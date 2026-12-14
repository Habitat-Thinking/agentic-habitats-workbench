// examples/check.mjs: the examples check. Deterministic; no model.
//
// The examples are the specification of a promotion: each case is what the
// Enterprise Context Layer's view answered (view.json, with its HTTP status
// in view.status) and what the prototype's page showed for it (shows.txt),
// read from a headless browser. They are captured from the prototype, never
// written by hand (demo/capture-examples.sh runs `capture`).
//
//   node examples/check.mjs <name>
//       For each case under examples/<name>/: serve the view's answer from
//       view.json, on this machine only, and open in a headless browser
//         the prototype   /tools/<name>/    from vibe/<name>/
//         the curated     /curated/<name>/  from curated/<name>/
//       Each shows PASS when it shows exactly what shows.txt says, or FAIL
//       with the difference. Exit 0 only when every page passes every case.
//       The gate's last goal (makefile: examples-check).
//
//   node examples/check.mjs capture <name> <case> <base-url>
//       Open <base-url>/tools/<name>/ (the prototype, served by the real
//       Enterprise Context Layer), keep the view's answer as the page
//       received it, and what the page shows, in examples/<name>/<case>/.
//
// What a page "shows" (shows.txt): its title; every line of text it shows,
// in order, with a table's cells joined by " | "; then every link, with
// where it goes. Nothing else: no styling, no console.
//
// The browser is the one in DEMO_BROWSER (the factory's images and the
// organisation's container set it), through playwright-core.

import { createServer } from 'node:http';
import { existsSync, mkdirSync, readFileSync, readdirSync, statSync, writeFileSync } from 'node:fs';
import { extname, join, normalize, resolve, sep } from 'node:path';
import { chromium } from 'playwright-core';

const ROOT = process.cwd();
const VIEW_ROUTE = /^\/views\/overdue-vaccinations\/?$/;
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.json': 'application/json' };

const launch = () =>
	chromium.launch({ executablePath: process.env.DEMO_BROWSER, headless: true, args: ['--no-sandbox', '--disable-dev-shm-usage'] });

// What the page shows, as text (see the top of this file).
async function shows(page) {
	const seen = await page.evaluate(() => ({
		title: document.title,
		text: document.body ? document.body.innerText : '',
		links: [...document.querySelectorAll('a[href]')]
			.filter((a) => a.getClientRects().length > 0)
			.map((a) => `${a.innerText.trim()} -> ${a.getAttribute('href')}`)
	}));
	const lines = seen.text
		.split('\n')
		.map((l) => l.split('\t').map((c) => c.trim()).join(' | ').trim())
		.filter(Boolean);
	return [`title: ${seen.title}`, 'text:', ...lines.map((l) => `  ${l}`), 'links:', ...seen.links.map((l) => `  ${l}`)].join('\n') + '\n';
}

// A time limit on anything the browser might never finish.
function bounded(promise, ms, what) {
	let timer;
	const limit = new Promise((_, no) => { timer = setTimeout(() => no(new Error(`${what} (after ${ms / 1000} s)`)), ms); });
	return Promise.race([promise, limit]).finally(() => clearTimeout(timer));
}

// Opens a page and returns what it shows. With onView, the view's answer
// is fetched through the browser's route, read in full, handed to onView,
// and then given to the page unchanged: a deterministic read of the body,
// whatever its status.
async function open(browser, url, onView) {
	const page = await browser.newPage({ viewport: { width: 1280, height: 900 } });
	if (onView) {
		await page.route((u) => VIEW_ROUTE.test(u.pathname), async (route) => {
			const r = await bounded(route.fetch(), 10000, "the view's answer never arrived");
			onView({ status: r.status(), body: await bounded(r.text(), 10000, "the view's body never arrived") });
			await route.fulfill({ response: r });
		});
	}
	await page.goto(url, { waitUntil: 'load', timeout: 15000 });
	await page.waitForLoadState('networkidle', { timeout: 8000 }).catch(() => {});
	await page.waitForTimeout(300);
	const text = await bounded(shows(page), 10000, 'the page never showed anything');
	await page.close();
	return text;
}

// --- capture ------------------------------------------------------------------

async function capture(name, kase, base) {
	const dir = join(ROOT, 'examples', name, kase);
	mkdirSync(dir, { recursive: true });
	const browser = await launch();
	let view = null;
	let text;
	try {
		text = await open(browser, `${base}/tools/${name}/`, (v) => { view = v; });
	} finally {
		await bounded(browser.close(), 10000, 'the browser never closed').catch(() => {});
	}
	if (!view) throw new Error('the page never asked for the view');
	writeFileSync(join(dir, 'view.json'), view.body);
	writeFileSync(join(dir, 'view.status'), `${view.status}\n`);
	writeFileSync(join(dir, 'shows.txt'), text);
	console.log(`captured ${name}/${kase}: the view answered ${view.status}; the page shows ${text.split('\n').length - 1} lines`);
}

// --- check --------------------------------------------------------------------

