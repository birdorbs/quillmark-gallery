// The gallery's site, written into dist/: an index of the catalogue, a page per quill with its
// pages as pictures, its fields and its commands, each quill's .quill file and JSON Schema,
// Quillmark App over every quill at app/, and llms.txt, sitemap.xml and robots.txt.
//
// Usage: node scripts/site.mjs [--strict]
// SITE names where dist/ is published, for canonical links, the sitemap and llms.txt; every
// other link is relative, so dist/ serves from any path. A quill that fails to render, pack or
// print its schema is left out and named at the end; --strict then exits 1.

import { spawnSync } from 'node:child_process';
import { copyFileSync, cpSync, existsSync, mkdirSync, readdirSync, readFileSync, renameSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { stringify } from 'yaml';
import { exampleMarkdown } from './example.mjs';
import { BIN, REPO, ROOT, SITE, TODAY, catalogue, node, quillmark, quills, readYaml, titleOf, useCommands, version } from './lib.mjs';

const strict = process.argv.includes('--strict');
const DIST = join(ROOT, 'dist');
const WORK = join(ROOT, '.cache', 'site');
const QUILLMARK = 'https://quillmark.dev/';
const QUILLMARK_REPO = 'https://github.com/birdorbs/quillmark';
const PAGE_PPI = 144;
const THUMB_PPI = 72;
/** CSS pixels per point of paper: a US Letter page is 34rem wide alone, 26rem among others. */
const ALONE = 544 / 612;
const AMONG = 416 / 612;
const RESERVED = ['app', 'quills'];
const ORIGIN = {
	original: 'Original to this gallery',
	'built-from-standard': 'Built from a published standard',
	'ported-wording': 'Carries the wording of its source',
	'official-form': 'An official form, filled in place',
	derived: 'Derived from another work'
};

const escape = (value) =>
	String(value).replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
/** Escaped text, with `backticked` words as code. */
const prose = (value) => escape(value).replace(/`([^`]+)`/g, '<code>$1</code>');
const sentence = (text) => (/[.!?]$/.test(text) ? text : `${text}.`);
const plural = (count, word) => `${count} ${word}${count === 1 ? '' : 's'}`;

function pngSize(file) {
	const header = readFileSync(file).subarray(16, 24);
	return { width: header.readUInt32BE(0), height: header.readUInt32BE(4) };
}

/**
 * Renders the quill's example as PNGs named `<stem>-<n>.png` in `dir`, and returns them in page
 * order. The acroform backend writes PDF alone, so its pages are pictured by pdftoppm.
 */
function renderPages(quill, dir, stem, ppi) {
	const scratch = join(WORK, 'render', quill.name, stem);
	rmSync(scratch, { recursive: true, force: true });
	mkdirSync(scratch, { recursive: true });
	const acroform = quill.meta.backend === 'acroform';
	const target = join(scratch, acroform ? 'p.pdf' : 'p.png');
	const report = quillmark(['render', quill.dir, '-o', target, ...(acroform ? [] : ['--ppi', String(ppi)]), '--today', TODAY]);
	if (!report.ok) throw new Error((report.diagnostics ?? []).map((d) => d.message).join('; ') || 'render failed');
	if (acroform) {
		const raster = spawnSync('pdftoppm', ['-png', '-r', String(ppi), target, join(scratch, 'p')], { encoding: 'utf8' });
		if (raster.error) throw new Error('an acroform quill renders only to PDF, and pdftoppm (poppler-utils) is not here to picture it');
		if (raster.status !== 0) throw new Error(`pdftoppm: ${raster.stderr.trim()}`);
	}
	const pageOf = (file) => Number(file.match(/-(\d+)\.png$/)?.[1] ?? 1);
	const files = readdirSync(scratch).filter((file) => file.endsWith('.png')).sort((a, b) => pageOf(a) - pageOf(b));
	if (files.length === 0) throw new Error('render wrote no page');
	return files.map((file, i) => {
		const name = `${stem}-${i + 1}.png`;
		renameSync(join(scratch, file), join(dir, name));
		return { file: name, ...pngSize(join(dir, name)) };
	});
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
	return `<table>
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

