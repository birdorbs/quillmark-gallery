// Proves an acroform quill against the form it fills: that form.pdf still pictures the issuer's
// pages, and that every box answers the line it is meant for. Run it after replacing a form with
// a newer revision or moving a box.
//
// Usage: node scripts/form-mapping.mjs <name> ...
// Reads design/<name>/mapping.yaml, a case for every box: `set` is what the document answers,
// `over` what it held before (nothing by default), and the ink that appears between the two must
// lie `at` (below, right or left of) the words `label` as the form prints them on `page`, the
// `nth` time they occur there. On the right it starts from `gap` to `reach` points after them. A case's text is the longest the box is meant to take, so one that
// no longer fits fails too. Needs pdftotext and pdftoppm (poppler-utils). Exits 1 on any failure.

import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, rmSync } from 'node:fs';
import { join } from 'node:path';
import { openForm, paintPage } from './acroform.mjs';
import { ROOT, quills, readYaml } from './lib.mjs';

const PPI = 72;
const PROOF_PPI = 150;
let failed = 0;
const fail = (message) => {
	failed += 1;
	console.error(`fail  ${message}`);
};

function raster(pdf, stem) {
	execFileSync('pdftoppm', ['-r', String(PROOF_PPI), pdf, stem], { stdio: 'ignore' });
}

/** How many pixels of two PPM files differ, and by how much of a channel's 255 at most. */
function difference(a, b) {
	const [one, two] = [a, b].map((file) => readFileSync(file));
	if (one.length !== two.length) return { pixels: Infinity, most: 255 };
	const seen = new Set();
	let most = 0;
	for (let i = 0; i < one.length; i++) {
		if (one[i] === two[i]) continue;
		seen.add(Math.floor((one.length - i - 1) / 3));
		most = Math.max(most, Math.abs(one[i] - two[i]));
	}
	return { pixels: seen.size, most };
}

function background(quill, expected) {
	const source = join(ROOT, 'design', quill.name, 'source', expected.source);
	const sha256 = createHash('sha256').update(readFileSync(source)).digest('hex');
	if (sha256 !== quill.provenance.source.sha256) fail(`${quill.name}: ${expected.source} is not the file provenance.yaml records`);
	const work = join(ROOT, '.cache', 'form-mapping', quill.name);
	rmSync(work, { recursive: true, force: true });
	mkdirSync(work, { recursive: true });
	raster(source, join(work, 'source'));
	raster(join(quill.dir, 'form.pdf'), join(work, 'form'));
	for (let page = 1; page <= expected.pages; page++) {
		const { pixels, most } = difference(join(work, `source-${page}.ppm`), join(work, `form-${page}.ppm`));
		const allowed = expected.differing_pixels?.[page] ?? 0;
		if (pixels > allowed) fail(`${quill.name}: page ${page} differs from the source in ${pixels} pixels, by up to ${most} of 255`);
		else console.log(`page ${page} of ${quill.name}: ${pixels === 0 ? 'identical to the source' : `${pixels} pixels differ, by up to ${most} of 255`} at ${PROOF_PPI} ppi`);
	}
}

