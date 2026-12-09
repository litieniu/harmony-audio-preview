/**
 * 书目模型与查询逻辑。
 *
 * 示例书目为本作品原创的演示文案，不对应任何真实出版物；
 * previewUrl 指向 SoundHelix 公开示例音频，仅用于验证播放器链路。
 * 接入真实书库时，把 PREVIEW_BOOKS 换成后端接口返回即可，页面层不用改。
 */

export interface Book {
  id: string;
  title: string;
  author: string;
  narrator: string;
  category: string;
  /** 封面色块颜色，离线展示用，不依赖外部图片 */
  coverColor: string;
  /** 全书总时长文案，如「共 412 集 · 约 96 小时」 */
  totalDuration: string;
  rating: number;
  previewUrl: string;
  synopsis: string;
  highlights: string;
  narrationReview: string;
  whyRecommend: string;
  listeningTips: string;
}

export const CATEGORIES: string[] = ['全部', '玄幻', '都市', '悬疑', '历史', '科幻'];

const DEMO_AUDIO_BASE = 'https://www.soundhelix.com/examples/mp3';

export const PREVIEW_BOOKS: Book[] = [
  {
    id: 'book-01',
    title: '长夜听潮',
    author: '江临舟',
    narrator: '沈听澜',
    category: '悬疑',
    coverColor: '#1F3A5F',
    totalDuration: '共 186 集 · 约 42 小时',
    rating: 9.2,
    previewUrl: `${DEMO_AUDIO_BASE}/SoundHelix-Song-1.mp3`,
    synopsis: '海港小城连续三个雨夜有人听见退潮后传来钟声，退休刑警与年轻电台主播被迫合作，顺着潮汐表追一段被海水冲淡的旧案。',
    highlights: '潮汐与钟声双线索推进，每集结尾留一个可验证的小钩子，不靠故弄玄虚拖时长。',
    narrationReview: '主播嗓音低沉克制，雨声和海浪的底噪压得很低，夜里戴耳机听不吵，人物切换靠语气区分，不夸张。',
    whyRecommend: '适合喜欢慢热推理、能接受前三集铺垫的人；试听前 5 分钟就能判断这种克制的叙事节奏合不合口味。',
    listeningTips: '建议睡前听，倍速 1.25× 刚好；悬疑线细节多，不建议开车时跳着听。'
  },
  {
    id: 'book-02',
    title: '山外有山',
    author: '顾青崖',
    narrator: '陆长风',
    category: '玄幻',
    coverColor: '#7A2E2E',
    totalDuration: '共 512 集 · 约 128 小时',
    rating: 9.0,
    previewUrl: `${DEMO_AUDIO_BASE}/SoundHelix-Song-2.mp3`,
    synopsis: '外门杂役少年靠一本残缺的听山诀辨识灵气走向，在宗门大比与山外来客之间，一步步走出属于自己的修行路。',
    highlights: '升级节奏稳，战斗场面写的是方位与时机，不是单纯堆数值；配角各有立场，不脸谱化。',
    narrationReview: '主播中气足，打斗段落语速自然加快又不糊字；女声角色由同一主播压嗓区分，能听清但不出戏。',
    whyRecommend: '长篇玄幻最怕中段注水，这本试听段落信息密度高，5 分钟能听出文笔和演播是否撑得起长线。',
    listeningTips: '通勤听最合适，1.5× 也不丢细节；章节长，建议开睡眠定时防睡着后跳集。'
  },
  {
    id: 'book-03',
    title: '人间烟火小馆',
    author: '苏晚晴',
    narrator: '唐小满',
    category: '都市',
    coverColor: '#B7791F',
    totalDuration: '共 240 集 · 约 55 小时',
    rating: 8.8,
    previewUrl: `${DEMO_AUDIO_BASE}/SoundHelix-Song-3.mp3`,
    synopsis: '老城区一家只开夜里四小时的小馆，店主听客人讲心事，也用一碗热汤把散掉的人重新聚到一张桌子边。',
    highlights: '单元剧结构，每集一个客人、一个心结，治愈但不说教，笑点来自生活细节。',
    narrationReview: '主播声音亲切，市井对话有烟火气，情绪段落收得住，不煽情过头。',
    whyRecommend: '下班路上听最解压，试听一集的完整单元就能决定要不要追，不用担心长线弃坑。',
    listeningTips: '适合碎片时间，单集听完即停；吃饭时听容易饿，慎选深夜时段。'
  },
  {
    id: 'book-04',
    title: '大漠孤烟',
    author: '韩铁衣',
    narrator: '赵朔',
    category: '历史',
    coverColor: '#5B4A2F',
    totalDuration: '共 320 集 · 约 80 小时',
    rating: 9.1,
    previewUrl: `${DEMO_AUDIO_BASE}/SoundHelix-Song-4.mp3`,
    synopsis: '边关驿卒在烽火与商队之间传递军情，也传递两代人没说出口的家书，历史的洪流落在小人物肩上。',
    highlights: '考据扎实，驿站、烽燧、商路细节可信；战争场面克制，重点在抉择不在血腥。',
    narrationReview: '主播声线厚重，古地名和官职读得准，停顿有分量，适合静下心来听。',
    whyRecommend: '历史类最怕枯燥或戏说，这本试听段落能同时验证史实密度和叙事温度。',
    listeningTips: '建议整段时间听，1.0× 原速最有味道；人名地名多，跳听容易跟丢。'
  },
  {
    id: 'book-05',
    title: '星尘回收站',
    author: '林小满',
    narrator: '陈星野',
    category: '科幻',
    coverColor: '#2E5E4E',
    totalDuration: '共 198 集 · 约 46 小时',
    rating: 8.9,
    previewUrl: `${DEMO_AUDIO_BASE}/SoundHelix-Song-5.mp3`,
    synopsis: '近地轨道回收站的年轻技师从废弃卫星里捡到一段不该存在的语音记录，顺着信号追向三十年前的深空任务。',
    highlights: '硬科幻设定落地，轨道力学和通信延迟都算进剧情，悬念来自物理约束而非反转硬凑。',
    narrationReview: '主播语速偏快但吐字清，术语不打磕；信号杂音的音效点到为止，不抢人声。',
    whyRecommend: '科幻听众试听 5 分钟就能判断设定是真硬还是贴标签，决策成本很低。',
    listeningTips: '戴耳机听音效层次更好；倍速别超过 1.25×，术语密度高。'
  },
  {
    id: 'book-06',
    title: '雾桥',
    author: '江临舟',
    narrator: '沈听澜',
    category: '悬疑',
    coverColor: '#374151',
    totalDuration: '共 154 集 · 约 36 小时',
    rating: 8.7,
    previewUrl: `${DEMO_AUDIO_BASE}/SoundHelix-Song-6.mp3`,
    synopsis: '跨江大桥大雾封桥之夜，七个被困桥上的人发现彼此的过去被同一场事故串在一起，天亮之前必须说出真相。',
    highlights: '封闭空间群像，每个人视角拼出一块真相，结构精巧，重听有新发现。',
    narrationReview: '同一主播分饰多角靠节奏和口头禅区分，试听段落正好能检验这一点是否成立。',
    whyRecommend: '喜欢本格推理和群像戏的听众值得一试，短篇幅也适合先听完一本再决定追长篇。',
    listeningTips: '建议连听，别隔太久，人物关系需要记忆；睡前听记得开定时。'
  },
  {
    id: 'book-07',
    title: '云端茶馆',
    author: '苏晚晴',
    narrator: '唐小满',
    category: '都市',
    coverColor: '#6D4C7D',
    totalDuration: '共 276 集 · 约 63 小时',
    rating: 8.6,
    previewUrl: `${DEMO_AUDIO_BASE}/SoundHelix-Song-7.mp3`,
    synopsis: '写字楼顶层的共享茶馆成了各行各业的树洞，产品经理、护士、外卖骑手在茶香里交换人生下半场。',
    highlights: '职场与生活观察细腻，不贩卖焦虑，冲突解决靠沟通不靠金手指。',
    narrationReview: '主播亲和力强，对话像朋友聊天，笑点 timing 准，不尬。',
    whyRecommend: '都市治愈系里少有的不悬浮，试听能快速判断这种日常叙事会不会觉得平淡。',
    listeningTips: '午休、通勤碎片时间友好，1.25× 到 1.5× 都舒服。'
  },
  {
    id: 'book-08',
    title: '剑归何处',
    author: '顾青崖',
    narrator: '陆长风',
    category: '玄幻',
    coverColor: '#334155',
    totalDuration: '共 428 集 · 约 104 小时',
    rating: 9.3,
    previewUrl: `${DEMO_AUDIO_BASE}/SoundHelix-Song-8.mp3`,
    synopsis: '退隐剑客重出江湖不是为了争天下第一，而是把散落各派的旧剑一一送回原主后人手里，了结师门旧账。',
    highlights: '江湖气重于修仙气，每把剑一段往事，单元与长线交织，中段不疲软。',
    narrationReview: '主播侠气足，招式描写不拖沓，抒情段落收放有度，是试听里最抓耳的一本。',
    whyRecommend: '玄幻武侠双修的听众闭眼试，5 分钟的开场白就能定调全书气质。',
    listeningTips: '适合整段沉浸听，原速或 1.25×；打斗密集时别开太快。'
  }
];

/** 按分类与关键词筛选书目；category 为「全部」时不做分类过滤。 */
export function filterBooks(category: string, keyword: string): Book[] {
  const kw = keyword.trim().toLowerCase();
  return PREVIEW_BOOKS.filter((book: Book) => {
    const categoryOk = category === '全部' || book.category === category;
    if (!categoryOk) {
      return false;
    }
    if (kw.length === 0) {
      return true;
    }
    return book.title.toLowerCase().includes(kw)
      || book.author.toLowerCase().includes(kw)
      || book.narrator.toLowerCase().includes(kw);
  });
}

export function findBookById(id: string): Book | undefined {
  return PREVIEW_BOOKS.find((book: Book) => book.id === id);
}

/** 毫秒转 mm:ss，供播放器进度显示。 */
export function formatTime(ms: number): string {
  if (!isFinite(ms) || ms < 0) {
    return '00:00';
  }
  const totalSeconds = Math.floor(ms / 1000);
  const minutes = Math.floor(totalSeconds / 60);
  const seconds = totalSeconds % 60;
  const mm = minutes < 10 ? `0${minutes}` : `${minutes}`;
  const ss = seconds < 10 ? `0${seconds}` : `${seconds}`;
  return `${mm}:${ss}`;
}
