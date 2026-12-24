// Proves two things.
//
// The quill's wording is Common Paper's: the text of the published source and of the rendered PDF
// are the same, character for character and in order, with only whitespace left out.
//
// The agreements kit reads terms faithfully: the published terms of its siblings, listed in
// siblings/sources.yaml, print the same way; what a person types comes back out of the PDF with
// nothing added; and markup the kit does not know stops the render.
//
// Usage: node design/mutual_nda/verify.mjs [<directory holding the downloaded source files>]
// Without a directory each source is downloaded from its recorded URL. Either way it must match
// the sha256 recorded beside the URL. Needs `pdftotext`, `pdfinfo` and
// `unzip`. Exits 1 on any difference.

import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { cpSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parse } from 'yaml';
import { TODAY, fixtures, quillmark, readYaml } from '../../scripts/lib.mjs';

const HERE = fileURLToPath(new URL('.', import.meta.url));
const ROOT = join(HERE, '../..');
const QUILL = join(ROOT, 'quills/mutual_nda/0.1.0');
const KIT = join(ROOT, 'kits/agreements/package');
const [termsFile, coverFile] = readYaml(join(QUILL, 'provenance.yaml')).source.files;
const siblings = readYaml(join(HERE, 'siblings/sources.yaml'));
const local = process.argv[2];
const out = mkdtempSync(join(tmpdir(), 'mutual-nda-'));
// Poppler complains on stderr of a tag it does not know in a PDF/UA file.
const QUIET = { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] };
let failures = 0;

function report(ok, label, detail = '') {
	if (!ok) failures += 1;
	console.log(`${ok ? 'ok  ' : 'FAIL'}  ${label}${ok || !detail ? '' : `\n${detail}`}`);
}

async function download({ url, sha256 }) {
	const matches = (bytes) => createHash('sha256').update(bytes).digest('hex') === sha256;
	if (local) {
		for (const name of readdirSync(local)) {
			if (!/\.(md|pdf)$/.test(name)) continue;
			const bytes = readFileSync(join(local, name));
			if (matches(bytes)) return bytes;
		}
		throw new Error(`${local} holds no file with the sha256 recorded for ${basename(url)}`);
	}
	const response = await fetch(url);
	if (!response.ok) throw new Error(`${url}: ${response.status}`);
	const bytes = Buffer.from(await response.arrayBuffer());
	if (!matches(bytes)) throw new Error(`${url} is not the recorded file`);
	return bytes;
}

const squeeze = (text) => text.replace(/\s+/g, '');
const INVISIBLE = /[\u00ad\u061c\u180e\u200b-\u200f\u202a-\u202e\u2060-\u2064\ufeff]/;

