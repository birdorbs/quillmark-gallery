// Proves the quill's wording is Common Paper's: extracts the words of the published source and
// of the rendered PDF and compares them one by one. Whitespace, a hyphen broken at a line end
// and the style of quotation marks are ignored; nothing else is.
//
// Usage: node design/mutual_nda/verify.mjs [<directory holding the downloaded source files>]
// Without a directory the source is downloaded from the URLs in provenance.yaml. Either way each
// file must match the sha256 recorded there. Needs `quillmark` and `pdftotext`. Exits 1 on any
// difference.

import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { TODAY, fixtures, quillmark, readYaml } from '../../scripts/lib.mjs';

const ROOT = fileURLToPath(new URL('../..', import.meta.url));
const QUILL = join(ROOT, 'quills/mutual_nda/0.1.0');
const [termsFile, coverFile] = readYaml(join(QUILL, 'provenance.yaml')).source.files;
const local = process.argv[2];
const out = mkdtempSync(join(tmpdir(), 'mutual-nda-'));
// Poppler complains on stderr of a tag it does not know in a PDF/UA file.
const QUIET = { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] };
let differences = 0;

async function source(file, names) {
	let bytes;
	if (local) {
		bytes = names.map((name) => {
			try {
				return readFileSync(join(local, name));
			} catch {
				return null;
			}
		}).find(Boolean);
		if (!bytes) throw new Error(`${local} holds none of ${names.join(', ')}`);
	} else {
		const response = await fetch(file.url);
		if (!response.ok) throw new Error(`${file.url}: ${response.status}`);
		bytes = Buffer.from(await response.arrayBuffer());
	}
	const sha256 = createHash('sha256').update(bytes).digest('hex');
	if (sha256 !== file.sha256) throw new Error(`${file.path} is not the recorded file: sha256 ${sha256}`);
	return bytes.toString('utf8');
}

const words = (text) =>
	text
		.replace(/[“”]/g, '"')
		.replace(/[‘’]/g, "'")
		.replace(/(\w)-\s*\n\s*(?=\w)/g, '$1-')
		.split(/\s+/)
		.filter(Boolean);

// Markdown's own marks, which print as style and not as words.
const unmarked = (markdown) =>
	markdown
		.replace(/<[^>]+>/g, '')
		.replace(/\[([^\]]+)\]\(https?:[^)]*\)/g, '$1')
		.replace(/\*\*/g, '')
		.replace(/^#+\s+/gm, '');

// The body of the pages from `first` to `last` in reading order, without the running header and
// footer, which are the quill's.
function printed(pdf, first, last) {
	const page = /Page size:\s+([\d.]+) x ([\d.]+)/.exec(execFileSync('pdfinfo', [pdf], QUIET));
	const [width, height] = [Math.ceil(page[1]), Math.floor(page[2])];
	const area = ['-x', '0', '-y', '40', '-W', String(width), '-H', String(height - 40 - 42)];
	return execFileSync('pdftotext', ['-raw', '-nopgbrk', ...area, '-f', String(first), '-l', String(last), pdf, '-'], QUIET);
}

const pages = (pdf) => Number(/Pages:\s+(\d+)/.exec(execFileSync('pdfinfo', [pdf], QUIET))[1]);

function render(id, ...args) {
	const pdf = join(out, `${id}.pdf`);
	const result = quillmark(['render', QUILL, ...args, '-o', pdf, '--today', TODAY]);
	if (!result.ok) throw new Error(`${id} does not render`);
	return pdf;
}

function compare(label, expected, actual) {
	let found = 0;
	for (let i = 0; i < Math.max(expected.length, actual.length); i += 1) {
		if (expected[i] === actual[i]) continue;
		found += 1;
		if (found === 1) {
			console.error(`  source:  ${expected.slice(Math.max(0, i - 4), i + 6).join(' ')}`);
			console.error(`  printed: ${actual.slice(Math.max(0, i - 4), i + 6).join(' ')}`);
		}
	}
	differences += found;
	console.log(`${label}: ${expected.length} words in the source, ${actual.length} printed, ${found} differences`);
}

try {
	const terms = await source(termsFile, ['Mutual-NDA-1.0.md', 'Mutual-NDA.md']);
	const cover = await source(coverFile, ['Mutual-NDA-coverpage.md']);

	const carried = readFileSync(join(QUILL, termsFile.carried_as), 'utf8');
	console.log(`${termsFile.carried_as}: ${carried === terms ? 'byte for byte the source' : 'DIFFERS from the source'}`);
	if (carried !== terms) differences += 1;

	const renders = [
		['example', render('example')],
		['blank', render('blank', '--blank')],
		...fixtures('mutual_nda').map(({ id, file }) => [id, render(id, file)]),
	];
	for (const [id, pdf] of renders) {
		const all = words(printed(pdf, 1, pages(pdf)));
		const start = all.findLastIndex((word, i) => word === 'Standard' && all[i + 1] === 'Terms' && all[i + 2] === '1.');
		compare(`standard terms, ${id}`, words(unmarked(terms)), start < 0 ? [] : all.slice(start));
	}

	// The cover page's fixed text, on the blank form, which prints the bracketed blanks as hints
	// under the rules. Two bracketed blanks are written into, not printed: the "1" of "[1 year(s)]"
	// is a rule. The table's borders are not words.
	const fixed = unmarked(cover)
		.replace(/^\|.*:-.*\|$/gm, '')
		.replace(/\|/g, ' ')
		.replace(/^- \[[x ]\]/gm, '')
		.replace(/\[1 (year\(s\))\]/g, '$1');
	const blank = printed(renders[1][1], 1, 1).replace(/_+/g, ' ');
	compare('cover page, blank', words(fixed), words(blank));
} finally {
	rmSync(out, { recursive: true, force: true });
}

console.log(`\n${differences} differences`);
process.exit(differences > 0 ? 1 : 0);
