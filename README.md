# 龙吟听书 · 有声试听

一款为有声小说听众做的 HarmonyOS 试听小应用：在决定追一本书之前，先用 5 分钟试听判断演播风格、语速和录制质量是否合口味，再决定要不要继续听下去。

> 本仓库包含两部分：`entry/` 是 HarmonyOS（ArkTS + ArkUI）工程源码；`preview/` 是零依赖的 Web 预览版，逻辑与 HarmonyOS 版一致，在浏览器里打开就能实际点、实际播，用于快速验收核心功能。试听演示音源使用 SoundHelix 公开示例音频，仅用于演示播放器功能，不代表任何有声书的真实内容。

## 作品用途与目标用户

- **用途**：有声书试听决策。列表浏览、分类筛选、详情查看、试听播放（播放/暂停、进度拖动、倍速、快进快退、睡眠定时）、收藏与最近播放。
- **目标用户**：通勤、睡前听有声小说的用户，以及在多个平台之间挑书、挑主播的听众。
- **核心价值**：把“盲选一本书听几集才发现不合口味”的成本，压缩到一次 5 分钟试听。

## 核心功能

1. **书目列表**：封面色块、书名、作者、主播、分类、总时长、评分，一屏扫完。
2. **分类筛选与搜索**：按玄幻、都市、悬疑、历史、科幻筛选，支持按书名/主播搜索。
3. **试听播放器**：播放/暂停、进度条拖动、已播/总时长、快退 15 秒、快进 15 秒、倍速切换（1.0× / 1.25× / 1.5× / 2.0×）。
4. **睡眠定时**：15 / 30 / 45 分钟后自动暂停，睡前听书常用。
5. **收藏与历史**：收藏喜欢的书，记录最近试听，数据用 AppStorage 持久化（HarmonyOS 版）/ localStorage（Web 预览版）。
6. **详情页**：剧情简介、演播点评、为什么推荐、收听建议四段式介绍，帮助做决策。

## 界面风格

白底、黑字、克制的红色点缀（品牌色），卡片式列表，底部常驻迷你播放器，点开进入全屏播放页。图标和封面用纯色块加书名首字，不依赖外部图片资源，离线也能完整展示。

## 架构

```mermaid
flowchart TB
    subgraph UI["ArkUI 页面层"]
        Index["pages/Index<br/>列表 + 筛选 + 搜索"]
        Detail["pages/Detail<br/>详情 + 四段式介绍"]
        Player["底部播放器<br/>进度 / 倍速 / 定时"]
    end
    subgraph State["状态层"]
        Store["AppStorage<br/>收藏 / 历史 / 播放状态"]
    end
    subgraph Service["服务层"]
        Audio["service/AudioService<br/>AVPlayer 封装"]
        Repo["model/Book<br/>书目数据与查询"]
    end
    Index --> Repo
    Index --> Store
    Detail --> Repo
    Player --> Audio
    Player --> Store
    Audio --> Store
```

- **页面层**只负责渲染和转发用户操作，不直接操作播放器实例。
- **AudioService** 是唯一持有 AVPlayer 的地方，对外暴露 `play(book)`、`pause()`、`seekTo(ms)`、`setSpeed(rate)` 和状态回调，页面通过回调刷新进度，避免多处持有播放器导致的的状态不一致。
- **Book 模型**把书目数据和查询逻辑（分类筛选、关键词搜索）放在一起，换真实后端接口时只改这一层，页面不用动。

## 目录结构

```text
harmony-audio-preview/
├── AppScope/app.json5                 # 应用级配置
├── build-profile.json5                # 工程构建配置
├── oh-package.json5                   # 工程依赖声明
├── hvigorfile.ts                      # 工程级构建脚本入口
├── entry/
│   ├── build-profile.json5
│   ├── oh-package.json5
│   ├── hvigorfile.ts
│   └── src/main/
│       ├── module.json5               # 模块配置与权限（网络、后台播放）
│       ├── ets/
│       │   ├── entryability/EntryAbility.ets
│       │   ├── pages/Index.ets        # 列表页
│       │   ├── pages/Detail.ets       # 详情页
│       │   ├── components/BookCard.ets
│       │   ├── model/Book.ets         # 数据模型与示例书目
│       │   └── service/AudioService.ets
│       └── resources/base/
│           ├── profile/main_pages.json
│           └── element/{string,color}.json
└── preview/
    └── index.html                     # Web 预览版（零依赖，可直接运行）
```

## 如何运行

### Web 预览版（推荐先验收这个）

```bash
cd preview
python3 -m http.server 8000
# 浏览器打开 http://127.0.0.1:8000
```

也可以直接双击打开 `preview/index.html`。列表、筛选、搜索、播放、倍速、睡眠定时、收藏都可以实际操作，演示音频走 SoundHelix 公开示例源，需要联网加载音频流。

### HarmonyOS 版

1. 用 DevEco Studio 打开本仓库根目录。
2. 等待 ohpm 依赖同步完成。
3. 选择 `entry` 模块，连接真机或启动模拟器后运行。
4. 命令行构建（在云端 IDE / DevSpace 中）：
   ```bash
   ohpm install
   hvigorw assembleHap --mode module -p module=entry -p product=default -p buildMode=debug --no-daemon
   ```
   产物为 `entry/build/default/outputs/default/entry-default-unsigned.hap`（debug 未签名包，正式上架需配置签名）。

## 数据说明

仓库里的 8 本示例书目（书名、简介、点评）均为本作品原创的演示文案，不对应任何真实出版物；每本书的试听地址指向 SoundHelix 的公开示例 MP3，仅用于验证播放器链路。接入真实书库时，把 `model/Book.ets` 里的 `PREVIEW_BOOKS` 换成后端接口返回即可，页面和播放器代码不用改。

## 作者

litieniu（龙吟有声）。本作品为个人原创，未使用任何第三方有声书音频或封面素材。

## 许可证

MIT，见 [LICENSE](LICENSE)。
