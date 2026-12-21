// 78 张塔罗牌数据（Rider-Waite-Smith 体系）
// 牌义为通用韦特体系归纳，供 demo 解读使用。

export const SUITS = {
  // slug = 牌面素材的文件名前缀，注意星币在素材里叫 Pents 而不是 Pentacles
  wands: { name: '权杖', en: 'Wands', slug: 'Wands', element: '火', theme: '行动 · 热情 · 事业 · 创造力' },
  cups: { name: '圣杯', en: 'Cups', slug: 'Cups', element: '水', theme: '情感 · 关系 · 直觉 · 疗愈' },
  swords: { name: '宝剑', en: 'Swords', slug: 'Swords', element: '风', theme: '思维 · 沟通 · 冲突 · 真相' },
  pents: { name: '星币', en: 'Pentacles', slug: 'Pents', element: '土', theme: '物质 · 工作 · 金钱 · 身体' },
};

export const RANK_LABELS = {
  1: 'Ace 王牌', 2: 'II', 3: 'III', 4: 'IV', 5: 'V', 6: 'VI', 7: 'VII',
  8: 'VIII', 9: 'IX', 10: 'X', 11: 'Page 侍从', 12: 'Knight 骑士',
  13: 'Queen 王后', 14: 'King 国王',
};

// ── 大阿卡纳 22 张 ──────────────────────────────────────
// [序号, 英文名, 中文名, 正位关键词, 逆位关键词, 核心原型]
const MAJOR = [
  [0, 'The Fool', '愚者', '新的起点,纯真,纵身一跃,无限可能', '鲁莽,逃避责任,缺乏方向,准备不足', '还没被经验污染的初心'],
  [1, 'The Magician', '魔术师', '行动力,资源整合,显化,主动出击', '操弄,空谈不动手,资源错配,自欺', '把想法变成现实的转化力'],
  [2, 'The High Priestess', '女祭司', '直觉,潜意识,静观其变,未说出口的真相', '忽视直觉,信息被隐瞒,自我怀疑', '不说破的直觉智慧'],
  [3, 'The Empress', '皇后', '丰盛,滋养,创造力,感官享受', '依赖,匮乏感,过度付出,创造力受阻', '丰饶与滋养的母性能量'],
  [4, 'The Emperor', '皇帝', '秩序,边界,责任,稳定结构', '僵化,控制欲,权威受挑战,失控', '划定边界的秩序之力'],
  [5, 'The Hierophant', '教皇', '传统,规则,系统学习,引路人', '叛逆,教条,形式主义,另辟蹊径', '传承与规矩的体系'],
  [6, 'The Lovers', '恋人', '结合,重要选择,价值观一致,深度联结', '失衡,回避选择,价值冲突,貌合神离', '选择与真正的联结'],
  [7, 'The Chariot', '战车', '意志力,前进,掌控局面,克服对立', '方向不明,内耗,强行推进,失控', '用意志驾驭矛盾'],
  [8, 'Strength', '力量', '温柔而坚定,耐心,驯服情绪,内在韧性', '自我怀疑,情绪失控,硬碰硬,气馁', '以柔克刚的内在力量'],
  [9, 'The Hermit', '隐者', '内省,独处,寻找答案,自我指引', '孤立,逃避人群,过度封闭,拒绝求助', '向内寻找答案的独行'],
  [10, 'Wheel of Fortune', '命运之轮', '转机,周期,时机成熟,不可控的变化', '停滞,时机未到,抗拒变化,循环困局', '周期与时机'],
  [11, 'Justice', '正义', '公平,因果,承担责任,理性权衡', '失衡,推卸责任,偏见,判决不公', '因果与公平的秤'],
  [12, 'The Hanged Man', '倒吊人', '换视角,主动暂停,臣服,以退为进', '拖延,无谓牺牲,白等,钻牛角尖', '换一个角度就通了'],
  [13, 'Death', '死神', '结束,蜕变,断舍离,旧阶段终结', '抗拒结束,拖延告别,停滞在过渡期', '彻底的更新换代'],
  [14, 'Temperance', '节制', '调和,耐心,中道,融合差异', '失衡,极端,急躁,过犹不及', '把不同元素调成一杯好酒'],
  [15, 'The Devil', '恶魔', '执念,束缚,诱惑,成瘾式依赖', '挣脱束缚,看清真相,解除依赖,戒断', '看不见的枷锁'],
  [16, 'The Tower', '高塔', '崩塌,真相揭开,重建,突发变动', '延迟的崩塌,勉强维系,抗拒改变', '地基被抽走的那一刻'],
  [17, 'The Star', '星星', '希望,疗愈,指引,信心恢复', '失望,信心不足,迷失方向,疗愈受阻', '黑夜里的那颗北极星'],
  [18, 'The Moon', '月亮', '幻象,不安,潜意识浮现,看不清', '迷雾散去,真相浮现,走出焦虑', '朦胧中分不清真假'],
  [19, 'The Sun', '太阳', '明朗,成功,活力,坦率', '暂时受挫,过度乐观,延迟的好消息', '阳光下的坦荡与生机'],
  [20, 'Judgement', '审判', '觉醒,召唤,清算过去,重新出发', '自我怀疑,逃避审视,迟迟不肯醒来', '回应内心的召唤'],
  [21, 'The World', '世界', '完成,整合,圆满,进入新循环', '差一步,未收尾,圆满受阻', '一个周期的完满落幕'],
];

