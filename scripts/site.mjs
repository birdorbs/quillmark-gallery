// The gallery's site, written into dist/: an index of the catalogue, a page per quill with its
// live editor, its fields and its commands, each quill's .quill file and JSON Schema,
// Quillmark App over every quill at app/, and llms.txt, sitemap.xml and robots.txt.
//
// A quill with a showcase (AUTHORING.md) is pictured by it, and its editor opens on it.
//
// Usage: node scripts/site.mjs [--strict]
// SITE names where dist/ is published, for canonical links, the sitemap and llms.txt; every
// other link is relative, so dist/ serves from any path. A quill that fails to render, pack or
// print its schema is left out and named at the end; --strict then exits 1.

import { spawn } from 'node:child_process';
import { copyFileSync, cpSync, existsSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { availableParallelism } from 'node:os';
import { dirname, join } from 'node:path';
import { svelte } from '@sveltejs/vite-plugin-svelte';
import { build } from 'vite';
import { stringify } from 'yaml';
import { openForm, paintPage } from './acroform.mjs';
import { exampleMarkdown, picturesOf } from './example.mjs';
import { BIN, QUILLS, REPO, ROOT, SITE, TODAY, catalogue, featured, leads, notes, ownCommands, quillmark, quills, readYaml, showcase, titleOf, version, versionsOf } from './lib.mjs';
import { readPng, shrink, smallPng } from './picture.mjs';

const strict = process.argv.includes('--strict');
const DIST = join(ROOT, 'dist');
const WORK = join(ROOT, '.cache', 'site');
const QUILLMARK = 'https://quillmark.dev/';
const QUILLMARK_REPO = 'https://github.com/birdorbs/quillmark';
const PAGE_PPI = 144;
/** The index draws a page about 200 CSS pixels wide, so a third of a page's picture is sharp at twice that. */
const THUMB_SHRINK = 3;
/** The first browsers with `light-dark()`: a lower target rewrites it, and the editor loses its colours. */
const CSS_TARGET = ['chrome123', 'edge123', 'firefox128', 'safari18'];
const RESERVED = ['app', 'editor', 'quills'];

const escape = (value) =>
	String(value).replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
/** Escaped text, with `backticked` words as code. */
const prose = (value) => escape(value).replace(/`([^`]+)`/g, '<code>$1</code>');
const sentence = (text) => (/[.!?]$/.test(text) ? text : `${text}.`);
/** The first sentence of a description. */
const opening = (text) => {
	const open = (part) => part.split('(').length > part.split(')').length;
	const parts = text.split(/(?<=[a-z\d)][.!?])\s+(?=[A-Z\d])/);
	let first = parts.shift();
	while (open(first) && parts.length > 0) first += ` ${parts.shift()}`;
	return first;
};
const plural = (count, word) => `${count} ${word}${count === 1 ? '' : 's'}`;

/** Runs quillmark without holding up the other quills, and answers what it wrote to stdout. */
function run(args) {
	return new Promise((resolve, reject) => {
		const child = spawn(process.execPath, [BIN, ...args], { cwd: ROOT, stdio: ['ignore', 'pipe', 'pipe'] });
		const [out, err] = [[], []];
		child.stdout.on('data', (data) => out.push(data));
		child.stderr.on('data', (data) => err.push(data));
		child.on('error', reject);
		child.on('close', (code) => {
			const text = Buffer.concat(out).toString();
			if (code === 0) resolve(text);
			else reject(new Error(`quillmark ${args[0]}: ${(Buffer.concat(err).toString() || text).trim()}`));
		});
	});
}

/**
 * Pictures the first page of the document that leads the quill, as `page.png` in `dir` and small as
 * `thumb.png`. The acroform backend writes PDF alone, so the engine paints its page.
 */
async function pictures(quill, dir, shown) {
	let raster;
	if (quill.meta.backend === 'acroform') {
		const { session } = await openForm(quill.dir, shown && readFileSync(shown, 'utf8'));
		raster = paintPage(session, 0, PAGE_PPI);
	} else {
		const scratch = join(WORK, 'render', quill.name);
		rmSync(scratch, { recursive: true, force: true });
		mkdirSync(scratch, { recursive: true });
		await run(['render', quill.dir, ...(shown ? [shown] : []), '-o', join(scratch, 'p.png'), '--ppi', String(PAGE_PPI), '--today', TODAY]);
		const pageOf = (file) => Number(file.match(/-(\d+)\.png$/)?.[1] ?? 1);
		const [first] = readdirSync(scratch).sort((a, b) => pageOf(a) - pageOf(b));
		if (!first) throw new Error('render wrote no page');
		raster = readPng(readFileSync(join(scratch, first)));
	}
	const keep = (file, image) => {
		writeFileSync(join(dir, file), smallPng(image));
		return { file, width: image.width, height: image.height };
	};
	return {
		first: keep('page.png', raster),
		thumb: keep('thumb.png', shrink(raster, THUMB_SHRINK))
	};
}

const SHAPES = { lines: 'lines', blocks: 'blocks' };

function typeOf(field) {
	const optional = field.type.endsWith('?');
	const type = optional ? field.type.slice(0, -1) : field.type;
	let words = type;
	if (type === 'array') words = field.items?.type === 'object' ? 'rows' : `list of ${typeOf(field.items ?? { type: 'text' })}`;
	else if (type === 'object') words = 'group';
	else if (type === 'enum') words = 'choice';
	else if (type === 'matrix') words = 'checklist';
	else if (SHAPES[field.shape]) words = `${type}, ${SHAPES[field.shape]}`;
	return words;
}

function notesOf(field) {
	const type = field.type.replace(/\?$/, '');
	const notes = [];
	const code = (value) => `<code>${escape(value)}</code>`;
	if (type === 'enum') notes.push(`One of ${(field.values ?? []).map(code).join(', ')}.`);
	if (type === 'matrix') notes.push(`Tick any of ${Object.keys(field.members ?? {}).map(code).join(', ')}.`);
	if ((type === 'number' || type === 'integer') && (field.min !== undefined || field.max !== undefined)) {
		notes.push(
			field.min !== undefined && field.max !== undefined
				? `From ${field.min} to ${field.max}.`
				: field.min !== undefined
					? `At least ${field.min}.`
					: `At most ${field.max}.`
		);
	}
	if (type === 'array' && field.max !== undefined) notes.push(`Up to ${field.max}.`);
	if ((type === 'text' || type === 'richtext') && field.max !== undefined) notes.push(`Up to ${field.max} characters.`);
	if (field.default !== undefined && field.default !== '' && typeof field.default !== 'object') {
		notes.push(`Default ${code(field.default)}.`);
	}
	return notes;
}

/** A card's fields as table rows, nested ones under the address a document writes them at. */
function fieldRows(fields, prefix = '', when = '') {
	return Object.entries(fields ?? {}).flatMap(([key, field]) => {
		const type = field.type.replace(/\?$/, '');
		const inner = type === 'array' && field.items?.type === 'object' ? field.items.properties : field.properties;
		const address = `${prefix}${key}`;
		const variants = Object.entries(field.variants ?? {}).flatMap(([choice, extra]) =>
			fieldRows(extra, `${address}.`, `Only when <code>${escape(address)}</code> is <code>${escape(choice)}</code>.`)
		);
		return [
			{ address, prefix, key, type: typeOf(field), help: field.description ?? field.title ?? '', notes: [...(when ? [when] : []), ...notesOf(field)], group: inner !== undefined && prefix === '' },
			...(inner ? fieldRows(inner, `${address}${type === 'array' ? '[].' : '.'}`, when) : []),
			...variants
		];
	});
}

function fieldTable(card, caption) {
	const rows = fieldRows(card.fields);
	if ('body' in card) {
		rows.push({
			address: 'body',
			prefix: '',
			key: 'body',
			type: 'richtext, blocks',
			help: card.body?.description ?? 'The text after the fields, written as Markdown.',
			notes: []
		});
	}
	if (rows.length === 0) return '';
	return `<table class="fields">
