// A quill's example document as markdown: what the app opens on, and what a person copies to
// start a document of their own. The CLI renders the example but does not write it out.
//
// Usage: node scripts/example.mjs <name>      prints the markdown

import { createRequire } from 'node:module';
import { pathToFileURL } from 'node:url';
import { BIN, ROOT } from './lib.mjs';

const require = createRequire(BIN);
const load = (specifier) => import(pathToFileURL(require.resolve(specifier)).href);

const quivers = new Map();
function open(root) {
	if (!quivers.has(root)) {
		quivers.set(
			root,
			Promise.all([load('@quillmark/quiver/node'), load('@quillmark/wasm')]).then(async ([{ fromDir }, wasm]) => {
				await wasm.init?.();
				return fromDir(root);
			})
		);
	}
	return quivers.get(root);
}

/**
 * The example document's markdown, or `null` for a quill that declares no example. `root` is
 * the directory holding the `quills/` folder the quill is read from.
 */
export async function exampleMarkdown(name, root = ROOT) {
	const quill = await (await open(root)).getQuill(name);
	return quill.exampleDocument()?.toMarkdown() ?? null;
}

/** The pictures a document of the quill names, as the paths it writes them at. */
export async function picturesOf(name, markdown, root = ROOT) {
	const quill = await (await open(root)).getQuill(name);
	return quill.references(quill.parse(markdown));
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
	const markdown = await exampleMarkdown(process.argv[2]);
	if (markdown === null) process.exit(1);
	process.stdout.write(markdown);
}
