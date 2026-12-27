// Vertragstests für das Bewertungssystem (CONTRACT.md) gegen web/core.mjs.
// Diese Datei ist unabhängig von den Implementierungsbranches geschrieben und
// soll nach dem Merge mit feature/ratings-web-core grün laufen.
import test from 'node:test';
import assert from 'node:assert/strict';
import {
  validateOffer, validateOffers, encodeBackup, decodeBackup, importPlan,
  replaceExamples, ratingSummary, formatRating
} from '../core.mjs';

const base = {
  id: crypto.randomUUID(),
  variety: 'Margherita',
  shop: 'Pizzeria Vertrag',
  size: {shape: 'round', widthCM: 30, heightCM: 0},
  priceCents: 900,
  isExample: false
};
const make = overrides => validateOffer({...base, id: crypto.randomUUID(), ...overrides});
const ratingError = /Bitte vergib 1 bis 5 Sterne oder keine Bewertung\./;

test('Vertrag: validateOffer akzeptiert rating 1..5, null und fehlend und liefert rating immer', () => {
  for (const rating of [1, 2, 3, 4, 5]) {
    const offer = validateOffer({...base, rating});
    assert.equal(offer.rating, rating);
  }
  assert.equal(validateOffer(base).rating, null);
  assert.equal(validateOffer({...base, rating: null}).rating, null);
  assert.equal(validateOffer({...base, rating: undefined}).rating, null);
  assert.ok(Object.hasOwn(validateOffer(base), 'rating'), 'rating muss im Ergebnis immer enthalten sein');
  assert.deepEqual(validateOffers([{...base, rating: 4}, {...base, id: crypto.randomUUID(), rating: null}]).map(o => o.rating), [4, null]);
});

test('Vertrag: validateOffer lehnt ungültige Bewertungen mit deutscher Meldung ab', () => {
  for (const rating of [0, 6, -1, 4.5, 0.5, 5.1, '4', '5', '', true, false, NaN, Infinity, -Infinity, {}, []]) {
    assert.throws(() => validateOffer({...base, rating}), ratingError, `rating ${String(rating)}`);
  }
});

test('Vertrag: isFavorite bleibt unabhängig von rating erhalten', () => {
  const rated = validateOffer({...base, rating: 3, isFavorite: true});
  assert.equal(rated.rating, 3);
  assert.equal(rated.isFavorite, true);
  const unrated = validateOffer({...base, isFavorite: true});
  assert.equal(unrated.rating, null);
  assert.equal(unrated.isFavorite, true);
});

test('Vertrag: encodeBackup/decodeBackup Roundtrip bewahrt rating und null', () => {
  const offers = [make({rating: 1}), make({rating: 5}), make({rating: null}), make({})];
  const restored = decodeBackup(encodeBackup(offers));
  assert.deepEqual(restored, offers);
  assert.deepEqual(restored.map(o => o.rating), [1, 5, null, null]);
  assert.deepEqual(decodeBackup(JSON.stringify(offers)).map(o => o.rating), [1, 5, null, null]);
});

test('Vertrag: alte Backups ohne rating bleiben lesbar und bedeuten null', () => {
  const legacy = {...base};
  delete legacy.rating;
  assert.equal(Object.hasOwn(legacy, 'rating'), false);
  assert.equal(decodeBackup(JSON.stringify([legacy]))[0].rating, null);
  const backup = {format: 'Pizza2', version: 1, createdAt: '2026-01-01T00:00:00.000Z', offers: [legacy]};
  assert.equal(decodeBackup(JSON.stringify(backup))[0].rating, null);
});

test('Vertrag: ratingSummary 10×4★ + 5×5★ = 65/15, count 15, deutsch 4,3', () => {
  const ten = Array.from({length: 10}, () => make({rating: 4}));
  const five = Array.from({length: 5}, () => make({rating: 5}));
  const summary = ratingSummary([...ten, ...five]);
  assert.equal(summary.count, 15);
  assert.ok(Math.abs(summary.average - 65 / 15) < 1e-12, `average ${summary.average}`);
  assert.notEqual(summary.average, 4.5, 'es wird der echte Mittelwert umgesetzt');
  assert.equal(formatRating(summary.average), '4,3');
});