<caption>${escape(caption)}</caption>
<thead><tr><th scope="col">Field</th><th scope="col">Type</th><th scope="col">What to type</th></tr></thead>
<tbody>
${rows
	.map(
		(row) =>
			`<tr${row.group ? ' class="group"' : ''}><th scope="row"><code>${row.prefix ? `<span class="in">${escape(row.prefix)}</span>` : ''}${escape(row.key)}</code></th><td class="type">${escape(row.type)}</td><td>${prose(row.help)}${row.notes.length > 0 ? `<small>${row.notes.join(' ')}</small>` : ''}</td></tr>`
	)
	.join('\n')}
</tbody>
</table>`;
}

const copyBlock = (text) => `<div class="copy"><pre><code>${escape(text)}</code></pre></div>`;

const COPY_SCRIPT = `<script>
for (const block of document.querySelectorAll('.copy')) {
	const button = document.createElement('button');
	button.type = 'button';
	button.textContent = 'Copy';
	button.addEventListener('click', async () => {
		await navigator.clipboard.writeText(block.querySelector('pre').textContent);
		button.textContent = 'Copied';
		setTimeout(() => (button.textContent = 'Copy'), 1600);
	});
	block.classList.add('has-button');
	block.append(button);
}
</script>`;

/** Fetches `files` into the browser's cache once the page itself has loaded, unless the reader asked for less data. Safari has no `<link rel="prefetch">`. */
const loadAhead = (files) => `<script type="module">
if (document.readyState !== 'complete') await new Promise((loaded) => addEventListener('load', loaded));
const files = navigator.connection?.saveData ? [] : ${JSON.stringify(files)};
for (const file of files) fetch(file, { priority: 'low' }).then((response) => response.arrayBuffer()).catch(() => {});
</script>`;

/** One page of the site. `up` is the way from the page to dist/: '' or '../'. */
function page({ up, path, title, description, image, head = '', main }) {
	const canonical = `${SITE}${path}`;
	return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${escape(title)}</title>
<meta name="description" content="${escape(description)}">
<link rel="canonical" href="${escape(canonical)}">
<meta property="og:type" content="website">
<meta property="og:site_name" content="Quillmark Gallery">
<meta property="og:title" content="${escape(title)}">
<meta property="og:description" content="${escape(description)}">
<meta property="og:url" content="${escape(canonical)}">${
		image
			? `
