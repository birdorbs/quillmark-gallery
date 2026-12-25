// Proves the site in dist/ the way a visitor meets it, under a path of its own: every link and
// anchor resolves, the home page loads the editor ahead, and the quill with the most pictures opens in
// its page's editor, fetches them all and downloads as a PDF.
//
// Usage: node scripts/site-check.mjs      after npm run site; needs Google Chrome, or CHROME naming a Chromium
// Exits 1 on any failure.

import { existsSync, readFileSync, statSync } from 'node:fs';
import { createServer } from 'node:http';
import { extname, join, normalize } from 'node:path';
import { chromium } from 'playwright-core';
import { ROOT, SITE, walk } from './lib.mjs';

const DIST = join(ROOT, 'dist');
const PREFIX = '/some/path/';
const TYPES = { '.html': 'text/html; charset=utf-8', '.css': 'text/css', '.js': 'text/javascript', '.json': 'application/json', '.png': 'image/png', '.svg': 'image/svg+xml', '.wasm': 'application/wasm' };

let failed = 0;
const fail = (message) => {
	failed += 1;
	console.error(`fail  ${message}`);
};

/** The file of dist/ an address under PREFIX names, or null. */
function fileAt(pathname) {
	if (!pathname.startsWith(PREFIX)) return null;
	const file = join(DIST, normalize(decodeURIComponent(pathname.slice(PREFIX.length))));
	if (!existsSync(file)) return null;
	if (!statSync(file).isDirectory()) return file;
	const index = join(file, 'index.html');
	return pathname.endsWith('/') && existsSync(index) ? index : null;
}

const server = createServer((request, response) => {
	const file = fileAt(new URL(request.url, 'http://localhost').pathname);
	if (!file) return response.writeHead(404).end();
	response.writeHead(200, { 'content-type': TYPES[extname(file)] ?? 'application/octet-stream' }).end(readFileSync(file));
});
await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
const base = `http://127.0.0.1:${server.address().port}${PREFIX}`;

const unescape = (text) => text.replaceAll('&quot;', '"').replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&amp;', '&');
const pages = walk(DIST).filter((file) => file.endsWith('.html') && !file.startsWith('app/'));
let links = 0;

function resolves(from, address) {
	const published = address.startsWith(SITE) ? base + address.slice(SITE.length) : address;
	const url = new URL(published, base + from.replace(/index\.html$/, ''));
	if (!url.href.startsWith(new URL(base).origin)) return;
	links += 1;
	const file = fileAt(url.pathname);
	if (!file) return fail(`${from} links to ${address}, which is not there`);
	const id = url.hash.slice(1);
	if (id && !url.pathname.startsWith(`${PREFIX}app/`) && !readFileSync(file, 'utf8').includes(`id="${id}"`)) {
		fail(`${from} links to ${address}, and that page has no such place`);
	}
}

for (const page of pages) {
	const html = readFileSync(join(DIST, page), 'utf8');
	for (const [, address] of html.matchAll(/\s(?:href|src)="([^"]*)"/g)) resolves(page, unescape(address));
	for (const [, address] of html.matchAll(/<meta property="og:(?:url|image)" content="([^"]*)"/g)) resolves(page, unescape(address));
}
for (const file of ['llms.txt', 'sitemap.xml']) {
	// A quiver's address is a folder the library reads from, not a page.
	for (const [address] of readFileSync(join(DIST, file), 'utf8').matchAll(/https?:\/\/[^\s<>()`']+/g)) {
		if (address.startsWith(SITE) && !/\?quill=|\/quiver\/$/.test(address)) resolves(file, address.replace(/[.,]$/, ''));
	}
}
console.log(`${links} links on ${pages.length} pages`);

const names = pages.filter((page) => /^[^/]+\/index\.html$/.test(page)).map((page) => page.split('/')[0]);
const picturesOf = (each) => (existsSync(join(DIST, each, 'example')) ? walk(join(DIST, each, 'example')) : []);
const name = names.sort((a, b) => picturesOf(b).length - picturesOf(a).length)[0];
const pictures = picturesOf(name).map((path) => `${base}${name}/example/${path}`);
const browser = await chromium.launch(process.env.CHROME ? { executablePath: process.env.CHROME } : { channel: 'chrome' });
try {
	const tab = await browser.newPage();
	const fetched = new Set();
	tab.on('response', (response) => response.ok() && fetched.add(response.url()));
	await tab.goto(base, { waitUntil: 'networkidle' });
	const ahead = new Set(fetched);
	fetched.clear();
	await tab.goto(`${base}${name}/`);
	await tab.locator('.editor-page canvas').first().waitFor({ timeout: 30_000 });
	const late = [...fetched].filter((address) => address.startsWith(`${base}editor/`) && !ahead.has(address));
	if (late.length > 0) throw new Error(`the home page did not load ${late.join(', ')}`);
	const [file] = await Promise.all([
		tab.waitForEvent('download', { timeout: 30_000 }),
		tab.getByRole('button', { name: 'Download PDF' }).click()
	]);
	if (!readFileSync(await file.path(), 'latin1').startsWith('%PDF-')) throw new Error(`${file.suggestedFilename()} is no PDF`);
	const missing = pictures.filter((address) => !fetched.has(address));
	if (missing.length > 0) throw new Error(`the editor did not fetch ${missing.join(', ')}`);
	console.log(`${name} opens in its editor with its ${pictures.length} pictures and downloads as a PDF`);
} catch (error) {
	fail(`${name} does not open whole in its editor: ${error.message}`);
} finally {
	await browser.close();
}

server.close();
process.exit(failed > 0 ? 1 : 0);
