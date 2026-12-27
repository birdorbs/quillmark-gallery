// Proves three things.
//
// The standard terms are Common Paper's: the text of the published source and of every rendered
// PDF are the same, character for character and in order, with only whitespace left out.
//
// The cover page supplies them all: every term the source links has a row, and each section a row
// names exists and uses the term.
//
// What a person types copies out of the PDF as typed.
//
// Usage: node design/services_agreement/verify.mjs [<downloaded psa.md>]
// Without a file the source is downloaded from its recorded URL. Either way it must match the
// recorded sha256. Needs `pdftotext` and `pdfinfo`. Exits 1 on any difference.

import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parse } from 'yaml';
import { TODAY, fixtures, quillmark, readYaml } from '../../scripts/lib.mjs';

const QUILL = fileURLToPath(new URL('../../quills/services_agreement/0.1.0', import.meta.url));
const [file] = readYaml(join(QUILL, 'provenance.yaml')).source.files;
const out = mkdtempSync(join(tmpdir(), 'services-agreement-'));
// Poppler complains on stderr of a tag it does not know in a PDF/UA file.
const QUIET = { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] };
const INVISIBLE = /[\u00ad\u061c\u180e\u200b-\u200f\u202a-\u202e\u2060-\u2064\ufeff]/;
let failures = 0;

function report(ok, label, detail = '') {
	if (!ok) failures += 1;
	console.log(`${ok ? 'ok  ' : 'FAIL'}  ${label}${ok || !detail ? '' : `\n      ${detail}`}`);
}

async function source() {
	if (process.argv[2]) return readFileSync(process.argv[2]);
	const response = await fetch(file.url);
	if (!response.ok) throw new Error(`${file.url}: ${response.status}`);
	return Buffer.from(await response.arrayBuffer());
}

const squeeze = (text) => text.replace(/\s+/g, '');
const unmarked = (markdown) => markdown.replace(/<\/?span\b[^>]*>/g, '').replace(/\*\*/g, '').replace(/^#+\s+/gm, '');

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

// The pages in reading order, without the running header and footer, which are the quill's.
function printed(pdf) {
	const page = /Page size:\s+([\d.]+) x ([\d.]+)/.exec(execFileSync('pdfinfo', [pdf], QUIET));
	const [width, height] = [Math.ceil(page[1]), Math.floor(page[2])];
	const area = ['-x', '0', '-y', '44', '-W', String(width), '-H', String(height - 88)];
	return execFileSync('pdftotext', ['-raw', '-nopgbrk', ...area, pdf, '-'], QUIET);
}

const strings = (value) =>
	typeof value === 'string' ? [value] : value && typeof value === 'object' ? Object.values(value).flatMap(strings) : [];

try {
	const bytes = await source();
	report(createHash('sha256').update(bytes).digest('hex') === file.sha256, 'the source matches its recorded sha256');
	report(readFileSync(join(QUILL, file.carried_as)).equals(bytes), `${file.carried_as} is byte for byte the source`);
	const terms = bytes.toString('utf8');
	const expected = squeeze(unmarked(renumbered(terms)));

	const plate = readFileSync(join(QUILL, 'plate.typ'), 'utf8');
	const anchors = Object.fromEntries([...plate.matchAll(/^ {4}"([^"]+)": <([a-z-]+)>,$/gm)].map(([, term, label]) => [term, label]));
	const linked = [...new Set([...terms.matchAll(/class="[a-z]+_link">([^<]*?)(?:'s)?</g)].map(([, term]) => term))];
	const missing = linked.filter((term) => !anchors[term] || !plate.includes(`anchor: <${anchors[term]}>`));
	report(missing.length === 0, `each of the ${linked.length} linked terms has a row on the cover page`, missing.join(', '));

	const sections = {};
	let at = '';
	for (const line of renumbered(terms).split('\n')) {
		at = /^(\d+\.\d+) /.exec(line.trim())?.[1] ?? (/^\d+\. /.test(line) ? '' : at);
		if (at) sections[at] = `${sections[at] ?? ''} ${unmarked(line)}`;
	}
	const wrong = [];
	for (const row of plate.split(/kit\.term\(/).slice(1)) {
		const label = /anchor: <([a-z-]+)>/.exec(row)?.[1];
		const names = Object.keys(anchors).filter((term) => anchors[term] === label);
		if (label === 'customer' || label === 'provider') names.push('Notice Address');
		const named = /note: .*?\[Sections? ([\d., ]+)\]/.exec(row)?.[1].split(', ') ?? [];
		for (const section of named) {
			if (!sections[section] || (names.length > 0 && !names.some((term) => sections[section].includes(term)))) wrong.push(`${label}: ${section}`);
		}
	}
	report(wrong.length === 0, 'every section a row names uses its term', wrong.join('; '));

	const example = [];
	const gather = (fields) => {
		for (const field of Object.values(fields)) {
			if (field.properties) gather(field.properties);
			else if (field.variants) gather(field.variants[field.example] ?? {});
			else if (field.type === 'text' || field.type === 'array') example.push(...strings(field.example));
		}
	};
	gather(readYaml(join(QUILL, 'Quill.yaml')).schema.document.fields);
	const typed = (path) => {
		const data = parse(readFileSync(path, 'utf8').split(/^~~~.*$/m)[1]);
		delete data.statement_of_work.services;
		return strings(data).filter((value) => /[A-Z@/]/.test(value) && !value.startsWith('services_agreement@'));
	};
	const day = /^\d{4}-\d\d-\d\d$/;
	const renders = [
		{ id: 'example', args: [], values: example },
		{ id: 'blank', args: ['--blank'], values: [] },
		...fixtures('services_agreement').map(({ id, file: path }) => ({ id, args: [path], values: typed(path) }))
	];
	for (const { id, args, values } of renders) {
		const pdf = join(out, `${id}.pdf`);
		const result = quillmark(['render', QUILL, ...args, '-o', pdf, '--today', TODAY]);
		if (!result.ok) throw new Error(`${id} does not render: ${result.diagnostics.map((d) => d.message).join('; ')}`);
		const text = printed(pdf);
		const actual = squeeze(text);
		let same = expected.length;
		if (!actual.includes(expected)) {
			same = 0;
			while (actual.includes(expected.slice(0, same + 50))) same += 50;
		}
		report(same === expected.length, `${id}: standard terms, ${expected.length} characters, whitespace aside`, `differs near: ${expected.slice(same, same + 80)}`);
		report(!INVISIBLE.test(text), `${id}: no invisible character`);
		const kept = values.filter((value) => !day.test(value));
		const lost = kept.filter((value) => !actual.includes(squeeze(value)));
		report(lost.length === 0, `${id}: ${kept.length} typed values copy out as typed`, lost.join('\n      '));
	}
} finally {
	rmSync(out, { recursive: true, force: true });
}

console.log(`\n${failures} failures`);
process.exit(failures > 0 ? 1 : 0);
