import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { buildPrompt } from '../src/reading.mjs';
import { SPREADS, CARDS } from '../src/tarot-data.mjs';

assert.equal(CARDS.length, 78);
for (const card of CARDS) {
  const reference = readFileSync(new URL(`../skills/tarot-card-meanings/references/cards/${card.id}.md`, import.meta.url), 'utf8');
  const prompt = buildPrompt({ draw: [{ cardId: card.id, reversed: false }], spreadId: 'single', question: '今日有哪些值得关注的变化？', needCard: {} });
  assert.ok(prompt.includes(reference), `Missing selected reference: ${card.id}`);
}

for (const spread of SPREADS) {
  const draw = spread.positions.map((_, i) => ({ cardId: i === 0 ? 'major-20' : 'cups-13', reversed: i % 2 === 1 }));
  const prompt = buildPrompt({ draw, spreadId: spread.id, question: '这个月有哪些值得关注的变化？', needCard: {} });
  assert.ok(prompt.includes('相关意象或核心母题'));
  const selected = readFileSync(new URL('../skills/tarot-card-meanings/references/cards/major-20.md', import.meta.url), 'utf8');
  assert.ok(prompt.includes(selected));
  assert.ok(!prompt.includes('cardId：major-15'));
  assert.ok(!prompt.includes('900 字以内'));
  for (const position of spread.positions) assert.ok(prompt.includes(position.label));
}
console.log('所有内置牌阵均读取同一契约，并携带对应牌义与牌位。');
