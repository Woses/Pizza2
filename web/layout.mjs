// Shared responsive layout rules for Pizza².
// The web and SwiftUI views use the same threshold values. Web CSS mirrors
// the values below in custom properties and the rail/bottom selectors.

export const LAYOUT_RULES = Object.freeze({
  wideMinWidth: 768,
  railMinHeight: 340,
  contentMinWidth: 520,
  contentPadding: 24,
  railWidth: 168,
  gap: 20,
  shortMaxHeight: 600,
  segmentMinWidth: 240,
  segmentMinHeight: 320,
  minimumTouchTarget: 44,
});

function numberOf(value, fallback = 0) {
  const parsed = Number(value);
  return Number.isFinite(parsed) ? parsed : fallback;
}

function rect(left, top, width, height) {
  return { left, top, width, height, right: left + width, bottom: top + height, area: width * height };
}

/** Normalises DOMRect-like viewport segment objects for optional foldable APIs. */
export function normalizeSegments(segments) {
  if (!Array.isArray(segments)) return [];
  return segments.map((segment, index) => {
    if (!segment || typeof segment !== 'object') return null;
    const width = numberOf(segment.width);
    const height = numberOf(segment.height);
    if (!(width > 0 && height > 0)) return null;
    const left = numberOf(segment.left ?? segment.x);
    const top = numberOf(segment.top ?? segment.y);
    return { index, ...rect(left, top, width, height) };
  }).filter(Boolean);
}

/** A segment is only usable when it can hold the smallest supported view. */
export function usableSegments(segments) {
  return normalizeSegments(segments).filter(segment =>
    segment.width >= LAYOUT_RULES.segmentMinWidth && segment.height >= LAYOUT_RULES.segmentMinHeight
  );
}

function largestSegment(segments) {
  return segments.reduce((largest, segment) => !largest || segment.area > largest.area ? segment : largest, null);
}

/** Narrow or too-short surfaces always place the global navigation at the bottom. */
function fitsRail(width, height) {
  const neededWidth = LAYOUT_RULES.contentMinWidth + 2 * LAYOUT_RULES.contentPadding
    + LAYOUT_RULES.railWidth + LAYOUT_RULES.gap;
  return width >= LAYOUT_RULES.wideMinWidth
    && width >= neededWidth
    && height >= LAYOUT_RULES.railMinHeight;
}

function bottomSurface(surface, reason) {
  return {
    placement: 'bottom',
    reason,
    width: surface.width,
    height: surface.height,
    contentRegion: rect(surface.left, surface.top, surface.width, surface.height),
    railRegion: null,
  };
}

function railSurface(surface, reason) {
  const contentWidth = surface.width - LAYOUT_RULES.railWidth - LAYOUT_RULES.gap;
  return {
    placement: 'rail',
    reason,
    width: surface.width,
    height: surface.height,
    contentRegion: rect(surface.left, surface.top, contentWidth, surface.height),
    railRegion: rect(
      surface.left + surface.width - LAYOUT_RULES.railWidth,
      surface.top,
      LAYOUT_RULES.railWidth,
      surface.height
    ),
  };
}

function decideSingleSurface(surface, segmentContext) {
  if (surface.width < LAYOUT_RULES.wideMinWidth) {
    return bottomSurface(surface, segmentContext ? 'largest-usable-segment-narrow' : 'narrow');
  }
  if (surface.height < LAYOUT_RULES.railMinHeight) {
    return bottomSurface(surface, 'short-height');
  }
  if (!fitsRail(surface.width, surface.height)) {
    return bottomSurface(surface, 'insufficient-content-width');
  }
  return railSurface(surface, surface.height <= LAYOUT_RULES.shortMaxHeight ? 'wide-short' : 'wide-single');
}

/**
 * Chooses the global action placement.
 * Rules, in order:
 * 1. two visible side-by-side usable segments -> content left, navigation rail right;
 * 2. otherwise use the largest usable segment;
 * 3. wide/short -> right rail; narrow or too-short -> bottom;
 * 4. wide single surfaces use the validated right rail when minimum sizes fit.
 * Without segment data the whole viewport is the single surface.
 */