<meta property="og:image" content="${escape(SITE + image.path)}">
<meta property="og:image:width" content="${image.width}">
<meta property="og:image:height" content="${image.height}">
<meta property="og:image:alt" content="${escape(image.alt)}">
<meta name="twitter:card" content="summary_large_image">`
			: ''
	}
<link rel="icon" href="${up}logo.svg" type="image/svg+xml">
<link rel="stylesheet" href="${up}site.css">${head}
</head>
<body>
<a class="skip" href="#main">Skip to the content</a>
<header class="wrap head">
<a class="mark" href="${up || './'}"><img src="${up}logo.svg" alt="" width="26" height="26">quillmark <span>gallery</span></a>
<nav aria-label="Quillmark">
<a href="${QUILLMARK}">Docs</a>
<a href="${REPO}">GitHub</a>
</nav>
</header>
<main id="main">
${main}
</main>
<footer class="wrap foot">
<p>Made with <a href="${QUILLMARK}">Quillmark</a>, <a href="${QUILLMARK_REPO}">open source on GitHub</a>.</p>
<p><a href="${REPO}#use-these-in-your-app">Use these in your app</a> · <a href="${up}llms.txt">llms.txt</a></p>
</footer>
${COPY_SCRIPT}
</body>
</html>
`;
}

