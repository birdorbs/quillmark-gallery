// Pictures of a quill that fills a PDF form, and the values its boxes hold. The acroform backend
// writes PDF alone, and a PDF viewer draws its own version of a form field, so the pages here are
// the ones the engine paints for Quillmark App.

import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { deflateSync } from 'node:zlib';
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

const CRC = Uint32Array.from({ length: 256 }, (_, n) => {
	let c = n;
	for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
	return c;
});
const crc = (bytes) => {
	let c = 0xffffffff;
	for (const byte of bytes) c = CRC[(c ^ byte) & 0xff] ^ (c >>> 8);
	return (c ^ 0xffffffff) >>> 0;
};
function chunk(type, body) {
	const head = Buffer.alloc(4);
	head.writeUInt32BE(body.length);
	const named = Buffer.concat([Buffer.from(type, 'latin1'), body]);
	const tail = Buffer.alloc(4);
	tail.writeUInt32BE(crc(named));
	return Buffer.concat([head, named, tail]);
}

/** An opaque RGBA raster as the bytes of a PNG. */
export function png({ data, width, height }) {
	const header = Buffer.alloc(13);
	header.writeUInt32BE(width, 0);
	header.writeUInt32BE(height, 4);
	header.set([8, 2, 0, 0, 0], 8);
	const rows = Buffer.alloc((width * 3 + 1) * height);
	for (let y = 0, at = 0; y < height; y++) {
		rows[at++] = 0;
		for (let x = 0; x < width; x++) {
			const from = (y * width + x) * 4;
			rows[at++] = data[from];
			rows[at++] = data[from + 1];
			rows[at++] = data[from + 2];
		}
	}
	return Buffer.concat([
		Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
		chunk('IHDR', header),
		chunk('IDAT', deflateSync(rows, { level: 9 })),
		chunk('IEND', Buffer.alloc(0))
	]);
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
