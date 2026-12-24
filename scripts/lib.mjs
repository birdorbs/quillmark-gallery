// What every gallery script shares: where the quills are, how to run quillmark, how to read YAML.
//
// QUILLMARK_BIN names another quillmark.js to run in place of the one package.json pins, such as
// a build of quillmark-js that carries an engine not yet released.

import { execFileSync, spawnSync } from 'node:child_process';
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parse } from 'yaml';

export const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
export const QUILLS = join(ROOT, 'quills');
export const KITS = join(ROOT, 'kits');

export const BIN = process.env.QUILLMARK_BIN
	? resolve(process.env.QUILLMARK_BIN)
	: join(ROOT, 'node_modules/quillmark/dist/bin/quillmark.js');
export const SKILL_SCRIPTS = resolve(dirname(BIN), '../../skill/scripts');

export const readYaml = (file) => parse(readFileSync(file, 'utf8'));
export const rel = (path) => relative(ROOT, path);

const SEMVER = /^\d+\.\d+\.\d+$/;
const newestFirst = (a, b) => {
	const [x, y] = [a, b].map((v) => v.split('.').map(Number));
	return y[0] - x[0] || y[1] - x[1] || y[2] - x[2];
};
const dirs = (path) =>
	existsSync(path)
		? readdirSync(path).filter((entry) => statSync(join(path, entry)).isDirectory())
		: [];

/** Every quill, newest version of each, as `{ name, version, dir, meta, schema, provenance }`. */
export function quills(only = []) {
	const found = [];
	for (const name of dirs(QUILLS).sort()) {
		if (only.length > 0 && !only.includes(name)) continue;
		const version = dirs(join(QUILLS, name)).filter((v) => SEMVER.test(v)).sort(newestFirst)[0];
		if (!version) continue;
		const dir = join(QUILLS, name, version);
		if (!existsSync(join(dir, 'Quill.yaml'))) continue;
		const yaml = readYaml(join(dir, 'Quill.yaml'));
		const provenanceFile = join(dir, 'provenance.yaml');
		found.push({
			name,
			version,
			dir,
			meta: yaml.quill ?? {},
			schema: yaml.schema ?? {},
			provenance: existsSync(provenanceFile) ? readYaml(provenanceFile) : null
		});
	}
	const missing = only.filter((name) => !found.some((quill) => quill.name === name));
	if (missing.length > 0) throw new Error(`No quill named ${missing.join(', ')} under quills/`);
	return found;
}

export function kits() {
	return dirs(KITS)
		.sort()
		.filter((name) => existsSync(join(KITS, name, 'kit.yaml')))
		.map((name) => ({ name, dir: join(KITS, name), ...readYaml(join(KITS, name, 'kit.yaml')) }));
}

/** The fixtures of a quill: every `.md` in `design/<name>/fixtures/`. */
export function fixtures(name) {
	const dir = join(ROOT, 'design', name, 'fixtures');
	if (!existsSync(dir)) return [];
	return readdirSync(dir)
		.filter((file) => file.endsWith('.md'))
		.sort()
		.map((file) => ({ id: file.slice(0, -3), file: join(dir, file) }));
}

/** The full document that leads a quill, `design/<name>/showcase.md`, or null where its example does. */
export function showcase(name) {
	const file = join(ROOT, 'design', name, 'showcase.md');
	return existsSync(file) ? file : null;
}

/** Every file under a directory, as paths from it. */
export function walk(dir, base = dir) {
	return readdirSync(dir).flatMap((entry) => {
		const path = join(dir, entry);
		return statSync(path).isDirectory() ? walk(path, base) : [relative(base, path)];
	});
}

/** Runs quillmark with `--json` and returns its report; a crash becomes a failed report. */
export function quillmark(args, options = {}) {
	const run = spawnSync(process.execPath, [BIN, ...args, '--json'], {
		cwd: ROOT,
		encoding: 'utf8',
		maxBuffer: 64 << 20,
		...options
	});
	try {
		return JSON.parse(run.stdout);
	} catch {
		return {
			ok: false,
			files: [],
			diagnostics: [{ severity: 'error', message: (run.stderr || run.stdout || 'no output').trim() }]
		};
	}
}

export const node = (script, args) =>
	spawnSync(process.execPath, [script, ...args], { cwd: ROOT, encoding: 'utf8', maxBuffer: 64 << 20 });

export function version() {
	return execFileSync(process.execPath, [BIN, '--version'], { encoding: 'utf8' }).trim();
}

/** The date every `today` field renders as in a reference, so a render repeats. */
export const TODAY = '2026-12-23';

/** Where the site is published. Only canonical links, the sitemap and llms.txt carry it. */
export const SITE = (process.env.SITE ?? 'https://gallery.quillmark.dev/').replace(/\/*$/, '/');
export const REPO = 'https://github.com/birdorbs/quillmark-gallery';

const humanize = (key) => key.charAt(0).toUpperCase() + key.slice(1).replaceAll('_', ' ');

/**
 * The name a reader sees for a quill: the one gallery.yaml gives it, else its document's title,
 * else its key humanized.
 */
export const titleOf = (quill) => titles()[quill.name] ?? quill.schema.main?.title ?? humanize(quill.name);
let named;
const titles = () => (named ??= readYaml(join(ROOT, 'gallery.yaml')).titles ?? {});

/** The line gallery.yaml opens each quill's page with, by name. */
export const leads = () => readYaml(join(ROOT, 'gallery.yaml')).leads ?? {};

/** What gallery.yaml says a reader must know before they fill a quill in, by name. */
export const notes = () => readYaml(join(ROOT, 'gallery.yaml')).notes ?? {};

/** The names gallery.yaml opens the home page with. */
export const featured = () => readYaml(join(ROOT, 'gallery.yaml')).featured ?? [];

/**
 * gallery.yaml over the quills given: its categories in order, each with the quills it names
 * that exist. A quill no category names falls under a last category of its own, and an empty
 * category is left out.
 */
export function catalogue(all = quills()) {
	const byName = new Map(all.map((quill) => [quill.name, quill]));
	const { categories } = readYaml(join(ROOT, 'gallery.yaml'));
	const listed = new Set(categories.flatMap((category) => category.quills));
	const rest = all.filter((quill) => !listed.has(quill.name));
	return [
		...categories,
		{ id: 'more', title: 'More', description: 'Quills not yet filed under a heading.', quills: rest.map((q) => q.name) }
	]
		.map((category) => ({ ...category, quills: category.quills.flatMap((name) => byName.get(name) ?? []) }))
		.filter((category) => category.quills.length > 0);
}

/**
 * The commands that take a reader from a quill's page to a document of their own, each run
 * against a packed quill before it was written here.
 */
export function useCommands({ name, version }, site = SITE) {
	const file = `${name}-${version}.quill`;
	return [
		{ does: 'Download the quill', lines: [`curl -LO ${site}quills/${file}`] },
		{ does: 'Fill it in on your machine, in the live editor', lines: [`npx quillmark@latest serve --open ${file}`] },
		{ does: 'Render its example to a PDF', lines: [`npx quillmark@latest render ${file} -o ${name}.pdf`] },
		{
			does: 'Unpack it to make it your own, with the page redrawn on every save',
			lines: [`unzip ${file} -d ${name}`, `npx quillmark@latest serve --watch --open ${name}`]
		}
	];
}