// ── 小阿卡纳：花色 × 数字/宫廷 ─────────────────────────
const MINOR = {
  wands: {
    1: ['灵感迸发,新机会,行动的火种', '起步受阻,动力不足,空有想法'],
    2: ['规划,观望,评估不同路径', '犹豫不决,格局受限,只敢想不敢动'],
    3: ['拓展,等待回报,初步成果', '延误,合作不顺,短期看不到结果'],
    4: ['稳定,庆祝,归属感,阶段成果', '根基不稳,过渡期,庆祝被推迟'],
    5: ['竞争,摩擦,各持己见', '内耗,回避冲突,竞争转向内斗'],
    6: ['获得认可,胜利,阶段性肯定', '期待落空,被低估,名不副实'],
    7: ['坚守立场,抗压,捍卫成果', '疲于应付,放弃抵抗,压力过载'],
    8: ['迅速进展,消息传来,节奏加快', '拖延,节奏错乱,忙而无效'],
    9: ['戒备,坚持到最后,留有余力', '疲惫,疑心过重,身心透支'],
    10: ['重担,责任超载,什么都扛', '放下,学会分担,该卸下了'],
    11: ['热情尝试,新消息,好奇心', '三分钟热度,消息不实,眼高手低'],
    12: ['冲锋,行动力,说干就干', '鲁莽,急躁,冲动坏事'],
    13: ['自信,感染力,大方展现', '强势,自我中心,压过别人'],
    14: ['领导,愿景,掌舵', '独断,好大喜功,听不进意见'],
  },
  cups: {
    1: ['情感萌芽,新关系,心门打开', '情感受阻,封闭,不敢开始'],
    2: ['双向联结,结合,彼此看见', '失衡,误解,一方投入更多'],
    3: ['友谊,庆祝,共享快乐', '圈子出问题,过度社交,塑料情谊'],
    4: ['倦怠,视而不见,提不起劲', '重燃兴趣,走出停滞,愿意再看一眼'],
    5: ['失落,遗憾,只盯着打翻的杯子', '接受现实,疗愈开始,回头看见还有的'],
    6: ['怀旧,纯真,旧人旧事', '沉溺过去,走不出来,滤镜太厚'],
    7: ['选择太多,幻想,什么都想要', '看清现实,做决定,分清想要和需要'],
    8: ['离开,追寻更深的意义,转身', '犹豫,原地徘徊,想走又不敢走'],
    9: ['满足,如愿,值得的享受', '表面满足,欲求不满,快乐打折'],
    10: ['圆满,家庭和谐,情感归宿', '关系裂痕,理想落差,团圆是表象'],
    11: ['感性,直觉消息,天真浪漫', '情绪化,不切实际,想太多'],
    12: ['追求,浪漫,献殷勤', '忽冷忽热,空头承诺,只会说不会做'],
    13: ['共情,包容,情绪成熟的爱', '情绪淹没,界限模糊,过度共情'],
    14: ['情绪稳定,成熟的爱,能托住', '压抑情绪,情感操控,外冷内乱'],
  },
  swords: {
    1: ['清晰,真相,一刀切开的明白', '混乱,判断失误,越理越乱'],
    2: ['僵局,回避抉择,维持表面平衡', '打破僵局,被迫面对,不得不选'],
    3: ['心痛,伤害,被说破的真相', '疗愈,释怀,痛过之后开始好'],
    4: ['休息,恢复,暂停思考', '耗尽,无法喘息,休息不得'],
    5: ['冲突,争执,赢了也得不偿失', '和解,放下争执,各退一步'],
    6: ['过渡,离开困境,驶向平静', '停滞,旧问题复返,走不出去'],
    7: ['策略,隐瞒,迂回行事', '真相暴露,自欺被拆穿,遮不住了'],
    8: ['自我设限,受困,越想越窄', '松绑,找到出口,其实门没锁'],
    9: ['焦虑,夜间式担忧,想太多', '熬过去,开口求助,天亮了'],
    10: ['终结,谷底,该结束的结束了', '触底反弹,拒绝结束,拖着不收尾'],
    11: ['好奇,求知,想搞明白', '八卦,信息不实,道听途说'],
    12: ['果决,直率,快刀斩乱麻', '冲动,言语伤人,太锋利'],
    13: ['理性,独立,清醒的头脑', '冷漠,苛刻,太讲道理不讲感受'],
    14: ['逻辑,权威判断,客观决策', '滥用理性,武断,只用脑不用心'],
  },
  pents: {
    1: ['务实的机会,资源到位,可落地', '机会流失,投入无回报,时机不对'],
    2: ['平衡,多线并进,灵活调度', '顾此失彼,超载,哪头都没顾好'],
    3: ['协作,专业被认可,分工明确', '配合不佳,标准不一,各干各的'],
    4: ['守成,掌控资源,稳稳握住', '过度保守,失控支出,握太紧'],
    5: ['匮乏,被排除在外,资源紧张', '转机,得到支援,情况好转'],
    6: ['给予与接受,资源流动,慷慨', '不对等,附带条件,给得不甘心'],
    7: ['耐心投入,评估成果,长期主义', '急于求成,白费力气,方向错了'],
    8: ['精进,重复打磨,靠手艺吃饭', '敷衍,完美主义,卡在细节'],
    9: ['自足,享受成果,独立从容', '依赖,挥霍,坐吃山空'],
    10: ['长期稳固,家族资源,可传承', '短期思维,根基动摇,只顾眼前'],
    11: ['学习,新技能,脚踏实地开始', '拖延,三心二意,学了就忘'],
    12: ['稳扎稳打,可靠,按部就班', '停滞,过于保守,不敢变'],
    13: ['务实,照顾他人,把日子过好', '忽视自我,过度操心,累自己'],
    14: ['富足,稳健经营,物质安全感', '固执,物质至上,只剩钱'],
  },
};

