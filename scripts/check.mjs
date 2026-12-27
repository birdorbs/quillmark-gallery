// The gallery's gate: every quill renders clean, carries what the standard asks (AUTHORING.md)
// and survives its stress documents. A showcase, the page visitors see first, draws no warning.
//
// Usage: node scripts/check.mjs [<name> ...]
// Exits 1 on any failure. Notes, such as a field no click reaches, are printed and do not fail.

import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { exampleMarkdown } from './example.mjs';
import { ROOT, SKILL_SCRIPTS, TODAY, fixtures, kits, node, quillmark, quills, readYaml, showcase, version, walk } from './lib.mjs';

const only = process.argv.slice(2).filter((arg) => !arg.startsWith('--'));
const CACHE = join(ROOT, '.cache');
const ORIGINS = ['original', 'built-from-standard', 'ported-wording', 'official-form', 'derived'];
const OPEN_LICENCES = /^(OFL-1\.1|Apache-2\.0|MIT|MIT-0|CC0-1\.0|GUST-FONT-LICENSE|LPPL-1\.3c|Ubuntu-font-1\.0)$/;
const INVISIBLE = { 'U+200B': '\u200b', 'U+00AD': '\u00ad', 'U+2060': '\u2060', 'U+FEFF': '\ufeff' };
const FONT = /\.(ttf|otf|ttc|otc)$/i;

// Quillmark 0.156 warns of a card kind with no body even where the card holds rows.
const TOLERATED = 'quill::bodiless_card_kind';

let failed = 0;
const fail = (quill, message) => {
	failed += 1;
	console.error(`fail  ${quill}: ${message}`);
};
const note = (quill, message) => console.log(`note  ${quill}: ${message}`);

function lintSchema(quill) {
	const { name, schema, meta, dir } = quill;
	const kept = readdirSync(dirname(dir));
	if (kept.length > 1) fail(name, `quills/${name}/ holds ${kept.join(', ')}, and a quill keeps one version`);
	if (meta.name !== name) fail(name, `Quill.yaml names it ${meta.name}`);
	if (meta.version !== quill.version) fail(name, `Quill.yaml says version ${meta.version}, its directory ${quill.version}`);
	for (const key of ['description', 'author', 'license', 'homepage', 'requires']) {
		if (!meta[key]) fail(name, `quill.${key} is missing`);
	}
	if (!schema.document) return fail(name, 'schema.document is missing');
	const acroform = meta.backend === 'acroform';
	for (const [kind, card] of Object.entries(schema)) {
		if (!card?.label && kind === 'document') fail(name, 'schema.document.label is missing');
		if (!card?.description) fail(name, `schema.${kind}.description is missing`);
		for (const [key, field] of Object.entries(card?.fields ?? {})) {
			if (!field.description && field.type !== 'object') fail(name, `${kind}.${key} has no description`);
			if (field.type === 'object') {
				for (const [inner, property] of Object.entries(field.properties ?? {})) {
					if (!property.description && !acroform) note(name, `${kind}.${key}.${inner} has no description`);
				}
			}
		}
	}
	const hasExample = JSON.stringify(schema).includes('"example"');
	if (!hasExample) fail(name, 'declares no example, so it has no example document');
	if (!existsSync(join(ROOT, 'design', name, 'brief.md'))) fail(name, `design/${name}/brief.md is missing`);
	const ids = fixtures(name).map((fixture) => fixture.id);
	for (const id of ['minimal', 'maximal']) {
		if (!ids.includes(id)) fail(name, `design/${name}/fixtures/${id}.md is missing`);
	}
	return dir;
}

function lintProvenance(quill, kitNames) {
	const { name, provenance, dir } = quill;
	if (!provenance) return fail(name, 'provenance.yaml is missing');
	if (!ORIGINS.includes(provenance.origin)) fail(name, `provenance.origin is not one of ${ORIGINS.join(', ')}`);
	if (!['document', 'paper-form'].includes(provenance.blank)) fail(name, 'provenance.blank is not document or paper-form');
	for (const kit of [provenance.kit, ...(provenance.kits ?? [])]) {
		if (kit && !kitNames.includes(kit)) fail(name, `provenance names no kit: ${kit}`);
	}
	if (provenance.origin !== 'original') {
		for (const key of ['name', 'url', 'retrieved']) {
			if (!provenance.source?.[key]) fail(name, `provenance.source.${key} is missing`);
		}
		if (!provenance.changes) fail(name, 'provenance.changes is missing');
	}
	if (!provenance.licence?.layout || !provenance.licence?.example) fail(name, 'provenance.licence needs layout and example');
	if (provenance.licence?.wording && !provenance.attribution) fail(name, 'carries wording under a licence but no attribution');

	const files = walk(dir);
	const records = files.filter((file) => file.endsWith('provenance.yaml'));
	const fonts = [];
	for (const record of records) {
		const base = join(dir, record, '..');
		const data = record === 'provenance.yaml' ? provenance : readYaml(join(dir, record));
		for (const font of data?.fonts ?? []) fonts.push({ ...font, base });
		for (const file of data?.third_party_files ?? []) {
			if (!existsSync(join(base, file.path))) fail(name, `third-party file ${file.path} is recorded and absent`);
		}
	}
	for (const font of fonts) {
		if (!OPEN_LICENCES.test(font.licence ?? '')) fail(name, `font ${font.family} has no open licence recorded`);
		if (!font.licence_file || !existsSync(join(font.base, font.licence_file))) fail(name, `font ${font.family} has no licence text beside it`);
		if (font.modified !== false) fail(name, `font ${font.family} must be carried unmodified`);
	}
	const families = fonts.map((font) => font.family.replace(/\s+/g, '').toLowerCase());
	for (const file of files.filter((path) => FONT.test(path))) {
		const stem = file.split('/').pop().replace(/\s+/g, '').toLowerCase();
		if (!families.some((family) => stem.startsWith(family))) fail(name, `font file ${file} is in no provenance record`);
	}
}