function provenanceList(quill) {
	const { provenance, meta } = quill;
	const rows = [['What it is', prose(sentence(meta.description ?? titleOf(quill)))]];
	const link = (url, text = url) => `<a href="${escape(url)}">${escape(text)}</a>`;
	if (provenance) {
		const licence = provenance.licence ?? {};
		if (provenance.source?.name) {
			const { name, url, version: edition, retrieved } = provenance.source;
			const detail = [edition && `version ${edition}`, retrieved && `retrieved ${retrieved}`].filter(Boolean).join(', ');
			rows.push(['Source', `${url ? link(url, name) : escape(name)}${detail ? `, ${escape(detail)}` : ''}`]);
		}
		if (provenance.attribution) rows.push(['Attribution', prose(provenance.attribution)]);
		if (provenance.changes) rows.push(['Changes', prose(provenance.changes)]);
		rows.push([
			'Licence',
			[
				licence.layout && `layout ${escape(licence.layout)}`,
				licence.example && `example content ${escape(licence.example)}`,
				licence.wording && `wording ${escape(licence.wording)}`
			]
				.filter(Boolean)
				.join(', ') || 'Not recorded'
		]);
		if ((provenance.fonts ?? []).length > 0) {
			rows.push(['Typefaces', provenance.fonts.map((font) => `${escape(font.family)} (${escape(font.licence)})`).join(', ')]);
		}
	} else {
		rows.push(['Licence', escape(meta.license ?? 'Not recorded')]);
	}
	if (meta.author && !['Unknown', 'Quillmark Gallery'].includes(meta.author)) rows.push(['Author', escape(meta.author)]);
	rows.push(['Version', `${escape(quill.version)}${meta.requires ? `, on Quillmark ${escape(meta.requires)}` : ''}`]);
	const source = `${REPO}/tree/HEAD/quills/${quill.name}/${quill.version}`;
	rows.push(['Template file', link(`../quills/${quill.name}-${quill.version}.quill`, `${quill.name}-${quill.version}.quill`)]);
	rows.push(['Source files', link(source, `quills/${quill.name}/${quill.version}`)]);
	return `<dl>\n${rows.map(([term, value]) => `<dt>${term}</dt><dd>${value}</dd>`).join('\n')}\n</dl>`;
}

function quillPage(entry, editor) {
	const { quill, title, description, first, markdown, category, carried } = entry;
	const shown = { src: first.file, width: first.width, height: first.height, alt: `The first page of the example ${title}: ${sentence(description)}` };
	const editing = {
		quill: `../quills/${quill.name}-${quill.version}.quill`,
		older: versionsOf(quill.name).filter((version) => version !== quill.version).map((version) => ({ version, quill: `../quills/${quill.name}-${version}.quill` })),
		markdown,
		name: quill.name,
		images: Object.fromEntries(carried.map((path) => [path, `example/${path}`])),
		page: shown
	};
	const kinds = Object.entries(quill.schema).filter(([kind]) => kind !== 'document');
	const lead = sentence(leads()[quill.name] ?? opening(description));
	const note = notes()[quill.name];
	const count = fieldRows(quill.schema.document?.fields).filter((row) => row.prefix === '').length;
	const fold = (id, title, body) => `<details id="${id}">
<summary><h2>${title}</h2></summary>
<div class="body">
${body}
</div>
</details>`;

	const example = markdown
		? fold(
				'example',
				'Example document',
				`<p>The Markdown behind the example above.${
					carried.length > 0
						? ` Its pictures: ${carried.map((path) => `<a href="example/${escape(path)}" download><code>${escape(path)}</code></a>`).join(', ')}.`
						: ''
				}</p>
${copyBlock(markdown)}`
			)
		: '';
	const fields = fold(
		'fields',
		count > 1 ? `All ${count} fields` : 'Fields',
		`<p>Also as <a href="schema.json">a JSON Schema</a>.</p>
${fieldTable(quill.schema.document ?? {}, `The fields of ${title}`)}
${kinds
	.map(
		([kind, card]) => `<h3 id="card-${escape(kind)}">${escape(card.label ?? titleOf({ name: kind, schema: {} }))} <small>card <code>${escape(kind)}</code></small></h3>
${card.description ? `<p>${prose(card.description)}</p>` : ''}
${fieldTable(card, `The fields of a ${kind} card`)}`
	)
	.join('\n')}`
	);

	const main = `<div class="wrap intro">
<p class="crumb"><a href="../">Gallery</a>${category ? ` / <a href="../#${category.id}">${escape(category.title)}</a>` : ''}</p>
<h1>${escape(title)}</h1>
<p class="lede">${prose(lead)} <a href="#make-it-your-own">Make it your own</a></p>
${note ? `<p class="caveat">${prose(note)}</p>` : ''}
</div>
<div class="wrap">
<div class="qm-embed" id="editor">
<div class="qm-bar qm-head"></div>
<div class="qm-split qm-seam" data-qm-show="2">
<div><div class="editor-wait" role="status" aria-label="Loading the editor"><span></span></div></div>
<div class="qm-sheet"><div class="editor-opening"><img src="${shown.src}" width="${shown.width}" height="${shown.height}" alt="${escape(shown.alt)}" fetchpriority="high"></div></div>
</div>
</div>
</div>
<script type="application/json" id="opening">${JSON.stringify(editing).replaceAll('<', '\\u003c')}</script>
<div class="wrap parts">
<section class="part" aria-labelledby="make-it-your-own">
<h2 id="make-it-your-own">Make it your own</h2>
<div class="body">
<p>Copy this template to your computer, with Node.js 22 or later:</p>
${copyBlock(ownCommands(quill)[0])}
<p>Run the command it prints to write your documents in Quillmark App. To change the design, edit the files.</p>
</div>
</section>
<div class="folds">
${example}
${fields}
${fold('about', 'Licence and source', provenanceList(quill))}
</div>
</div>`;

	return page({
		up: '../',
		path: `${quill.name}/`,
		title: `${title} | Quillmark Gallery`,
		description: lead,
		image: { path: `${quill.name}/${first.file}`, ...first, alt: `The first page of the example ${title}.` },
		head: `\n<link rel="stylesheet" href="../${editor.style}">\n<script type="module" src="../${editor.script}"></script>`,
		main
	});
}

