import { readFileSync } from 'node:fs';
import { CARDS_BY_ID, SUITS, SPREADS } from './tarot-data.mjs';
import { enrichDraw, resolveSpread } from './tarot.mjs';

// ══════════════════════════════════════════════════════════
// 解读生成：按统一契约组织单牌与多牌输出
//   ① 一句话总览  ② 逐维度解读  ③ 牌间关系
//   ④ 结论与建议  ⑤ 行动项 + 时间窗；输出不带小标题和固定免责声明
// ══════════════════════════════════════════════════════════

const ELEMENT_CN = { 火: '火', 水: '水', 风: '风', 土: '土' };

function elementOf(cardId) {
  const c = CARDS_BY_ID.get(cardId);
  if (!c) return null;
  if (c.arcana === 'major') return '大阿卡纳';
  return SUITS[c.suit].element;
}

/** 牌间关系分析：元素分布、大牌密度、正逆比例、同花色聚集 */
export function analyzeRelations(enriched) {
  const elements = {};
  let majors = 0;
  let reversed = 0;
  const suits = {};

  for (const c of enriched) {
    const el = elementOf(c.cardId);
    elements[el] = (elements[el] ?? 0) + 1;
    const card = CARDS_BY_ID.get(c.cardId);
    if (card.arcana === 'major') majors++;
    else suits[card.suit] = (suits[card.suit] ?? 0) + 1;
    if (c.reversed) reversed++;
  }

  const total = enriched.length;
  const dominantSuit = Object.entries(suits).sort((a, b) => b[1] - a[1])[0];
  const notes = [];

  if (dominantSuit && dominantSuit[1] >= 3) {
    const s = SUITS[dominantSuit[0]];
    notes.push(`${s.name}出现 ${dominantSuit[1]} 次，牌面在「${s.theme}」上有明显侧重；需结合这些牌具体落在哪些位置判断它是否是本题主线。`);
  }

  // 元素冲突
  const fire = elements['火'] ?? 0;
  const water = elements['水'] ?? 0;
  if (fire >= 2 && water >= 2) {
    notes.push('火与水的主题同时出现，可作为行动与感受需要协调的线索；是否构成拉扯，要结合它们所在牌位判断。');
  }
  const air = elements['风'] ?? 0;
  const earth = elements['土'] ?? 0;
  if (air >= 2 && earth >= 2) {
    notes.push('风与土的主题同时出现，可作为思考与落实需要衔接的线索；具体影响由相应牌位和牌义决定。');
  }

  return {
    elements, majors, reversed, suits, notes, total,
    dominantSuit: dominantSuit?.[0] ?? null,
    dominantCount: dominantSuit?.[1] ?? 0,
  };
}

// ── ① 一句话总览 ────────────────────────────────────────
function overview(enriched, needCard, question) {
  const first = enriched[0];
  const firstCard = CARDS_BY_ID.get(first.cardId);
  const domain = question || needCard?.domain || '这件事';

  if (enriched.length === 1) {
    const subject = question || domain;
    return `围绕「${subject}」，${first.name}${first.reversed ? '逆位' : '正位'}把重点放在「${firstCard.prototype}」；本次先从这个主题理解问题，不据此断定具体事件。`;
  }

  const last = enriched[enriched.length - 1];
  const lastCard = CARDS_BY_ID.get(last.cardId);
  return `围绕「${domain}」，牌阵从「${first.positionLabel}」的「${firstCard.prototype}」展开，到「${last.positionLabel}」的「${lastCard.prototype}」收束；整体判断以这两端与中间牌位的联系为准。`;
}

// ── ② 逐维度解读 ────────────────────────────────────────
// 关键：同一张牌放在「优势位」和放在「阻碍位」，解读必须不同。
// 只按正逆位套模板会说出「权杖十是你的资源，可以放心用」这种胡话。
const ROLE = {
  资源: ['focus', 'strength', 'chance', 'advice'],
  阻碍: ['block', 'obstacle', 'resist', 'challenge', 'hidden', 'hopes'],
};

function roleOf(positionKey) {
  if (ROLE.资源.includes(positionKey)) return '资源';
  if (ROLE.阻碍.includes(positionKey)) return '阻碍';
  return '中性';
}

