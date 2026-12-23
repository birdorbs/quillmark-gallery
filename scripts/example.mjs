// A quill's example document as markdown: what the app opens on, and what a person copies to
// start a document of their own. The CLI renders the example but does not write it out.
//
// Usage: node scripts/example.mjs <name>      prints the markdown

import { createRequire } from 'node:module';
import { pathToFileURL } from 'node:url';
import { BIN, ROOT } from './lib.mjs';

const require = createRequire(BIN);
const load = (specifier) => import(pathToFileURL(require.resolve(specifier)).href);

let quiver;
async function open() {
	if (!quiver) {
		const [{ fromDir }, wasm] = await Promise.all([load('@quillmark/quiver/node'), load('@quillmark/wasm')]);
		await wasm.init?.();
		quiver = await fromDir(ROOT);
	}
	return quiver;
}

/** The example document's markdown, or `null` for a quill that declares no example. */
export async function exampleMarkdown(name) {
	const quill = await (await open()).getQuill(name);
	return quill.exampleDocument()?.toMarkdown() ?? null;
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
	const markdown = await exampleMarkdown(process.argv[2]);
	if (markdown === null) process.exit(1);
	process.stdout.write(markdown);
}
