import assert from 'node:assert/strict';
import { test } from 'node:test';

import { lastWeeks, mergeDays, monthsBetween } from '../src/github.js';

test('monthsBetween は、満の月数を返す', () => {
  const from = new Date('2018-06-27T00:00:00Z');

  assert.equal(monthsBetween(from, new Date('2018-06-27T00:00:00Z')), 0);
  assert.equal(monthsBetween(from, new Date('2018-07-26T00:00:00Z')), 0);
  assert.equal(monthsBetween(from, new Date('2018-07-27T00:00:00Z')), 1);
  assert.equal(monthsBetween(from, new Date('2026-11-28T00:00:00Z')), 101);
});

test('mergeDays は、同じ日を1つにまとめ、今日より先の日を除いて、古い順に並べる', () => {
  const days = [
    { date: '2026-01-02', weekday: 5, count: 3 },
    { date: '2025-12-31', weekday: 3, count: 1 },
    { date: '2026-01-01', weekday: 4, count: 2 },
    { date: '2026-01-01', weekday: 4, count: 2 },
    { date: '2026-01-03', weekday: 6, count: 0 },
  ];

  assert.deepEqual(
    mergeDays(days, '2026-01-02').map((day) => day.date),
    ['2025-12-31', '2026-01-01', '2026-01-02'],
  );
});

test('lastWeeks は、今週を含めた週の分を、日曜から取り出す', () => {
  const days = Array.from({ length: 30 }, (_, index) => ({ date: `day-${index}`, weekday: (index + 2) % 7, count: index }));
  const result = lastWeeks(days, 2);

  assert.equal(result[0].weekday, 0);
  assert.equal(result.at(-1), days.at(-1));
  assert.equal(result.length, 7 + days.at(-1).weekday + 1);
  assert.deepEqual(lastWeeks([], 2), []);
});