function perDimension(enriched, question) {
  return enriched.map((c, i) => {
    const role = roleOf(c.position);
    const kw = c.keywords.slice(0, 3).join('、');
    const face = `这张${c.name}${c.reversed ? '逆位' : '正位'}的核心是「${kw}」。`;
    const V = i % 2; // 交替措辞，避免同一段话在牌阵里重复出现

    let body;
    if (enriched.length === 1) {
      body = `${face}在「${c.positionLabel}」位置上，结合「${question || '当前问题'}」，可先留意这个主题在现实里对应的具体安排或条件。`;
    } else if (role === '阻碍') {
      body = c.reversed
        ? `${face}作为「${c.positionLabel}」所代表的阻碍，它正在松动，或更多来自内部的预期、恐惧与未说出口的话。`
        : `${face}出现在「${c.positionLabel}」这个阻碍位置，说明有一项具体因素确实需要处理；先把它拆成可核实的小问题。`;
    } else if (role === '资源') {
      body = c.reversed
        ? `${face}这本可成为资源，但目前像是被压住了；先确认什么条件能让它重新发挥作用。`
        : `${face}它在「${c.positionLabel}」位置上可以作为可调用的资源。`;
    } else {
      const rev = [
        '逆位让这里的重点落在尚未展开、延迟或需要调整的部分，具体要看现实阻力。',
        '逆位提示这个主题可能不易直接推进，先找出当前可核实的限制。',
      ];
      const up = [
        '正位让这个主题较容易在现实行动或互动中显现，仍需结合实际反馈判断。',
        '正位显示这里有可展开的空间，可以用一个具体行动检验。',
      ];
      body = `${face}${c.reversed ? rev[V] : up[V]}`;
    }
    return enriched.length === 1 ? body : `在「${c.positionLabel}」位置，${body}`;
  }).join('\n\n');
}

// ── ③ 牌间关系 ──────────────────────────────────────────
function relations(rel, enriched, needCard, question) {
  if (enriched.length === 1) {
    return `这项提醒是否贴合「${question || needCard?.domain || '你关心的事'}」，要看现实中是否有相应的安排或条件；有对应迹象时再顺着它调整，没有时就不把象征延伸成必然事件。`;
  }
  if (!rel.notes.length) {
    const first = enriched[0];
    const last = enriched[enriched.length - 1];
    const firstCard = CARDS_BY_ID.get(first.cardId);
    const lastCard = CARDS_BY_ID.get(last.cardId);
    return `「${first.positionLabel}」的「${firstCard.prototype}」与「${last.positionLabel}」的「${lastCard.prototype}」提供了整组的两端线索；中间牌位说明它们如何衔接到原问题。`;
  }
  return rel.notes.join(' ');
}

// ── ④ 结论与建议 ────────────────────────────────────────
function advice(enriched, rel, needCard, question) {
  const out = [];
  const domain = question || needCard?.domain || '这件事';

  if (enriched.length === 1) {
    out.push(`从刚才对应到的现实事项里挑一件由你能掌握的小事，先做低风险的调整或收尾。`);
  } else {
    out.push(`先把「${domain}」中已确认的事实与仍待核实的部分分开，再从牌阵建议位挑一个你能掌控的小步骤。`);
  }

  const stuck = enriched.filter((c) => roleOf(c.position) === '阻碍' || c.reversed).map((c) => c.positionLabel);
  if (enriched.length > 1 && stuck.length) {
    out.push(`「${stuck.join('」「')}」对应的提醒值得优先核实；把它拆成一个可观察的小步骤，并根据反馈决定是否继续调整。`);
  }

  // 只有同一花色真的占了多数，才谈"议题集中"，否则是过度解读
  if (rel.dominantSuit && rel.dominantCount >= 3) {
    out.push(`牌面有 ${rel.dominantCount} 张集中在「${SUITS[rel.dominantSuit].theme}」，可优先检查这部分对你当前安排的实际影响。`);
  }

  return out.join(' ');
}