// Markdown's own marks, which print as style and not as words.
const unmarked = (markdown) =>
	markdown
		.replace(/<\/?(span|label)\b[^>]*>/g, '')
		.replace(/\[([^\]]+)\]\(https?:[^)]*\)/g, '$1')
		.replace(/\*\*/g, '')
		.replace(/^#+\s+/gm, '');

// A subclause prints under its clause's number: item 1 of clause 2 is "2.1".
function renumbered(markdown) {
	let clause = 0;
	return markdown
		.split('\n')
		.map((line) => {
			clause = /^(\d+)\. /.exec(line)?.[1] ?? clause;
			return line.replace(/^ {4}(\d+)\. /, `${clause}.$1 `);
		})
		.join('\n');
}

// The body of the pages in reading order, without the running header and footer, which are the
// quill's.
function printed(pdf, first = 1, last = 999) {
	const page = /Page size:\s+([\d.]+) x ([\d.]+)/.exec(execFileSync('pdfinfo', [pdf], QUIET));
	const [width, height] = [Math.ceil(page[1]), Math.floor(page[2])];
	const area = ['-x', '0', '-y', '36', '-W', String(width), '-H', String(height - 36 - 38)];
	return execFileSync('pdftotext', ['-raw', '-nopgbrk', ...area, '-f', String(first), '-l', String(last), pdf, '-'], QUIET);
}

function render(quill, id, ...args) {
	const pdf = join(out, `${id}.pdf`);
	const result = quillmark(['render', quill, ...args, '-o', pdf, '--today', TODAY]);
	if (!result.ok) throw new Error(`${id} does not render: ${result.diagnostics.map((d) => d.message).join('; ')}`);
	return pdf;
}

// `expected` closes the text of the pages, character for character.
function compare(label, source, text) {
	const [expected, actual] = [squeeze(source), squeeze(text)];
	let detail = '';
	if (!actual.endsWith(expected)) {
		const same = (start) => {
			let i = 0;
			while (i < expected.length && expected[i] === actual[start + i]) i += 1;
			return i;
		};
		const starts = [...Array(actual.length).keys()].filter((at) => actual.startsWith(expected.slice(0, 8), at));
		const start = starts.sort((a, b) => same(b) - same(a))[0] ?? 0;
		const i = same(start);
		detail = `      source:  ${expected.slice(Math.max(0, i - 30), i + 40)}\n      printed: ${actual.slice(Math.max(0, start + i - 30), start + i + 40)}`;
	}
	report(!detail, `${label}: ${expected.length} characters, whitespace aside`, detail);
}

const strings = (value) =>
	typeof value === 'string' ? [value] : value && typeof value === 'object' ? Object.values(value).flatMap(strings) : [];

// A quill in the scratch directory that lays terms out with the kit.
function throwaway(name, terms) {
	const dir = join(out, name);
	cpSync(join(HERE, 'siblings', name), dir, { recursive: true });
	cpSync(KIT, join(dir, 'packages/agreements-kit'), { recursive: true });
	mkdirSync(join(dir, 'assets'), { recursive: true });
	writeFileSync(join(dir, 'assets/terms.md'), terms);
	return dir;
}

// The ICLA is published as a PDF of hard-wrapped lines. This reads its terms out of it: `words`
// as they stand, and `terms` with the marks the kit reads put around them.
function readIcla(bytes) {
	const pdf = join(out, 'icla-source.pdf');
	writeFileSync(pdf, bytes);
	const text = execFileSync('pdftotext', ['-layout', pdf, '-'], QUIET).replace(/([^.:"\s])\s*\f\s*/g, '$1\n   ').replace(/\f/g, '');
	const signing = /^Please sign:.*$/m;
	const words = text.slice(text.indexOf('You accept and agree')).replace(signing, '');
	const terms = words
		.replace(/^(\d\. )(Definitions|Grant of Copyright License|Grant of Patent License)\./gm, '$1**$2**.')
		.replace(/^ +/gm, '    ');
	return { words, terms };
}

const REFUSED = {
	'an unknown tag': '1. **A**. Text with <u>a tag</u>.',
	'a tag inside bold': '1. **A**. Text **with <br> a tag**.',
	'a span of an unknown class': '1. **A**. Text <span class="note">here</span>.',
	'a span never closed': '1. **A**. Text <span class="keyterms_link">here.',
	'bold never closed': '1. **A**. Text **here.',
	'an HTML comment': '1. **A**. Text <!-- here -->.',
	'an entity': '1. **A**. Fees &amp; taxes.',
	'an image': '1. **A**. Text ![here](https://a.example/b.png).',
	'a reference link': '1. **A**. Text [here][1].',
	'a bullet list': '1. **A**. Text:\n\n    - one\n    - two',
	'a table': '1. **A**. Text:\n\n| a | b |\n| - | - |',
	'a second heading': '1. **A**. Text.\n\n## More\n\n2. **B**. Text.',
	'a skipped number': '1. **A**. Text.\n3. **B**. Text.',
	'a clause off the grid': '1. **A**. Text.\n   1. **B**. Text.',
	'a lettered list in capitals': '1. **A**. Text.\n    A. Text.',
	'an anchor no term uses': ['1. **A**. Text.', '("Fees": <fees>)'],
	'a linked term with no anchor': '1. **A**. The <span class="keyterms_link">Fees</span>.'
};

try {
	console.log('Mutual NDA');
	const terms = (await download(termsFile)).toString('utf8');
	const cover = (await download(coverFile)).toString('utf8');
	report(readFileSync(join(QUILL, termsFile.carried_as), 'utf8') === terms, `${termsFile.carried_as} is byte for byte the source`);

	const example = Object.values(readYaml(join(QUILL, 'Quill.yaml')).schema.main.fields).flatMap((field) =>
		field.properties ? Object.values(field.properties).map((property) => property.example) : field.type === 'text' ? field.example : []
	);
	const typed = (file) => {
		const { modifications, ...fields } = parse(readFileSync(file, 'utf8').split('~~~')[1]);
		const plain = /[*]|^- /m.test(modifications ?? '') ? [] : [modifications];
		return strings([fields, plain]).filter((value) => /[A-Z@/]/.test(value) && !value.startsWith('mutual_nda@'));
	};
	const renders = [
		{ id: 'example', args: [], values: strings(example) },
		{ id: 'blank', args: ['--blank'], values: [] },
		...fixtures('mutual_nda').map(({ id, file }) => ({ id, args: [file], values: typed(file) }))
	];
	const texts = {};
	for (const { id, args, values } of renders) {
		const pdf = render(QUILL, id, ...args);
		const text = (texts[id] = printed(pdf));
		compare(`${id}: standard terms`, unmarked(terms), text);
		report(!INVISIBLE.test(text), `${id}: no invisible character`);
		const lost = values.filter((value) => !squeeze(text).includes(squeeze(value)));
		report(lost.length === 0, `${id}: ${values.length} typed values copy out as typed`, `      ${lost.join('\n      ')}`);
		if (id === 'blank') texts.cover = printed(pdf, 1, 1);
	}
	const word = join(out, 'unbroken.docx');
	quillmark(['render', QUILL, fixtures('mutual_nda').find(({ id }) => id === 'unbroken').file, '-o', word, '--today', TODAY]);
	const wordText = execFileSync('unzip', ['-p', word, 'word/document.xml'], QUIET).replace(/<[^>]*>/g, '');
	const changed = renders.find(({ id }) => id === 'unbroken').values.filter((value) => !squeeze(wordText).includes(squeeze(value).replace('&', '&amp;')));
	report(changed.length === 0 && !INVISIBLE.test(wordText), 'unbroken: the values reach Word as typed', `      ${changed.join('\n      ')}`);
	report(texts.unbroken.includes('legal-notices@haldenbuoy.example\n'), 'unbroken: an address that fits stays on one line');

	// The cover page's fixed text, on the blank form, which prints the bracketed blanks as hints
	// under the rules. The "1" of "[1 year(s)]" is a rule to write on, not printed. The table's
	// borders are not words.
	const fixed = unmarked(cover)
		.replace(/^\|.*:-.*\|$/gm, '')
		.replace(/\|/g, ' ')
		.replace(/^- \[[x ]\]/gm, '')
		.replace(/\[1 (year\(s\))\]/g, '$1');
	compare('blank: cover page', fixed, texts.cover);

	console.log('\nThe kit, over the published terms of its siblings');
	const psa = (await download(siblings.services_agreement)).toString('utf8');
	const icla = readIcla(await download(siblings.contributor_agreement));
	for (const [name, terms, words] of [
		['services_agreement', psa, unmarked(renumbered(psa))],
		['contributor_agreement', icla.terms, icla.words]
	]) {
		const dir = throwaway(name, terms);
		const text = printed(render(dir, name));
		compare(name, words, text);
		report(!INVISIBLE.test(text), `${name}: no invisible character`);
	}

	console.log('\nThe kit refuses');
	const refusing = throwaway('contributor_agreement', '');
	for (const [label, given] of Object.entries(REFUSED)) {
		const [source, anchors = '(:)'] = [given].flat();
		writeFileSync(join(refusing, 'assets/terms.md'), source);
		writeFileSync(
			join(refusing, 'plate.typ'),
			`#import "@local/agreements-kit:0.1.0" as kit\n#kit.standard-terms(read("assets/terms.md"), anchors: ${anchors})\n`
		);
		const result = quillmark(['render', refusing, '-o', join(out, 'refused.pdf'), '--today', TODAY]);
		const message = result.diagnostics.find((d) => d.severity === 'error')?.message ?? 'it rendered';
		report(!result.ok && message.includes('standard-terms: '), label, `      ${message}`);
	}
} finally {
	if (process.env.KEEP) console.log(`\nkept ${out}`);
	else rmSync(out, { recursive: true, force: true });
}

console.log(`\n${failures} failures`);
process.exit(failures > 0 ? 1 : 0);
