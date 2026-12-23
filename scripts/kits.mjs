// Copies each kit's package into the quills that use it. A quill imports only what it carries,
// so a kit's shared Typst is vendored into every member as `packages/<kit>-kit/`.
//
// Usage: node scripts/kits.mjs [--check]
// --check writes nothing and exits 1 where a copy differs from its kit.

import { cpSync, existsSync, readFileSync, rmSync } from 'node:fs';
import { join } from 'node:path';
import { kits, quills, rel, walk } from './lib.mjs';

const check = process.argv.includes('--check');
const all = quills();
let stale = 0;

const same = (a, b) => {
	if (!existsSync(b)) return false;
	const [left, right] = [walk(a).sort(), walk(b).sort()];
	return (
		left.length === right.length &&
		left.every((file, i) => file === right[i] && readFileSync(join(a, file)).equals(readFileSync(join(b, file))))
	);
};

for (const kit of kits()) {
	const source = join(kit.dir, 'package');
	for (const quill of all.filter((q) => q.provenance?.kit === kit.name || q.provenance?.kits?.includes(kit.name))) {
		const target = join(quill.dir, 'packages', `${kit.name}-kit`);
		if (same(source, target)) continue;
		stale += 1;
		if (check) {
			console.error(`stale  ${rel(target)} differs from ${rel(source)}: run npm run kits`);
		} else {
			rmSync(target, { recursive: true, force: true });
			cpSync(source, target, { recursive: true });
			console.log(`synced ${rel(target)}`);
		}
	}
}

if (check && stale > 0) process.exit(1);
if (!check) console.log(stale === 0 ? 'Every kit copy is current.' : `${stale} synced.`);
