# OneDaily（每日一事）项目总结

> 本文档既是一份完整的项目总结，也可直接作为提示词交给 PPT 生成工具（如 Gamma、博思 AIPPT、ChatPPT、Claude/ChatGPT + Marp/PPT 插件等），按"一节一页幻灯片"的规则即可产出汇报幻灯片。

---

## 一、项目概述（Slide 1：封面 / 项目一句话）

- **项目名称**：OneDaily（应用内中文名：每日一事）
- **项目定位**：一款基于 OpenHarmony 的轻量化每日习惯打卡应用
- **目标用户**：希望养成运动、阅读、早起等长期习惯的个人用户
- **核心价值**：低门槛打卡 + 连续天数激励 + AI 个性化鼓励 + 徽章成就感
- **应用形态**：单 Activity + 多 Page（声明式路由 `@ohos.router`）
- **包名 / 版本**：`com.example.onedaily` / `versionName 1.0.0` / `versionCode 1000000`
- **设备目标**：仅 `phone`（Stage 模型）

## 二、技术栈（Slide 2）

- **操作系统**：OpenHarmony / HarmonyOS
- **UI 框架**：ArkUI（Stage 模型，声明式 UI）
- **开发语言**：ArkTS（TypeScript 超集，强类型）
- **构建系统**：Hvigor
- **目标 API**：`6.1.1(24)`，`apiType: stageMode`，严格大小写检查开启
- **持久化**：`@ohos.data.preferences`（轻量 KV 存储）
- **通知**：`@ohos.notificationManager`
- **网络**：`@ohos.net.http`（用于 AI 提示语调用）
- **日志**：`@ohos.hilog`（封装在 `utils/Logger.ets`）
- **测试框架**：`@ohos/hypium`
- **代码规范**：ESLint + TypeScript-ESLint + 安全规则集（覆盖 AES/Hash/MAC/RSA/DSA/ECDHA/DH/3DES）
- **第三方依赖**：零运行时三方包（`dependencies: {}`）

## 三、系统架构（Slide 3）

### 3.1 分层架构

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

### 3.2 启动流程

1. `EntryAbility.onCreate()` → `StoreService.getInstance().init(context)`
2. `EntryAbility.onWindowStageCreate()` → 加载首页 `pages/Index`
3. `Index.aboutToAppear()` → 轮询 `StoreService.isInitialized()` → 加载 habits / checkins / streaks
4. 并行调用 `TipService.getTip(habit)` 获取每条习惯的 AI 提示语
5. 用户打卡 → `StoreService.checkIn()` → 自动触发 `updateHabitBadges()`

### 3.3 路由表（来自 `main_pages.json`）

| 页面 | 文件 | 触发场景 |
|------|------|---------|
| Index | `pages/Index.ets` | 应用入口 |
| AddHabit | `pages/AddHabit.ets` | 顶栏 "+" 按钮 |
| HabitDetail | `pages/HabitDetail.ets` | 点击习惯卡片 |
| Statistics | `pages/Statistics.ets` | 侧边抽屉 → 统计数据 |
| Settings | `pages/Settings.ets` | 侧边抽屉 → 设置 |

---

## 四、功能模块详解

### 4.1 习惯管理（Slide 4）

- **新建习惯**：`AddHabit` 页面提供：
  - 名称 + 描述（必填名称）
  - 12 个 emoji 图标选择（🎯 起步默认）
  - 6 种主题色选择（默认 `#F5A623` 暖橙）
  - 提醒开关 + 30 分钟粒度的时间选择器
- **存储字段**：`id / name / description / icon / color / createdAt / reminderTime / enableReminder`
- **ID 生成**：`generateUUID()` 自实现 UUID v4（`Math.random`）
- **副作用**：保存时自动通过 `initBadgesForHabit()` 初始化徽章集合

### 4.2 每日打卡（Slide 5）

- **入口**：`Index` 页面每张 `HabitCard` 的全宽打卡按钮
- **状态机**：
  - 未打卡 → 暖橙 `#F5A623` 实心按钮，显示 "打卡"
  - 已打卡 → 薄荷绿 `#7ED3B2` 实心按钮，显示 "已打卡"
  - 再次点击 → 弹窗确认 "取消今日打卡"
- **数据记录**：`CheckIn { id, habitId, date(YYYY-MM-DD), completed, note }`
- **去重**：同一天同一习惯仅保留一条 `CheckIn`（按 `habitId + date` 索引）
- **副作用链**：`checkIn()` → `updateHabitBadges()` 自动重新评估徽章解锁

### 4.3 连续天数 / 习惯统计（Slide 6）

- **`getStreak(habitId)` 算法**：
  1. 拉取该习惯全部 `completed=true` 的打卡，按日期倒序
  2. 从今天开始回溯：若当日有打卡则计数 +1，前推一天
  3. 否则中断，返回当前 streak
