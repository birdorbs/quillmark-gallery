// Rewrites the generated parts of README.md: the catalogue, a table per category of each
// quill's preview, name and description, and the commands that use a quill. Each part sits
// between `<!-- <part>:start -->` and `<!-- <part>:end -->`.
//
// Usage: node scripts/readme.mjs [--check]
// --check writes nothing and exits 1 where README.md is stale.

import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT, SITE, catalogue, quills, titleOf, useCommands } from './lib.mjs';

const check = process.argv.includes('--check');
const README = join(ROOT, 'README.md');
const cell = (text) => String(text).replaceAll('|', '\\|').replaceAll('\n', ' ');

function catalogueTables(categories) {
	return categories
		.map((category) => {
			const rows = category.quills.map((quill) => {
				const title = titleOf(quill);
				const preview = existsSync(join(ROOT, 'previews', `${quill.name}.png`))
					? `<img src="previews/${quill.name}.png" width="140" alt="The first page of the example ${title}">`
					: '';
				return `| ${preview} | [${cell(title)}](${SITE}${quill.name}/)<br>[\`${quill.name}\`](quills/${quill.name}/${quill.version}) | ${cell(quill.meta.description ?? '')} |`;
			});
			return [`### ${category.title}`, '', category.description, '', '| Preview | Quill | What it is |', '| --- | --- | --- |', ...rows].join('\n');
		})
		.join('\n\n');
}

function useSteps(quill) {
	return useCommands(quill)
		.map((step) => `${step.does}:\n\n\`\`\`sh\n${step.lines.join('\n')}\n\`\`\``)
		.join('\n\n');
}

const all = quills();
const categories = catalogue(all);
const sample = all.find((quill) => quill.name === 'invoice') ?? categories[0]?.quills[0];
const parts = {
	catalogue: categories.length > 0 ? catalogueTables(categories) : 'No quill yet.',
	use: sample ? useSteps(sample) : ''
};

const before = readFileSync(README, 'utf8');
let after = before;
for (const [part, text] of Object.entries(parts)) {
	const [start, end] = [`<!-- ${part}:start -->`, `<!-- ${part}:end -->`];
	const [from, to] = [after.indexOf(start), after.indexOf(end)];
	if (from === -1 || to < from) throw new Error(`README.md has no ${start} … ${end} to write between`);
	after = `${after.slice(0, from + start.length)}\n${text}\n${after.slice(to)}`;
}

if (after === before) console.log('README.md is current.');
else if (check) {
	console.error('stale  README.md: run npm run readme');
	process.exit(1);
} else {
	writeFileSync(README, after);
	console.log('README.md rewritten.');
}
