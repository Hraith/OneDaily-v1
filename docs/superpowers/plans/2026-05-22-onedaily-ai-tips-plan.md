# AI Tips 功能实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在首页每个习惯卡片的打卡按钮下方展示一条 AI 生成的提示语，每次打开 App 刷新，AI 请求失败时降级到本地预设文案。

**Architecture:** 新增 TipService 作为统一的 tip 获取入口，根据 provider 配置决定调用 AI 接口还是本地预设。各页面通过 HabitCard 组件的 tip 属性展示内容。

**Tech Stack:** ArkTS, @ohos.net.http, @ohos.data.preferences

---

## 文件结构

| 文件 | 作用 |
|------|------|
| `entry/src/main/ets/config/AiConfig.ets` | 新建，AI 厂商配置（provider, apiKey, baseUrl, model） |
| `entry/src/main/ets/config/TipPresets.ets` | 新建，本地预设文案库（按关键词匹配） |
| `entry/src/main/ets/services/TipService.ets` | 新建，核心服务，提供 `getTip(habit)` |
| `entry/src/main/ets/components/HabitCard.ets` | 修改，在打卡按钮下方新增 tip 展示行 |
| `entry/src/main/ets/pages/Index.ets` | 修改，为每个 habit 加载 tip 数据并传入 HabitCard |

---

## Task 1: 创建 AiConfig.ets 配置文件

**Files:**
- Create: `entry/src/main/ets/config/AiConfig.ets`

```typescript
export type AiProvider = 'mock' | 'minimax' | 'wenxin' | 'openai';

export interface AiConfig {
  provider: AiProvider;
  apiKey: string;
  baseUrl: string;
  model: string;
}

export const DEFAULT_AI_CONFIG: AiConfig = {
  provider: 'mock',
  apiKey: '',
  baseUrl: 'https://api.minimax.chat',
  model: 'MiniMax-Text-01',
};
```

**Steps:**

- [ ] Step 1: 创建文件 `entry/src/main/ets/config/AiConfig.ets`，内容如上

---

## Task 2: 创建 TipPresets.ets 本地预设文案库

**Files:**
- Create: `entry/src/main/ets/config/TipPresets.ets`

```typescript
export interface TipPreset {
  keywords: string[];
  tip: string;
}

export const TIP_PRESETS: TipPreset[] = [
  {
    keywords: ['运动', '跑步', '健身', '锻炼', '瑜伽', '拉伸'],
    tip: '坚持运动，身体已经在悄悄改变'
  },
  {
    keywords: ['读书', '阅读', '看书'],
    tip: '阅读是精神的粮食，日积月累终成大海'
  },
  {
    keywords: ['早起', '早睡', '睡眠'],
    tip: '清晨的第一缕阳光，属于早起的你'
  },
  {
    keywords: ['喝水', '健康'],
    tip: '身体70%是水，养成喝水好习惯'
  },
  {
    keywords: ['冥想', '正念', '放松'],
    tip: '此刻的宁静，是最好的礼物'
  },
  {
    keywords: ['背单词', '英语', '学习'],
    tip: '每天积累一点，进步超乎想象'
  },
];

export const DEFAULT_TIP = '完成比完美更重要，继续加油';

export function getPresetTip(habitName: string): string {
  const name = habitName.toLowerCase();
  for (const preset of TIP_PRESETS) {
    for (const keyword of preset.keywords) {
      if (name.includes(keyword.toLowerCase())) {
        return preset.tip;
      }
    }
  }
  return DEFAULT_TIP;
}
```

**Steps:**

- [ ] Step 1: 创建文件 `entry/src/main/ets/config/TipPresets.ets`，内容如上

---

## Task 3: 创建 TipService.ets 核心服务

**Files:**
- Create: `entry/src/main/ets/services/TipService.ets`