- **首页展示**：每张 `HabitCard` 顶部
  - `🔥 连续 N 天`（有连续时）
  - `🌱 开始第 1 天`（首次打卡）
- **统计页 (`Statistics`)**：
  - **月度完成率**：本月 `completed=true` 总数 / 预期应打卡数
  - **近 7 天趋势柱状图**：每日完成数 vs 当日习惯数
  - **每习惯累计完成次数**排行榜

### 4.4 提醒通知（Slide 7）

- **触发源**：`AddHabit` 创建时勾选提醒 / `HabitDetail` 重新设置
- **API**：`NotificationService.scheduleReminder(habitId, habitName, time)`
- **底层**：`@ohos.notificationManager.publish()`，`slotType: CONTENT_INFORMATION`
- **通知 ID**：由 `hashCode(habitId)` 派生，保证习惯增删时通知被准确替换
- **权限申请**：`Settings` 页面 Toggle 触发 `requestEnableNotification()`
- ⚠️ **已知限制**：当前实现为"立即推送"，并未真正按 `reminderTime` 定时调度

### 4.5 AI 提示语（Slide 8）

- **目标**：在每个习惯卡片底部展示一句 ≤20 字的鼓励语
- **调用入口**：`TipService.getInstance().getTip(habit)`
- **降级链路**：
  ```
  AI 提供商 HTTP 调用（5s 超时）
       ↓ 失败 / 非字符串
  本地关键词预设 getPresetTip()
       ↓ 关键词未命中
  DEFAULT_TIP = "完成比完美更重要，继续加油"
  ```
- **支持的 AI 提供商**（通过 `AiProvider` 切换）：
  - `mock`：直接走本地预设
  - `minimax`：`POST ${baseUrl}/v1/text/chatcompletion_v2`
  - `wenxin`：`POST ${baseUrl}/rpc/2.0/ai_custom/v1/wenxinworkshop/chat/completions`
  - `openai`：`POST ${baseUrl}/v1/chat/completions`
  - `volcengine`：`POST ${baseUrl}/chat/completions`
  - `deepseek`：`POST ${baseUrl}/chat/completions`（当前默认）
- **本地预设关键词覆盖**：运动 / 跑步 / 健身 / 锻炼 / 瑜伽 / 拉伸、读书 / 阅读 / 看书、早起 / 早睡 / 睡眠、喝水 / 健康、冥想 / 正念 / 放松、背单词 / 英语 / 学习
- **请求 prompt**：`"请为习惯"<name>"生成一条20字以内的鼓励打卡提示语，只需要返回提示语，不需要其他内容。"`
- **响应截断**：超过 20 字追加省略号 `…`
- ⚠️ **安全提示**：`config/AiConfig.ets` 的 `DEFAULT_AI_CONFIG.apiKey` 以明文提交在源码中，需在生产前替换或外部化

### 4.6 徽章成就系统（Slide 9）

- **设计目标**：用里程碑式反馈激励长期坚持
- **数据模型**：
  - `Badge { id, name, icon, type, threshold, unlockedAt }`
  - `HabitBadges { habitId, badges: Badge[] }`
  - `unlockedAt === 0` 表示未解锁（哨兵值）
- **默认徽章集合 `BADGE_DEFINITIONS`**：

| ID | 名称 | 类型 | 阈值 | 触发条件 |
|---|---|---|---|---|
| `streak_7` | 初起步 | streak | 7 | 连续打卡 7 天 |
| `streak_30` | 小成 | streak | 30 | 连续打卡 30 天 |
| `streak_100` | 大成 | streak | 100 | 连续打卡 100 天 |
| `count_30` | 30 次 | count | 30 | 累计打卡 30 次 |
| `count_100` | 100 次 | count | 100 | 累计打卡 100 次 |
| `count_365` | 365 次 | count | 365 | 累计打卡 365 次 |

- **解锁时机**：`StoreService.checkIn()` 内部调用 `updateHabitBadges(habitId)`
  - streak 型：`getStreak(habitId) >= threshold` 时解锁
  - count 型：`completed=true` 累计数 `>= threshold` 时解锁
  - **单向解锁**：`unlockedAt` 一旦写入 `Date.now()` 永不复原
- **展示位置**：`HabitDetail` 顶部信息卡下方，水平横向 `List` 渲染 `BadgeItem`（80vp 宽）
- **样式**：
  - 未解锁：图标 + 名称全部灰色 `#CCCCCC`，副文案 "进行中"
  - 已解锁：图标暖橙 `#F5A623`，名称深灰 `#4A4A4A`，副文案薄荷绿 `#7ED3B2`

### 4.7 数据持久化与备份（Slide 10）

