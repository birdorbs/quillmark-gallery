// Proves three things.
//
// The quill's wording is the ASF's with exactly the changes listed in brief.md: the source PDF's
// text, with each row of that table applied, equals the text of every rendered document from
// first word to last, character for character and in order, the spaces between words included. Only
// line breaks and the rules to write on are left out. A row that no longer matches the source, or matches it another number of
// times, fails.
//
// The ASF is named once on the page, in the note that this version is derived and differs.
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
	const area = ['-x', '0', '-y', '36', '-W', String(width), '-H', String(height - 74)];
	return execFileSync('pdftotext', ['-raw', '-nopgbrk', ...area, pdf, '-'], QUIET);
}

// The table under "The changes" in the brief: `from | to | times | when`, an empty cell for
// words left out or a change that always applies.
const changes = readFileSync(fileURLToPath(new URL('./brief.md', import.meta.url)), 'utf8')
	.split('\n')
	.map((line) => /^\| \d+ \| `(.+?)` \| (?:`(.+?)`)? *\| (\d+) \| (\w*) *\|/.exec(line))
	.filter(Boolean)
	.map(([, from, to = '', times, when]) => ({ from, to, times: Number(times), when }));
const [, NOTE] = /^> (This agreement is derived from .+)$/m.exec(readFileSync(fileURLToPath(new URL('./brief.md', import.meta.url)), 'utf8'));

function adapt(source, d) {
	const { project = '', steward = {} } = d;
	const applies = {
		'': true,
		unpromised: steward.nonprofit_promise !== 'included',
		policy: Boolean(steward.privacy_policy),
		unpublished: !steward.privacy_policy
	};
	const facts = { project, steward: steward.name ?? '', email: steward.email ?? '', policy: steward.privacy_policy ?? '' };
	let text = source;
	for (const { from, to, times, when } of changes) {
		if (!(when in applies)) throw new Error(`the brief lists a change for an unknown case: ${when}`);
		if (!applies[when]) continue;
		const parts = text.split(from);
		if (parts.length - 1 !== times) throw new Error(`"${from}" stands ${parts.length - 1} times in the source, not ${times}`);
		text = parts.join(to.replace(/\{(\w+)\}/g, (_, key) => facts[key]));
	}
	return `${text} ${NOTE}`;
}

const MONTHS = 'January February March April May June July August September October November December'.split(' ');
const longDate = (day) => {
	const [y, m, d] = day.split('-').map(Number);
	return `${MONTHS[m - 1]} ${d}, ${y}`;
};

// The agreement with the contributor's answers written after its labels.
function completed(text, { contributor = {} }) {
	const answers = [
		['Full name:', contributor.name],
		['suffix, or middle name', contributor.public_name],
		['Residence Address:', contributor.address],
		['Country:', contributor.country],
		['E-Mail:', contributor.email],
		['and the site it is on', contributor.account_ids?.join(', ')],
		['Date:', contributor.signed && longDate(contributor.signed)]
	];
	let filled = text;
	for (const [label, answer] of answers) {
		if (filled.split(label).length !== 2) throw new Error(`"${label}" does not stand once in the agreement`);
		if (answer) filled = filled.replace(label, () => `${label} ${answer}`);
	}
	return contributor.family_name_first ? filled.replace('check this box', '× check this box') : filled;
}

const strings = (value) =>
	typeof value === 'string' ? [value] : value && typeof value === 'object' ? Object.values(value).flatMap(strings) : [];

// A long value may break across lines after one of its marks, where no space was typed.
const whole = (page, typed) =>
	strings(typed).filter((value) => value.length > 1).reduce((text, value) => {
		const pattern = [...squeeze(value)].map((c) => c.replace(/[\\^$.*+?()[\]{}|/]/, '\\$&')).join('\\s*');
		return text.replace(new RegExp(pattern, 'gu'), () => words(value));
	}, page);

const examples = (fields) =>
	Object.fromEntries(
		Object.entries(fields)
			.map(([key, field]) => [key, field.properties ? examples(field.properties) : field.example])
			.filter(([, value]) => value !== undefined)
	);

try {
	const bytes = process.argv[2] ? readFileSync(process.argv[2]) : await download(file.url);
	report(sha256(bytes) === file.sha256, 'the source matches its recorded sha256');
	const original = join(out, 'source.pdf');
	writeFileSync(original, bytes);
	const text = words(execFileSync('pdftotext', ['-layout', original, '-'], QUIET));

	if (!process.argv[2]) {
		const page = await download(source.permission.read_at);
		report(sha256(page) === source.permission.sha256, 'the page that gives permission matches its recorded sha256');
		report(words(page.toString('utf8')).includes(words(source.permission.quote)), 'the permission quoted in provenance.yaml stands on it');
	}

	report(changes.length > 0, `${changes.length} changes listed in the brief`);
	const promised = adapt(text, { steward: { nonprofit_promise: 'included' } });
	const terms = promised.slice(promised.indexOf('You accept and agree'), promised.indexOf(' Please sign:'));
	compare('assets/terms.md, words and the spaces between them', terms, words(readFileSync(join(QUILL, 'assets/terms.md'), 'utf8').replace(/\*\*/g, '')));

	for (const { id, args, typed } of [
		{ id: 'blank', args: ['--blank'], typed: {} },
		{ id: 'example', args: [], typed: examples(readYaml(join(QUILL, 'Quill.yaml')).schema.main.fields) },
		...fixtures('contributor_agreement').map(({ id, file: path }) => ({ id, args: [path], typed: parse(readFileSync(path, 'utf8').split('~~~')[1]) }))
	]) {
		const pdf = join(out, `${id}.pdf`);
		const result = quillmark(['render', QUILL, ...args, '-o', pdf, '--today', TODAY]);
		if (!result.ok) throw new Error(`${id} does not render: ${result.diagnostics.map((d) => d.message).join('; ')}`);
		const page = printed(pdf);
		const expected = completed(adapt(text, typed), typed);
		compare(`${id}: the whole agreement, whitespace aside`, squeeze(expected), squeeze(page));
		compare(`${id}: the whole agreement, words and the spaces between them`, words(expected), whole(words(page), typed));
		report(!INVISIBLE.test(page), `${id}: no invisible character`);

		const everything = [execFileSync('pdftotext', ['-raw', '-nopgbrk', pdf, '-'], QUIET), execFileSync('pdfinfo', [pdf], QUIET)].map(words).join(' ');
		const note = everything.split(NOTE);
		report(note.length === 2 && !/apache|foundation|\basf\b/i.test(note.join(' ')), `${id}: the ASF is named in the derivation note alone`);

		const { $quill, $kind, paper, project, steward: { nonprofit_promise, ...steward } = {}, contributor: { signed, ...contributor } = {} } = typed;
		const values = strings([project, steward, contributor]);
		const lost = values.filter((value) => !squeeze(page).includes(squeeze(value)));
		report(lost.length === 0, `${id}: ${values.length} typed values copy out as typed`, lost.join('\n      '));
	}
} finally {
	rmSync(out, { recursive: true, force: true });
}

console.log(`\n${failures} failures`);
process.exit(failures > 0 ? 1 : 0);