function indexPage(categories, editor) {
	const section = (id, title, entries) => `<section class="category" id="${id}" aria-labelledby="${id}-title">
<h2 id="${id}-title">${escape(title)}</h2>
<ul class="cards">
${entries
	.map(
		({ quill, title, thumb }) => `<li class="card">
<h3><a href="${quill.name}/">${escape(title)}</a></h3>
<div class="well"><img src="${quill.name}/${thumb.file}" width="${thumb.width}" height="${thumb.height}" alt="The first page of the example ${escape(title)}." loading="lazy"></div>
</li>`
	)
	.join('\n')}
</ul>
</section>`;
	const all = categories.flatMap((category) => category.entries);
	const start = featured().flatMap((name) => all.find((entry) => entry.quill.name === name) ?? []);
	const sections = [
		...(start.length > 0 ? [section('start', 'Start from one of these', start)] : []),
		...categories.map((category) => section(category.id, category.title, category.entries))
	].join('\n');
	const first = categories[0]?.entries[0];
	const description = 'Document templates to edit in your browser and download as PDF or Word.';

	const main = `<h1 class="unseen">Quillmark Gallery</h1>
<div class="wrap">
<nav aria-label="Categories">
<ul class="contents">
${categories.map((category) => `<li><a href="#${category.id}">${escape(category.title)}</a></li>`).join('\n')}
</ul>
</nav>
</div>
<div class="wrap">
${sections}
</div>
${loadAhead(editor.files)}`;

	return page({
		up: '',
		path: '',
		title: 'Quillmark Gallery: document templates for PDF and Word',
		description,
		image: first && { path: `${first.quill.name}/${first.first.file}`, ...first.first, alt: `The first page of the example ${first.title}.` },
		main
	});
}

function llmsTxt(categories) {
	const sample = categories[0]?.entries[0]?.quill ?? { name: 'letter', version: '0.1.0' };
	const lines = [
		'# Quillmark Gallery',
		'',
		'> Everyday documents as Quillmark quills. A quill is a document template: typed fields over a designed page. A document is a Markdown file whose YAML block fills the fields, and Quillmark renders it to PDF, Word, PNG or SVG.',
		'',
		`Each quill below has a page with pictures of its example, a JSON Schema of its fields, and a \`.quill\` file, a zip of its source. To write a document for a quill, read its schema and write Markdown that opens with its title, \`# document :: <title>\`, where the quill takes one, then a \`~~~yaml\` block naming \`$quill: <name>\` and the fields. Its text follows, and each card opens on a line of its own, \`# <kind> :: <title>\`, with a \`~~~yaml\` block for its fields. Quillmark itself is documented at ${QUILLMARK} and its source is at ${QUILLMARK_REPO}.`,
		'',
		'## Use a quill',
		'',
		'Start a quill of your own from a copy of one here:',
		'',
		'```sh',
		...ownCommands(sample),
		'```',
		'',
		`Render a document with a quill as it is, from its \`.quill\` file: \`curl -LO ${SITE}quills/${sample.name}-${sample.version}.quill\`, then \`npx quillmark@latest render ${sample.name}-${sample.version}.quill document.md -o document.pdf\`.`,
		'',
		`Load every quill in a browser app: \`Quiver.fromBuiltUrl('${SITE}app/quiver/')\` from \`@quillmark/quiver\`.`,
		'',
		`Edit a quill's document in the browser, on its own page: ${SITE}<name>/.`,
		''
	];
	for (const category of categories) {
		lines.push(`## ${category.title}`, '', category.description, '');
		for (const { quill, title, description } of category.entries) {
			lines.push(
				`- [${title}](${SITE}${quill.name}/): ${sentence(description)} Name \`${quill.name}\`, version ${quill.version}. [Schema](${SITE}${quill.name}/schema.json). [Quill file](${SITE}quills/${quill.name}-${quill.version}.quill).`
			);
		}
		lines.push('');
	}
	return lines.join('\n');
}