- **存储方案**：`@ohos.data.preferences`，单 prefs 文件名 `'onedaily'`
- **存储键**：

| 键 | 类型 | 说明 |
|---|---|---|
| `habits` | `Habit[]` | 所有习惯 |
| `checkins` | `CheckIn[]` | 所有打卡记录 |
| `habit_badges` | `HabitBadges[]` | 所有徽章状态（每习惯一条） |

- **初始化模式**：单例 + `ensureInit()` 防止异步初始化未完成就被调用
- **备份能力**：`EntryBackupAbility`（`BackupExtensionAbility` 存根），通过 `module.json5` 的 `backup_config` profile 启用
- **删除级联**：`deleteHabit(habitId)` 会同步清理该习惯的徽章记录

---

## 五、UI 设计系统（Slide 11）

### 5.1 配色（来自 `color.json`）

| 角色 | 色值 | 用途 |
|---|---|---|
| 背景 | `#FFF8F0` 暖米色 | 应用主背景 |
| 主色 | `#F5A623` 暖橙 | 按钮、激活态、强调 |
| 成功 | `#7ED3B2` 薄荷 | 已完成、已解锁 |
| 文字主 | `#4A4A4A` 深灰 | 标题、内容 |
| 文字副 | `#9B9B9B` 浅灰 | 辅助说明 |
| 危险 | `#FF6B6B` 珊瑚红 | 删除、警告 |
| 卡片背景 | `#FFFFFF` | 卡片底色 |

- 暗色主题：已通过 `dark/element/color.json` 提供覆盖

### 5.2 圆角

- 卡片：`16px`
- 按钮：`12px`
- 输入框：`8px`

### 5.3 字体

- 主字号：`50fp`（`page_text_font_size`）

### 5.4 视觉特征

- 暖色调 + 大圆角 + 留白充足，营造"轻松无压力"的打卡氛围
- 习惯卡片：白底圆角卡 + 左侧 emoji + 名称 + 连续天数 + 全宽打卡按钮 + AI 提示行
- 进度条：底部 8px 高，灰底薄荷绿填充

---

## 六、项目文件结构（Slide 12）

```
entry/
├── build-profile.json5                      # 模块构建配置
├── obfuscation-rules.txt                    # Release 混淆规则（当前关闭）
├── oh-package.json5                         # 入口包声明
└── src/
    ├── main/
    │   ├── module.json5                     # 模块清单（权限 / 能力 / 页面）
    │   ├── resources/
    │   │   ├── base/                        # 颜色、字符串、字体、页面 profile
    │   │   └── dark/                        # 暗色主题覆盖
    │   └── ets/
    │       ├── entryability/EntryAbility.ets            # 入口 UIAbility
    │       ├── entrybackupability/                      # 备份扩展能力
    │       ├── pages/                                   # 5 个页面
    │       ├── components/                              # 4 个组件（含 BadgeItem）
    │       ├── services/                                # 3 个服务（含 TipService）
    │       ├── models/Habit.ets                         # 所有数据模型
    │       ├── utils/DateUtils.ets                      # 日期工具
    │       ├── utils/Logger.ets                         # 日志封装
    │       └── config/                                  # AI 配置 + 提示语预设
    ├── test/LocalUnit.test.ets             # 本地单测（模板占位）
    └── ohosTest/                           # 设备测试（模板占位）

docs/superpowers/
├── specs/                                  # 设计文档（产品 spec）
└── plans/                                  # 实施计划
```

---

## 七、模块依赖关系图（Slide 13）

```
EntryAbility ──► StoreService ◄──── pages/Index
                       ▲                    ▲
                       │                    │
                       │ pages/HabitDetail  │ services/TipService ──► config/AiConfig
                       │ pages/AddHabit     │                    └─► config/TipPresets
                       │                    │
                       │ pages/Statistics   └──► NotificationService ──► @ohos.notificationManager
                       │ pages/Settings
                       │
                       └────► @ohos.data.preferences
                              ├─ key: habits
                              ├─ key: checkins
                              └─ key: habit_badges
```

---

## 八、亮点与差异化（Slide 14：产品亮点）

1. **习惯即任务、低门槛决策**：每天只有一次"打卡 / 取消打卡"的二选一，无复杂任务树
2. **AI 个性化鼓励**：在卡片内嵌一句 ≤20 字提示，5 秒降级，不打扰用户体验
3. **离线可用**：所有提示语本地预设保证断网场景正常工作
4. **里程碑激励**：连续 / 累计双维度徽章，覆盖新手到长期用户
5. **暖色调设计语言**：降低习惯养成的心理负担
6. **OpenHarmony 原生**：完全使用 ArkUI 声明式语法，无 Web/H5 套壳

---

## 九、已知问题与改进方向（Slide 15）

