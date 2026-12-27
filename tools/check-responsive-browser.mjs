// Optional browser regression check for the responsive navigation.
// Development tool only: requires Playwright with Chromium and WebKit
// (for example the official mcr.microsoft.com/playwright image), and a built
// web app (`node tools/build-web.mjs`). It is not a project dependency and not
// part of the macOS CI workflow. Set WEB_ROOT to override the default path.
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { chromium, webkit } from 'playwright';

// Optional browser regression check for the responsive navigation.
// Run with Playwright installed (for example in the official Playwright Docker
// image) after `node tools/build-web.mjs`. This is a development tool, not a
// project dependency and not part of the macOS CI workflow.
//
// docker run --rm --user "$(id -u):$(id -g)" -e PLAYWRIGHT_BROWSERS_PATH=/ms-playwright \
//   -v "$PWD/build/web":/workspace/build/web:ro -v "$PWD/tools/browser-check":/check:ro \
//   -v "$PWD/tools/browser-check-node:/pw" -w /pw mcr.microsoft.com/playwright:v1.55.0-jammy \
//   bash -lc 'cd /check && NODE_PATH=/pw/node_modules node responsive-check.mjs'
import { fileURLToPath } from 'node:url';
const root = process.env.WEB_ROOT || fileURLToPath(new URL('../build/web', import.meta.url));
const mime = { '.html': 'text/html; charset=utf-8', '.mjs': 'text/javascript; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8', '.json': 'application/json; charset=utf-8', '.svg': 'image/svg+xml', '.png': 'image/png', '.webp': 'image/webp', '.ico': 'image/x-icon' };
const server = http.createServer((req, res) => {
  let rel = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  if (rel.endsWith('/')) rel += 'index.html';
  const file = path.join(root, rel);
  if (!file.startsWith(root) || !fs.existsSync(file) || fs.statSync(file).isDirectory()) { res.writeHead(404); res.end('not found'); return; }
  res.writeHead(200, { 'content-type': mime[path.extname(file)] || 'application/octet-stream' });
  fs.createReadStream(file).pipe(res);
});
await new Promise(r => server.listen(0, '127.0.0.1', r));
const base = `http://127.0.0.1:${server.address().port}/`;

const viewports = [
  { name: '320x640', width: 320, height: 640, layout: 'bottom' },
  { name: '390x844', width: 390, height: 844, layout: 'bottom' },
  { name: '844x390', width: 844, height: 390, layout: 'rail' },
  { name: '767x500', width: 767, height: 500, layout: 'bottom' },
  { name: '768x500', width: 768, height: 500, layout: 'rail' },
  { name: '768x339', width: 768, height: 339, layout: 'bottom' },
  { name: '768x340', width: 768, height: 340, layout: 'rail' },
  { name: '1240x800', width: 1240, height: 800, layout: 'rail' },
];

const results = [];
let failures = 0;
function check(label, cond, detail = '') {
  if (!cond) { failures++; results.push(`FAIL ${label}${detail ? ': ' + detail : ''}`); }
  else results.push(`ok   ${label}`);
}