/** One page of the site. `up` is the way from the page to dist/: '' or '../'. */
function page({ up, path, title, description, image, main }) {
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
<link rel="stylesheet" href="${up}site.css">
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
<p>Made with <a href="${QUILLMARK}">Quillmark</a>, which turns a document into a form people fill in. <a href="${QUILLMARK_REPO}">Its source is on GitHub.</a></p>
<p><a href="${REPO}">The gallery's source</a> · <a href="${up}llms.txt">llms.txt</a></p>
</footer>
${COPY_SCRIPT}
</body>
</html>
`;
}

function provenanceList(quill) {
	const { provenance, meta } = quill;
	const rows = [];
	const link = (url, text = url) => `<a href="${escape(url)}">${escape(text)}</a>`;
	if (provenance) {
		const licence = provenance.licence ?? {};
		rows.push(['Origin', escape(ORIGIN[provenance.origin] ?? provenance.origin ?? 'Not recorded')]);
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
		if (provenance.kit) rows.push(['Kit', `${escape(provenance.kit)}, the design and fields it shares with its family`]);
		if ((provenance.fonts ?? []).length > 0) {
			rows.push(['Typefaces', provenance.fonts.map((font) => `${escape(font.family)} (${escape(font.licence)})`).join(', ')]);
		}
	} else {
		rows.push(['Licence', escape(meta.license ?? 'Not recorded')]);
		rows.push(['Origin', 'Not recorded: this quill carries no <code>provenance.yaml</code> yet']);
	}
	if (meta.author && meta.author !== 'Unknown') rows.push(['Author', escape(meta.author)]);
	rows.push(['Version', `${escape(quill.version)}, for the ${escape(meta.backend ?? 'typst')} backend${meta.requires ? `, on Quillmark ${escape(meta.requires)}` : ''}`]);
	const source = `${REPO}/tree/main/quills/${quill.name}/${quill.version}`;
	rows.push(['Source files', link(source, `quills/${quill.name}/${quill.version}`)]);
	return `<dl>\n${rows.map(([term, value]) => `<dt>${term}</dt><dd>${value}</dd>`).join('\n')}\n</dl>`;
}

function quillPage(entry) {
	const { quill, title, description, pages, markdown, category } = entry;
	const scale = pages.length === 1 ? ALONE : AMONG;
	const sheets = pages
		.map((image, i) => {
			const width = Math.max(Math.round((image.width / PAGE_PPI) * 72 * scale), 256);
			const alt = `${pages.length === 1 ? '' : `Page ${i + 1} of ${pages.length} of `}${pages.length === 1 ? 'The' : 'the'} example ${title}: ${sentence(description)}`;
			return `<li class="sheet" style="width:${width}px"><a href="${image.file}"><img src="${image.file}" width="${image.width}" height="${image.height}" alt="${escape(alt)}"${i === 0 ? ' fetchpriority="high"' : ' loading="lazy"'}></a></li>`;
		})
		.join('\n');
	const kinds = Object.entries(quill.schema).filter(([kind]) => kind !== 'main');
	const steps = useCommands(quill, SITE)
		.map((step) => `<li><p>${escape(step.does)}</p>${copyBlock(step.lines.join('\n'))}</li>`)
		.join('\n');
	const editor = `../app/?quill=${quill.name}`;
	const file = `../quills/${quill.name}-${quill.version}.quill`;

	const main = `<div class="wrap intro">
<p class="crumb"><a href="../">Gallery</a>${category ? ` / <a href="../#${category.id}">${escape(category.title)}</a>` : ''}</p>
<h1>${escape(title)}</h1>
<p class="lede">${prose(sentence(description))}</p>
<p class="actions">
<a class="button primary" href="${editor}">Open in the editor</a>
<a class="button" href="${file}" download>Download .quill</a>
</p>
<p class="facts">Version ${escape(quill.version)} · ${plural(pages.length, 'page')} · ${plural(fieldRows(quill.schema.main?.fields).filter((row) => row.prefix === '').length, 'field')}${kinds.length > 0 ? ` · ${plural(kinds.length, 'kind')} of card` : ''}</p>
</div>
<div class="desk">
<ul class="wrap sheets" aria-label="The example document, page by page">
${sheets}
</ul>
</div>
<div class="wrap parts">
<section class="part" aria-labelledby="use">
<h2 id="use">Use it</h2>
<div class="body">
<p><a href="${editor}">The editor</a> fills this quill in the browser and downloads the page as PDF or Word. From a terminal, with Node.js 22 or later:</p>
<ol class="steps">
${steps}
</ol>
</div>
</section>
<section class="part" aria-labelledby="fields">
<h2 id="fields">Fields</h2>
<div class="body">
<p>${prose(quill.schema.main?.description ?? `What a ${title} holds.`)} A program or a model reads the same fields as <a href="schema.json">a JSON Schema</a>.</p>
${fieldTable(quill.schema.main ?? {}, `The fields of ${title}`)}
${kinds
	.map(
		([kind, card]) => `<h3 id="card-${escape(kind)}">${escape(card.title ?? titleOf({ name: kind, schema: {} }))} <small>card <code>${escape(kind)}</code></small></h3>
${card.description ? `<p>${prose(card.description)}</p>` : ''}
${fieldTable(card, `The fields of a ${kind} card`)}`
	)
	.join('\n')}
</div>
</section>${
		markdown
			? `
<section class="part" aria-labelledby="example">
<h2 id="example">Example document</h2>
<div class="body">
<p>The document the pictures above show, as the Markdown file a writer or a program hands to Quillmark.</p>
<details>
<summary>${escape(quill.name)}.md</summary>
${copyBlock(markdown)}
</details>
</div>
</section>`
			: ''
	}
<section class="part" aria-labelledby="about">
<h2 id="about">Licence and source</h2>
<div class="body">
${provenanceList(quill)}
</div>
</section>
</div>`;

	return page({
		up: '../',
		path: `${quill.name}/`,
		title: `${title}: a Quillmark quill`,
		description: sentence(description),
		image: { path: `${quill.name}/${pages[0].file}`, ...pages[0], alt: `The first page of the example ${title}.` },
		main
	});
}

function indexPage(categories, count) {
	const sections = categories
		.map(
			(category) => `<section class="category" id="${category.id}" aria-labelledby="${category.id}-title">
<header>
<h2 id="${category.id}-title">${escape(category.title)}</h2>
<p>${prose(category.description)}</p>
</header>
<ul class="cards">
${category.entries
	.map(
		({ quill, title, description, thumb }) => `<li class="card">
<h3><a href="${quill.name}/">${escape(title)}</a></h3>
<p>${prose(sentence(description))}</p>
<div class="well"><img src="${quill.name}/${thumb.file}" width="${thumb.width}" height="${thumb.height}" alt="The first page of the example ${escape(title)}." loading="lazy"></div>
</li>`
	)
	.join('\n')}
</ul>
</section>`
		)
		.join('\n');
	const first = categories[0]?.entries[0];
	const sample = first?.quill.name ?? 'letter';
	const description = 'Everyday documents as Quillmark quills: each a typed form over a designed page. Open one in the editor, render it from a terminal, or unpack it to make your own.';

	const main = `<div class="wrap intro">
<h1>Quillmark Gallery</h1>
<p class="lede">Everyday documents as quills: each a typed form over a designed page. Fill one in the <a href="app/">editor</a>, render it from a terminal, or unpack it to make your own.</p>
<nav aria-label="Categories">
<ul class="contents">
${categories.map((category) => `<li><a href="#${category.id}">${escape(category.title)}</a></li>`).join('\n')}
<li><a href="#developers">For developers</a></li>
</ul>
</nav>
</div>
<div class="wrap">
${sections}
<section class="category part" id="developers" aria-labelledby="developers-title">
<h2 id="developers-title">For developers</h2>
<div class="body">
<p>Every quill here is one <code>.quill</code> file, linked from its page with its JSON Schema. An app that renders in the browser loads all ${count} at once from the gallery's packed quiver, by address:</p>
${copyBlock(`import { Quiver } from '@quillmark/quiver';

const quiver = await Quiver.fromBuiltUrl('${SITE}app/quiver/');
const quill = await quiver.getQuill('${sample}');`)}
<p><a href="app/quiver/quiver.json"><code>app/quiver/quiver.json</code></a> lists the quills and versions it holds. <a href="llms.txt"><code>llms.txt</code></a> indexes the gallery for a model: each quill with its page, its schema and its file. <a href="${QUILLMARK}">Quillmark's documentation</a> covers rendering a quill from JavaScript, Python and Rust.</p>
</div>
</section>
</div>`;

	return page({
		up: '',
		path: '',
		title: 'Quillmark Gallery: everyday documents as typed forms',
		description,
		image: first && { path: `${first.quill.name}/${first.pages[0].file}`, ...first.pages[0], alt: `The first page of the example ${first.title}.` },
		main
	});
}

function llmsTxt(categories) {
	const sample = categories[0]?.entries[0]?.quill ?? { name: 'letter', version: '0.1.0' };
	const lines = [
		'# Quillmark Gallery',
		'',
		'> Everyday documents as Quillmark quills. A quill is a document template: a typed form over a designed page. A document is a Markdown file whose YAML block fills the form, and Quillmark renders it to PDF, Word, PNG or SVG.',
		'',
		`Each quill below has a page with pictures of its example, a JSON Schema of its fields, and a \`.quill\` file, a zip of its source. To write a document for a quill, read its schema and write Markdown that opens with a \`~~~\` block naming \`$quill: <name>\` and the fields. Quillmark itself is documented at ${QUILLMARK} and its source is at ${QUILLMARK_REPO}.`,
		'',
		'## Use a quill',
		'',
		...useCommands(sample, SITE).flatMap((step) => [`${step.does}:`, '', '```sh', ...step.lines, '```', '']),
		`Render a document of your own: \`npx quillmark@latest render ${sample.name}-${sample.version}.quill document.md -o document.pdf\`.`,
		'',
		`Load every quill in a browser app: \`Quiver.fromBuiltUrl('${SITE}app/quiver/')\` from \`@quillmark/quiver\`.`,
		'',
		`Fill a quill in the browser: ${SITE}app/?quill=<name>.`,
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
	const urls = [SITE, ...entries.map((entry) => `${SITE}${entry.quill.name}/`), `${SITE}app/`];
	return `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
${urls.map((url) => `<url><loc>${escape(url)}</loc></url>`).join('\n')}
</urlset>
`;
}

