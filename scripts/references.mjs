// Reference renders: what each quill printed when it was last looked at, kept so the next
// engine release is compared against it line by line.
//
// Usage: node scripts/references.mjs [--update] [<name> ...]
// Without --update it renders afresh and compares, exiting 1 where a line moved more than 1 pt,
// a line appeared or vanished, or the page count changed. --update rewrites references/<name>/
// and previews/<name>.png, the first page of the showcase where there is one and else of the
// example. compare.mjs reads a page's own text and not what its form boxes hold,
// so the boxes of an acroform quill are compared besides.

import { existsSync, mkdirSync, readFileSync, readdirSync, renameSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { boxesOf, openForm, paintPage } from './acroform.mjs';
import { ROOT, SKILL_SCRIPTS, TODAY, fixtures, node, quillmark, quills, rel, showcase } from './lib.mjs';
import { png } from './picture.mjs';

const args = process.argv.slice(2);
const update = args.includes('--update');
const only = args.filter((arg) => !arg.startsWith('--'));
const CACHE = join(ROOT, '.cache', 'references');
const PREVIEW_PPI = 110;

let failed = 0;

function renders(quill) {
	const shown = showcase(quill.name);
	return [
		...(shown ? [{ id: 'showcase', args: [shown] }] : []),
		{ id: 'example', args: [] },
		{ id: 'blank', args: ['--blank'] },
		...fixtures(quill.name).map((fixture) => ({ id: fixture.id, args: [fixture.file] }))
	];
}

for (const quill of quills(only)) {
	const kept = join(ROOT, 'references', quill.name);
	const fresh = update ? kept : join(CACHE, quill.name);
	if (update) rmSync(kept, { recursive: true, force: true });
	mkdirSync(fresh, { recursive: true });
	let moved = 0;

	for (const render of renders(quill)) {
		const pdf = join(fresh, `${render.id}.pdf`);
		const report = quillmark(['render', quill.dir, ...render.args, '-o', pdf, '--today', TODAY]);
		if (!report.ok) {
			failed += 1;
			moved += 1;
			console.error(`fail  ${quill.name}/${render.id}: ${(report.diagnostics ?? []).map((d) => d.message).join('; ')}`);
			continue;
		}
		if (update) continue;
		const reference = join(kept, `${render.id}.pdf`);
		if (!existsSync(reference)) {
			failed += 1;
			moved += 1;
			console.error(`fail  ${quill.name}/${render.id}: no reference; run npm run references -- --update ${quill.name}`);
			continue;
		}
		const compare = node(join(SKILL_SCRIPTS, 'compare.mjs'), [reference, pdf, '--tolerance', '1']);
		if (compare.status !== 0) {
			failed += 1;
			moved += 1;
			console.error(`fail  ${quill.name}/${render.id} moved from its reference:\n${compare.stdout}${compare.stderr}`);
		}
		if (quill.meta.backend === 'acroform') {
			const [was, is] = await Promise.all([boxesOf(reference), boxesOf(pdf)]);
			const changed = [
				...was.filter((box) => !is.includes(box)).map((box) => `- ${box}`),
				...is.filter((box) => !was.includes(box)).map((box) => `+ ${box}`)
			];
			if (changed.length > 0) {
				failed += 1;
				moved += 1;
				console.error(`fail  ${quill.name}/${render.id}: its boxes differ from the reference:\n${changed.join('\n')}`);
			}
		}
	}

	const shown = showcase(quill.name);
	if (update && quill.meta.backend === 'acroform') {
		mkdirSync(join(ROOT, 'previews'), { recursive: true });
		const { session } = await openForm(quill.dir, shown && readFileSync(shown, 'utf8'));
		writeFileSync(join(ROOT, 'previews', `${quill.name}.png`), png(paintPage(session, 0, PREVIEW_PPI)));
		console.log(`kept  ${rel(kept)}`);
	} else if (update) {
		const stem = join(ROOT, 'previews', quill.name);
		mkdirSync(join(ROOT, 'previews'), { recursive: true });
		const report = quillmark(['render', quill.dir, ...(shown ? [shown] : []), '-o', `${stem}.png`, '--ppi', String(PREVIEW_PPI), '--today', TODAY]);
		const first = (report.files ?? []).map((file) => file.path ?? file).sort()[0];
		if (first && existsSync(join(ROOT, first)) && join(ROOT, first) !== `${stem}.png`) {
			renameSync(join(ROOT, first), `${stem}.png`);
		}
		for (const file of readdirSync(join(ROOT, 'previews'))) {
			if (file.startsWith(`${quill.name}-`) && /-\d+\.png$/.test(file)) rmSync(join(ROOT, 'previews', file));
		}
		console.log(`kept  ${rel(kept)}`);
	} else {
		console.log(`${moved === 0 ? 'same' : 'MOVED'}  ${quill.name}`);
	}
}

process.exit(failed > 0 ? 1 : 0);