for (const [engineName, engine] of [['chromium', chromium], ['webkit', webkit]]) {
  const browser = await engine.launch({ args: engineName === 'chromium' ? ['--no-sandbox'] : [] });
  for (const vp of viewports) {
    const context = await browser.newContext({ viewport: { width: vp.width, height: vp.height }, deviceScaleFactor: 2, isMobile: true, hasTouch: true });
    const page = await context.newPage();
    const errors = [];
    page.on('pageerror', e => errors.push(e.message));
    await page.goto(base, { waitUntil: 'networkidle' });
    await page.waitForTimeout(150);

    const info = await page.evaluate(() => {
      const root = document.documentElement;
      const nav = document.getElementById('app-actions');
      const navRect = nav?.getBoundingClientRect();
      const main = document.querySelector('main');
      const mainRect = main?.getBoundingClientRect();
      const buttons = [...document.querySelectorAll('#app-actions button')].map(b => b.getBoundingClientRect());
      return {
        layout: root.dataset.layout,
        reason: root.dataset.layoutReason,
        segments: root.dataset.layoutSegments,
        navCount: document.querySelectorAll('#app-actions').length,
        navVisible: nav ? getComputedStyle(nav).display !== 'none' && getComputedStyle(nav).visibility !== 'hidden' : false,
        navRect: navRect && { left: navRect.left, right: navRect.right, top: navRect.top, bottom: navRect.bottom, width: navRect.width, height: navRect.height },
        mainRect: mainRect && { left: mainRect.left, right: mainRect.right, top: mainRect.top, bottom: mainRect.bottom, width: mainRect.width },
        minButtonHeight: Math.min(...buttons.map(b => b.height)),
        minButtonWidth: Math.min(...buttons.map(b => b.width)),
        scrollWidth: root.scrollWidth,
        clientWidth: root.clientWidth,
        clientHeight: root.clientHeight,
        bodyScrollWidth: document.body.scrollWidth,
        keyboardInset: root.style.getPropertyValue('--keyboard-inset'),
        actionsHeight: root.style.getPropertyValue('--actions-bar-height'),
        buttons: [...document.querySelectorAll('#app-actions button')].map(b => ({ id: b.id, expanded: b.getAttribute('aria-expanded'), height: b.getBoundingClientRect().height, width: b.getBoundingClientRect().width })),
      };
    });
    const p = `${engineName} ${vp.name}`;
    check(`${p} layout=${vp.layout}`, info.layout === vp.layout, `got ${info.layout} (${info.reason})`);
    check(`${p} exactly one navigation`, info.navCount === 1 && info.navVisible, `count=${info.navCount} visible=${info.navVisible}`);
    check(`${p} no horizontal overflow`, info.scrollWidth <= info.clientWidth + 1 && info.bodyScrollWidth <= info.clientWidth + 1, `scrollWidth=${info.scrollWidth} body=${info.bodyScrollWidth} client=${info.clientWidth}`);
    check(`${p} touch targets >=44`, info.minButtonHeight >= 44 - 0.5 && info.minButtonWidth >= 44 - 0.5, `min=${info.minButtonWidth.toFixed(1)}x${info.minButtonHeight.toFixed(1)}`);
    check(`${p} no page errors`, errors.length === 0, errors.join(' | '));
    if (info.layout === 'rail') {
      check(`${p} rail is right of content`, info.navRect.left >= info.clientWidth - 200 && info.navRect.right <= info.clientWidth + 0.5, JSON.stringify(info.navRect));
      check(`${p} content does not overlap rail`, info.mainRect.right <= info.navRect.left + 0.5, `main.right=${info.mainRect.right} nav.left=${info.navRect.left}`);
    } else {
      check(`${p} bottom bar spans viewport bottom`, Math.abs(info.navRect.bottom - info.clientHeight) <= 1 || info.navRect.bottom <= info.clientHeight + 0.5, JSON.stringify(info.navRect));
    }

    // aria-expanded and modal usability
    await page.click('#new-offer');
    await page.waitForTimeout(80);
    const expanded = await page.getAttribute('#new-offer', 'aria-expanded');
    const dialogOpen = await page.locator('#modal').evaluate(el => el.open || el.hasAttribute('open') || el.getAttribute('open') !== null).catch(() => false);
    check(`${p} aria-expanded=true on open`, expanded === 'true', `aria-expanded=${expanded}`);
    const closeOk = await page.evaluate(() => {
      const btn = document.querySelector('#modal [data-action="close"]');
      if (btn) { btn.click(); return true; }
      return false;
    });
    check(`${p} modal closes`, closeOk, 'no close button');
    await page.waitForTimeout(60);

    if (engineName === 'chromium') {
      // Load examples and test state/scroll preservation across layout changes.
      await page.locator('#welcome button[data-action="examples"]').click();
      await page.waitForTimeout(150);
      const offers = await page.locator('#offers .offer-card').count();
      check(`${p} example offers render`, offers > 0, `count=${offers}`);
      if (offers >= 2) {
        await page.locator('#offers .offer-card button[data-action="select"]').nth(0).click();
        await page.locator('#offers .offer-card button[data-action="select"]').nth(1).click();
        await page.waitForTimeout(80);
        const selectedBefore = await page.locator('#offers .offer-card.selected').count();
        const scrollBefore = await page.evaluate(() => { window.scrollTo(0, Math.min(300, document.documentElement.scrollHeight - innerHeight - 10)); return { y: window.scrollY, layout: document.documentElement.dataset.layout }; });
        await page.setViewportSize({ width: 768, height: 500 });
        await page.waitForTimeout(200);
        const afterRail = await page.evaluate(() => ({ layout: document.documentElement.dataset.layout, selected: document.querySelectorAll('#offers .offer-card.selected').length, scrollY: window.scrollY, overflow: document.documentElement.scrollWidth - document.documentElement.clientWidth }));
        await page.setViewportSize({ width: 390, height: 844 });
        await page.waitForTimeout(200);
        const afterBottom = await page.evaluate(() => ({ layout: document.documentElement.dataset.layout, selected: document.querySelectorAll('#offers .offer-card.selected').length, scrollY: window.scrollY }));
        check(`${p} selection preserved across layout change`, selectedBefore === 2 && afterRail.selected === 2 && afterBottom.selected === 2, `${selectedBefore}/${afterRail.selected}/${afterBottom.selected}`);
        if (scrollBefore.layout !== afterRail.layout) check(`${p} scroll position preserved when layout changes`, Math.abs(afterRail.scrollY - scrollBefore.y) <= 8, `before=${scrollBefore.y} rail=${afterRail.scrollY}`);
        check(`${p} no overflow after layout switch`, afterRail.overflow <= 1, `overflow=${afterRail.overflow}`);
      }
      const envVar = await page.evaluate(() => getComputedStyle(document.getElementById('app-actions')).paddingBottom);
      check(`${p} actions bar has safe-area padding`, parseFloat(envVar) >= 12, envVar);
    }
    await context.close();
  }
  // Optional foldable/duo segment API: two usable segments, unusable segments, viewport fallback.
  const segmentCases = [
    { name: 'two-usable-segments', width: 1240, height: 800, segments: [
      { left: 0, top: 0, width: 600, height: 800 }, { left: 640, top: 0, width: 600, height: 800 },
    ], layout: 'rail', reason: 'two-usable-segments', count: '2' },
    { name: 'unusable-segments-fallback', width: 800, height: 600, segments: [
      { left: 0, top: 0, width: 100, height: 100 },
    ], layout: 'rail', reason: 'viewport-fallback', count: '0' },
  ];
  for (const sc of segmentCases) {
    const context = await browser.newContext({ viewport: { width: sc.width, height: sc.height } });
    await context.addInitScript(segments => { window.viewportSegments = segments; }, sc.segments);
    const page = await context.newPage();
    await page.goto(base, { waitUntil: 'networkidle' });
    await page.waitForTimeout(120);
    const info = await page.evaluate(() => {
      const nav = document.getElementById('app-actions').getBoundingClientRect();
      const main = document.querySelector('main').getBoundingClientRect();
      return { layout: document.documentElement.dataset.layout, reason: document.documentElement.dataset.layoutReason,
        count: document.documentElement.dataset.layoutSegments, nav, main,
        overflow: document.documentElement.scrollWidth - document.documentElement.clientWidth };
    });
    const p = `${engineName} segments ${sc.name}`;
    check(`${p} layout=${sc.layout}`, info.layout === sc.layout, `got ${info.layout} (${info.reason})`);
    check(`${p} reason=${sc.reason}`, info.reason === sc.reason, info.reason);
    check(`${p} usable segment count=${sc.count}`, info.count === sc.count, info.count);
    check(`${p} no horizontal overflow`, info.overflow <= 1, String(info.overflow));
    if (sc.name === 'two-usable-segments') {
      check(`${p} content stays in left segment`, info.main.right <= 641, `main.right=${info.main.right}`);
      check(`${p} rail stays in right segment`, info.nav.left >= 1030 && info.nav.right <= sc.width + 0.5, JSON.stringify({ left: info.nav.left, right: info.nav.right }));
      check(`${p} hinge gap stays free`, info.main.right <= 600.5 && info.nav.left >= 1030, `main.right=${info.main.right} nav.left=${info.nav.left}`);
    }
    await context.close();
  }
  await browser.close();
}
server.close();
console.log(results.join('\n'));
console.log(`\n${results.filter(r => r.startsWith('ok')).length} passed, ${failures} failed`);
process.exit(failures ? 1 : 0);
