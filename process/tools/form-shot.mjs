// Screenshots a quill in Quillmark App: the form beside its page.
// Usage: node form-shot.mjs <quills-root-or-quill-dir> <name> <out.png> [port]
import { spawn } from 'node:child_process';
import { createRequire } from 'node:module';
const require = createRequire('/opt/node22/lib/node_modules/');
let chromium;
try { ({ chromium } = await import('playwright')); } catch { ({ chromium } = require('playwright')); }
const [root, name, out, port = String(4300 + Math.floor(Math.random() * 500))] = process.argv.slice(2);
const bin = process.env.QUILLMARK_BIN ?? '/home/user/quillmark-gallery/node_modules/quillmark/dist/bin/quillmark.js';
const server = spawn(process.execPath, [bin, 'serve', '--watch', root, '--port', port], { stdio: ['ignore', 'pipe', 'pipe'] });
let log = '';
server.stdout.on('data', (d) => (log += d));
server.stderr.on('data', (d) => (log += d));
try {
	const url = `http://localhost:${port}/?quill=${name}`;
	for (let i = 0; i < 60; i++) {
		try { if ((await fetch(url)).ok) break; } catch {}
		await new Promise((r) => setTimeout(r, 500));
	}
	const browser = await chromium.launch();
	const page = await browser.newPage({ viewport: { width: 1500, height: 1100 }, deviceScaleFactor: 1 });
	await page.goto(url, { waitUntil: 'networkidle' });
	await page.waitForTimeout(4000);
	await page.screenshot({ path: out });
	// the whole form, scrolled: find the tallest scrollable element on the left half and grow the viewport to it
	const height = await page.evaluate(() => {
		let best = 0;
		for (const el of document.querySelectorAll('*')) {
			const r = el.getBoundingClientRect();
			if (r.left < 700 && el.scrollHeight > el.clientHeight + 40 && getComputedStyle(el).overflowY !== 'visible') best = Math.max(best, el.scrollHeight);
		}
		return best;
	});
	if (height > 1100) {
		await page.setViewportSize({ width: 1500, height: Math.min(height + 200, 9000) });
		await page.waitForTimeout(2500);
		await page.screenshot({ path: out.replace(/\.png$/, '-full.png') });
	}
	await browser.close();
	console.log(`wrote ${out}` + (height > 1100 ? ` and ${out.replace(/\.png$/, '-full.png')}` : ''));
} catch (error) {
	console.error(String(error), '\n', log);
	process.exitCode = 1;
} finally {
	server.kill();
}