const { openPdf } = await import(pathToFileURL(join(SKILL_SCRIPTS, 'pdf-modules.mjs')).href);

async function textOf(pdf) {
	const { task, document } = await openPdf(new Uint8Array(readFileSync(pdf)));
	let text = '';
	for (let number = 1; number <= document.numPages; number += 1) {
		const { items } = await (await document.getPage(number)).getTextContent({ disableNormalization: true });
		text += items.map((item) => (item.str ?? '') + (item.hasEOL ? '\n' : '')).join('') + '\n';
	}
	await task.destroy();
	return text;
}

// A character nobody can see breaks what a reader copies out of the PDF. A soft hyphen that ends
// a line is the engine's own hyphenation, and pasted text joins again there.
async function lintCopy(quill, id, pdf, source) {
	const text = (await textOf(pdf)).replace(/\u00ad(?=\s*\n)/g, '');
	for (const [code, character] of Object.entries(INVISIBLE)) {
		const at = text.indexOf(character);
		if (at === -1 || source.includes(character)) continue;
		const around = text.slice(Math.max(0, at - 20), at + 20).replaceAll(character, `<${code}>`).replace(/\s+/g, ' ');
		fail(quill, `${id}: the PDF's text holds ${code}, which the document did not type: ${around}`);
	}
}

console.log(`${version()}\n`);

const kitRun = node(join(ROOT, 'scripts/kits.mjs'), ['--check']);
if (kitRun.status !== 0) {
	failed += 1;
	process.stderr.write(kitRun.stderr);
}

const all = quills(only);
const kitNames = kits().map((kit) => kit.name);
mkdirSync(CACHE, { recursive: true });

for (const quill of all) {
	const { name, dir } = quill;
	const before = failed;
	lintSchema(quill);
	lintProvenance(quill, kitNames);

	const gate = quillmark(['check', '--strict', dir]);
	const found = [...(gate.diagnostics ?? []), ...(gate.checked ?? []).flatMap((entry) => entry.diagnostics ?? [])];
	for (const diagnostic of found) {
		if (diagnostic.code !== TOLERATED) fail(name, `check --strict: ${diagnostic.code ?? diagnostic.severity} ${diagnostic.message}`);
	}
	if (!gate.ok && found.length === 0) fail(name, 'check --strict failed');

	const out = join(CACHE, name);
	mkdirSync(out, { recursive: true });
	const shown = showcase(name);
	if (shown) {
		const held = quillmark(['check', '--strict', dir, shown]);
		for (const diagnostic of [...(held.diagnostics ?? []), ...(held.checked ?? []).flatMap((entry) => entry.diagnostics ?? [])]) {
			fail(name, `showcase: ${diagnostic.code ?? diagnostic.severity} ${diagnostic.message}`);
		}
	}
	for (const fixture of [...(shown ? [{ id: 'showcase', file: shown, strict: true }] : []), ...fixtures(name)]) {
		const render = quillmark(['render', dir, fixture.file, '-o', join(out, `${fixture.id}.pdf`), '--today', TODAY]);
		for (const diagnostic of render.diagnostics ?? []) {
			if (diagnostic.severity === 'error' || !render.ok || fixture.strict) fail(name, `${fixture.id}: ${diagnostic.message}`);
			else note(name, `${fixture.id}: ${diagnostic.code ?? 'warning'} ${diagnostic.message}`);
		}
		if (!render.ok && (render.diagnostics ?? []).length === 0) fail(name, `${fixture.id} did not render`);
		// A form's own wording is its publisher's.
		if (render.ok && quill.meta.backend !== 'acroform') {
			await lintCopy(name, fixture.id, join(out, `${fixture.id}.pdf`), readFileSync(fixture.file, 'utf8'));
		}
	}

	// The acroform backend writes PDF alone.
	if (quill.meta.backend !== 'acroform') {
		const word = quillmark(['render', dir, '-o', join(out, 'example.docx'), '--today', TODAY]);
		if (!word.ok) fail(name, `Word export failed: ${(word.diagnostics ?? []).map((d) => d.message).join('; ')}`);
		for (const diagnostic of word.diagnostics ?? []) {
			if (word.ok) note(name, `docx: ${diagnostic.code ?? ''} ${diagnostic.message}`);
		}

		const markdown = await exampleMarkdown(name);
		if (markdown !== null) {
			const example = join(out, 'example.md');
			writeFileSync(example, markdown);
			const pdf = join(out, 'example.pdf');
			if (quillmark(['render', dir, '-o', pdf, '--today', TODAY]).ok) await lintCopy(name, 'example', pdf, markdown);
			const regions = quillmark(['check', '--regions', dir, example]);
			const unreachable = regions.checked?.[0]?.regions?.unreachable ?? [];
			if (unreachable.length > 0) note(name, `no click reaches ${unreachable.join(', ')}`);
		}
	}

	console.log(`${failed === before ? 'pass' : 'FAIL'}  ${name}@${quill.version}`);
}

console.log(`\n${all.length} quills, ${failed} failures`);
process.exit(failed > 0 ? 1 : 0);