// ── ⑤ 行动项 + 时间窗 ──────────────────────────────────
function monthObservationWindow(question) {
  const match = String(question ?? '').match(/(?:(\d{4})年)?(\d{1,2}|十一|十二|一|二|三|四|五|六|七|八|九|十)月/);
  if (!match) return '以当前月份剩余的时间为观察范围，按牌阵对应的阶段或领域记录实际变化；到月底再回看哪些提醒得到现实印证，并据此调整计划。';
  const chineseMonths = { 一: 1, 二: 2, 三: 3, 四: 4, 五: 5, 六: 6, 七: 7, 八: 8, 九: 9, 十: 10, 十一: 11, 十二: 12 };
  const month = Number(match[2]) || chineseMonths[match[2]];
  const today = new Date();
  const year = match[1] ? Number(match[1]) : today.getFullYear();
  const targetKey = year * 12 + month;
  const currentKey = today.getFullYear() * 12 + (today.getMonth() + 1);
  if (targetKey < currentKey) {
    return `你问的${year}年${month}月已经过去；这组牌可作为回顾线索，不把已过日期写成行动安排。接下来的决定以当前现实信息为准。`;
  }
  if (targetKey === currentKey) {
    return `以${month}月尚未过去的时间为观察范围，按牌阵对应的阶段或领域记录实际变化；已过日期只作回顾，不作行动安排。到月底再回看哪些提醒得到现实印证，并据此调整计划。`;
  }
  return `在${year}年${month}月按牌阵对应的阶段或领域观察实际变化；具体行动以届时的现实条件为准，到月底再回看哪些提醒得到印证。`;
}

function weekObservationWindow(question) {
  const text = String(question ?? '');
  if (/上周|上星期/.test(text)) return '你问的这一周已经过去；牌面只作为回顾线索，不把已过日期写成行动安排，接下来的选择以当前现实信息为准。';
  if (/下周|下一周/.test(text)) return '在你问的下一周按周初、周中、周末观察实际变化；具体行动以那一周的现实条件为准，周末再回看哪些提醒得到印证。';
  if (/本周|这周/.test(text)) return '以本周剩余的时间为观察范围，按周初、周中、周末对应位置回看节奏；已过日期只作回顾，不作行动安排。';
  return '以你所问的这一周为观察范围，按周初、周中、周末记录实际变化；到该周结束时再回看哪些提醒得到现实印证，已过日期只作回顾。';
}

function yearObservationWindow(question) {
  const text = String(question ?? '');
  const explicitYear = Number(text.match(/(\d{4})年/)?.[1]);
  const today = new Date();
  const year = explicitYear || (/明年|来年|下一年/.test(text) ? today.getFullYear() + 1 : today.getFullYear());
  if (year < today.getFullYear()) return `${year}年已经过去；季度牌只作回顾线索，不把已过时间段写成行动安排，之后的决定以当前现实信息为准。`;
  if (year === today.getFullYear()) return `以${year}年尚未过去的时间为观察范围，已结束的季度只作回顾；接下来依据现实条件安排行动，并在年末回看哪些提醒得到印证。`;
  return `在${year}年按季度观察实际变化，具体行动以届时的现实条件为准；到年末再回看哪些提醒得到印证。`;
}

function actions(enriched, rel, needCard, question) {
  if (needCard?.period === 'month' || needCard?.domain === '月运势') {
    return monthObservationWindow(question);
  }
  if (needCard?.period === 'week') return weekObservationWindow(question);
  if (needCard?.period === 'year') return yearObservationWindow(question);
  const subject = question || needCard?.domain || '这件事';
  return `接下来围绕「${subject}」观察实际反馈，再判断这项调整是否适合继续；若现实情况与牌面提醒不符，以现实信息为准。`;
}

/** 组装完整解读（template 模式：离线、确定性、零成本） */
export function renderTemplateReading({ draw, spreadId, needCard, question }) {
  const spread = resolveSpread(spreadId, needCard);
  const enriched = enrichDraw(draw, spread);
  const rel = analyzeRelations(enriched);
  const single = enriched.length === 1;

  const parts = single
    ? [
        [
          overview(enriched, needCard, question),
          perDimension(enriched, question),
          relations(rel, enriched, needCard, question),
          advice(enriched, rel, needCard, question),
          actions(enriched, rel, needCard, question),
        ].filter(Boolean).join('\n\n'),
      ]
    : [
        [
          overview(enriched, needCard, question),
          relations(rel, enriched, needCard, question),
        ].filter(Boolean).join('\n\n'),
        [
          perDimension(enriched, question),
          advice(enriched, rel, needCard, question),
          actions(enriched, rel, needCard, question),
        ].filter(Boolean).join('\n\n'),
      ];

  return { parts, content: parts.join('\n\n'), enriched, relations: rel };
}

