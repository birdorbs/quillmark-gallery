// Proves two things.
//
// The quill's wording is the ASF's: the text of its published PDF and of the rendered blank form
// are the same from first word to last, character for character and in order, with only
// whitespace and the rules to write on left out. A filled form keeps the terms the same.
//
// What a person types copies out of the PDF as typed.
//
// Usage: node design/contributor_agreement/verify.mjs [<downloaded icla.pdf>]
// Without a file the source is downloaded from its recorded URL. Either way it must match the
// recorded sha256. Needs `pdftotext` and `pdfinfo`. Exits 1 on any difference.

import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parse } from 'yaml';
import { TODAY, fixtures, quillmark, readYaml } from '../../scripts/lib.mjs';

const QUILL = fileURLToPath(new URL('../../quills/contributor_agreement/0.1.0', import.meta.url));
const { source } = readYaml(join(QUILL, 'provenance.yaml'));
const [file] = source.files;
const out = mkdtempSync(join(tmpdir(), 'contributor-agreement-'));
// Poppler complains on stderr of a tag it does not know in a PDF/UA file.
const QUIET = { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] };
const INVISIBLE = /[\u00ad\u061c\u180e\u200b-\u200f\u202a-\u202e\u2060-\u2064\ufeff]/;
let failures = 0;

function report(ok, label, detail = '') {
	if (!ok) failures += 1;
	console.log(`${ok ? 'ok  ' : 'FAIL'}  ${label}${ok || !detail ? '' : `\n      ${detail}`}`);
}

async function download(url) {
	const response = await fetch(url);
	if (!response.ok) throw new Error(`${url}: ${response.status}`);
	return Buffer.from(await response.arrayBuffer());
}
const sha256 = (bytes) => createHash('sha256').update(bytes).digest('hex');

// A word broken at its own hyphen stays one word.
const words = (text) => text.replace(/\f/g, '\n').replace(/_/g, '').replace(/-\n\s*/g, '-').replace(/\s+/g, ' ').trim();
const squeeze = (text) => words(text).replace(/ /g, '');

function compare(label, expected, actual) {
	let i = 0;
	while (i < expected.length && expected[i] === actual[i]) i += 1;
	report(expected === actual, `${label}: ${expected.length} characters`, `source:  ${expected.slice(Math.max(0, i - 30), i + 40)}\n      printed: ${actual.slice(Math.max(0, i - 30), i + 40)}`);
}

// The pages in reading order, without the running header and footer, which are the quill's.
function printed(pdf) {
	const page = /Page size:\s+([\d.]+) x ([\d.]+)/.exec(execFileSync('pdfinfo', [pdf], QUIET));
	const [width, height] = [Math.ceil(page[1]), Math.floor(page[2])];
	const area = ['-x', '0', '-y', '46', '-W', String(width), '-H', String(height - 92)];
	return execFileSync('pdftotext', ['-raw', '-nopgbrk', ...area, pdf, '-'], QUIET);
}

const strings = (value) =>
	typeof value === 'string' ? [value] : value && typeof value === 'object' ? Object.values(value).flatMap(strings) : [];

try {
	const bytes = process.argv[2] ? readFileSync(process.argv[2]) : await download(file.url);
	report(sha256(bytes) === file.sha256, 'the source matches its recorded sha256');
	const original = join(out, 'source.pdf');
	writeFileSync(original, bytes);
	const text = execFileSync('pdftotext', ['-layout', original, '-'], QUIET);
	const terms = text.slice(text.indexOf('You accept and agree'), text.search(/^Please sign:/m));

	if (!process.argv[2]) {
		const page = await download(source.permission.read_at);
		report(sha256(page) === source.permission.sha256, 'the page that gives permission matches its recorded sha256');
		report(words(page.toString('utf8')).includes(words(source.permission.quote)), 'the permission quoted in provenance.yaml stands on it');
	}

	compare('assets/terms.md, words and the spaces between them', words(terms), words(readFileSync(join(QUILL, 'assets/terms.md'), 'utf8').replace(/\*\*/g, '')));

	const example = Object.values(readYaml(join(QUILL, 'Quill.yaml')).schema.main.fields).flatMap((field) => strings(field.example));
	const typed = (path) => {
		const { $quill, $kind, paper, ...fields } = parse(readFileSync(path, 'utf8').split('~~~')[1]);
		return strings(fields).filter((value) => !/^\d{4}-\d\d-\d\d$/.test(value));
	};
	for (const { id, args, values } of [
		{ id: 'blank', args: ['--blank'], values: [] },
		{ id: 'example', args: [], values: example },
		...fixtures('contributor_agreement').map(({ id, file: path }) => ({ id, args: [path], values: typed(path) }))
	]) {
		const pdf = join(out, `${id}.pdf`);
		const result = quillmark(['render', QUILL, ...args, '-o', pdf, '--today', TODAY]);
		if (!result.ok) throw new Error(`${id} does not render: ${result.diagnostics.map((d) => d.message).join('; ')}`);
		const page = printed(pdf);
		if (id === 'blank') compare('blank: the whole agreement, whitespace aside', squeeze(text), squeeze(page));
		else report(squeeze(page).includes(squeeze(terms)), `${id}: the terms are the source's`);
		report(!INVISIBLE.test(page), `${id}: no invisible character`);
		const lost = values.filter((value) => !squeeze(page).includes(squeeze(value)));
		report(lost.length === 0, `${id}: ${values.length} typed values copy out as typed`, lost.join('\n      '));
	}
} finally {
	rmSync(out, { recursive: true, force: true });
}

console.log(`\n${failures} failures`);
process.exit(failures > 0 ? 1 : 0);
