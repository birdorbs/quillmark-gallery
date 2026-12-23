// The gallery's gate: every quill renders clean, carries what the standard asks (AUTHORING.md)
// and survives its stress documents.
//
// Usage: node scripts/check.mjs [<name> ...]
// Exits 1 on any failure. Notes, such as a field no click reaches, are printed and do not fail.

import { existsSync, mkdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { exampleMarkdown } from './example.mjs';
import { ROOT, TODAY, fixtures, kits, node, quillmark, quills, readYaml, version, walk } from './lib.mjs';

const only = process.argv.slice(2).filter((arg) => !arg.startsWith('--'));
const CACHE = join(ROOT, '.cache');
const ORIGINS = ['original', 'built-from-standard', 'ported-wording', 'official-form', 'derived'];
const OPEN_LICENCES = /^(OFL-1\.1|Apache-2\.0|MIT|MIT-0|CC0-1\.0|GUST-FONT-LICENSE|LPPL-1\.3c|Ubuntu-font-1\.0)$/;
const FONT = /\.(ttf|otf|ttc|otc)$/i;

let failed = 0;
const fail = (quill, message) => {
	failed += 1;
	console.error(`fail  ${quill}: ${message}`);
};
const note = (quill, message) => console.log(`note  ${quill}: ${message}`);

function lintSchema(quill) {
	const { name, schema, meta, dir } = quill;
	if (meta.name !== name) fail(name, `Quill.yaml names it ${meta.name}`);
	if (meta.version !== quill.version) fail(name, `Quill.yaml says version ${meta.version}, its directory ${quill.version}`);
	for (const key of ['description', 'author', 'license', 'homepage', 'requires']) {
		if (!meta[key]) fail(name, `quill.${key} is missing`);
	}
	if (!schema.main) return fail(name, 'schema.main is missing');
	const acroform = meta.backend === 'acroform';
	for (const [kind, card] of Object.entries(schema)) {
		if (!card?.title && kind === 'main') fail(name, 'schema.main.title is missing');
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
	for (const diagnostic of [...(gate.diagnostics ?? []), ...(gate.checked ?? []).flatMap((entry) => entry.diagnostics ?? [])]) {
		fail(name, `check --strict: ${diagnostic.code ?? diagnostic.severity} ${diagnostic.message}`);
	}
	if (!gate.ok && failed === before) fail(name, 'check --strict failed');

	const out = join(CACHE, name);
	mkdirSync(out, { recursive: true });
	for (const fixture of fixtures(name)) {
		const render = quillmark(['render', dir, fixture.file, '-o', join(out, `${fixture.id}.pdf`), '--today', TODAY]);
		for (const diagnostic of render.diagnostics ?? []) {
			if (diagnostic.severity === 'error' || !render.ok) fail(name, `${fixture.id}: ${diagnostic.message}`);
			else note(name, `${fixture.id}: ${diagnostic.code ?? 'warning'} ${diagnostic.message}`);
		}
		if (!render.ok && (render.diagnostics ?? []).length === 0) fail(name, `${fixture.id} did not render`);
	}

	const word = quillmark(['render', dir, '-o', join(out, 'example.docx'), '--today', TODAY]);
	if (!word.ok) fail(name, `Word export failed: ${(word.diagnostics ?? []).map((d) => d.message).join('; ')}`);
	for (const diagnostic of word.diagnostics ?? []) {
		if (word.ok) note(name, `docx: ${diagnostic.code ?? ''} ${diagnostic.message}`);
	}

	if (quill.meta.backend !== 'acroform') {
		const markdown = await exampleMarkdown(name);
		if (markdown !== null) {
			const example = join(out, 'example.md');
			writeFileSync(example, markdown);
			const regions = quillmark(['check', '--regions', dir, example]);
			const unreachable = regions.checked?.[0]?.regions?.unreachable ?? [];
			if (unreachable.length > 0) note(name, `no click reaches ${unreachable.join(', ')}`);
		}
	}

	console.log(`${failed === before ? 'pass' : 'FAIL'}  ${name}@${quill.version}`);
}

console.log(`\n${all.length} quills, ${failed} failures`);
process.exit(failed > 0 ? 1 : 0);