// ── 组装 78 张牌 ────────────────────────────────────────
export const CARDS = (() => {
  const out = [];
  for (const [n, en, zh, up, rev, proto] of MAJOR) {
    const num = String(n).padStart(2, '0');
    const file = n === 0 ? '00_Fool.jpg' : `${num}_${en.replace(/^The /, '').replace(/\s+/g, '_')}.jpg`;
    out.push({
      id: `major-${num}`,
      num,
      name: zh,
      nameEn: en,
      arcana: 'major',
      suit: null,
      rank: n,
      upright: up.split(','),
      reversed: rev.split(','),
      prototype: proto,
      img: file,
    });
  }
  for (const [suit, ranks] of Object.entries(MINOR)) {
    for (const [rank, [up, rev]] of Object.entries(ranks)) {
      const r = Number(rank);
      const num = String(r).padStart(2, '0');
      out.push({
        id: `${suit}-${num}`,
        num,
        name: `${SUITS[suit].name}${r <= 10 ? ['', 'Ace', '二', '三', '四', '五', '六', '七', '八', '九', '十'][r] : ['', '', '', '', '', '', '', '', '', '', '', '侍从', '骑士', '王后', '国王'][r]}`,
        nameEn: `${['', 'Ace', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine', 'Ten', 'Page', 'Knight', 'Queen', 'King'][r]} of ${SUITS[suit].en}`,
        arcana: 'minor',
        suit,
        rank: r,
        upright: up.split(','),
        reversed: rev.split(','),
        // 小阿卡纳的原型直接用它的首要关键词，避免在解读里漏出分类法原文
        prototype: up.split(',')[0],
        img: `${SUITS[suit].slug}${num}.jpg`,
      });
    }
  }
  return out;
})();