/** Everything one quill puts in dist/, or a throw naming what failed. */
async function lay(quill) {
	if (RESERVED.includes(quill.name)) throw new Error(`the site keeps ${quill.name}/ for itself`);
	const out = join(DIST, quill.name);
	mkdirSync(out, { recursive: true });

	const pages = renderPages(quill, out, 'page', PAGE_PPI);
	const [thumb, ...rest] = renderPages(quill, out, 'thumb', THUMB_PPI);
	for (const extra of rest) rmSync(join(out, extra.file));

	const bundle = join(DIST, 'quills', `${quill.name}-${quill.version}.quill`);
	const pack = quillmark(['pack', quill.dir, '-o', bundle]);
	if (!pack.ok) throw new Error(`pack: ${(pack.diagnostics ?? []).map((d) => d.message).join('; ')}`);

	const schema = node(BIN, ['schema', quill.dir]);
	if (schema.status !== 0) throw new Error(`schema: ${schema.stderr.trim()}`);
	JSON.parse(schema.stdout);
	writeFileSync(join(out, 'schema.json'), schema.stdout);

	const stage = join(WORK, 'stage', quill.name);
	rmSync(stage, { recursive: true, force: true });
	for (const each of readdirSync(join(ROOT, 'quills', quill.name))) {
		const from = join(ROOT, 'quills', quill.name, each);
		if (existsSync(join(from, 'Quill.yaml'))) cpSync(from, join(stage, 'quills', quill.name, each), { recursive: true });
	}
	const markdown = await exampleMarkdown(quill.name, stage);

	return { quill, title: titleOf(quill), description: quill.meta.description ?? titleOf(quill), pages, thumb, markdown };
}

