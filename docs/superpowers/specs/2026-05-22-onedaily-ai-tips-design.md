# AI Tips 功能设计方案

**日期：** 2026/05/22
**状态：** 已批准

---

## 1. 概述

在首页每个习惯打卡卡片底部展示一条与该习惯相关的 AI 生成提示语（Tip），每次打开 App 时刷新。同时保留本地预设文案作为 AI 请求失败时的降级方案。

## 2. 核心逻辑

每次打开 App 进入首页时，对每个习惯独立调用 `TipService.getTip(habit)`，优先请求 AI 接口生成个性化 tip，失败时降级到本地预设文案库。

## 3. TipService 接口

```typescript
// services/TipService.ets
getTip(habit: Habit): Promise<string>
```

返回一条 tip 内容，限制在 20 字以内。

## 4. AI 接口配置

AI 接口使用独立配置文件管理，方便切换不同厂商模型：

```typescript
// config/AiConfig.ets
export interface AiConfig {
  provider: 'minimax' | 'wenxin' | 'openai' | 'mock';
  apiKey: string;
  baseUrl: string;
  model: string;
}

export const DEFAULT_AI_CONFIG: AiConfig = { ... };
```

配置文件路径：`entry/src/main/ets/config/AiConfig.ets`

**支持的 Provider：**
- `mock` — 本地模拟模式，不发真实请求，用于调试
- `minimax` — MiniMax API
- `wenxin` — 百度文心一言
- `openai` — OpenAI API（兼容格式）

切换方式：修改 `AiConfig.ets` 中的 `provider` 字段即可。

## 5. 本地预设文案库

按习惯名称关键词匹配，文件路径：`entry/src/main/ets/config/TipPresets.ets`

| 关键词 | 示例习惯 | 预设文案 |
|--------|---------|---------|
| 运动/跑步/健身/锻炼 | "每天跑步" | "坚持跑步，身体已经在悄悄改变" |
| 读书/阅读 | "每天读书" | "阅读是精神的粮食，日积月累终成大海" |
| 早起/早睡/睡眠 | "早起" | "清晨的第一缕阳光，属于早起的你" |
| 喝水/健康 | "多喝水" | "身体70%是水，养成喝水好习惯" |
| 冥想/正念/放松 | "冥想" | "此刻的宁静，是最好的礼物" |
| 背单词/英语/学习 | "背单词" | "每天积累一点，进步超乎想象" |
| 默认 | 其他 | "完成比完美更重要，继续加油" |

## 6. 组件展示

在 `HabitCard` 底部打卡按钮下方新增一行：

```
💡 [tip 内容]
```

样式：
- 字号：12px
- 颜色：`#9B9B9B`（次要文本色）
- 最大 2 行，超出截断
- 高度固定，不影响卡片布局

## 7. 页面入口

无独立页面，直接集成在首页 `Index.ets` 的 `HabitCard` 中，App 打开即生效。

## 8. 文件清单

| 文件 | 作用 |
|------|------|
| `services/TipService.ets` | 核心服务，对外提供 `getTip()` |
| `config/AiConfig.ets` | AI 厂商配置，切换 provider 即可换模型 |
| `config/TipPresets.ets` | 本地预设文案库 |
| `components/HabitCard.ets` | 展示 tip（新增一行） |
| `pages/Index.ets` | 调用 TipService 获取 tip 数据 |