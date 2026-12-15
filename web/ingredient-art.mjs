import {escapeHTML as esc} from './core.mjs';

let instance = 0;
// The same paths, gradients and even-odd cutouts are drawn by SwiftUI.
export function ingredientGlyphSVG(key, glyph) {
  const prefix = `ingredient-${key}-${++instance}`;
  const gradients = glyph.layers.map((l,i) => l.fill === 'none' ? '' : `<linearGradient id="${esc(prefix)}-${i}" x1="0" y1="0" x2="1" y2="1"><stop stop-color="${esc(l.fill)}"/><stop offset="1" stop-color="${esc(l.shade)}"/></linearGradient>`).join('');
  const paths = glyph.layers.map((l,i) => `<path d="${esc(l.path)}" fill="${l.fill === 'none' ? 'none' : `url(#${esc(prefix)}-${i})`}" fill-rule="evenodd" stroke="${esc(l.stroke)}" stroke-width="${l.width}" stroke-linecap="round" stroke-linejoin="round"/>`).join('');
  return `<svg viewBox="0 0 100 100" width="100%" height="100%" aria-hidden="true" focusable="false"><defs>${gradients}</defs>${paths}</svg>`;
}