| 类别 | 问题 | 建议改进 |
|---|---|---|
| 架构 | `components/DrawerPanel.ets` 和 `components/ProgressBar.ets` 未被 `Index.ets` 使用，被内联重写 | 抽取内联实现 → 使用统一组件 |
| 复用 | `generateTimeRange()` 在 `AddHabit.ets` 和 `HabitDetail.ets` 中重复 | 迁移至 `utils/DateUtils.ets` |
| 缺陷 | `NotificationService.scheduleReminder` 实际立即推送而非按时间调度 | 接入 `@ohos.reminderAgent` 或后台任务 |
| 安全 | `config/AiConfig.ets` 默认 `apiKey` 明文写入源码 | 外部化为构建期注入 / 环境变量 |
| 体验 | `BadgeItem.currentValue` 属性已声明但未使用 | 实现解锁进度条展示 |
| 测试 | `entry/src/test` 与 `ohosTest` 仅有模板占位 | 为 `StoreService.getStreak` / `updateHabitBadges` 补充用例 |
| 启动 | `Index.ets` 轮询 `isInitialized()` | 改造为一次性 promise + 标志位 |
| AI | 提示语未持久化，每次进入首页都重新请求 | 接入本地缓存 + TTL |

---

## 十、未来可扩展方向（Slide 16：Roadmap）

- **习惯分组 / 标签**：将多个习惯归类到"健康""学习""生活"等
- **云同步**：接入 OpenHarmony 账号体系，跨设备同步习惯与打卡
- **打卡笔记 + 心情**：在 `CheckIn.note` 上扩展，记录每天感受
- **习惯挑战**：30 天 / 100 天挑战赛，社交分享
- **多端适配**：从 `phone` 扩展到 `tablet`、`2in1`
- **数据可视化增强**：热力图、年历视图、习惯完成率曲线
- **AI 升级**：基于多日打卡历史的趋势反馈（不再仅基于习惯名）
- **无障碍**：TalkBack 适配、高对比度模式

---

## 十一、汇报演示要点（Slide 17：演讲提示）

- **建议演示流程**（10–15 分钟）：
  1. 打开应用 → 首页展示多个习惯卡片
  2. 点击 "+" 新建一个"晨跑"习惯（演示 AddHabit）
  3. 回到首页，点击打卡 → 展示连续天数变化 + AI 提示
  4. 点击卡片进入详情 → 展示日历视图 + 徽章列表
  5. 侧边抽屉 → 统计 → 展示周/月趋势
  6. 设置 → 通知权限 → 提醒流程
- **关键卖点话术**：
  - "鸿蒙原生 ArkUI，纯声明式 UI，无任何 Web 套壳"
  - "AI 提示语 5 秒降级，离线也能给用户鼓励"
  - "双维度徽章激励，新手和老用户都有目标"

---

## 附录 A：直接可用的 PPT 生成 Prompt 模板

> 将以下整段作为 prompt 粘贴到任意 LLM / Gamma / 博思 AIPPT，可一键生成汇报幻灯片：

```
请根据以下项目总结，生成一份约 16 页的中文项目汇报 PPT（每节一页）：
主题为 OneDaily（每日一事）—— 一款基于 OpenHarmony ArkUI 的习惯打卡应用。
技术栈：ArkTS + ArkUI（Stage 模型）+ Hvigor + @ohos.data.preferences +
@ohos.notificationManager + @ohos.net.http。

请按以下大纲逐页生成（每页标题 + 4–6 个要点 + 必要的图表）：

第 1 页：封面（项目名、定位、版本、技术栈徽标）
第 2 页：技术栈总览
第 3 页：系统分层架构图（Pages / Components / Services / Models / Utils&Config）
第 4 页：功能模块 1 - 习惯管理（CRUD + 字段）
第 5 页：功能模块 2 - 每日打卡（状态机 + CheckIn 模型）
第 6 页：功能模块 3 - 连续天数 & 统计（streak 算法 + 月度完成率 + 周趋势）
第 7 页：功能模块 4 - 提醒通知
第 8 页：功能模块 5 - AI 提示语（降级链路 + 6 家厂商支持）
第 9 页：功能模块 6 - 徽章成就系统（6 枚徽章表 + 解锁规则）
第 10 页：数据持久化（3 个存储键 + 备份能力）
第 11 页：UI 设计系统（配色 + 圆角）
第 12 页：项目文件结构
第 13 页：模块依赖关系图
第 14 页：产品亮点
第 15 页：已知问题与改进方向
第 16 页：Roadmap 与未来规划

视觉风格：暖色调、商务简约、每页配 1–2 个示意（架构图 / 表格 / 流程图）。
```

---

**文档版本**：v1.0  
**生成时间**：基于 OneDaily 仓库当前 main 分支代码与设计文档  
**适用场景**：项目汇报、课程作业展示、技术分享、毕业设计答辩