/**
 * Quillmark App over the quills that made it, at dist/app/. It is built from their staged
 * copies, so a quill left out, or a directory under quills/ that is not yet one, stays out.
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
		if (!served.includes(quill.name)) throw new Error(`the app does not serve ${quill.name}, which its page links to`);
	}
}

console.log(`${version()}\n${SITE}\n`);
rmSync(DIST, { recursive: true, force: true });
mkdirSync(join(DIST, 'quills'), { recursive: true });

const laid = new Map();
const failed = [];
for (const quill of quills()) {
	try {
		laid.set(quill.name, await lay(quill));
		console.log(`laid  ${quill.name}@${quill.version}`);
	} catch (error) {
		failed.push(quill.name);
		rmSync(join(DIST, quill.name), { recursive: true, force: true });
		rmSync(join(DIST, 'quills', `${quill.name}-${quill.version}.quill`), { force: true });
		console.warn(`warn  ${quill.name}@${quill.version} is left out: ${error.message}`);
	}
}

const categories = catalogue([...laid.values()].map((entry) => entry.quill)).map((category) => ({
	...category,
	entries: category.quills.map((quill) => Object.assign(laid.get(quill.name), { category }))
}));
const entries = categories.flatMap((category) => category.entries);

buildApp(entries);
for (const entry of entries) writeFileSync(join(DIST, entry.quill.name, 'index.html'), quillPage(entry));
writeFileSync(join(DIST, 'index.html'), indexPage(categories, entries.length));
writeFileSync(join(DIST, 'llms.txt'), llmsTxt(categories));
writeFileSync(join(DIST, 'sitemap.xml'), sitemap(entries));
writeFileSync(join(DIST, 'robots.txt'), `User-agent: *\nAllow: /\n\nSitemap: ${SITE}sitemap.xml\n`);
for (const file of ['site.css', 'logo.svg']) copyFileSync(join(ROOT, 'site', file), join(DIST, file));

console.log(`\n${plural(entries.length, 'quill')} in dist/`);
if (failed.length > 0) console.warn(`left out: ${failed.join(', ')}`);
process.exit(strict && failed.length > 0 ? 1 : 0);
