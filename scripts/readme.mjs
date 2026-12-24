// Rewrites the generated parts of README.md: the catalogue, a list of quills per category,
// and the commands that open a quill in the live editor. Each part sits between
// `<!-- <part>:start -->` and `<!-- <part>:end -->`.
//
// Usage: node scripts/readme.mjs [--check]
// --check writes nothing and exits 1 where README.md is stale.

import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT, SITE, catalogue, quills, titleOf, useCommands } from './lib.mjs';

const check = process.argv.includes('--check');
const README = join(ROOT, 'README.md');

function catalogueLists(categories) {
	return categories
		.map(({ title, quills }) => `**${title}**<br>\n${quills.map((quill) => `[${titleOf(quill)}](${SITE}${quill.name}/)`).join(' · ')}`)
		.join('\n\n');
}

function useBlock(quill) {
	const [download, serve] = useCommands(quill);
	return `\`\`\`sh\n${[...download.lines, ...serve.lines].join('\n')}\n\`\`\``;
}

const all = quills();
const categories = catalogue(all);
const sample = all.find((quill) => quill.name === 'invoice') ?? categories[0]?.quills[0];
const parts = {
	catalogue: categories.length > 0 ? catalogueLists(categories) : 'No quill yet.',
	use: sample ? useBlock(sample) : ''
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
