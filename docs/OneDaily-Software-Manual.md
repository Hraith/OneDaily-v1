# OneDaily（每日一事）软件说明书

> **文档版本**：v1.0  
> **适用版本**：`com.example.onedaily` v1.0.0（versionCode 1000000），目标 API `6.1.1(24)`  
> **目标读者**：开发人员、产品/测试人员、运维及后续维护者  
> **编写依据**：基于当前 `feature/new-features` 分支代码（含 `BadgeItem`、`TipService`、`AiConfig` 等新增模块）

---

## 目录

- [第一章 项目概述](#第一章-项目概述)
- [第二章 系统架构](#第二章-系统架构)
- [第三章 功能模块](#第三章-功能模块)
  - [3.1 首页与每日打卡（Index）](#31-首页与每日打卡index)
  - [3.2 新建习惯（AddHabit）](#32-新建习惯addhabit)
  - [3.3 习惯详情（HabitDetail）](#33-习惯详情habitdetail)
  - [3.4 统计（Statistics）](#34-统计statistics)
  - [3.5 设置（Settings）](#35-设置settings)
- [第四章 数据模型](#第四章-数据模型)
- [第五章 服务层](#第五章-服务层)
  - [5.1 StoreService — 持久化](#51-storeservice--持久化)
  - [5.2 NotificationService — 提醒通知](#52-notificationservice--提醒通知)
  - [5.3 TipService — AI 提示语](#53-tipservice--ai-提示语)
- [第六章 配置与基础设施](#第六章-配置与基础设施)
- [第七章 UI 设计系统](#第七章-ui-设计系统)
- [第八章 关键流程](#第八章-关键流程)
- [第九章 构建与部署](#第九章-构建与部署)
- [第十章 已知问题与风险](#第十章-已知问题与风险)
- [第十一章 路线图](#第十一章-路线图)
- [附录 A 项目文件清单](#附录-a-项目文件清单)

---

## 第一章 项目概述

### 1.1 产品定位

**OneDaily（每日一事）** 是一款基于 OpenHarmony 的轻量化每日习惯打卡应用，面向希望养成运动、阅读、早起等长期习惯的个人用户。

**核心价值主张**

| 维度 | 设计选择 |
| --- | --- |
| 决策成本 | 每天一次"打卡 / 取消打卡"二选一，无任务树 |
| 反馈激励 | 连续天数 + 累计次数双维度徽章 |
| 情感连接 | AI 生成 ≤20 字个性化鼓励，断网时回落到本地预设 |
| 心理负担 | 暖米色 + 大圆角 + 留白充足的视觉语言 |

### 1.2 应用形态

- **形态**：单 UIAbility + 多 Page（声明式路由）
- **设备目标**：仅 `phone`（Stage 模型）
- **包名 / 版本**：`com.example.onedaily` / 1.0.0
- **依赖**：零运行时三方包（`dependencies: {}`）

### 1.3 技术栈

| 类别 | 选型 |
| --- | --- |
| 操作系统 | OpenHarmony / HarmonyOS |
| UI 框架 | ArkUI（Stage 模型，声明式 UI） |
| 开发语言 | ArkTS（TypeScript 超集，强类型） |
| 构建系统 | Hvigor |
| 持久化 | `@ohos.data.preferences` |
| 通知 | `@ohos.notificationManager` |
| 网络 | `@ohos.net.http`（AI 提示语调用） |
| 日志 | `@ohos.hilog`（封装于 `utils/Logger.ets`） |
| 测试 | `@ohos/hypium`（仅模板占位） |
| 代码规范 | ESLint + TypeScript-ESLint + 安全规则集 |

---

## 第二章 系统架构

### 2.1 分层架构

```
┌────────────────────────────────────────────────────────┐
│  Pages（页面层）Index / HabitDetail / AddHabit /       │
│  Statistics / Settings                                  │
├────────────────────────────────────────────────────────┤
│  Components（组件层）HabitCard / BadgeItem /            │
│  ProgressBar / DrawerPanel                             │
├────────────────────────────────────────────────────────┤
│  Services（业务服务层）StoreService /                   │
│  NotificationService / TipService                       │
├────────────────────────────────────────────────────────┤
│  Models（数据模型）Habit / CheckIn / Badge /            │
│  HabitBadges                                           │
├────────────────────────────────────────────────────────┤
│  Utils + Config（基础设施）DateUtils / Logger /         │
│  AiConfig / TipPresets                                  │
└────────────────────────────────────────────────────────┘
```

### 2.2 模块依赖关系

```
                ┌─────────────────┐
                │   EntryAbility  │
                └────────┬────────┘
                         │ onCreate → init
                         ▼
                ┌─────────────────┐
                │  StoreService   │◄─────────┐
                └─────────────────┘          │
                         ▲                   │
            ┌────────────┼────────────┐      │
            │            │            │      │
            │            │            │      │
   ┌────────┴───┐ ┌──────┴──────┐ ┌───┴──────┴───┐
   │ pages/Index│ │pages/Habit  │ │pages/AddHabit│
   │ pages/Stats│ │Detail       │ │pages/Settings│
   └─────┬──────┘ └──────┬──────┘ └──────┬───────┘
         │               │               │
         │               │               │
         ▼               ▼               ▼
   ┌────────────┐  ┌──────────────────────────┐
   │ TipService │  │   NotificationService    │
   └─────┬──────┘  └────────────┬─────────────┘
         │                      │
         ▼                      ▼
   ┌─────────────┐        ┌──────────────────────┐
   │ AiConfig +  │        │@ohos.notification    │
   │ TipPresets  │        │Manager               │
   └─────────────┘        └──────────────────────┘

                    ▼（所有服务）
         ┌──────────────────────────┐
         │  @ohos.data.preferences  │
         │  ├─ habits               │
         │  ├─ checkins             │
         │  └─ habit_badges         │
         └──────────────────────────┘
```

### 2.3 启动流程

1. `EntryAbility.onCreate()` → `await StoreService.getInstance().init(this.context)`
2. `EntryAbility.onWindowStageCreate()` → `loadContent('pages/Index')`
3. `Index.aboutToAppear()` → 轮询 `StoreService.isInitialized()`（每 50 ms）→ 加载 habits / checkins / streaks
4. 并行调用 `TipService.getInstance().getTip(habit)` 获取每条习惯的提示语
5. 用户打卡 → `StoreService.checkIn()` → 自动 `updateHabitBadges()`

### 2.4 路由表

| 路由目标 | 源文件 | 触发场景 |
| --- | --- | --- |
| `pages/Index` | `pages/Index.ets` | 应用入口（冷启动） |
| `pages/AddHabit` | `pages/AddHabit.ets` | 首页顶栏 `+` 按钮 |
| `pages/HabitDetail` | `pages/HabitDetail.ets` | 点击习惯卡片 |
| `pages/Statistics` | `pages/Statistics.ets` | 侧边抽屉 → 统计数据 |
| `pages/Settings` | `pages/Settings.ets` | 侧边抽屉 → 设置 |

路由注册于 `resources/base/profile/main_pages.json`。

---

## 第三章 功能模块

### 3.1 首页与每日打卡（Index）

**职责**：展示所有习惯、每日打卡、显示今日进度、侧滑抽屉导航。

**页面状态**

| 字段 | 类型 | 作用 |
| --- | --- | --- |
| `habits` | `Habit[]` | 全部习惯列表 |
| `streaks` | `Map<string, number>` | 习惯 ID → 当前连续天数 |
| `checkedToday` | `Set<string>` | 今日已打卡的习惯 ID 集合 |
| `tips` | `Map<string, string>` | 习惯 ID → AI/预设提示语 |
| `isDrawerOpen` | `boolean` | 侧边抽屉可见性 |
| `isLoading` | `boolean` | 首屏 Loading 状态 |
| `showConfirmDialog` | `boolean` | 取消打卡的二次确认弹窗 |
| `refreshKey` | `number` | 触发重新加载的递增键 |

**关键交互**

- **顶部栏**：左侧汉堡按钮打开抽屉、中部标题"每日一事"、右侧 `+` 跳到新增页。
- **习惯卡片**：点击卡片体 → 跳详情；点击底部打卡按钮 → 切换打卡态；已打卡态下再次点击 → 弹窗二次确认"取消今日打卡"。
- **底部进度条**：今日 `已打卡 / 总习惯`，灰底薄荷绿填充。
- **侧边抽屉**：半屏遮罩 + 70 % 宽左滑入；含"统计数据 / 设置 / 关于"。

**生命周期**

- `aboutToAppear()` → `loadData()`
- `onPageShow()` → `refreshKey++` + `loadData()`（从详情页返回时强制刷新）

**`loadData()` 行为**

1. 轮询 `storeService.isInitialized()`，最多 ~50 ms × N 次（防御 EntryAbility 异步初始化未完成）。
2. 读取 habits、逐个计算 streak、判定 `isCheckedToday`。
3. 并发请求每个 habit 的 AI tip，失败回退到本地预设。

### 3.2 新建习惯（AddHabit）

**职责**：创建新习惯（名称、描述、图标、颜色、提醒）。

**可选项**

- **图标**：12 个 emoji（🎯 📚 🏃 💪 🧘 💤 💧 🥗 ✍️ 🎨 🎵 📝），默认 🎯
- **主题色**：6 色（`#F5A623` 暖橙、`#7ED3B2` 薄荷、`#FF6B6B` 珊瑚红、`#4A90D9` 蓝、`#9B59B6` 紫、`#1ABC9C` 青），默认暖橙
- **提醒**：开关 + 30 分钟粒度 `TextPicker`（00:00 ~ 23:30，默认 21:00）

**保存流程**

```
点击保存
  → 校验 name 非空
  → createHabit() 生成 ID 与默认值
  → 附加 description / reminderTime / enableReminder
  → StoreService.saveHabit(habit)   ← 自动 initBadgesForHabit
  → 若开启提醒，NotificationService.scheduleReminder(id, name, time)
  → router.back()
```

**UUID 生成**：`models/Habit.ets` 内自实现 v4（`Math.random`）UUID，模板 `xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx`。

### 3.3 习惯详情（HabitDetail）

**职责**：单习惯的日历视图、徽章进度、提醒管理、删除。

**页面分区（自上而下）**

1. **顶部栏**：返回箭头、习惯名、删除按钮（红色 `#FF6B6B`）
2. **信息卡**：大图标 + 习惯名 + 连续天数 + 累计次数
3. **徽章成就**：水平 `List` 渲染 6 枚徽章（`BadgeItem`，80vp 宽）
4. **打卡记录**：最近 14 天的 `Flex` 网格（已打卡 ✓，未打卡 ○）
5. **提醒设置**：开关 + 时间选择器，变更立即持久化
6. **删除确认弹窗**：居中卡片 + 取消/删除

**提醒操作语义**

- 开启提醒 → `updateReminder(true, time)` → 保存 + `scheduleReminder`
- 关闭提醒 → `updateReminder(false, time)` → 保存 + `cancelReminder`

**删除语义**

`StoreService.deleteHabit(habitId)` 级联清理：
- 从 `habits` 移除该习惯
- 从 `habit_badges` 移除该习惯的徽章条目
- **不主动清理 `checkins`**（保留历史记录，避免误删其他习惯的同 ID 打卡）

### 3.4 统计（Statistics）

**职责**：可视化本月完成率、最近 7 天趋势、各习惯本月完成数。

**计算逻辑**

| 指标 | 公式 |
| --- | --- |
| 本月完成率 | 本月 `completed=true` 总数 / (习惯数 × 当月天数) × 100%（整数四舍五入） |
| 近 7 天每日完成数 | 当日 `completed=true` 的 count |
| 各习惯本月完成数 | 该习惯本月 `completed=true` 的 count |

**UI**

- **本月完成率卡**：大字号薄荷绿百分数 + 三段式 `Divider` 进度
- **本周趋势卡**：7 根柱子，每柱高度 = `completed / total * 80vp`
- **各习惯完成情况**：列表，每行 `icon + name + 本月完成数 / 30`（上限提示）

### 3.5 设置（Settings）

**职责**：通知权限开关、关于信息。

**实现要点**

- `aboutToAppear()` 调用 `notificationService.requestPermission()` 预热并回填当前 `notificationEnabled`。
- 关于卡片：应用名 `每日一事`、版本 `1.0.0`、简短描述。

---

## 第四章 数据模型

定义于 `entry/src/main/ets/models/Habit.ets`。

### 4.1 核心接口

```ts
interface Habit {
  id: string;            // UUID v4
  name: string;          // 习惯名（必填）
  description: string;   // 描述
  icon: string;          // emoji 字符串
  color: string;         // 主题色 hex
  createdAt: number;     // Date.now()
  reminderTime: string;  // "HH:mm"，默认 "21:00"
  enableReminder: boolean;
}

interface CheckIn {
  id: string;
  habitId: string;
  date: string;          // "YYYY-MM-DD"
  completed: boolean;    // 始终为 true（取消打卡走删除路径）
  note: string;          // 预留，暂未使用
}

interface Badge {
  id: string;
  name: string;
  icon: string;
  type: 'streak' | 'count';
  threshold: number;
  unlockedAt: number;    // 0 = 未解锁，否则 Date.now()
}

interface HabitBadges {
  habitId: string;
  badges: Badge[];       // 长度恒为 6
}
```

### 4.2 默认徽章定义 `BADGE_DEFINITIONS`

| ID | 名称 | 类型 | 阈值 | 触发条件 |
| --- | --- | --- | --- | --- |
| `streak_7` | 初起步 | streak | 7 | 连续打卡 7 天 |
| `streak_30` | 小成 | streak | 30 | 连续打卡 30 天 |
| `streak_100` | 大成 | streak | 100 | 连续打卡 100 天 |
| `count_30` | 30 次 | count | 30 | 累计打卡 30 次 |
| `count_100` | 100 次 | count | 100 | 累计打卡 100 次 |
| `count_365` | 365 次 | count | 365 | 累计打卡 365 次 |

每个新习惯创建时通过 `createHabitBadges(habitId)` 深拷贝该数组并将 `unlockedAt` 初始化为 0。

### 4.3 工厂函数

| 函数 | 作用 |
| --- | --- |
| `createHabitBadges(habitId)` | 深拷贝 `BADGE_DEFINITIONS`，所有 `unlockedAt = 0` |
| `createHabit(name, icon?, color?)` | 生成 UUID、默认描述空、默认 21:00 提醒、关闭提醒 |
| `generateUUID()` | RFC-4122 v4 风格 UUID 模板 + `Math.random` |

---

## 第五章 服务层

### 5.1 StoreService — 持久化

**实现方式**：单例包装 `@ohos.data.preferences`，prefs 名 `'onedaily'`，三个 JSON 序列化键。

**存储键**

| Key | 类型 | 说明 |
| --- | --- | --- |
| `habits` | `Habit[]` | 全部习惯 |
| `checkins` | `CheckIn[]` | 全部打卡记录 |
| `habit_badges` | `HabitBadges[]` | 全部徽章状态（每习惯一条） |

**公共 API**

| 方法 | 行为 |
| --- | --- |
| `getInstance()` | 懒加载单例 |
| `isInitialized()` | `preferences` 是否已就位 |
| `init(context)` | 异步初始化（`initPromise` 缓存） |
| `getHabits()` | 读 `habits`，JSON 反序列化为 `Habit[]`，默认 `[]` |
| `saveHabit(habit)` | 按 id upsert；新习惯额外 `initBadgesForHabit(id)` |
| `deleteHabit(habitId)` | 删除 habit + 该习惯的徽章条目 |
| `getCheckIns()` | 读 `checkins`，默认 `[]` |
| `checkIn(habitId, date, completed=true)` | 按 `habitId+date` upsert；写完触发 `updateHabitBadges` |
| `getCheckInsByHabit(habitId)` | 过滤 |
| `isCheckedToday(habitId)` | 与 `DateUtils.getToday()` 比对 |
| `getStreak(habitId)` | 详见下节算法 |
| `getHabitBadges(habitId)` | 命中则返回，否则返回新创建的 6 枚 |
| `updateHabitBadges(habitId)` | 重算 streak 与累计，遍历徽章解锁 |
| `initBadgesForHabit(habitId)` | 缺失则插入 6 枚初始徽章 |

**`getStreak(habitId)` 算法**

```
1. 拉取该习惯全部 completed=true 的 CheckIn
2. 按 date 倒序
3. 从今天开始：
   - 若今日有打卡 → streak=1，cursor=昨天
   - 否则若最新打卡是昨天 → streak=1，cursor=前天
   - 否则 → streak=0，直接返回
4. 循环：cursor 当日有打卡 → streak++，cursor=前一天；否则中断
```

**并发安全**：所有写操作串行在 `await put + flush` 后才返回，原子性由 preferences API 保障。

### 5.2 NotificationService — 提醒通知

**实现方式**：单例包装 `@ohos.notificationManager`。

**公共 API**

| 方法 | 行为 |
| --- | --- |
| `requestPermission()` | 调用 `requestEnableNotification()` |
| `scheduleReminder(habitId, habitName, time)` | 发布一条标题 `习惯提醒`、内容 `该打卡「{name}」了…` 的通知 |
| `cancelReminder(habitId)` | 按 id 取消通知 |

**通知 ID 派生**：`Math.abs(hashCode(habitId))`，Java 风格 32-bit 字符串哈希，保证习惯增删时通知可被准确替换。

**已知限制（详见第十章）**：`scheduleReminder` 当前 **立即推送**，`time` 参数仅记日志，**未真正定时调度**。

### 5.3 TipService — AI 提示语

**实现方式**：默认导出类（`export default`），单例；运行期可通过 `updateConfig(AiConfig)` 切换提供商。

**支持的 AI Provider**

| Provider | Endpoint | 响应字段 |
| --- | --- | --- |
| `minimax` | `${baseUrl}/v1/text/chatcompletion_v2` | `choices[0].messages[0].content` |
| `wenxin` | `${baseUrl}/rpc/2.0/ai_custom/v1/wenxinworkshop/chat/completions` | 同上 |
| `openai` | `${baseUrl}/v1/chat/completions` | `choices[0].message.content` |
| `volcengine` | `${baseUrl}/chat/completions` | 同上 |
| `deepseek` | `${baseUrl}/chat/completions`（**默认**） | 同上 |
| `mock` | — | 走本地预设 |

**调用流程**

```
getTip(habit)
  ├─ provider == 'mock'        → getPresetTip(name)
  └─ 否则 requestAiTip(habit)
        ├─ POST 5s 超时
        ├─ parseAiResponse(provider, body)
        ├─ 失败 / 非字符串 / 长度 > 20 → getPresetTip(name)
        └─ 成功 → 截断到 20 字 + '…'
```

**提示语 prompt**：`"请为习惯"<name>"生成一条20字以内的鼓励打卡提示语，只需要返回提示语，不需要其他内容。"`

**本地预设关键词**（`config/TipPresets.ets`）：

| 关键词 | 提示语 |
| --- | --- |
| 运动/跑步/健身/锻炼/瑜伽/拉伸 | 坚持运动，身体已经在悄悄改变 |
| 读书/阅读/看书 | 阅读是精神的粮食，日积月累终成大海 |
| 早起/早睡/睡眠 | 清晨的第一缕阳光，属于早起的你 |
| 喝水/健康 | 身体 70% 是水，养成喝水好习惯 |
| 冥想/正念/放松 | 此刻的宁静，是最好的礼物 |
| 背单词/英语/学习 | 每天积累一点，进步超乎想象 |
| （兜底） | 完成比完美更重要，继续加油 |

---

## 第六章 配置与基础设施

### 6.1 `config/AiConfig.ets`

```ts
type AiProvider = 'mock' | 'minimax' | 'wenxin' | 'openai' | 'volcengine' | 'deepseek';
interface AiConfig { provider, apiKey, baseUrl, model }

DEFAULT_AI_CONFIG = {
  provider: 'deepseek',
  apiKey: '<内置明文>',          // ⚠ 仓库内可见，生产前必须外部化
  baseUrl: 'https://api.deepseek.com',
  model: 'deepseek-v4-flash'
}
```

### 6.2 `utils/DateUtils.ets`

| 方法 | 作用 |
| --- | --- |
| `getToday(): string` | 返回 `YYYY-MM-DD`（本地时区） |
| `formatDate(date)` | 月日补零 |
| `parseDate('YYYY-MM-DD'): Date` | 解析为本地时间 `Date` |
| `getDaysBetween(a, b): number` | 绝对日差（毫秒 → 天） |
| `addDays(dateStr, days): string` | 日期加减 |
| `getWeekDates(): string[]` | 最近 7 天（最早 → 最新） |

### 6.3 `utils/Logger.ets`

封装 `@ohos.hilog`，域 `0xFF00`，标签 `OneDaily`，提供 `debug/info/warn/error` 四级。

### 6.4 `entrybackupability/EntryBackupAbility.ets`

`BackupExtensionAbility` 存根，`onBackup()` 与 `onRestore(bundleVersion)` 仅打日志、不实际读写数据。在 `module.json5` 中通过 `backup_config` profile 注册，`allowToBackupRestore: true`。

---

## 第七章 UI 设计系统

### 7.1 配色（来自 `color.json`）

| 角色 | 色值 | 用途 |
| --- | --- | --- |
| 背景 | `#FFF8F0` 暖米色 | 应用主背景 |
| 主色 | `#F5A623` 暖橙 | 按钮、激活态、强调 |
| 成功/薄荷 | `#7ED3B2` | 已完成、已解锁 |
| 文字主 | `#4A4A4A` 深灰 | 标题、内容 |
| 文字副 | `#9B9B9B` 浅灰 | 辅助说明 |
| 危险 | `#FF6B6B` 珊瑚红 | 删除、警告 |
| 卡片背景 | `#FFFFFF` | 卡片底色 |

**暗色主题**：`resources/dark/element/color.json` 仅覆盖 `start_window_background = #000000`，业务页面未适配深色模式（页面中颜色多以硬编码 hex 引用）。

### 7.2 圆角

- 卡片：`16vp`
- 按钮：`12vp`
- 输入框：`8vp`

### 7.3 字体

- 基础字号：`50fp`（资源 `page_text_font_size`）

### 7.4 视觉特征

- 暖色调 + 大圆角 + 充足留白 → "轻松无压力"的打卡氛围
- 习惯卡片：白底圆角卡 + 左侧 emoji + 名称 + 连续天数 + 全宽打卡按钮 + AI 提示行
- 进度条：底部 8vp 高，灰底薄荷绿填充

### 7.5 组件清单

| 组件 | 文件 | 是否被使用 |
| --- | --- | --- |
| `HabitCard` | `components/HabitCard.ets` | ✅ 首页使用 |
| `BadgeItem` | `components/BadgeItem.ets` | ✅ 详情页使用 |
| `ProgressBar` | `components/ProgressBar.ets` | ❌ 未引用（首页内联实现） |
| `DrawerPanel` | `components/DrawerPanel.ets` | ❌ 未引用（首页内联实现） |

---

## 第八章 关键流程

### 8.1 新建习惯到首次打卡

```mermaid
sequenceDiagram
    actor User
    participant Index
    participant AddHabit
    participant StoreService
    participant NotificationService
    participant Prefs

    User->>Index: 点击 +
    Index->>AddHabit: router.pushUrl
    User->>AddHabit: 填写并保存
    AddHabit->>StoreService: saveHabit(habit)
    StoreService->>StoreService: initBadgesForHabit(id)
    StoreService->>Prefs: put('habits') + put('habit_badges') + flush
    AddHabit->>NotificationService: scheduleReminder (若开启)
    AddHabit->>Index: router.back()
    User->>Index: 点击打卡按钮
    Index->>StoreService: checkIn(id, today)
    StoreService->>StoreService: updateHabitBadges(id)
    StoreService->>Prefs: put('checkins') + put('habit_badges') + flush
    Index->>Index: 重新加载 + 渲染
```

### 8.2 徽章解锁

```
StoreService.checkIn()
  → 写入/更新 CheckIn
  → updateHabitBadges(habitId)
       → streak = getStreak(habitId)
       → count  = completed 总数
       → 遍历该习惯的 Badge：
            若 unlockedAt == 0 且满足阈值 → unlockedAt = Date.now()
       → 若有变化 → put('habit_badges') + flush
```

> ⚠ **单向解锁**：`unlockedAt` 一旦写入永不回退，徽章一旦达成即永久保留。

### 8.3 AI 提示语降级

```
HTTP 调用（5s）
  ├─ 200 + 字符串内容 + ≤20 字  → 返回
  ├─ 200 + 字符串内容 + >20 字   → 截断 + '…'
  └─ 失败 / 超时 / 非字符串      → getPresetTip(name)
                                    ├─ 命中关键词 → 预设
                                    └─ 未命中     → DEFAULT_TIP
```

---

## 第九章 构建与部署

### 9.1 构建命令

```bash
# 调试构建
hvigor build --mode module -p product=phone -k debug

# 发布构建
hvigor build --mode module -p product=phone -k release

# 清理
hvigor clean

# 测试（hvigor）
hvigor test
```

### 9.2 模块清单要点（`module.json5`）

- 模块名 `entry`，类型 `entry`
- 设备类型仅 `phone`
- `requestPermissions`: `ohos.permission.INTERNET`
- UIAbility：`EntryAbility`，`exported=true`，绑定 `entity.system.home` + `ohos.want.action.home`
- 扩展能力：`EntryBackupAbility`，`type=backup`，`exported=false`

### 9.3 测试现状

- `entry/src/test/LocalUnit.test.ets` 与 `entry/src/ohosTest/Ability.test.ets` 均为模板占位（各含一条 `assertContain`），**未覆盖任何业务逻辑**。
- 后续建议补：`StoreService.getStreak`、`StoreService.updateHabitBadges`、`DateUtils` 的边界用例。

### 9.4 代码检查

`code-linter.json5` 启用 TypeScript-ESLint + 安全规则集（AES / Hash / MAC / RSA / DSA / ECDH / DH / 3DES），目标 `**/*.ets`，忽略 `oh_modules/`、`build/`、`.preview/`。

---

## 第十章 已知问题与风险

| 类别 | 现象 | 建议改进 |
| --- | --- | --- |
| 架构 | `components/ProgressBar.ets`、`components/DrawerPanel.ets` 未被使用，首页内联重写 | 抽取首页内联实现 → 改用统一组件 |
| 复用 | `generateTimeRange()` 在 `AddHabit.ets` 与 `HabitDetail.ets` 重复 | 迁移至 `utils/DateUtils.ets` |
| 缺陷 | `NotificationService.scheduleReminder` 实际立即推送，`time` 未生效 | 接入 `@ohos.reminderAgent` 或 `AlarmExtensionAbility` 真正定时 |
| 安全 | `config/AiConfig.ets` 内置明文 `apiKey` | 外部化为构建期注入或运行时从云端拉取 |
| 体验 | `BadgeItem.currentValue` 已声明但未使用 | 渲染"距离解锁还差 N"的进度条 |
| 启动 | `Index.ets` 轮询 `isInitialized()`（每 50 ms） | 一次性 promise + 标志位即可 |
| 性能 | 每次进入首页都重新请求所有 tip，无缓存 | 接入本地缓存 + TTL |
| 测试 | 仅模板占位 | 补充 streak / 徽章解锁 / 边界日期的单测 |
| 暗色 | 业务页面颜色硬编码，暗色主题未生效 | 改为 `$r('app.color.xxx')` 引用并补 dark 资源 |
| 资源 | 颜色值在 `.ets` 内多处硬编码 hex | 集中通过 `$color:` 资源访问 |

---

## 第十一章 路线图

| 方向 | 内容 |
| --- | --- |
| 习惯分组 | 按"健康/学习/生活"标签归类 |
| 云同步 | 接入 OpenHarmony 账号体系，跨设备同步 |
| 打卡笔记 | 利用 `CheckIn.note` 字段，扩展心情记录 |
| 习惯挑战 | 30 天 / 100 天挑战赛 + 社交分享 |
| 多端 | 从 `phone` 扩展到 `tablet`、`2in1` |
| 可视化 | 热力图、年历视图、完成率曲线 |
| AI 升级 | 基于多日打卡历史的趋势反馈（不再仅基于习惯名） |
| 无障碍 | TalkBack 适配、高对比度模式 |
| 调度 | `NotificationService` 接入真正的定时能力 |

---

## 附录 A 项目文件清单

```
OneDaily/
├── CLAUDE.md                                  # Claude Code 项目指引
├── PROJECT_SUMMARY.md                         # 项目总结（PPT 源）
├── docs/
│   ├── OneDaily-Software-Manual.md            # ← 本文件
│   └── superpowers/
│       ├── plans/2026-05-22-onedaily-ai-tips-plan.md
│       └── specs/
│           ├── 2026-05-22-onedaily-ai-tips-design.md
│           └── 2026-05-22-onedaily-badge-design.md
└── entry/
    ├── build-profile.json5
    ├── obfuscation-rules.txt
    ├── oh-package.json5
    └── src/
        ├── main/
        │   ├── module.json5
        │   ├── resources/
        │   │   ├── base/
        │   │   │   ├── element/{color,float,string}.json
        │   │   │   ├── media/{background,foreground,startIcon}.png + layered_image.json
        │   │   │   └── profile/{main_pages,backup_config}.json
        │   │   └── dark/element/color.json
        │   └── ets/
        │       ├── entryability/EntryAbility.ets
        │       ├── entrybackupability/EntryBackupAbility.ets
        │       ├── pages/                      # 5 个页面
        │       │   ├── Index.ets
        │       │   ├── AddHabit.ets
        │       │   ├── HabitDetail.ets
        │       │   ├── Statistics.ets
        │       │   └── Settings.ets
        │       ├── components/                 # 4 个组件
        │       │   ├── HabitCard.ets
        │       │   ├── BadgeItem.ets
        │       │   ├── ProgressBar.ets         # ⚠ 未被使用
        │       │   └── DrawerPanel.ets         # ⚠ 未被使用
        │       ├── services/                   # 3 个服务
        │       │   ├── StoreService.ets
        │       │   ├── NotificationService.ets
        │       │   └── TipService.ets
        │       ├── models/Habit.ets
        │       ├── utils/{DateUtils,Logger}.ets
        │       └── config/{AiConfig,TipPresets}.ets
        ├── test/LocalUnit.test.ets             # 模板占位
        └── ohosTest/Ability.test.ets           # 模板占位
```

---

**文档结束**。如对个别章节有疑问或希望补充用例图、时序图、状态机图等可视化内容，可在 `docs/` 下另起子文件维护。