function sitemap(entries) {
	const urls = [SITE, ...entries.map((entry) => `${SITE}${entry.quill.name}/`)];
	return `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
${urls.map((url) => `<url><loc>${escape(url)}</loc></url>`).join('\n')}
</urlset>
`;
}

/** Copies a showcase's pictures beside its page. */
function carry(paths, from, to) {
	for (const path of paths) {
		mkdirSync(dirname(join(to, path)), { recursive: true });
		copyFileSync(join(from, path), join(to, path));
	}
	return paths;
}

/** Everything one quill puts in dist/, or a throw naming what failed. */
async function lay(quill) {
	if (RESERVED.includes(quill.name)) throw new Error(`the site keeps ${quill.name}/ for itself`);
	const out = join(DIST, quill.name);
	mkdirSync(out, { recursive: true });

	const shown = showcase(quill.name);
	const work = await Promise.allSettled([
		pictures(quill, out, shown),
		run(['schema', quill.dir]),
		...versionsOf(quill.name).map((version) =>
			run(['pack', join(QUILLS, quill.name, version), '-o', join(DIST, 'quills', `${quill.name}-${version}.quill`)])
		)
	]);
	for (const { reason } of work) if (reason) throw reason;
	const [{ first, thumb }, schema] = work.map(({ value }) => value);
	JSON.parse(schema);
	writeFileSync(join(out, 'schema.json'), schema);

	const stage = join(WORK, 'stage', quill.name);
	rmSync(stage, { recursive: true, force: true });
	for (const each of readdirSync(join(ROOT, 'quills', quill.name))) {
		const from = join(ROOT, 'quills', quill.name, each);
		if (existsSync(join(from, 'Quill.yaml'))) cpSync(from, join(stage, 'quills', quill.name, each), { recursive: true });
	}
	const markdown = shown ? readFileSync(shown, 'utf8') : await exampleMarkdown(quill.name, stage);
	const carried = shown ? carry(await picturesOf(quill.name, markdown, stage), dirname(shown), join(out, 'example')) : [];

	return { quill, carried, title: titleOf(quill), description: quill.meta.description ?? titleOf(quill), first, thumb, markdown };
}

/**
 * Quillmark App over the quills that made it, at dist/app/. It is built from their staged
 * copies, so a quill left out, or a directory under quills/ that is not yet one, stays out. Its
 * icon is the site's logo.
 */