export const CARDS_BY_ID = new Map(CARDS.map((c) => [c.id, c]));

// ── 牌阵 ────────────────────────────────────────────────
// dim* 系列是「动态维度牌阵」：AI 深挖场景后按分析维度选用
export const SPREADS = [
  {
    id: 'single', name: '单张指引', desc: '一张牌看当下最需要看见的', count: 1,
    positions: [{ key: 'focus', label: '此刻的指引' }],
    creditCost: 0, premium: false,
  },
  {
    id: 'three-time', name: '三牌阵 · 时间流', desc: '过去 / 现在 / 未来', count: 3,
    positions: [
      { key: 'past', label: '过去' },
      { key: 'present', label: '现在' },
      { key: 'future', label: '未来' },
    ],
    creditCost: 0, premium: false,
  },
  {
    id: 'dim3-relation', name: '三维关系牌阵', desc: '现状 / 阻碍 / 走向', count: 3,
    positions: [
      { key: 'now', label: '现状' },
      { key: 'block', label: '阻碍' },
      { key: 'trend', label: '走向' },
    ],
    creditCost: 0, premium: false,
  },
  {
    id: 'love-time', name: '桃花·时间流', desc: '三个月内桃花机会与脱单建议', count: 4,
    positions: [
      { key: 'm1', label: '第一个月' },
      { key: 'm2', label: '第二个月' },
      { key: 'm3', label: '第三个月' },
      { key: 'advice', label: '脱单建议' },
    ],
    creditCost: 1, premium: false,
  },
  {
    id: 'dim4-relation', name: '四维关系牌阵', desc: '现状 / 对方 / 阻碍 / 走向', count: 4,
    positions: [
      { key: 'now', label: '你的现状' },
      { key: 'other', label: '对方的真实想法' },
      { key: 'block', label: '阻碍因素' },
      { key: 'trend', label: '可能走向' },
    ],
    creditCost: 1, premium: false,
  },
  {
    id: 'dim5-career', name: '五维事业牌阵', desc: '现状 / 优势 / 阻力 / 机会 / 走向', count: 5,
    positions: [
      { key: 'now', label: '现状' },
      { key: 'strength', label: '你的优势' },
      { key: 'resist', label: '阻力' },
      { key: 'chance', label: '机会' },
      { key: 'trend', label: '走向' },
    ],
    creditCost: 1, premium: false,
  },
  {
    id: 'celtic-cross', name: '凯尔特十字', desc: '十张牌的全景深度剖析', count: 10,
    positions: [
      { key: 'present', label: '现状' },
      { key: 'challenge', label: '挑战' },
      { key: 'past', label: '过去根源' },
      { key: 'future', label: '近期未来' },
      { key: 'above', label: '意识层面' },
      { key: 'below', label: '潜意识' },
      { key: 'advice', label: '建议' },
      { key: 'external', label: '外部环境' },
      { key: 'hopes', label: '希望与恐惧' },
      { key: 'outcome', label: '最终结果' },
    ],
    creditCost: 3, premium: true,
  },
  {
    id: 'horseshoe', name: '马蹄形牌阵', desc: '七张牌梳理来龙去脉', count: 7,
    positions: [
      { key: 'past', label: '过去' },
      { key: 'present', label: '现在' },
      { key: 'hidden', label: '隐藏因素' },
      { key: 'obstacle', label: '障碍' },
      { key: 'external', label: '他人态度' },
      { key: 'advice', label: '应对建议' },
      { key: 'outcome', label: '结果' },
    ],
    creditCost: 2, premium: true,
  },
  {
    id: 'month-time', name: '月运势·时间线', desc: '总览 / 上中下旬 / 好消息 / 留意 / 建议', count: 7,
    positions: [
      { key: 'overview', label: '本月总览' },
      { key: 'early', label: '上旬' },
      { key: 'middle', label: '中旬' },
      { key: 'late', label: '下旬' },
      { key: 'goodNews', label: '本月助力' },
      { key: 'caution', label: '需要留意' },
      { key: 'advice', label: '行动建议' },
    ],
    creditCost: 2, premium: true,
  },
  {
    id: 'month-domains', name: '月运势·生活领域', desc: '总览 / 四个生活领域 / 好消息 / 留意 / 建议', count: 8,
    positions: [
      { key: 'overview', label: '本月总览' },
      { key: 'love', label: '感情与关系' },
      { key: 'wealth', label: '财富与资源' },
      { key: 'career', label: '事业与学业' },
      { key: 'social', label: '人际与支持' },
      { key: 'goodNews', label: '本月助力' },
      { key: 'caution', label: '需要留意' },
      { key: 'advice', label: '行动建议' },
    ],
    creditCost: 2, premium: true,
  },
  {
    id: 'week-time', name: '周运势·时间线', desc: '总览 / 周初周中周末 / 助力 / 留意 / 建议', count: 7,
    positions: [
      { key: 'overview', label: '本周总览' },
      { key: 'early', label: '周初' },
      { key: 'middle', label: '周中' },
      { key: 'late', label: '周末' },
      { key: 'goodNews', label: '本周助力' },
      { key: 'caution', label: '需要留意' },
      { key: 'advice', label: '行动建议' },
    ],
    creditCost: 2, premium: true,
  },
  {
    id: 'week-domains', name: '周运势·生活领域', desc: '总览 / 四个生活领域 / 助力 / 留意 / 建议', count: 8,
    positions: [
      { key: 'overview', label: '本周总览' },
      { key: 'love', label: '感情与关系' },
      { key: 'wealth', label: '财富与资源' },
      { key: 'career', label: '事业与学业' },
      { key: 'social', label: '人际与支持' },
      { key: 'goodNews', label: '本周助力' },
      { key: 'caution', label: '需要留意' },
      { key: 'advice', label: '行动建议' },
    ],
    creditCost: 2, premium: true,
  },
  {
    id: 'year-time', name: '年运势·季度线', desc: '总览 / 四季度 / 助力 / 留意 / 建议', count: 8,
    positions: [
      { key: 'overview', label: '年度总览' },
      { key: 'q1', label: '第一季度' },
      { key: 'q2', label: '第二季度' },
      { key: 'q3', label: '第三季度' },
      { key: 'q4', label: '第四季度' },
      { key: 'goodNews', label: '年度助力' },
      { key: 'caution', label: '需要留意' },
      { key: 'advice', label: '行动建议' },
    ],
    creditCost: 2, premium: true,
  },
  {
    id: 'year-domains', name: '年运势·生活领域', desc: '总览 / 四个生活领域 / 助力 / 留意 / 建议', count: 8,
    positions: [
      { key: 'overview', label: '年度总览' },
      { key: 'love', label: '感情与关系' },
      { key: 'wealth', label: '财富与资源' },
      { key: 'career', label: '事业与学业' },
      { key: 'social', label: '人际与支持' },
      { key: 'goodNews', label: '年度助力' },
      { key: 'caution', label: '需要留意' },
      { key: 'advice', label: '行动建议' },
    ],
    creditCost: 2, premium: true,
  },
];

