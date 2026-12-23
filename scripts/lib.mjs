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