```typescript
import http from '@ohos.net.http';
import { Habit } from '../models/Habit';
import { AiConfig, DEFAULT_AI_CONFIG } from '../config/AiConfig';
import { getPresetTip } from '../config/TipPresets';

const TIMEOUT_MS = 5000;

class TipService {
  private static instance: TipService;
  private config: AiConfig = DEFAULT_AI_CONFIG;

  static getInstance(): TipService {
    if (!TipService.instance) {
      TipService.instance = new TipService();
    }
    return TipService.instance;
  }

  updateConfig(config: AiConfig) {
    this.config = config;
  }

  async getTip(habit: Habit): Promise<string> {
    if (this.config.provider === 'mock') {
      return this.getMockTip(habit);
    }

    try {
      const tip = await this.requestAiTip(habit);
      if (tip && tip.length > 0) {
        return tip.length > 20 ? tip.substring(0, 20) + '…' : tip;
      }
    } catch (e) {
      console.error('AI tip request failed:', e);
    }

    return getPresetTip(habit.name);
  }

  private async requestAiTip(habit: Habit): Promise<string> {
    const headers: Array<{ key: string; value: string }> = [];
    let body = '';
    const url = this.buildUrl(habit);

    if (this.config.provider === 'minimax') {
      headers.push({ key: 'Authorization', value: 'Bearer ' + this.config.apiKey });
      headers.push({ key: 'Content-Type', value: 'application/json' });
      body = this.buildMinimaxBody(habit);
    } else if (this.config.provider === 'wenxin') {
      headers.push({ key: 'Content-Type', value: 'application/json' });
      body = this.buildWenxinBody(habit);
    } else if (this.config.provider === 'openai') {
      headers.push({ key: 'Authorization', value: 'Bearer ' + this.config.apiKey });
      headers.push({ key: 'Content-Type', value: 'application/json' });
      body = this.buildOpenAIBody(habit);
    }

    const httpRequest = http.createHttp();
    try {
      const result = await httpRequest.request(url, {
        method: http.RequestMethod.POST,
        header: headers,
        extraData: body,
        connectTimeout: TIMEOUT_MS,
        readTimeout: TIMEOUT_MS,
      });
      return this.parseAiResponse(result.result as string);
    } finally {
      httpRequest.destroy();
    }
  }

  private buildUrl(habit: Habit): string {
    if (this.config.provider === 'minimax') {
      return this.config.baseUrl + '/v1/text/chatcompletion_v2';
    } else if (this.config.provider === 'wenxin') {
      return this.config.baseUrl + '/rpc/2.0/ai_custom/v1/wenxinworkshop/chat/completions';
    } else if (this.config.provider === 'openai') {
      return this.config.baseUrl + '/v1/chat/completions';
    }
    return '';
  }

  private buildMinimaxBody(habit: Habit): string {
    return JSON.stringify({
      model: this.config.model,
      messages: [
        {
          role: 'user',
          content: '请为习惯"' + habit.name + '"生成一条20字以内的鼓励打卡提示语，只需要返回提示语，不需要其他内容。'
        }
      ]
    });
  }

  private buildWenxinBody(habit: Habit): string {
    return JSON.stringify({
      model: this.config.model,
      messages: [
        {
          role: 'user',
          content: '请为习惯"' + habit.name + '"生成一条20字以内的鼓励打卡提示语，只需要返回提示语，不需要其他内容。'
        }
      ]
    });
  }

  private buildOpenAIBody(habit: Habit): string {
    return JSON.stringify({
      model: this.config.model,
      messages: [
        {
          role: 'user',
          content: '请为习惯"' + habit.name + '"生成一条20字以内的鼓励打卡提示语，只需要返回提示语，不需要其他内容。'
        }
      ]
    });
  }

  private parseAiResponse(response: string): string {
    try {
      const parsed = JSON.parse(response);

      if (this.config.provider === 'minimax') {
        const choices = parsed?.choices;
        if (choices && choices.length > 0) {
          return choices[0]?.messages?.[0]?.content?.trim() || '';
        }
      } else if (this.config.provider === 'wenxin') {
        const choices = parsed?.choices;
        if (choices && choices.length > 0) {
          return choices[0]?.messages?.[0]?.content?.trim() || '';
        }
      } else if (this.config.provider === 'openai') {
        const choices = parsed?.choices;
        if (choices && choices.length > 0) {
          return choices[0]?.message?.content?.trim() || '';
        }
      }
    } catch (e) {
      console.error('parseAiResponse failed:', e);
    }
    return '';
  }

  private getMockTip(habit: Habit): string {
    return getPresetTip(habit.name);
  }
}

export default TipService;
```

**Steps:**

- [ ] Step 1: 创建文件 `entry/src/main/ets/services/TipService.ets`，内容如上

---

## Task 4: 修改 HabitCard.ets 添加 tip 展示

**Files:**
- Modify: `entry/src/main/ets/components/HabitCard.ets`

**变更：** 在打卡按钮下方新增一行展示 tip 内容。

找到打卡按钮所在的 `Row()` 块，在其后添加：

```typescript
Row() {
  Text('💡 ' + this.tip)
    .fontSize(12)
    .fontColor('#9B9B9B')
    .maxLines(2)
    .textOverflow({ overflow: TextOverflow.Ellipsis })
    .width('100%')
    .margin({ top: 8 });
}
```