/** 微信结果只保留自然段正文；兼容清理模型偶尔输出的标题与旧版免责声明。 */
export function normalizeReadingOutput(value) {
  const titleLine = /^\s*(?:#{1,6}\s*)?(?:🔮\s*)?(?:\*\*)?(?:你的塔罗解读|塔罗解读(?:结果)?|解读结果|牌已经为你抽好了.*|完整解读[:：]?)(?:\*\*)?.*$/i;
  const sectionPrefix = /^\s*(?:#{1,6}\s*)?(?:\*\*)?(?:第[一二三四五1-5]部分[：:]\s*)?(?:[一二三四五1-5][、.．]\s*)?(?:总体印象|逐张解读|牌与牌之间|结论与建议|接下来)(?:\*\*)?\s*[:：-]?\s*/;
  const boilerplate = /以上内容基于塔罗象征体系[^。\n]*(?:。|$)(?:如果你的困扰已影响到睡眠、进食或日常功能，请寻求专业心理帮助。?)?/g;
  const lines = String(value ?? '').split(/\r?\n/)
    .filter((line) => !titleLine.test(line))
    .map((line) => line.replace(sectionPrefix, ''));
  return lines.join('\n')
    .replace(boilerplate, '')
    .replace(/^\s*(?:完整解读|解读结果)[:：]?\s*$/gim, '')
    .replace(/^\s*[_*]+\s*$/gm, '')
    .replace(/\n{3,}/g, '\n\n')
    .trim();
}

/** 把 LLM 输出的两段式解读按分隔行拆成两条消息；没有分隔行时整段作为一条。 */
export function splitReadingParts(content) {
  const lines = String(content ?? '').split(/\r?\n/);
  const idx = lines.findIndex((line) => line.trim() === '===PART2===');
  if (idx === -1) return [String(content).trim()].filter(Boolean);
  const first = lines.slice(0, idx).join('\n').trim();
  const second = lines.slice(idx + 1).join('\n').trim();
  return [first, second].filter(Boolean);
}

// ── LLM 模式（可选）─────────────────────────────────────
export function buildPrompt({ draw, spreadId, needCard, question }) {
  const spread = resolveSpread(spreadId, needCard);
  const enriched = enrichDraw(draw, spread);
  const multi = enriched.length >= 2;
  const loveTime = spreadId === 'love-time' || needCard?.domain === '桃花';
  const cards = enriched.map((c) => {
    const card = CARDS_BY_ID.get(c.cardId);
    return `${c.positionLabel}: ${c.name} / ${card.nameEn}（${c.reversed ? '逆位' : '正位'}）关键词: ${c.keywords.join('、')}`;
  }).join('\n');

  const contract = readFileSync(new URL('../skills/tarot-reading/references/reading-contract.md', import.meta.url), 'utf8');
  const selected = [...new Set(enriched.map(c => c.cardId))].map(id => {
    if (!CARDS_BY_ID.has(id)) throw new Error('Unknown card reference');
    return readFileSync(new URL(`../skills/tarot-card-meanings/references/cards/${id}.md`, import.meta.url), 'utf8');
  }).join('\n\n');
  const structure = enriched.map(c => {
    const card = CARDS_BY_ID.get(c.cardId);
    return { position: c.positionLabel, name: c.name, arcana: card.arcana,
      element: card.suit ? SUITS[card.suit].element : null,
      court: card.arcana === 'minor' && card.rank >= 11,
      number: card.arcana === 'minor' && card.rank <= 10 ? card.rank : null };
  });
  return `你是阿布，正在解释用户真实抽出的牌。以下契约适用于所有牌阵。
${contract}
【用户问题】${question || '（未明确说明：请先确认问题，不生成解读）'}
【已知线索】${needCard?.clues?.join('、') || '无'}
【当前日期】${new Date().toLocaleDateString('zh-CN', { timeZone: 'Asia/Shanghai' })}
【真实牌面】
${cards}
【结构事实，供选择值得解释的特征，不逐项播报】
${JSON.stringify(structure)}
【仅本次牌的参考含义；按实际方向和牌位选择，不照抄】
${selected}
【本次格式】${multi ? '两条消息，中间独立一行 ===PART2===；每张一段，覆盖总览牌在内的所有位置。' : '一条消息，五个自然段，解释实际出现的一张牌。'}
${loveTime ? '本题是新的感情机会；人物特征只能在有条件的机会解释中出现，不假定已有具体对象。' : ''}
字数随牌数和解释需要调整，多牌通常每张120—200字，优先保证含义到问题的连接完整。
`;
}

export async function callLLM({ prompt, model, apiKey, baseUrl }) {
  const res = await fetch(`${baseUrl}/chat/completions`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${apiKey}` },
    body: JSON.stringify({
      model,
      messages: [{ role: 'user', content: prompt }],
      temperature: 0.8,
    }),
  });
  if (!res.ok) throw new Error(`LLM ${res.status}: ${(await res.text()).slice(0, 200)}`);
  const data = await res.json();
  return data.choices?.[0]?.message?.content ?? '';
}

/** 个性化牌阵设计提示词：让 LLM 依据问题与用户指定方向生成 3–5 个牌位。 */
export function buildSpreadPrompt({ question, direction }) {
  return `你是塔罗牌阵设计师。根据用户的问题和明确指定的方向，设计一个 3–5 张的个性化牌阵。

【用户问题】${question || '（未明确说明）'}
【用户指定方向】${direction || '未指定'}

只输出一个 JSON 对象，不要输出其他文字：
{"name":"牌阵名","desc":"一句话说明","positions":[{"key":"p1","label":"位置名"},{"key":"p2","label":"位置名"}]}

要求：位置名简短、具体、彼此不重复，3–5 个位置，共同覆盖用户指定的方向。`;
}

/** 把 LLM 返回的 JSON 解析成 spread 对象；解析失败返回 null。 */
export function parseCustomSpread(text) {
  try {
    const cleaned = String(text ?? '').replace(/^```(?:json)?\s*/i, '').replace(/\s*```$/, '').trim();
    const start = cleaned.indexOf('{');
    const end = cleaned.lastIndexOf('}');
    if (start === -1 || end === -1 || end <= start) return null;
    const obj = JSON.parse(cleaned.slice(start, end + 1));
    if (!obj || !Array.isArray(obj.positions) || !obj.positions.length) return null;
    const positions = obj.positions.slice(0, 6).map((p, i) => ({
      key: String(p?.key || `c${i + 1}`),
      label: String(p?.label || `位置 ${i + 1}`).trim(),
    }));
    return {
      id: 'custom',
      name: String(obj.name || '自定义牌阵'),
      desc: String(obj.desc || '围绕你指定方向的个性化牌阵'),
      count: positions.length,
      positions,
    };
  } catch {
    return null;
  }
}

/** 牌阵选择提示词：把选择规则和当前注册牌阵目录一起交给 LLM。 */
export function buildSpreadSelectionPrompt({ question, clues = [] }) {
  const rules = readFileSync(
    new URL('../skills/tarot-spread-selection/SKILL.md', import.meta.url),
    'utf8',
  );
  const catalog = SPREADS.map((s) => ({
    id: s.id,
    name: s.name,
    desc: s.desc,
    positions: s.positions.map((p) => p.label),
  }));
  return `${rules}

【当前日期】${new Date().toLocaleDateString('zh-CN', { timeZone: 'Asia/Shanghai' })}
【用户问题】${question || '（未明确说明：停止，不生成牌阵）'}
【已知线索】${clues?.length ? clues.join('、') : '无'}
【已注册牌阵目录】
${JSON.stringify(catalog)}

只输出一个 JSON 对象，不要输出其他文字。`;
}

/** 把 LLM 返回的牌阵选择解析成可执行结果；解析失败返回 null。 */
export function parseSpreadSelection(text) {
  try {
    const cleaned = String(text ?? '').replace(/^```(?:json)?\s*/i, '').replace(/\s*```$/, '').trim();
    const start = cleaned.indexOf('{');
    const end = cleaned.lastIndexOf('}');
    if (start === -1 || end === -1 || end <= start) return null;
    const obj = JSON.parse(cleaned.slice(start, end + 1));
    if (!obj || typeof obj !== 'object') return null;

    if (obj.type === 'existing' && typeof obj.spreadId === 'string' && obj.spreadId) {
      return { type: 'existing', spreadId: obj.spreadId };
    }

    if (obj.type === 'custom' && Array.isArray(obj.positions) && obj.positions.length) {
      const positions = obj.positions.slice(0, 6).map((p, i) => ({
        key: String(p?.key || `c${i + 1}`),
        label: String(p?.label || `位置 ${i + 1}`).trim(),
      }));
      return {
        type: 'custom',
        id: 'custom',
        name: String(obj.name || '自定义牌阵'),
        desc: String(obj.desc || '围绕你的问题的个性化牌阵'),
        count: positions.length,
        positions,
        creditCost: 1,
        premium: false,
      };
    }

    return null;
  } catch {
    return null;
  }
}