// A server on this machine only, for one case: the view's answer from its
// files, and the two tiers' files from the working copy.
function serve(caseDir) {
	const status = Number(readFileSync(join(caseDir, 'view.status'), 'utf8').trim());
	const body = readFileSync(join(caseDir, 'view.json'));
	const tiers = { tools: resolve(ROOT, 'vibe'), curated: resolve(ROOT, 'curated') };
	const server = createServer((req, res) => {
		const path = new URL(req.url, 'http://x').pathname;
		if (VIEW_ROUTE.test(path)) {
			res.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' });
			return res.end(body);
		}
		const m = /^\/(tools|curated)\/([A-Za-z0-9._-]+)(\/.*)?$/.exec(path);
		if (m && req.method === 'GET') {
			const base = join(tiers[m[1]], m[2]);
			let rest = decodeURIComponent(m[3] || '/');
			if (rest.endsWith('/')) rest += 'index.html';
			const file = normalize(join(base, rest));
			if (file.startsWith(base + sep) && existsSync(file) && statSync(file).isFile()) {
				res.writeHead(200, { 'Content-Type': `${TYPES[extname(file)] || 'application/octet-stream'}; charset=utf-8`, 'Cache-Control': 'no-store' });
				return res.end(readFileSync(file));
			}
		}
		res.writeHead(404, { 'Content-Type': 'application/json' });
		res.end('{"outcome": "refused", "message": "not there"}\n');
	});
	return new Promise((ok) => server.listen(0, '127.0.0.1', () => ok(server)));
}

function difference(expected, got) {
	const e = expected.split('\n');
	const g = got.split('\n');
	const out = [];
	for (let i = 0; i < Math.max(e.length, g.length); i++) {
		if (e[i] !== g[i]) {
			if (e[i] !== undefined) out.push(`- ${e[i]}`);
			if (g[i] !== undefined) out.push(`+ ${g[i]}`);
		}
		if (out.length >= 8) break;
	}
	return out;
}

const LABELS = {
	'1-workshop-date': "the workshop's date",
	'2-later-date': 'a later date, more overdue',
	'3-nobody-overdue': 'nobody overdue',
	'4-view-refused': 'the view refused'
};

async function check(name) {
	const examples = join(ROOT, 'examples', name);
	const cases = readdirSync(examples).filter((d) => existsSync(join(examples, d, 'shows.txt'))).sort();
	if (cases.length === 0) throw new Error(`no examples under examples/${name}/`);
	const pages = [
		{ label: 'prototype (vibe/)', path: `/tools/${name}/`, built: existsSync(join(ROOT, 'vibe', name, 'index.html')) },
		{ label: 'curated (curated/)', path: `/curated/${name}/`, built: existsSync(join(ROOT, 'curated', name, 'index.html')) }
	];
	console.log(`The examples check · ${name} · ${cases.length} cases, captured from the prototype`);
	console.log("Each case: the view's answer served from view.json, the page opened in a headless browser, what it shows against shows.txt.");
	console.log();
	console.log(`  ${'case'.padEnd(36)}${pages[0].label.padEnd(24)}${pages[1].label}`);
	console.log(`  ${'─'.repeat(82)}`);
	const browser = await launch();
	let failed = 0;
	for (const kase of cases) {
		const dir = join(examples, kase);
		const expected = readFileSync(join(dir, 'shows.txt'), 'utf8');
		const server = await serve(dir);
		const base = `http://127.0.0.1:${server.address().port}`;
		const results = [];
		for (const p of pages) {
			if (!p.built) {
				results.push({ ok: false, note: 'not built' });
				continue;
			}
			const got = await open(browser, base + p.path).catch((e) => `the page didn't open: ${e.message.split('\n')[0]}\n`);
			results.push(got === expected ? { ok: true } : { ok: false, diff: difference(expected, got) });
		}
		server.close();
		const word = (r) => (r.ok ? 'PASS' : `FAIL${r.note ? ` (${r.note})` : ''}`);
		const label = `${kase.split('-')[0]} ${LABELS[kase] || kase}`;
		console.log(`  ${label.padEnd(36)}${word(results[0]).padEnd(24)}${word(results[1])}`);
		results.forEach((r, i) => {
			if (!r.ok) failed++;
			for (const d of r.diff || []) console.log(`      ${pages[i].label.split(' ')[0]}: ${d}`);
		});
	}
	await bounded(browser.close(), 10000, "the browser never closed").catch(() => {});
	console.log();
	const total = cases.length * pages.length;
	console.log(failed === 0 ? `PASS: every page shows what the prototype showed, in every case (${total} of ${total})` : `FAIL: ${failed} of ${total} pages differ from what the prototype showed`);
	return failed === 0;
}

const [first, ...rest] = process.argv.slice(2);
try {
	if (first === 'capture') {
		const [name, kase, base] = rest;
		if (!name || !kase || !base) throw new Error('Usage: check.mjs capture <name> <case> <base-url>');
		await capture(name, kase, base);
	} else if (first) {
		process.exitCode = (await check(first)) ? 0 : 1;
	} else {
		throw new Error('Usage: check.mjs <name> | check.mjs capture <name> <case> <base-url>');
	}
} catch (e) {
	console.error(`examples check: ${e.message}`);
	process.exitCode = 2;
}
// Exit now, so a browser process left behind can never keep this alive.
process.exit(process.exitCode ?? 0);