完整修改后的 `build()` 方法中打卡按钮区域为：

```typescript
build() {
  Column() {
    Row() {
      Text(this.habit.icon)
        .fontSize(28)
        .margin({ right: 12 });
      Text(this.habit.name)
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor('#4A4A4A');
    }
    .width('100%')
    .alignItems(VerticalAlign.Center);

    Row() {
      if (this.streak > 0) {
        Text('🔥 连续 ' + this.streak + ' 天')
          .fontSize(14)
          .fontColor('#F5A623');
      } else {
        Text('🌱 开始第 1 天')
          .fontSize(14)
          .fontColor('#7ED3B2');
      }
    }
    .width('100%')
    .margin({ top: 10, bottom: 15 });

    Row() {
      if (this.isChecked) {
        Text('已打卡 ✓')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .backgroundColor('#7ED3B2')
          .borderRadius(12)
          .textAlign(TextAlign.Center)
          .width('100%')
          .height(44)
          .onClick(() => {
            this.onCheckIn();
          });
      } else {
        Text('打 卡')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .backgroundColor('#F5A623')
          .borderRadius(12)
          .textAlign(TextAlign.Center)
          .width('100%')
          .height(44)
          .onClick(() => {
            this.onCheckIn();
          });
      }
    }

    Row() {
      Text('💡 ' + this.tip)
        .fontSize(12)
        .fontColor('#9B9B9B')
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .margin({ top: 8 });
    }
  }
  .width('100%')
  .padding(16)
  .backgroundColor('#FFFFFF')
  .borderRadius(16)
  .shadow({
    radius: 6,
    color: 'rgba(0, 0, 0, 0.08)',
    offsetX: 0,
    offsetY: 2
  });
}
```

同时需要在组件开头添加 `@Prop tip: string = '';` 属性声明。

**Steps:**

- [ ] Step 1: 在 `HabitCard` 中添加 `@Prop tip: string = '';` 属性
- [ ] Step 2: 在打卡按钮的 `Row()` 之后添加 tip 展示的 `Row()` 块

---

## Task 5: 修改 Index.ets 加载并传递 tip 数据

**Files:**
- Modify: `entry/src/main/ets/pages/Index.ets`

**变更：**
1. 引入 `TipService`
2. 新增 `@State tips: Map<string, string> = new Map();` 存储每个习惯的 tip
3. 在 `loadData()` 中加载 tip 数据
4. 将 tip 传入 `HabitCard` 组件

在 `Index` struct 中添加：

```typescript
@State tips: Map<string, string> = new Map();
private tipService: TipService = TipService.getInstance();
```

在 `loadData()` 末尾（`this.isLoading = false;` 之前）添加 tip 加载：

```typescript
const newTips = new Map<string, string>();
for (let i = 0; i < habitList.length; i++) {
  const habit = habitList[i];
  const tip = await this.tipService.getTip(habit);
  newTips.set(habit.id, tip);
}
this.tips = newTips;
```

在 `HabitCard` 组件调用处添加 `tip` prop：

```typescript
HabitCard({
  habit: habit,
  streak: this.streaks.get(habit.id) || 0,
  isChecked: this.checkedToday.has(habit.id),
  onCheckIn: () => {
    this.handleCheckIn(habit);
  },
  tip: this.tips.get(habit.id) || ''
})
```

**Steps:**

- [ ] Step 1: 在文件顶部添加 `import TipService from '../services/TipService';`
- [ ] Step 2: 添加 `@State tips: Map<string, string> = new Map();` 和 `private tipService`
- [ ] Step 3: 在 `loadData()` 末尾 `this.isLoading = false;` 之前添加 tip 加载逻辑
- [ ] Step 4: 在 `HabitCard` 调用处添加 `tip: this.tips.get(habit.id) || ''` prop

---

## 自检清单

完成实现后，对照设计文档检查：

1. **Task 1-3 文件存在且内容完整** — AiConfig、TipPresets、TipService 三个新文件正确创建
2. **Task 4 HabitCard 修改** — 打卡按钮下方有 tip 展示行，字体 12px，颜色 `#9B9B9B`，最多 2 行
3. **Task 5 Index 修改** — `loadData` 中为每个 habit 调用 `tipService.getTip`，并传递给 HabitCard
4. **设计文档 AI Provider 切换** — `AiConfig.ets` 中 `provider` 字段可切换 mock/minimax/wenxin/openai
5. **fallback 机制** — AI 请求失败时返回本地预设文案，而非空白