export function chooseLayout({ width, height, segments = [] } = {}) {
  const viewportWidth = numberOf(width);
  const viewportHeight = numberOf(height);
  const allSegments = normalizeSegments(segments);
  const usable = usableSegments(allSegments);
  const common = {
    viewportWidth,
    viewportHeight,
    segmentCount: allSegments.length,
    usableSegmentCount: usable.length,
  };

  if (usable.length >= 2) {
    const ordered = [...usable].sort((a, b) => a.left - b.left || a.top - b.top);
    const content = ordered[0];
    const navigation = ordered[ordered.length - 1];
    const sideBySide = content.right <= navigation.left + 0.01;
    const contentUsable = content.width >= LAYOUT_RULES.segmentMinWidth
      && content.width - 2 * LAYOUT_RULES.contentPadding >= LAYOUT_RULES.contentMinWidth
      && content.height >= LAYOUT_RULES.segmentMinHeight
      && content.height >= LAYOUT_RULES.railMinHeight;
    const railUsable = navigation.width >= LAYOUT_RULES.railWidth
      && navigation.height >= LAYOUT_RULES.railMinHeight;
    if (sideBySide && contentUsable && railUsable) {
      return {
        ...common,
        usableSegmentCount: usable.length,
        placement: 'rail',
        reason: 'two-usable-segments',
        width: content.width + navigation.width,
        height: Math.max(content.height, navigation.height),
        contentRegion: rect(content.left, content.top, content.width, content.height),
        railRegion: rect(
          navigation.right - LAYOUT_RULES.railWidth,
          navigation.top,
          LAYOUT_RULES.railWidth,
          navigation.height
        ),
      };
    }
  }

  if (allSegments.length > 0) {
    const largest = largestSegment(usable);
    if (largest) {
      return { ...common, ...decideSingleSurface(largest, true), selectedSegment: {
        left: largest.left, top: largest.top, width: largest.width, height: largest.height,
      } };
    }
    // No usable segment: keep the app usable and fall back to the viewport.
    return {
      ...common,
      ...decideSingleSurface(rect(0, 0, viewportWidth, viewportHeight), false),
      reason: 'viewport-fallback',
      observedReason: decideSingleSurface(rect(0, 0, viewportWidth, viewportHeight), false).reason,
    };
  }

  return { ...common, ...decideSingleSurface(rect(0, 0, viewportWidth, viewportHeight), false) };
}

/** Reads optional viewport segment APIs without requiring them. */
export function readViewportSegments(win = typeof window !== 'undefined' ? window : undefined) {
  if (!win) return [];
  if (Array.isArray(win.viewportSegments)) return win.viewportSegments;
  if (typeof win.getWindowSegments === 'function') {
    try { return win.getWindowSegments() || []; } catch { return []; }
  }
  return [];
}

/**
 * Starts observing viewport, visual viewport and segment changes.
 * It only updates data attributes and CSS custom properties on <html>.
 * The single DOM navigation, inputs and scroll position are not recreated.
 */
