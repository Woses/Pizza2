import test from 'node:test';
import assert from 'node:assert/strict';
import {validateOffer, validateOffers, encodeBackup, decodeBackup, importPlan, replaceExamples, ratingSummary, formatRating, rank} from '../core.mjs';

const baseOffer = {
  id: crypto.randomUUID(),
  variety: 'Margherita',
  shop: 'Beispiel Pizzeria Eins',
  size: {shape: 'round', widthCM: 28, heightCM: 0},
  priceCents: 850,
  isExample: false
};
const make = overrides => validateOffer({...baseOffer, id: crypto.randomUUID(), ...overrides});
const ratingError = /Bitte vergib 1 bis 5 Sterne oder keine Bewertung\./;

test('validateOffer accepts ratings 1..5, missing and null, and always returns rating', () => {
  for (const rating of [1, 2, 3, 4, 5]) assert.equal(validateOffer({...baseOffer, rating}).rating, rating);
  assert.equal(validateOffer(baseOffer).rating, null);
  assert.equal(validateOffer({...baseOffer, rating: null}).rating, null);
  assert.equal(validateOffer({...baseOffer, rating: undefined}).rating, null);
  assert.ok(Object.hasOwn(validateOffer(baseOffer), 'rating'));
});

test('validateOffer rejects invalid ratings with a German message', () => {
  for (const rating of [0, 6, -1, 4.5, '4', true, false, NaN, Infinity, {}, []]) {
    assert.throws(() => validateOffer({...baseOffer, rating}), ratingError, `rating ${String(rating)}`);
  }
});

test('encodeBackup/decodeBackup round-trip ratings and null', () => {
  const offers = [make({rating: 4}), make({rating: null}), make({})];
  const restored = decodeBackup(encodeBackup(offers));
  assert.deepEqual(restored, offers);
  assert.deepEqual(restored.map(o => o.rating), [4, null, null]);
});

test('old backups without rating remain readable and mean unrated', () => {
  const legacy = {...baseOffer};
  delete legacy.rating;
  assert.deepEqual(decodeBackup(JSON.stringify([legacy]))[0].rating, null);
  const backup = {format: 'Pizza2', version: 1, createdAt: '2026-01-01T00:00:00.000Z', offers: [legacy]};
  assert.equal(decodeBackup(JSON.stringify(backup))[0].rating, null);
});

test('importPlan treats offers with different ratings as distinct content', () => {
  const ratedFour = make({rating: 4});
  const ratedFive = validateOffer({...ratedFour, id: crypto.randomUUID(), rating: 5});
  const plan = importPlan([ratedFour], [ratedFive]);
  assert.equal(plan.unchanged, 0);
  assert.deepEqual(plan.additions, [ratedFive]);
  const sameID = importPlan([ratedFour], [{...ratedFour, rating: 5}]);
  assert.equal(sameID.conflicts, 1);
  const clone = validateOffer({...ratedFour, id: crypto.randomUUID()});
  assert.equal(importPlan([ratedFour], [clone]).unchanged, 1);
});

test('replaceExamples preserves user rating and favorite for matching shop/variety/size', () => {
  const old = make({isExample: true, rating: 5, isFavorite: true});
  const fresh = make({isExample: true, id: old.id, rating: null});
  const refreshed = replaceExamples([old], [fresh]);
  assert.equal(refreshed.length, 1);
  assert.equal(refreshed[0].rating, 5);
  assert.equal(refreshed[0].isFavorite, true);
  assert.equal(refreshed[0].isExample, true);
});

test('ratingSummary computes unweighted arithmetic mean over rated offers', () => {
  const ten = Array.from({length: 10}, () => make({rating: 4}));
  const five = Array.from({length: 5}, () => make({rating: 5}));
  const summary = ratingSummary([...ten, ...five]);
  assert.equal(summary.count, 15);
  assert.ok(Math.abs(summary.average - 65 / 15) < 1e-12);
  assert.equal(formatRating(summary.average), '4,3');
  const even = ratingSummary([...Array.from({length: 5}, () => make({rating: 5})), ...Array.from({length: 5}, () => make({rating: 4}))]);
  assert.equal(even.count, 10);
  assert.equal(even.average, 4.5);
  assert.equal(formatRating(even.average), '4,5');
});

test('ratingSummary ignores unrated offers and handles empty input', () => {
  const result = ratingSummary([make({rating: 3}), make({rating: null}), make({})]);
  assert.equal(result.count, 1);
  assert.equal(result.average, 3);
  assert.deepEqual(ratingSummary([]), {average: null, count: 0});
  assert.deepEqual(ratingSummary([make({rating: null})]), {average: null, count: 0});
  assert.equal(formatRating(null), null);
});

test('ratingSummary filters by shop case-insensitively', () => {
  const a = make({shop: 'Pizzeria Bella', rating: 5});
  const a2 = make({shop: 'pizzeria bella', rating: 3});
  const b = make({shop: 'Pizzeria Roma', rating: 2});
  const filtered = ratingSummary([a, a2, b], 'PIZZERIA BELLA');
  assert.equal(filtered.count, 2);
  assert.equal(filtered.average, 4);
  assert.deepEqual(ratingSummary([a, a2, b], 'Unbekannt'), {average: null, count: 0});
});

test('rank keeps default behavior and supports optional minimumRating filter', () => {
  const low = make({variety: 'Salami', priceCents: 700, rating: 2});
  const high = make({variety: 'Salami', priceCents: 900, rating: 5});
  const unrated = make({variety: 'Salami', priceCents: 600, rating: null});
  assert.deepEqual(rank([low, high, unrated]).map(o => o.id), [unrated.id, low.id, high.id]);
  const filtered = rank([low, high, unrated], {minimumRating: 4});
  assert.deepEqual(filtered.map(o => o.id), [high.id]);
  assert.equal(rank([low, high, unrated], {minimumRating: null}).length, 3);
  assert.deepEqual(rank([low, high, unrated], {minimumRating: 1}).map(o => o.id), [low.id, high.id]);
});

test('formatRating always uses one decimal and German comma', () => {
  assert.equal(formatRating(4.333333333333333), '4,3');
  assert.equal(formatRating(4), '4,0');
  assert.equal(formatRating(4.5), '4,5');
  assert.equal(formatRating(1.25), '1,3');
  assert.equal(formatRating(undefined), null);
});
