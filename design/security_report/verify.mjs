// Checks quills/security_report's reading of CVSS vectors: renders one report holding every vector
// below and compares the vectors it warns of with those that are broken.
//
// Usage: node design/security_report/verify.mjs

import { execFileSync } from 'node:child_process';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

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
	`CVSS:4.0/${base4.replace('SI:N', 'SI:S')}`
];

const vectors = [...sound, ...broken];
const work = mkdtempSync(join(tmpdir(), 'security-report-'));
const file = join(work, 'vectors.md');
writeFileSync(
	file,
	'~~~\n$quill: security_report@0.1\n$kind: main\ntitle: Vectors\n~~~\n' +
		vectors.map((vector, i) => `\n~~~\n$kind: finding\ntitle: Vector ${i}\nseverity: low\ncvss_score: 1\ncvss_vector: "${vector}"\n~~~\n`).join('')
);
const run = execFileSync(
	join(root, 'node_modules', '.bin', 'quillmark'),
	['render', join(root, 'quills', 'security_report', '0.1.0'), file, '-o', join(work, 'vectors.pdf'), '--json'],
	{ encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }
);
rmSync(work, { recursive: true });

const warned = new Set([...run.matchAll(/finding\[(\d+)\]\.cvss_vector/g)].map((match) => Number(match[1])));
const wrong = vectors.filter((_, i) => warned.has(i) !== i >= sound.length);
for (const vector of wrong) console.error(`misread  ${vector}`);
console.log(`${vectors.length - wrong.length} of ${vectors.length} vectors read rightly`);
process.exit(wrong.length === 0 ? 0 : 1);
