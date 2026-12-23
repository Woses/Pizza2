import test from 'node:test';
import assert from 'node:assert/strict';
import {LAYOUT_RULES, chooseLayout, normalizeSegments, usableSegments} from '../layout.mjs';

test('phone portrait places the single navigation at the bottom', () => {
  assert.equal(chooseLayout({width: 320, height: 640}).placement, 'bottom');
  assert.equal(chooseLayout({width: 390, height: 844}).placement, 'bottom');
});

test('wide short surface uses the right rail at and above the measured threshold', () => {
  assert.equal(LAYOUT_RULES.contentMinWidth + 2 * LAYOUT_RULES.contentPadding + LAYOUT_RULES.railWidth + LAYOUT_RULES.gap, 756);
  const above = chooseLayout({width: 768, height: 500});
  assert.equal(above.placement, 'rail');
  assert.equal(above.reason, 'wide-short');
  assert.equal(above.contentRegion.width, 580);
  assert.equal(above.railRegion.width, LAYOUT_RULES.railWidth);
  assert.equal(above.contentRegion.right + LAYOUT_RULES.gap, above.railRegion.left);
  assert.equal(chooseLayout({width: 767, height: 500}).placement, 'bottom');
  assert.equal(chooseLayout({width: 768, height: 500}).placement, 'rail');
  assert.equal(chooseLayout({width: 768, height: 339}).placement, 'bottom');
  assert.equal(chooseLayout({width: 768, height: 340}).placement, 'rail');
});

test('two usable side-by-side segments put content left and navigation right without entering the hinge', () => {
  const layout = chooseLayout({width: 1240, height: 800, segments: [
    {left: 0, top: 0, width: 600, height: 800},
    {left: 640, top: 0, width: 600, height: 800},
  ]});
  assert.equal(layout.placement, 'rail');
  assert.equal(layout.reason, 'two-usable-segments');
  assert.equal(layout.usableSegmentCount, 2);
  assert.deepEqual(
    {left: layout.contentRegion.left, width: layout.contentRegion.width},
    {left: 0, width: 600}
  );
  assert.equal(layout.railRegion.left, 1072);
  assert.equal(layout.railRegion.right, 1240);
  assert.ok(layout.contentRegion.right <= 600);
  assert.ok(layout.railRegion.left >= 640);
});

test('an unusable segment is ignored and the largest usable segment is used', () => {
  const layout = chooseLayout({width: 1000, height: 700, segments: [
    {left: 0, top: 0, width: 900, height: 700},
    {left: 910, top: 0, width: 90, height: 700},
  ]});
  assert.equal(layout.placement, 'rail');
  assert.equal(layout.usableSegmentCount, 1);
  assert.match(layout.reason, /wide-/);
  assert.equal(layout.width, 900);
  assert.equal(layout.contentRegion.width, 900 - LAYOUT_RULES.railWidth - LAYOUT_RULES.gap);
  assert.equal(layout.railRegion.width, LAYOUT_RULES.railWidth);
});

test('a narrow remaining segment falls back to one column and bottom navigation', () => {
  const layout = chooseLayout({width: 500, height: 800, segments: [
    {left: 0, top: 0, width: 500, height: 800},
    {left: 510, top: 0, width: 90, height: 800},
  ]});
  assert.equal(layout.placement, 'bottom');
  assert.equal(layout.usableSegmentCount, 1);
  assert.equal(layout.contentRegion.width, 500);
  assert.equal(layout.railRegion, null);
});

test('no segment API or no usable segment keeps the app usable on the viewport', () => {
  assert.equal(normalizeSegments(null).length, 0);
  assert.equal(usableSegments([{width: 100, height: 100}]).length, 0);
  assert.equal(chooseLayout({width: 390, height: 844, segments: []}).placement, 'bottom');
  const fallback = chooseLayout({width: 800, height: 700, segments: [{width: 120, height: 120}]});
  assert.equal(fallback.reason, 'viewport-fallback');
  assert.equal(fallback.placement, 'rail');
});

test('768x500 uses the viewport rail for a single surface and respects segment minimums', () => {
  const layout = chooseLayout({width: 768, height: 500});
  assert.equal(layout.placement, 'rail');
  assert.equal(layout.reason, 'wide-short');
  const segments = chooseLayout({width: 900, height: 600, segments: [
    {left: 0, top: 0, width: 640, height: 600},
    {left: 650, top: 0, width: 250, height: 600},
  ]});
  assert.equal(segments.placement, 'rail');
  assert.equal(segments.reason, 'two-usable-segments');
  assert.equal(segments.usableSegmentCount, 2);
  assert.equal(segments.railRegion.width, 168);
  assert.equal(segments.railRegion.right, 900);
  const tooSmallRail = chooseLayout({width: 900, height: 600, segments: [
    {left: 0, top: 0, width: 640, height: 600},
    {left: 650, top: 0, width: 190, height: 600},
  ]});
  assert.equal(tooSmallRail.placement, 'bottom');
  assert.equal(tooSmallRail.reason, 'largest-usable-segment-narrow');
  assert.equal(tooSmallRail.usableSegmentCount, 1);
  assert.equal(tooSmallRail.width, 640);
});
