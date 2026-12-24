// Checks what quills/security_report makes of CVSS vectors, by rendering reports and reading them.
//
// 1. Form: of the vectors below, it warns of the broken ones and of no other.
// 2. Scores: with no score typed, it prints the published score beside every version 3 vector of a
//    published set, read back from the Word file. All 2,592 base vectors of version 3.1 are tried, and
//    200 each of three more sets: 3.0, and both versions with temporal and environmental metrics.
//    `--all` tries the 2,592 of version 3.0 too and 1,000 of each of the last two.
// 3. Disagreement: a typed score that is not the vector's warns and names the right one, and a typed
//    score that is one of the vector's own does not.
//
// The set is the test data of Red Hat's cvss library, fetched from its tag v3.6 into .cache/ and held
// to its SHA-256. It is LGPL-3.0-or-later, so it is read here and not carried:
// https://github.com/RedHatProductSecurity/cvss/tree/v3.6/tests
//
// Usage: node design/security_report/verify.mjs [--all]      some minutes; --all takes twice as long

import { execFile } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { promisify } from 'node:util';

const { unzipSync, strFromU8 } = createRequire(import.meta.url)('fflate');
const root = join(dirname(fileURLToPath(import.meta.url)), '..', '..');
const base3 = 'AV:N/AC:L/PR:L/UI:N/S:U/C:N/I:H/A:L';
const base4 = 'AV:N/AC:L/AT:N/PR:N/UI:N/VC:L/VI:L/VA:N/SC:N/SI:N/SA:N';
const sound = [
	`CVSS:3.1/${base3}`,
	`CVSS:3.0/${base3}`,
	'CVSS:3.1/AV:P/AC:H/PR:H/UI:R/S:C/C:H/I:L/A:N',
	`CVSS:3.1/${base3}/E:F/RL:O/RC:C/CR:H/IR:M/AR:L/MAV:A/MAC:H/MPR:N/MUI:R/MS:C/MC:X/MI:L/MA:N`,
	'CVSS:3.1/A:L/I:H/C:N/S:U/UI:N/PR:L/AC:L/AV:N',
	`CVSS:4.0/${base4}`,
	`CVSS:4.0/${base4}/E:P/CR:H/MAT:P/MUI:A/MSI:S/MSA:S/S:P/AU:Y/R:I/V:C/RE:M/U:Amber`
];
const broken = [
	base3,
	`(${base3})`,
	`CVSS:2.0/${base3}`,
	`CVSS:3.1/${base3.replace('PR:L', 'PR:M')}`,
	`CVSS:3.1/${base3.replace('/A:L', '')}`,
	`CVSS:3.1/${base3}/AV:N`,
	`CVSS:3.1/${base3}/`,
	`CVSS:3.1/${base3}/AT:N`,
	`cvss:3.1/${base3}`,
	`CVSS:3.1/${base3.toLowerCase()}`,
	`CVSS:4.0/${base3}`,
	`CVSS:4.0/${base4}/U:amber`,
	`CVSS:4.0/${base4.replace('AV:N/AC:L', 'AC:L/AV:N')}`,
	`CVSS:4.0/${base4}/CR:H/E:P`,
	`CVSS:4.0/${base4.replace('SI:N', 'SI:S')}`
];

const all = process.argv.includes('--all');
const sets = [
	['vectors_simple3', 'a461202a48e7fcac18f21b9c9c2f6dcc5e6896786dd917e1151800abd78f8be9', all ? 2592 : 200],
	['vectors_simple31', '6fbab0d5f4ac93d313aed1d088f2267f9856c33fa927d514602a59544d96baaa', 2592],
	['vectors_random3', '0569bf9813f9564827fb6877fe08f2ea9f4b893cb9cdce4da9b3f603c5e23b1c', all ? 1000 : 200],
	['vectors_random31', 'e6e0e716702327ec076b081f2c5ea5e4e45b31a6f8ae739db80e391d3cb7e121', all ? 1000 : 200]
];

// The engine runs out of memory on a Word file of some four hundred findings.
const batchSize = 144;
const work = mkdtempSync(join(tmpdir(), 'security-report-'));
let failed = false;
function report(name, wrong, count) {
	for (const line of wrong.slice(0, 20)) console.error(`wrong  ${line}`);
	console.log(`${name}: ${count - wrong.length} of ${count}`);
	failed ||= wrong.length > 0;
}

