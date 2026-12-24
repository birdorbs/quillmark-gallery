// Pictures of a quill that fills a PDF form, and the values its boxes hold. The acroform backend
// writes PDF alone, and a PDF viewer draws its own version of a form field, so the pages here are
// the ones the engine paints for Quillmark App.

import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { BIN, SKILL_SCRIPTS, TODAY, walk } from './lib.mjs';

const require = createRequire(BIN);
const load = (specifier) => import(pathToFileURL(require.resolve(specifier)).href);

// The engine paints into a canvas by handing it one ImageData, so these two stand in for a browser's.
globalThis.ImageData ??= class ImageData {
	constructor(data, width, height) {
		Object.assign(this, { data, width, height });
	}
};
globalThis.CanvasRenderingContext2D ??= class CanvasRenderingContext2D {
	canvas = { width: 0, height: 0 };
	// The pixels are a view of the engine's memory, which it reuses as soon as this returns.
	putImageData({ data, width, height }) {
		this.image = { data: data.slice(), width, height };
	}
};

let started;
async function runtime() {
	started ??= load('@quillmark/wasm').then(async ({ init, Engine }) => ({ ...(await init()), engine: new Engine() }));
	return started;
}

/**
 * A live session of the quill in `dir` over `markdown`, or over its example without one, and
 * `parse`, which reads another document for `session.update`.
 */
export async function openForm(dir, markdown = null) {
	const { Quill, Document, engine } = await runtime();
	const tree = new Map(walk(dir).map((path) => [path, new Uint8Array(readFileSync(join(dir, path)))]));
	const quill = Quill.fromTree(tree);
	const parse = (text) => Document.parse(text);
	const session = await engine.open(quill, markdown === null ? quill.exampleDocument() : parse(markdown), TODAY);
	return { session, parse };
}

/** One page as `{ width, height, data }`, RGBA. */
export function paintPage(session, page, ppi) {
	const context = new globalThis.CanvasRenderingContext2D();
	session.paint(context, page, ppi / 72);
	return context.image;
}

/** Every box of a filled PDF form as one line of text: its page, name, place and value. */
export async function boxesOf(file) {
	const { openPdf } = await import(pathToFileURL(join(SKILL_SCRIPTS, 'pdf-modules.mjs')).href);
	const { task, document } = await openPdf(new Uint8Array(readFileSync(file)));
	const boxes = [];
	for (let number = 1; number <= document.numPages; number++) {
		const page = await document.getPage(number);
		for (const each of await page.getAnnotations()) {
			if (each.subtype !== 'Widget') continue;
			const rect = each.rect.map((value) => value.toFixed(1)).join(' ');
			const option = each.buttonValue ?? each.exportValue ?? '';
			boxes.push(`page ${number} ${each.fieldName} ${option} [${rect}] ${JSON.stringify(each.fieldValue ?? '')}`);
		}
	}
	await task.destroy();
	return boxes;
}