const unescape = (text) =>
	text.replace(/&(amp|lt|gt|quot|apos|#39);/g, (_, name) => ({ amp: '&', lt: '<', gt: '>', quot: '"', apos: "'", '#39': "'" })[name]);

/** Each page's printed words with their places, in points from its top-left corner. */
function wordsOf(pdf) {
	const out = execFileSync('pdftotext', ['-bbox', pdf, '-'], { encoding: 'utf8', maxBuffer: 64 << 20 });
	return out.split('<page ').slice(1).map((page) =>
		[...page.matchAll(/<word xMin="([\d.-]+)" yMin="([\d.-]+)" xMax="([\d.-]+)" yMax="([\d.-]+)">(.*?)<\/word>/g)].map((m) => ({
			box: m.slice(1, 5).map(Number),
			text: unescape(m[5])
		}))
	);
}

function find(words, label, nth) {
	const wanted = label.split(' ');
	for (let i = 0, seen = 0; i + wanted.length <= words.length; i++) {
		if (!wanted.every((word, k) => words[i + k].text === word)) continue;
		seen += 1;
		if (seen < nth) continue;
		const boxes = words.slice(i, i + wanted.length).map((word) => word.box);
		return [0, 1, 2, 3].map((k) => Math[k < 2 ? 'min' : 'max'](...boxes.map((box) => box[k])));
	}
	return null;
}

function inkBetween(before, after) {
	let [x0, y0, x1, y1] = [Infinity, Infinity, -1, -1];
	for (let i = 0; i < after.data.length; i += 4) {
		if (before.data[i] === after.data[i] && before.data[i + 1] === after.data[i + 1] && before.data[i + 2] === after.data[i + 2]) continue;
		const at = i / 4;
		const [x, y] = [at % after.width, Math.floor(at / after.width)];
		[x0, y0, x1, y1] = [Math.min(x0, x), Math.min(y0, y), Math.max(x1, x + 1), Math.max(y1, y + 1)];
	}
	return x1 < 0 ? null : [x0, y0, x1, y1].map((value) => (value * 72) / PPI);
}

/** Whether `ink` sits where a value for `label` belongs, in points. */
function placed(ink, label, at, gap, reach) {
	const middle = ([, top, , bottom]) => (top + bottom) / 2;
	if (at === 'below') return Math.abs(ink[0] - label[0]) <= 24 && ink[1] >= label[3] - 3 && ink[1] - label[3] <= 20;
	const level = Math.abs(middle(ink) - middle(label)) <= 6;
	if (at === 'right') return level && ink[0] >= label[2] + gap - 1 && ink[0] - label[2] <= reach;
	return level && ink[2] <= label[0] + 1 && label[0] - ink[2] <= 20;
}

function leaves(value, path = '') {
	if (value === null || typeof value !== 'object') return [[path, value]];
	return Object.entries(value).flatMap(([key, inner]) => leaves(inner, path ? `${path}.${key}` : key));
}

const only = process.argv.slice(2);
if (only.length === 0) throw new Error('name a quill');
for (const quill of quills(only)) {
	const { name } = quill;
	const mapping = readYaml(join(ROOT, 'design', name, 'mapping.yaml'));
	background(quill, mapping.background);

	const words = wordsOf(join(quill.dir, 'form.pdf'));
	const minor = quill.version.split('.').slice(0, 2).join('.');
	const document = (fields) =>
		`~~~\n$quill: ${name}@${minor}\n$kind: main\n${Object.entries(fields).map(([key, value]) => `${key}: ${JSON.stringify(value)}\n`).join('')}~~~\n`;
	const { session, parse } = await openForm(quill.dir, document({}));
	const bases = new Map();
	const baseOf = (key, page) => {
		const id = `${key}#${page}`;
		if (!bases.has(id)) bases.set(id, paintPage(session, page, PPI));
		return bases.get(id);
	};
	const proved = new Set();

	for (const { set, over = {}, places } of mapping.cases) {
		const key = JSON.stringify(over);
		const held = new Map(leaves(over));
		const added = leaves(set).filter(([path, value]) => held.get(path) !== value);
		const says = added.map(([path, value]) => `${path} = ${JSON.stringify(value)}`).join(', ');

		const wanted = new Set(places.map((place) => place.page - 1));
		session.update(parse(document(over)));
		const before = new Map([...wanted].map((page) => [page, baseOf(key, page)]));
		const { dirtyPages } = session.update(parse(document(set)));
		for (const warning of session.warnings) fail(`${name}: ${says}: ${warning.message}`);
		for (const page of dirtyPages) if (!wanted.has(page)) fail(`${name}: ${says}: also changes page ${page + 1}`);
		const inks = new Map([...wanted].map((page) => [page, inkBetween(before.get(page), paintPage(session, page, PPI))]));
		for (const { page, label, at, nth = 1, gap = 0, reach = 60 } of places) {
			const ink = inks.get(page - 1);
			const box = find(words[page - 1], label, nth);
			if (!box) fail(`${name}: page ${page} does not print "${label}" ${nth} times`);
			else if (!ink) fail(`${name}: ${says}: draws nothing on page ${page}`);
			else if (!placed(ink, box, at, gap, reach)) fail(`${name}: ${says}: lands at ${ink.map(Math.round)}, not ${at} "${label}" at ${box.map(Math.round)}`);
		}
		for (const [path, value] of added) proved.add(path).add(`${path}=${value}`);
	}

	const form = readYaml(join(quill.dir, 'Form.yaml'));
	for (const { name: box, schema_field, option } of form.fields) {
		if (!proved.has(option ? `${schema_field}=${option}` : schema_field)) fail(`${name}: no case fills the box ${box} (${schema_field})`);
	}
	console.log(`${mapping.cases.length} cases over ${form.fields.length} boxes of ${name}\n`);
}
console.log(failed === 0 ? 'every box answers its line' : `${failed} failures`);
process.exit(failed > 0 ? 1 : 0);
