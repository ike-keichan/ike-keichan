import assert from 'node:assert/strict';
import { test } from 'node:test';

import { monthsBetween } from '../src/github.js';

test('monthsBetween は、満の月数を返す', () => {
  const from = new Date('2018-06-27T00:00:00Z');

  assert.equal(monthsBetween(from, new Date('2018-06-27T00:00:00Z')), 0);
  assert.equal(monthsBetween(from, new Date('2018-07-26T00:00:00Z')), 0);
  assert.equal(monthsBetween(from, new Date('2018-07-27T00:00:00Z')), 1);
  assert.equal(monthsBetween(from, new Date('2026-11-28T00:00:00Z')), 101);
});