export function startLayout(win = typeof window !== 'undefined' ? window : undefined) {
  if (!win?.document?.documentElement) return { update() {}, destroy() {} };
  const doc = win.document;
  const root = doc.documentElement;
  let frame = 0;
  let resizeObserver;

  let pendingScroll = null;

  const update = () => {
    frame = 0;
    const previousPlacement = root.dataset.layout;
    const currentScroll = numberOf(win.scrollY, 0);
    const previousScroll = pendingScroll ?? currentScroll;
    const width = numberOf(win.innerWidth);
    const height = numberOf(win.innerHeight);
    const layout = chooseLayout({ width, height, segments: readViewportSegments(win) });
    const content = layout.contentRegion;
    const rail = layout.railRegion;
    const rightGap = Math.max(0, width - (content.left + content.width));

    root.dataset.layout = layout.placement;
    root.dataset.layoutReason = layout.reason;
    root.dataset.layoutSegments = String(layout.usableSegmentCount);
    root.style.setProperty('--rail-width', `${LAYOUT_RULES.railWidth}px`);
    root.style.setProperty('--layout-gap', `${LAYOUT_RULES.gap}px`);
    root.style.setProperty('--content-left', `${content.left}px`);
    root.style.setProperty('--content-width', `${content.width}px`);
    root.style.setProperty('--content-right-gap', `${rightGap}px`);
    root.style.setProperty('--content-top', `${content.top}px`);
    root.style.setProperty('--content-height', `${content.height}px`);
    root.style.setProperty('--rail-right-gap', `${rail ? Math.max(0, width - rail.right) : 0}px`);
    root.style.setProperty('--rail-top', `${rail ? rail.top : 0}px`);
    root.style.setProperty('--rail-height', `${rail ? rail.height : height}px`);
    root.style.setProperty('--content-bottom-gap', layout.placement === 'bottom'
      ? `${Math.max(0, height - (content.top + content.height))}px` : '0px');

    const visualViewport = win.visualViewport;
    const keyboardInset = visualViewport
      ? Math.max(0, Math.round(height - visualViewport.height - visualViewport.offsetTop))
      : 0;
    root.style.setProperty('--keyboard-inset', `${keyboardInset}px`);

    const actionBar = doc.getElementById('app-actions');
    const selectionBar = doc.getElementById('selection-bar');
    root.style.setProperty('--actions-bar-height', actionBar && layout.placement === 'bottom'
      ? `${Math.ceil(actionBar.getBoundingClientRect().height)}px` : '0px');
    root.style.setProperty('--selection-bar-height', selectionBar && !selectionBar.hidden
      ? `${Math.ceil(selectionBar.getBoundingClientRect().height)}px` : '0px');

    if (previousPlacement && previousPlacement !== layout.placement) {
      const restore = () => { try { win.scrollTo({ top: previousScroll, behavior: 'auto' }); } catch { win.scrollTo(0, previousScroll); } };
      if (typeof win.requestAnimationFrame === 'function') win.requestAnimationFrame(restore);
      else restore();
      pendingScroll = null;
    } else if (previousPlacement === layout.placement) {
      pendingScroll = null;
    }
    if (typeof win.CustomEvent === 'function') {
      doc.dispatchEvent(new win.CustomEvent('pizza2:layoutchange', { detail: layout }));
    }
    return layout;
  };

  const schedule = () => {
    if (frame) return;
    frame = typeof win.requestAnimationFrame === 'function' ? win.requestAnimationFrame(update) : setTimeout(update, 0);
  };

  update();
  win.addEventListener('resize', schedule, { passive: true });
  win.addEventListener('orientationchange', () => {
    // Some mobile browsers adjust scroll before dispatching the resize event.
    // Remember the pre-rotation position so a layout switch can restore it.
    pendingScroll = numberOf(win.scrollY, 0);
    schedule();
  });
  if (win.visualViewport) {
    win.visualViewport.addEventListener('resize', schedule);
    win.visualViewport.addEventListener('scroll', schedule);
  }
  if (typeof win.ResizeObserver === 'function') {
    const observed = ['app-actions', 'selection-bar'].map(id => doc.getElementById(id)).filter(Boolean);
    if (observed.length) {
      resizeObserver = new win.ResizeObserver(schedule);
      observed.forEach(element => resizeObserver.observe(element));
    }
  }

  return {
    update,
    destroy() {
      if (frame && typeof win.cancelAnimationFrame === 'function') win.cancelAnimationFrame(frame);
      win.removeEventListener('resize', schedule);
      win.removeEventListener('orientationchange', schedule);
      win.visualViewport?.removeEventListener('resize', schedule);
      win.visualViewport?.removeEventListener('scroll', schedule);
      resizeObserver?.disconnect();
    },
  };
}
