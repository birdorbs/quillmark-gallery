// Proves that one document fills both resumes and that each column extracts whole.
//
// 1. Each field of the schema is `resume`'s, descriptions and examples included.
// 2. fixtures/resume_example.md is `resume`'s example with its `$quill` line changed.
// 3. In the showcase and every fixture of one page, `pdftotext` reads the main column's section headings, then
//    the side column's, with no flags and in the file's own order (`-raw`). Longer fixtures are
//    named as skipped: they are read by eye.
// 4. In all of them, however long, the email address is one unbroken word of the text, and the
//    name reads as typed, its words apart and none cut. Hyphens are left out of account, since
//    `pdftotext` with no flags drops one that ends a line.
//
// Usage: node design/resume_two_column/verify.mjs     Needs `pdftotext`. Exits 1 on any difference.

import { execFileSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';
import { parse } from 'yaml';
import { exampleMarkdown } from '../../scripts/example.mjs';
import { TODAY, fixtures, quillmark, readYaml, showcase } from '../../scripts/lib.mjs';

const ROOT = fileURLToPath(new URL('../..', import.meta.url));
const QUILL = join(ROOT, 'quills/resume_two_column/0.1.0');
const MAIN = ['Experience', 'Projects', 'Publications', 'Volunteering', 'References'];
const EARNED = ['Education', 'Certifications', 'Awards'];
const SIDE = ['Skills', 'Languages', 'Interests'];
let failed = 0;
const say = (ok, what) => {
	if (!ok) failed += 1;
	console.log(`${ok ? 'same ' : 'FAIL '} ${what}`);
};

const fields = (name) => readYaml(join(ROOT, 'quills', name, '0.1.0/Quill.yaml')).schema.main.fields;
const [classic, columns] = [fields('resume'), fields('resume_two_column')];
say(isDeepStrictEqual(classic, columns) && isDeepStrictEqual(Object.keys(classic), Object.keys(columns)), 'schema.main.fields');

const moved = (await exampleMarkdown('resume')).replace('$quill: resume@', '$quill: resume_two_column@');
say(moved === readFileSync(join(ROOT, 'design/resume_two_column/fixtures/resume_example.md'), 'utf8'), 'resume_example.md');

const out = mkdtempSync(join(tmpdir(), 'two-column-'));
for (const { id, file } of [...fixtures('resume_two_column'), { id: 'showcase', file: showcase('resume_two_column') }]) {
	const { basics, work } = parse(readFileSync(file, 'utf8').split('~~~')[1]);
	const [main, side] = work ? [MAIN, [...SIDE, ...EARNED]] : [[...MAIN, ...EARNED], SIDE];
	const pdf = join(out, `${id}.pdf`);
	quillmark(['render', QUILL, file, '-o', pdf, '--today', TODAY]);
	for (const flags of [[], ['-raw']]) {
		const text = execFileSync('pdftotext', [...flags, pdf, '-'], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] });
		const lines = text.split('\n').map((line) => line.trim());
		const pages = text.split('\f').length - 1;
		const what = `${id} pdftotext ${flags.join(' ')}`.trimEnd();
		if (basics.email) say(text.split(/\s+/).includes(basics.email), `${what}: email whole`);
		if (basics.name) say(text.replace(/-\s*/g, '').replace(/\s+/g, ' ').includes(basics.name.replace(/-/g, '')), `${what}: name whole`);
		if (pages > 1) {
			console.log(`skip  ${what}: column order, ${pages} pages`);
			continue;
		}
		const last = Math.max(...main.map((title) => lines.lastIndexOf(title)));
		const first = Math.min(...side.map((title) => lines.indexOf(title)).filter((at) => at >= 0));
		say(last < first, `${what}: column order`);
	}
}
rmSync(out, { recursive: true });
process.exit(failed > 0 ? 1 : 0);