function buildApp(entries) {
	const stage = join(WORK, 'app');
	rmSync(stage, { recursive: true, force: true });
	mkdirSync(stage, { recursive: true });
	for (const { quill } of entries) {
		cpSync(join(WORK, 'stage', quill.name, 'quills', quill.name), join(stage, 'quills', quill.name), { recursive: true });
	}
	const config = join(stage, 'app.yaml');
	writeFileSync(config, stringify({ ...readYaml(join(ROOT, 'app.yaml')), quills: '.' }));
	if (existsSync(join(ROOT, 'app.css'))) copyFileSync(join(ROOT, 'app.css'), join(stage, 'app.css'));
	const report = quillmark(['build', '--config', config, '--out', join(DIST, 'app')]);
	if (!report.ok) throw new Error(`quillmark build: ${(report.diagnostics ?? []).map((d) => d.message).join('; ')}`);
	const served = readYaml(join(DIST, 'app', 'quiver', 'quiver.json')).quills.map((quill) => quill.name);
	for (const { quill } of entries) {
		if (!served.includes(quill.name)) throw new Error(`the app does not serve ${quill.name}`);
	}
	const index = join(DIST, 'app', 'index.html');
	const page = readFileSync(index, 'utf8');
	const icon = /<link\s+rel="icon"[^>]*>/;
	if (!icon.test(page)) throw new Error('the app has no icon to replace with the logo');
	writeFileSync(index, page.replace(icon, '<link rel="icon" href="../logo.svg" type="image/svg+xml">'));
}

/**
 * The live editor the quills' pages share, at dist/editor/: its script, its stylesheet and every file
 * it loads to open a document, as paths under dist/. It compiles with the `@quillmark/wasm` that `quillmark` brings, which packed the quills.
 */
async function buildEditor() {
	const { output } = await build({
		configFile: false,
		root: join(ROOT, 'site', 'editor'),
		base: './',
		logLevel: 'warn',
		plugins: [svelte({ configFile: false })],
		build: {
			outDir: join(DIST, 'editor'),
			emptyOutDir: true,
			assetsDir: '',
			cssCodeSplit: false,
			cssTarget: CSS_TARGET,
			chunkSizeWarningLimit: 4096,
			rolldownOptions: { input: join(ROOT, 'site', 'editor', 'main.js') }
		}
	});
	const script = output.find((file) => file.type === 'chunk' && file.isEntry);
	const style = output.find((file) => file.type === 'asset' && file.fileName.endsWith('.css'));
	const loads = output.filter(({ fileName }) => /^worker|\.wasm$|\.[ot]tf$/.test(fileName) && !fileName.startsWith('KaTeX'));
	return {
		script: `editor/${script.fileName}`,
		style: `editor/${style.fileName}`,
		files: [script, style, ...loads].map((file) => `editor/${file.fileName}`)
	};
}

console.log(`${version()}\n${SITE}\n`);
rmSync(DIST, { recursive: true, force: true });
mkdirSync(join(DIST, 'quills'), { recursive: true });

const laid = new Map();
const failed = [];
const waiting = quills();
await Promise.all(
	Array.from({ length: Math.min(4, availableParallelism()) }, async () => {
		for (let quill = waiting.shift(); quill; quill = waiting.shift()) {
			try {
				laid.set(quill.name, await lay(quill));
				console.log(`laid  ${quill.name}@${quill.version}`);
			} catch (error) {
				failed.push(quill.name);
				rmSync(join(DIST, quill.name), { recursive: true, force: true });
				for (const version of versionsOf(quill.name)) rmSync(join(DIST, 'quills', `${quill.name}-${version}.quill`), { force: true });
				console.warn(`warn  ${quill.name}@${quill.version} is left out: ${error.message}`);
			}
		}
	})
);

const categories = catalogue([...laid.values()].map((entry) => entry.quill)).map((category) => ({
	...category,
	entries: category.quills.map((quill) => Object.assign(laid.get(quill.name), { category }))
}));
const entries = categories.flatMap((category) => category.entries);

buildApp(entries);
const editor = await buildEditor();
for (const entry of entries) writeFileSync(join(DIST, entry.quill.name, 'index.html'), quillPage(entry, editor));
writeFileSync(join(DIST, 'index.html'), indexPage(categories, editor));
writeFileSync(join(DIST, 'llms.txt'), llmsTxt(categories));
writeFileSync(join(DIST, 'sitemap.xml'), sitemap(entries));
writeFileSync(join(DIST, 'robots.txt'), `User-agent: *\nAllow: /\n\nSitemap: ${SITE}sitemap.xml\n`);
for (const file of ['site.css', 'logo.svg']) copyFileSync(join(ROOT, 'site', file), join(DIST, file));

console.log(`\n${plural(entries.length, 'quill')} in dist/`);
if (failed.length > 0) console.warn(`left out: ${failed.join(', ')}`);
process.exit(strict && failed.length > 0 ? 1 : 0);