test('Vertrag: ratingSummary 5×5★ + 5×4★ = 4.5, deutsch 4,5', () => {
  const offers = [
    ...Array.from({length: 5}, () => make({rating: 5})),
    ...Array.from({length: 5}, () => make({rating: 4}))
  ];
  const summary = ratingSummary(offers);
  assert.equal(summary.count, 10);
  assert.equal(summary.average, 4.5);
  assert.equal(formatRating(summary.average), '4,5');
});

test('Vertrag: ratingSummary ignoriert unbewertete Angebote und leere Liste', () => {
  const summary = ratingSummary([make({rating: 3}), make({rating: null}), make({})]);
  assert.equal(summary.count, 1);
  assert.equal(summary.average, 3);
  assert.deepEqual(ratingSummary([]), {average: null, count: 0});
  assert.deepEqual(ratingSummary([make({rating: null}), make({})]), {average: null, count: 0});
});

test('Vertrag: ratingSummary filtert nach Geschäft (case-insensitiv) und unbekanntem Geschäft', () => {
  const a = make({shop: 'Pizzeria Vertrag', rating: 5});
  const a2 = make({shop: 'pizzeria vertrag', rating: 3});
  const b = make({shop: 'Andere Pizzeria', rating: 2});
  const filtered = ratingSummary([a, a2, b], 'PIZZERIA VERTRAG');
  assert.equal(filtered.count, 2);
  assert.equal(filtered.average, 4);
  assert.deepEqual(ratingSummary([a, a2, b], 'Pizzeria Unbekannt'), {average: null, count: 0});
});

test('Vertrag: importPlan/contentKey unterscheidet Angebote mit verschiedener Bewertung', () => {
  const ratedFour = make({rating: 4});
  const ratedFive = make({rating: 5});
  const fresh = importPlan([ratedFour], [ratedFive]);
  assert.equal(fresh.unchanged, 0);
  assert.deepEqual(fresh.additions, [ratedFive]);
  // gleiche Kennung, andere Bewertung → Konflikt
  const sameID = importPlan([ratedFour], [{...ratedFour, rating: 5}]);
  assert.equal(sameID.conflicts, 1);
  assert.equal(sameID.unchanged, 0);
  assert.equal(sameID.additions.length, 0);
  // gleiche Bewertung + andere Kennung → bereits vorhanden
  const clone = make({rating: 4});
  assert.equal(importPlan([ratedFour], [clone]).unchanged, 1);
  // unbewertet vs bewerteet Inhalt sind ebenfalls verschieden
  const unrated = make({rating: null});
  assert.equal(importPlan([ratedFour], [unrated]).additions.length, 1);
});

test('Vertrag: replaceExamples bewahrt Nutzerbewertung und Favorit bei gleichem shop/variety/size', () => {
  const old = make({isExample: true, rating: 5, isFavorite: true});
  const fresh = make({isExample: true, rating: null});
  const own = make({isExample: false, rating: 2});
  const refreshed = replaceExamples([old, own], [fresh]);
  assert.equal(refreshed.length, 2);
  const kept = refreshed.filter(o => o.isExample);
  assert.equal(kept.length, 1);
  assert.equal(kept[0].rating, 5);
  assert.equal(kept[0].isFavorite, true);
  const ownKept = refreshed.find(o => !o.isExample);
  assert.equal(ownKept.rating, 2);
});

test('Vertrag: formatRating nutzt deutsches Dezimalformat mit einer Nachkommastelle', () => {
  assert.equal(formatRating(4.333333333333333), '4,3');
  assert.equal(formatRating(4.5), '4,5');
  assert.equal(formatRating(4), '4,0');
  assert.equal(formatRating(1.25), '1,3');
});