export const SPREADS_BY_ID = new Map(SPREADS.map((s) => [s.id, s]));

// AI 深挖场景后，按「分析维度」选用哪个牌阵
export const DIMENSION_SPREAD_MAP = {
  1: 'single',
  3: 'dim3-relation',
  4: 'dim4-relation',
  5: 'dim5-career',
  7: 'month-time',
  8: 'month-domains',
};

// 问题域 → 默认分析维度（AI 深挖后填槽，不自由生成）
export const DOMAIN_PRESETS = {
  桃花: { spreadId: 'love-time', dimensions: ['第一个月', '第二个月', '第三个月', '脱单建议'] },
  感情: { spreadId: 'dim4-relation', dimensions: ['你的现状', '对方的真实想法', '阻碍因素', '可能走向'] },
  事业: { spreadId: 'dim5-career', dimensions: ['现状', '你的优势', '阻力', '机会', '走向'] },
  复合: { spreadId: 'dim4-relation', dimensions: ['你的现状', '对方的真实想法', '阻碍因素', '可能走向'] },
  选择: { spreadId: 'dim3-relation', dimensions: ['选项A的本质', '选项B的本质', '如何选择'] },
  自我: { spreadId: 'dim3-relation', dimensions: ['现状', '阻碍', '走向'] },
  财运: { spreadId: 'dim5-career', dimensions: ['现状', '你的优势', '阻力', '机会', '走向'] },
  日常: { spreadId: 'single', dimensions: ['此刻的指引'] },
};