// Renders one report with a finding for each { vector, score? }, and returns the CLI's JSON.
async function render(findings, out) {
	const file = join(work, `${out}.md`);
	const card = ({ vector, score }, i) =>
		`\n~~~\n$kind: finding\ntitle: Vector ${i}\nseverity: low\n${score === undefined ? '' : `cvss_score: ${score}\n`}cvss_vector: "${vector}"\n~~~\n`;
	writeFileSync(file, '~~~\n$quill: security_report@0.1\n$kind: main\ntitle: Vectors\n~~~\n' + findings.map(card).join(''));
	const { stdout } = await promisify(execFile)(
		join(root, 'node_modules', '.bin', 'quillmark'),
		['render', join(root, 'quills', 'security_report', '0.1.0'), file, '-o', join(work, out), '--json'],
		{ maxBuffer: 1 << 28 }
	);
	return stdout;
}

async function published(name, sha256) {
	const kept = join(root, '.cache', 'cvss', name);
	if (!existsSync(kept)) {
		const answer = await fetch(`https://raw.githubusercontent.com/RedHatProductSecurity/cvss/v3.6/tests/${name}`);
		if (!answer.ok) throw new Error(`${name}: ${answer.status}`);
		mkdirSync(dirname(kept), { recursive: true });
		writeFileSync(kept, Buffer.from(await answer.arrayBuffer()));
	}
	const bytes = readFileSync(kept);
	if (createHash('sha256').update(bytes).digest('hex') !== sha256) throw new Error(`${name} is not the file that was checked`);
	return bytes.toString('utf8').trim().split('\n').map((line) => {
		const [vector, scores] = line.split(' - ');
		return { vector, scores: scores.slice(1, -1).split(', ') };
	});
}

// The score a vector prints: the last of base, temporal and environmental that it has metrics for.
function expected({ vector, scores }) {
	const further = vector.split('/').slice(9).filter((metric) => !metric.endsWith(':X'));
	if (further.some((metric) => !/^(E|RL|RC):/.test(metric))) return scores[2];
	return further.length > 0 ? scores[1] : scores[0];
}

const warnedOf = (run, key) => new Set([...run.matchAll(new RegExp(`finding\\[(\\d+)\\]\\.${key}`, 'g'))].map((match) => Number(match[1])));

const vectors = [...sound, ...broken];
const warned = warnedOf(await render(vectors.map((vector) => ({ vector, score: vector.startsWith('CVSS:4') ? 1 : undefined })), 'form.pdf'), 'cvss_vector');
report('vectors whose form is read rightly', vectors.filter((_, i) => warned.has(i) !== i >= sound.length), vectors.length);

for (const [name, sha256, count] of sets) {
	const rows = await published(name, sha256);
	const step = Math.floor(rows.length / count);
	const chosen = rows.filter((_, i) => i % step === 0).slice(0, count);
	const wrong = [];
	const batches = [];
	for (let at = 0; at < chosen.length; at += batchSize) batches.push(chosen.slice(at, at + batchSize));
	const check = async (batch, worker) => {
		await render(batch.map(({ vector }) => ({ vector })), `scores-${worker}.docx`);
		const xml = strFromU8(unzipSync(readFileSync(join(work, `scores-${worker}.docx`)))['word/document.xml']);
		const printed = new Map();
		for (const [paragraph] of xml.matchAll(/<w:p[ >].*?<\/w:p>/gs)) {
			const text = [...paragraph.matchAll(/<w:t(?: [^>]*)?>([^<]*)<\/w:t>/g)].map((match) => match[1]).join('');
			const found = text.match(/^(\d+\.\d)\s*(CVSS:\S+)$/);
			if (found) printed.set(found[2], found[1]);
		}
		for (const row of batch) {
			if (printed.get(row.vector) !== expected(row)) wrong.push(`${row.vector}  prints ${printed.get(row.vector)}, published ${expected(row)}`);
		}
	};
	await Promise.all([0, 1, 2].map(async (worker) => {
		while (batches.length > 0) await check(batches.shift(), worker);
	}));
	report(`${name}, scores printed as published`, wrong, chosen.length);
}

const some = (await published(...sets.at(-1))).filter((_, i) => i % 401 === 0).slice(0, 200);
const own = warnedOf(await render(some.map(({ vector }, i) => ({ vector, score: some[i].scores[vector.match(/\/(?:E|RL|RC):[^X]/) ? i % 2 : 0] })), 'own.pdf'), 'cvss_score');
report("typed scores that are the vector's own and draw no warning", some.filter((_, i) => own.has(i)).map((row) => row.vector), some.length);
const off = some.map((row) => ({ ...row, score: ['0.0', '10.0', '4.9', '5.1', '3.3'].find((score) => !row.scores.includes(score)) }));
const run = await render(off, 'off.pdf');
const named = new Map([...run.matchAll(/the vector scores (\d+\.\d)[^]*?finding\[(\d+)\]\.cvss_score/g)].map((match) => [Number(match[2]), match[1]]));
report('typed scores that disagree and are answered with the right one', off.filter((row, i) => named.get(i) !== expected(row)).map((row) => row.vector), off.length);

rmSync(work, { recursive: true });
process.exit(failed ? 1 : 0);
