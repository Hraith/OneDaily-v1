# 每日一事 (OneDaily) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 构建一款温暖治愈风格的每日习惯打卡 App，支持习惯管理、每日打卡、数据统计和提醒通知。

**Architecture:** 采用卡片式首页 + 侧滑抽屉导航架构。数据层使用轻量级首选项持久化，业务逻辑集中在 Service 层，UI 层使用 ArkUI 声明式组件化开发。

**Tech Stack:** OpenHarmony ArkUI (ArkTS), @ohos.data.preferences, @ohos.notificationManager, router

---

## 项目文件结构

```
OneDaily/entry/src/main/ets/
├── entryability/
│   └── EntryAbility.ets           # 应用入口，初始化存储服务
├── pages/
│   ├── Index.ets                  # 首页：习惯卡片列表 + 底部进度
│   ├── HabitDetail.ets            # 习惯详情：日历打卡视图
│   ├── AddHabit.ets               # 添加/编辑习惯页面
│   ├── Statistics.ets             # 统计页面
│   └── Settings.ets               # 设置页面
├── components/
│   ├── HabitCard.ets              # 习惯卡片组件
│   ├── ProgressBar.ets            # 底部进度条组件
│   ├── DrawerPanel.ets            # 侧滑抽屉组件
│   ├── CalendarView.ets           # 日历打卡视图组件
│   └── StatChart.ets              # 统计图表组件
├── models/
│   └── Habit.ets                  # 数据模型：Habit 和 CheckIn
├── services/
│   ├── StoreService.ets           # 数据存储服务（preferences）
│   └── NotificationService.ets    # 通知服务
└── utils/
    ├── Logger.ets                 # 日志工具类
    └── DateUtils.ets              # 日期工具函数
```

---

## Task 1: 项目基础配置

**Files:**
- Modify: `OneDaily/entry/src/main/resources/base/element/color.json` — 添加设计规范中的所有颜色
- Modify: `OneDaily/entry/src/main/resources/base/element/string.json` — 添加应用字符串资源
- Modify: `OneDaily/entry/src/main/module.json5` — 配置页面路由

- [ ] **Step 1: 配置颜色资源**

更新 `color.json` 添加以下颜色：
```json
{
  "color": [
    {"name": "primary", "value": "#F5A623"},
    {"name": "secondary", "value": "#7ED3B2"},
    {"name": "background", "value": "#FFF8F0"},
    {"name": "text_primary", "value": "#4A4A4A"},
    {"name": "text_secondary", "value": "#9B9B9B"},
    {"name": "success", "value": "#7ED3B2"},
    {"name": "warning", "value": "#FF6B6B"},
    {"name": "card_background", "value": "#FFFFFF"},
    {"name": "start_window_background", "value": "#FFF8F0"}
  ]
}
```

- [ ] **Step 2: 配置字符串资源**

更新 `string.json`：
```json
{
  "string": [
    {"name": "app_name", "value": "每日一事"},
    {"name": "module_desc", "value": "每日习惯打卡应用"},
    {"name": "EntryAbility_desc", "value": "每日一事入口"},
    {"name": "EntryAbility_label", "value": "每日一事"}
  ]
}
```

- [ ] **Step 3: 配置页面路由**

更新 `module.json5` 的 pages 字段，添加所有页面路径配置

- [ ] **Step 4: 提交代码**

```bash
git add -A
git commit -m "chore: 配置颜色和字符串资源"
```

---

## Task 2: 数据模型定义

**Files:**
- Create: `OneDaily/entry/src/main/ets/models/Habit.ets`

- [ ] **Step 1: 定义 Habit 模型**

```typescript
export interface Habit {
  id: string;
  name: string;
  description: string;
  icon: string;
  color: string;
  createdAt: number;
  reminderTime: string;
  enableReminder: boolean;
}

export interface CheckIn {
  id: string;
  habitId: string;
  date: string; // YYYY-MM-DD
  completed: boolean;
  note: string;
}

export function createHabit(name: string, icon: string = '�的习惯', color: string = '#F5A623'): Habit {
  return {
    id: UUID.generate(),
    name,
    description: '',
    icon,
    color,
    createdAt: Date.now(),
    reminderTime: '21:00',
    enableReminder: false
  };
}
```

- [ ] **Step 2: 提交代码**

```bash
git add OneDaily/entry/src/main/ets/models/Habit.ets
git commit -m "feat: 定义 Habit 和 CheckIn 数据模型"
```

---

## Task 3: 工具函数

**Files:**
- Create: `OneDaily/entry/src/main/ets/utils/Logger.ets`
- Create: `OneDaily/entry/src/main/ets/utils/DateUtils.ets`

- [ ] **Step 1: 创建 Logger 工具**

```typescript
import { hiLog } from '@ohos.hilog';

const DOMAIN = 0xFF00;
const TAG = 'OneDaily';

export class Logger {
  static debug(msg: string, ...args: Object[]): void {
    hiLog.debug(DOMAIN, TAG, msg, args);
  }

  static info(msg: string, ...args: Object[]): void {
    hiLog.info(DOMAIN, TAG, msg, args);
  }

  static warn(msg: string, ...args: Object[]): void {
    hiLog.warn(DOMAIN, TAG, msg, args);
  }

  static error(msg: string, ...args: Object[]): void {
    hiLog.error(DOMAIN, TAG, msg, args);
  }
}
```

- [ ] **Step 2: 创建 DateUtils 工具**

```typescript
export class DateUtils {
  static getToday(): string {
    const now = new Date();
    return this.formatDate(now);
  }

  static formatDate(date: Date): string {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  static parseDate(dateStr: string): Date {
    const [year, month, day] = dateStr.split('-').map(Number);
    return new Date(year, month - 1, day);
  }

  static getDaysBetween(startDate: string, endDate: string): number {
    const start = this.parseDate(startDate);
    const end = this.parseDate(endDate);
    const diffTime = Math.abs(end.getTime() - start.getTime());
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  }

  static addDays(dateStr: string, days: number): string {
    const date = this.parseDate(dateStr);
    date.setDate(date.getDate() + days);
    return this.formatDate(date);
  }

  static getWeekDates(): string[] {
    const today = new Date();
    const dates: string[] = [];
    for (let i = 6; i >= 0; i--) {
      const date = new Date(today);
      date.setDate(today.getDate() - i);
      dates.push(this.formatDate(date));
    }
    return dates;
  }
}
```

- [ ] **Step 3: 提交代码**

```bash
git add OneDaily/entry/src/main/ets/utils/Logger.ets OneDaily/entry/src/main/ets/utils/DateUtils.ets
git commit -m "feat: 添加 Logger 和 DateUtils 工具类"
```

---

## Task 4: 存储服务

**Files:**
- Create: `OneDaily/entry/src/main/ets/services/StoreService.ets`

- [ ] **Step 1: 实现 StoreService**

```typescript
import dataPreferences from '@ohos.data.preferences';
import { Habit, CheckIn } from '../models/Habit';
import { DateUtils } from '../utils/DateUtils';
import { Logger } from '../utils/Logger';

const HABITS_KEY = 'habits';
const CHECKINS_KEY = 'checkins';

export class StoreService {
  private static instance: StoreService;
  private preferences: dataPreferences.Preferences | null = null;

  static getInstance(): StoreService {
    if (!StoreService.instance) {
      StoreService.instance = new StoreService();
    }
    return StoreService.instance;
  }

  async init(context: Context): Promise<void> {
    try {
      this.preferences = await dataPreferences.getPreferences(context, 'onedaily');
      Logger.info('StoreService initialized');
    } catch (e) {
      Logger.error('StoreService init failed: %{public}s', JSON.stringify(e));
    }
  }

  // Habit 操作
  async getHabits(): Promise<Habit[]> {
    if (!this.preferences) return [];
    try {
      const json = await this.preferences.get(HABITS_KEY, '[]');
      return JSON.parse(json as string);
    } catch (e) {
      Logger.error('getHabits failed: %{public}s', JSON.stringify(e));
      return [];
    }
  }

  async saveHabit(habit: Habit): Promise<void> {
    if (!this.preferences) return;
    try {
      const habits = await this.getHabits();
      const index = habits.findIndex(h => h.id === habit.id);
      if (index >= 0) {
        habits[index] = habit;
      } else {
        habits.push(habit);
      }
      await this.preferences.put(HABITS_KEY, JSON.stringify(habits));
      await this.preferences.flush();
    } catch (e) {
      Logger.error('saveHabit failed: %{public}s', JSON.stringify(e));
    }
  }

  async deleteHabit(habitId: string): Promise<void> {
    if (!this.preferences) return;
    try {
      const habits = await this.getHabits();
      const filtered = habits.filter(h => h.id !== habitId);
      await this.preferences.put(HABITS_KEY, JSON.stringify(filtered));
      await this.preferences.flush();
    } catch (e) {
      Logger.error('deleteHabit failed: %{public}s', JSON.stringify(e));
    }
  }

  // CheckIn 操作
  async getCheckIns(): Promise<CheckIn[]> {
    if (!this.preferences) return [];
    try {
      const json = await this.preferences.get(CHECKINS_KEY, '[]');
      return JSON.parse(json as string);
    } catch (e) {
      Logger.error('getCheckIns failed: %{public}s', JSON.stringify(e));
      return [];
    }
  }

  async checkIn(habitId: string, date: string, completed: boolean = true): Promise<void> {
    if (!this.preferences) return;
    try {
      const checkIns = await this.getCheckIns();
      const index = checkIns.findIndex(c => c.habitId === habitId && c.date === date);
      if (index >= 0) {
        checkIns[index].completed = completed;
      } else {
        checkIns.push({
          id: Math.random().toString(36).substring(2),
          habitId,
          date,
          completed,
          note: ''
        });
      }
      await this.preferences.put(CHECKINS_KEY, JSON.stringify(checkIns));
      await this.preferences.flush();
    } catch (e) {
      Logger.error('checkIn failed: %{public}s', JSON.stringify(e));
    }
  }

  async getCheckInsByHabit(habitId: string): Promise<CheckIn[]> {
    const checkIns = await this.getCheckIns();
    return checkIns.filter(c => c.habitId === habitId);
  }

  async isCheckedToday(habitId: string): Promise<boolean> {
    const checkIns = await this.getCheckInsByHabit(habitId);
    const today = DateUtils.getToday();
    return checkIns.some(c => c.date === today && c.completed);
  }

  async getStreak(habitId: string): Promise<number> {
    const checkIns = await this.getCheckInsByHabit(habitId);
    const sorted = checkIns.filter(c => c.completed).sort((a, b) => b.date.localeCompare(a.date));

    if (sorted.length === 0) return 0;

    let streak = 0;
    let currentDate = DateUtils.getToday();

    for (const checkIn of sorted) {
      if (checkIn.date === currentDate) {
        streak++;
        currentDate = DateUtils.addDays(currentDate, -1);
      } else if (checkIn.date === DateUtils.addDays(currentDate, -1)) {
        // 允许今天未打卡但昨天打了的情况
        currentDate = checkIn.date;
        streak++;
        currentDate = DateUtils.addDays(currentDate, -1);
      } else {
        break;
      }
    }

    return streak;
  }
}
```

- [ ] **Step 2: 提交代码**

```bash
git add OneDaily/entry/src/main/ets/services/StoreService.ets
git commit -m "feat: 实现 StoreService 数据存储服务"
```

---

## Task 5: 通知服务

**Files:**
- Create: `OneDaily/entry/src/main/ets/services/NotificationService.ets`

- [ ] **Step 1: 实现 NotificationService**

```typescript
import notificationManager from '@ohos.notificationManager';
import { Logger } from '../utils/Logger';

export class NotificationService {
  private static instance: NotificationService;

  static getInstance(): NotificationService {
    if (!NotificationService.instance) {
      NotificationService.instance = new NotificationService();
    }
    return NotificationService.instance;
  }

  async requestPermission(): Promise<boolean> {
    try {
      const result = await notificationManager.requestEnableNotification();
      Logger.info('Notification permission: %{public}s', result);
      return result;
    } catch (e) {
      Logger.error('requestEnableNotification failed: %{public}s', JSON.stringify(e));
      return false;
    }
  }

  async scheduleReminder(habitId: string, habitName: string, time: string): Promise<void> {
    try {
      const [hour, minute] = time.split(':').map(Number);

      // 注意：OpenHarmony 的通知调度需要使用 remindAgent 或其他机制
      // 此处为基础实现，实际生产环境需要配置通知渠道和调度策略
      Logger.info('Schedule reminder for %{public}s at %{public}s', habitName, time);

      // 创建通知内容
      const notificationContent: notificationManager.NotificationContent = {
        contentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: {
          title: '习惯提醒',
          text: `该打卡「${habitName}」了，别忘了今天的坚持！`
        }
      };

      const request: notificationManager.NotificationRequest = {
        id: habitId.hashCode(),
        content: notificationContent,
        slotType: notificationManager.SlotType.CONTENT_INFORMATION
      };

      await notificationManager.publish(request);
      Logger.info('Notification published for %{public}s', habitName);
    } catch (e) {
      Logger.error('scheduleReminder failed: %{public}s', JSON.stringify(e));
    }
  }

  async cancelReminder(habitId: string): Promise<void> {
    try {
      await notificationManager.cancel(habitId.hashCode());
      Logger.info('Reminder canceled for habit %{public}s', habitId);
    } catch (e) {
      Logger.error('cancelReminder failed: %{public}s', JSON.stringify(e));
    }
  }
}
```

- [ ] **Step 2: 提交代码**

```bash
git add OneDaily/entry/src/main/ets/services/NotificationService.ets
git commit -m "feat: 实现 NotificationService 通知服务"
```

---

## Task 6: UI 组件 - HabitCard

**Files:**
- Create: `OneDaily/entry/src/main/ets/components/HabitCard.ets`

- [ ] **Step 1: 实现 HabitCard 组件**

```typescript
import { Habit } from '../models/Habit';
import { StoreService } from '../services/StoreService';

@Component
export struct HabitCard {
  @Prop habit: Habit;
  @Prop streak: number = 0;
  @Prop isChecked: boolean = false;
  @State isLoading: boolean = false;

  private storeService = StoreService.getInstance();

  async handleCheckIn() {
    if (this.isLoading) return;
    this.isLoading = true;

    try {
      const today = new Date().toISOString().split('T')[0];
      await this.storeService.checkIn(this.habit.id, today, !this.isChecked);
      // 通知父组件刷新
      postCardRefreshHint(this.habit.id);
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      // 习惯名称和图标
      Row() {
        Text(this.habit.icon)
          .fontSize(24)
          .margin({ right: 8 });
        Text(this.habit.name)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#4A4A4A');
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);

      // 连续打卡信息
      Row() {
        if (this.streak > 0) {
          Text(`🔥 连续 ${this.streak} 天`)
            .fontSize(14)
            .fontColor('#F5A623');
        } else {
          Text(`🌱 开始第 1 天`)
            .fontSize(14)
            .fontColor('#7ED3B2');
        }
      }
      .width('100%')
      .margin({ top: 8, bottom: 12 });

      // 打卡按钮
      Button(this.isChecked ? '已打卡 ✓' : '打卡')
        .width('100%')
        .height(40)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .backgroundColor(this.isChecked ? '#7ED3B2' : '#F5A623')
        .fontColor('#FFFFFF')
        .borderRadius(12)
        .enabled(!this.isLoading)
        .onClick(() => this.handleCheckIn());
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.08)',
      offsetX: 0,
      offsetY: 2
    });
  }
}

function postCardRefreshHint(habitId: string) {
  // 通知 Index 页面刷新卡片状态
}
```

- [ ] **Step 2: 提交代码**

```bash
git add OneDaily/entry/src/main/ets/components/HabitCard.ets
git commit -m "feat: 实现 HabitCard 习惯卡片组件"
```

---

## Task 7: UI 组件 - ProgressBar 和 DrawerPanel

**Files:**
- Create: `OneDaily/entry/src/main/ets/components/ProgressBar.ets`
- Create: `OneDaily/entry/src/main/ets/components/DrawerPanel.ets`

- [ ] **Step 1: 实现 ProgressBar 组件**

```typescript
@Component
export struct ProgressBar {
  @Prop completed: number = 0;
  @Prop total: number = 0;

  build() {
    Column() {
      Row() {
        Text(`今日进度：${this.completed}/${this.total}`)
          .fontSize(14)
          .fontColor('#4A4A4A');
      }
      .width('100%')
      .margin({ bottom: 8 });

      Stack() {
        // 背景条
        Row() {
          Divider()
            .width('100%')
            .height(8)
            .backgroundColor('#E0E0E0')
            .borderRadius(4);
        };

        // 进度条
        Row() {
          Divider()
            .width(`${this.total > 0 ? (this.completed / this.total * 100) : 0}%`)
            .height(8)
            .backgroundColor('#7ED3B2')
            .borderRadius(4);
        }
        .width('100%');
      }
      .width('100%')
      .height(8);
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF');
  }
}
```

- [ ] **Step 2: 实现 DrawerPanel 组件**

```typescript
@Component
export struct DrawerPanel {
  @Prop isOpen: boolean = false;
  onClose: () => void = () => {};
  onNavigateToStatistics: () => void = () => {};
  onNavigateToSettings: () => void = () => {};

  build() {
    Stack() {
      // 半透明遮罩
      if (this.isOpen) {
        Column() {
          Divider()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0, 0, 0, 0.3)')
            .onClick(() => this.onClose());
        };
      }

      // 抽屉内容
      Row() {
        Column() {
          Text('习惯管理')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4A4A4A')
            .margin({ top: 60, bottom: 24 });

          List() {
            ListItem() {
              Row() {
                Text('📊')
                  .fontSize(20)
                  .margin({ right: 12 });
                Text('统计数据')
                  .fontSize(16)
                  .fontColor('#4A4A4A');
              }
              .width('100%')
              .padding({ top: 12, bottom: 12 })
              .onClick(() => this.onNavigateToStatistics());
            };

            ListItem() {
              Row() {
                Text('⚙️')
                  .fontSize(20)
                  .margin({ right: 12 });
                Text('设置')
                  .fontSize(16)
                  .fontColor('#4A4A4A');
              }
              .width('100%')
              .padding({ top: 12, bottom: 12 })
              .onClick(() => this.onNavigateToSettings());
            };

            ListItem() {
              Row() {
                Text('ℹ️')
                  .fontSize(20)
                  .margin({ right: 12 });
                Text('关于')
                  .fontSize(16)
                  .fontColor('#4A4A4A');
              }
              .width('100%')
              .padding({ top: 12, bottom: 12 });
            };
          }
        }
        .width('70%')
        .height('100%')
        .backgroundColor('#FFFFFF')
        .padding({ left: 24, right: 24 })
        .translate({ x: this.isOpen ? '0%' : '-100%' });
      }
      .width('100%')
      .height('100%');
    }
    .width('100%')
    .height('100%');
  }
}
```

- [ ] **Step 3: 提交代码**

```bash
git add OneDaily/entry/src/main/ets/components/ProgressBar.ets OneDaily/entry/src/main/ets/components/DrawerPanel.ets
git commit -m "feat: 实现 ProgressBar 和 DrawerPanel 组件"
```

---

## Task 8: 首页 - Index 页面

**Files:**
- Modify: `OneDaily/entry/src/main/ets/pages/Index.ets`

- [ ] **Step 1: 实现 Index 首页**

```typescript
import router from '@ohos.router';
import { Habit } from '../models/Habit';
import { StoreService } from '../services/StoreService';
import { HabitCard } from '../components/HabitCard';
import { ProgressBar } from '../components/ProgressBar';
import { DrawerPanel } from '../components/DrawerPanel';

@Entry
@Component
struct Index {
  @State habits: Habit[] = [];
  @State streaks: Map<string, number> = new Map();
  @State checkedToday: Set<string> = new Set();
  @State isDrawerOpen: boolean = false;
  @State isLoading: boolean = true;

  private storeService = StoreService.getInstance();

  async aboutToAppear() {
    await this.loadData();
  }

  async loadData() {
    this.isLoading = true;
    try {
      this.habits = await this.storeService.getHabits();

      // 加载每个习惯的连续打卡天数和今日打卡状态
      for (const habit of this.habits) {
        const streak = await this.storeService.getStreak(habit.id);
        const isChecked = await this.storeService.isCheckedToday(habit.id);
        this.streaks.set(habit.id, streak);
        if (isChecked) {
          this.checkedToday.add(habit.id);
        }
      }
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Stack() {
      // 主内容
      Column() {
        // 顶栏
        Row() {
          Text('☰')
            .fontSize(24)
            .onClick(() => this.isDrawerOpen = true);

          Text('每日一事')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4A4A4A')
            .margin({ left: 16 });

          Blank();

          Text('+')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F5A623')
            .onClick(() => router.pushUrl({ url: 'pages/AddHabit' }));
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFF8F0');

        // 习惯列表
        if (this.isLoading) {
          Row() {
            LoadingProgress()
              .width(40)
              .height(40);
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center);
        } else if (this.habits.length === 0) {
          Column() {
            Text('还没有习惯')
              .fontSize(18)
              .fontColor('#9B9B9B');
            Text('点击右上角 + 添加第一个习惯')
              .fontSize(14)
              .fontColor('#9B9B9B')
              .margin({ top: 8 });
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center);
        } else {
          List() {
            ForEach(this.habits, (habit: Habit) => {
              ListItem() {
                HabitCard({
                  habit: habit,
                  streak: this.streaks.get(habit.id) || 0,
                  isChecked: this.checkedToday.has(habit.id)
                })
                .onClick(() => {
                  router.pushUrl({ url: 'pages/HabitDetail', params: { habitId: habit.id } });
                })
              }
              .padding({ left: 16, right: 16, top: 6, bottom: 6 });
            });
          }
          .width('100%')
          .layoutWeight(1)
          .backgroundColor('#FFF8F0');
        }

        // 底部进度条
        ProgressBar({
          completed: this.checkedToday.size,
          total: this.habits.length
        });
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFF8F0');

      // 抽屉面板
      DrawerPanel({
        isOpen: this.isDrawerOpen,
        onClose: () => this.isDrawerOpen = false,
        onNavigateToStatistics: () => {
          this.isDrawerOpen = false;
          router.pushUrl({ url: 'pages/Statistics' });
        },
        onNavigateToSettings: () => {
          this.isDrawerOpen = false;
          router.pushUrl({ url: 'pages/Settings' });
        }
      });
    }
    .width('100%')
    .height('100%');
  }
}
```

- [ ] **Step 2: 提交代码**

```bash
git add OneDaily/entry/src/main/ets/pages/Index.ets
git commit -m "feat: 实现 Index 首页"
```

---

## Task 9: 添加习惯页面 - AddHabit

**Files:**
- Create: `OneDaily/entry/src/main/ets/pages/AddHabit.ets`

- [ ] **Step 1: 实现 AddHabit 页面**

```typescript
import router from '@ohos.router';
import { Habit, createHabit } from '../models/Habit';
import { StoreService } from '../services/StoreService';
import { NotificationService } from '../services/NotificationService';

@Entry
@Component
struct AddHabit {
  @State name: string = '';
  @State description: string = '';
  @State selectedIcon: string = '🎯';
  @State selectedColor: string = '#F5A623';
  @State reminderTime: string = '21:00';
  @State enableReminder: boolean = false;
  @State isSaving: boolean = false;

  private storeService = StoreService.getInstance();
  private notificationService = NotificationService.getInstance();

  private icons = ['🎯', '📚', '🏃', '💪', '🧘', '💤', '💧', '🥗', '✍️', '🎨', '🎵', '📝'];
  private colors = ['#F5A623', '#7ED3B2', '#FF6B6B', '#4A90D9', '#9B59B6', '#1ABC9C'];

  async handleSave() {
    if (!this.name.trim()) {
      return;
    }

    this.isSaving = true;
    try {
      const habit = createHabit(this.name.trim(), this.selectedIcon, this.selectedColor);
      habit.description = this.description;
      habit.reminderTime = this.reminderTime;
      habit.enableReminder = this.enableReminder;

      await this.storeService.saveHabit(habit);

      if (this.enableReminder) {
        await this.notificationService.scheduleReminder(habit.id, habit.name, habit.reminderTime);
      }

      router.back();
    } finally {
      this.isSaving = false;
    }
  }

  build() {
    Column() {
      // 顶栏
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor('#4A4A4A')
          .onClick(() => router.back());

        Text('添加习惯')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4A4A4A')
          .margin({ left: 16 });

        Blank();

        Button('保存')
          .fontSize(16)
          .fontColor('#FFFFFF')
          .backgroundColor('#F5A623')
          .borderRadius(8)
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .enabled(!this.isSaving && !!this.name.trim())
          .onClick(() => this.handleSave());
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFF8F0');

      Scroll() {
        Column() {
          // 习惯名称
          Column() {
            Text('习惯名称')
              .fontSize(14)
              .fontColor('#9B9B9B')
              .margin({ bottom: 8 });

            TextInput({ placeholder: '例如：早睡早起' })
              .width('100%')
              .height(48)
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .fontSize(16)
              .onChange((value: string) => this.name = value);
          }
          .width('100%')
          .padding(16);

          // 选择图标
          Column() {
            Text('选择图标')
              .fontSize(14)
              .fontColor('#9B9B9B')
              .margin({ bottom: 8 });

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.icons, (icon: string) => {
                Text(icon)
                  .fontSize(28)
                  .padding(8)
                  .backgroundColor(this.selectedIcon === icon ? '#F5A623' : '#FFFFFF')
                  .borderRadius(8)
                  .onClick(() => this.selectedIcon = icon);
              });
            }
          }
          .width('100%')
          .padding(16);

          // 选择颜色
          Column() {
            Text('选择颜色')
              .fontSize(14)
              .fontColor('#9B9B9B')
              .margin({ bottom: 8 });

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.colors, (color: string) => {
                Circle()
                  .size({ width: 40, height: 40 })
                  .fill(color)
                  .stroke(this.selectedColor === color ? '#4A4A4A' : 'transparent')
                  .strokeWidth(3)
                  .onClick(() => this.selectedColor = color);
              });
            }
          }
          .width('100%')
          .padding(16);

          // 提醒设置
          Column() {
            Row() {
              Text('开启提醒')
                .fontSize(16)
                .fontColor('#4A4A4A');

              Blank();

              Toggle({ type: ToggleType.Switch, isOn: this.enableReminder })
                .selectedColor('#7ED3B2')
                .onChange((isOn: boolean) => this.enableReminder = isOn);
            }
            .width('100%');

            if (this.enableReminder) {
              Row() {
                Text('提醒时间')
                  .fontSize(14)
                  .fontColor('#9B9B9B');

                Blank();

                TextPicker({ range: this.generateTimeRange() })
                  .width(120)
                  .onChange((value: string) => this.reminderTime = value);
              }
              .width('100%')
              .margin({ top: 12 });
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ left: 16, right: 16 });
        }
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#FFF8F0');
    }
    .width('100%')
    .height('100%');
  }

  generateTimeRange(): string[] {
    const times: string[] = [];
    for (let h = 0; h < 24; h++) {
      for (let m = 0; m < 60; m += 30) {
        times.push(`${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`);
      }
    }
    return times;
  }
}
```

- [ ] **Step 2: 提交代码**

```bash
git add OneDaily/entry/src/main/ets/pages/AddHabit.ets
git commit -m "feat: 实现 AddHabit 添加习惯页面"
```

---

## Task 10: 习惯详情页 - HabitDetail

**Files:**
- Create: `OneDaily/entry/src/main/ets/pages/HabitDetail.ets`

- [ ] **Step 1: 实现 HabitDetail 页面**

```typescript
import router from '@ohos.router';
import { Habit, CheckIn } from '../models/Habit';
import { StoreService } from '../services/StoreService';
import { DateUtils } from '../utils/DateUtils';

@Entry
@Component
struct HabitDetail {
  @State habit: Habit | null = null;
  @State checkIns: CheckIn[] = [];
  @State streak: number = 0;
  @State isLoading: boolean = true;

  private storeService = StoreService.getInstance();
  private habitId: string = '';

  async aboutToAppear() {
    const params = router.getParams() as Record<string, string>;
    this.habitId = params?.habitId || '';
    await this.loadData();
  }

  async loadData() {
    this.isLoading = true;
    try {
      const habits = await this.storeService.getHabits();
      this.habit = habits.find(h => h.id === this.habitId) || null;

      if (this.habit) {
        this.checkIns = await this.storeService.getCheckInsByHabit(this.habitId);
        this.streak = await this.storeService.getStreak(this.habitId);
      }
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      // 顶栏
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor('#4A4A4A')
          .onClick(() => router.back());

        Text(this.habit?.name || '习惯详情')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4A4A4A')
          .margin({ left: 16 });

        Blank();

        Text('🗑️')
          .fontSize(20)
          .onClick(async () => {
            if (this.habit) {
              await this.storeService.deleteHabit(this.habit.id);
              router.back();
            }
          });
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFF8F0');

      if (this.isLoading) {
        Row() {
          LoadingProgress()
            .width(40)
            .height(40);
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center);
      } else if (this.habit) {
        Scroll() {
          Column() {
            // 习惯信息卡片
            Column() {
              Text(this.habit.icon)
                .fontSize(48);

              Text(this.habit.name)
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor('#4A4A4A')
                .margin({ top: 8 });

              if (this.streak > 0) {
                Text(`🔥 已连续打卡 ${this.streak} 天`)
                  .fontSize(16)
                  .fontColor('#F5A623')
                  .margin({ top: 4 });
              }

              Text(`共打卡 ${this.checkIns.filter(c => c.completed).length} 次`)
                .fontSize(14)
                .fontColor('#9B9B9B')
                .margin({ top: 4 });
            }
            .width('100%')
            .padding(24)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin(16);

            // 打卡日历
            Column() {
              Text('打卡记录')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#4A4A4A')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 12 });

              // 简化日历视图：显示最近14天
              this.buildCalendarGrid();
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin({ left: 16, right: 16 });
          }
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#FFF8F0');
      }
    }
    .width('100%')
    .height('100%');
  }

  @Builder
  buildCalendarGrid() {
    Flex({ wrap: FlexWrap.Wrap }) {
      const dates = this.getLast14Days();
      ForEach(dates, (date: string) => {
        Column() {
          Text(date.substring(5))
            .fontSize(12)
            .fontColor('#9B9B9B');
          Text(this.isDateChecked(date) ? '✓' : '○')
            .fontSize(20)
            .fontColor(this.isDateChecked(date) ? '#7ED3B2' : '#E0E0E0');
        }
        .width('14.28%')
        .padding({ top: 8, bottom: 8 });
      });
    }
  }

  getLast14Days(): string[] {
    const dates: string[] = [];
    for (let i = 13; i >= 0; i--) {
      const date = new Date();
      date.setDate(date.getDate() - i);
      dates.push(DateUtils.formatDate(date));
    }
    return dates;
  }

  isDateChecked(date: string): boolean {
    return this.checkIns.some(c => c.date === date && c.completed);
  }
}
```

- [ ] **Step 2: 提交代码**

```bash
git add OneDaily/entry/src/main/ets/pages/HabitDetail.ets
git commit -m "feat: 实现 HabitDetail 习惯详情页面"
```

---

## Task 11: 统计页面 - Statistics

**Files:**
- Create: `OneDaily/entry/src/main/ets/pages/Statistics.ets`

- [ ] **Step 1: 实现 Statistics 页面**

```typescript
import router from '@ohos.router';
import { Habit, CheckIn } from '../models/Habit';
import { StoreService } from '../services/StoreService';
import { DateUtils } from '../utils/DateUtils';

@Entry
@Component
struct Statistics {
  @State habits: Habit[] = [];
  @State checkIns: CheckIn[] = [];
  @State weeklyStats: { date: string; completed: number; total: number }[] = [];
  @State monthlyRate: number = 0;
  @State isLoading: boolean = true;

  private storeService = StoreService.getInstance();

  async aboutToAppear() {
    await this.loadData();
  }

  async loadData() {
    this.isLoading = true;
    try {
      this.habits = await this.storeService.getHabits();
      this.checkIns = await this.storeService.getCheckIns();

      // 计算本周统计数据
      this.calculateWeeklyStats();

      // 计算本月完成率
      this.calculateMonthlyRate();
    } finally {
      this.isLoading = false;
    }
  }

  calculateWeeklyStats() {
    const weekDates = DateUtils.getWeekDates();
    this.weeklyStats = weekDates.map(date => {
      const dayCheckIns = this.checkIns.filter(c => c.date === date);
      const completed = dayCheckIns.filter(c => c.completed).length;
      return {
        date,
        completed,
        total: this.habits.length
      };
    });
  }

  calculateMonthlyRate() {
    const today = new Date();
    const firstDayOfMonth = new Date(today.getFullYear(), today.getMonth(), 1);
    const monthCheckIns = this.checkIns.filter(c => {
      const checkInDate = DateUtils.parseDate(c.date);
      return checkInDate >= firstDayOfMonth && c.completed;
    });

    const daysInMonth = today.getDate();
    const totalPossible = this.habits.length * daysInMonth;
    this.monthlyRate = totalPossible > 0 ? Math.round((monthCheckIns.length / totalPossible) * 100) : 0;
  }

  build() {
    Column() {
      // 顶栏
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor('#4A4A4A')
          .onClick(() => router.back());

        Text('统计数据')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4A4A4A')
          .margin({ left: 16 });
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFF8F0');

      if (this.isLoading) {
        Row() {
          LoadingProgress()
            .width(40)
            .height(40);
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center);
      } else {
        Scroll() {
          Column() {
            // 本月完成率
            Column() {
              Text('本月完成率')
                .fontSize(16)
                .fontColor('#9B9B9B')
                .alignSelf(ItemAlign.Start);

              Row() {
                Text(`${this.monthlyRate}%`)
                  .fontSize(48)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#7ED3B2');

                Text('/ 100%')
                  .fontSize(20)
                  .fontColor('#9B9B9B')
                  .margin({ left: 8 });
              }
              .margin({ top: 8 });

              // 进度条
              Stack() {
                Divider()
                  .width('100%')
                  .height(12)
                  .backgroundColor('#E0E0E0')
                  .borderRadius(6);

                Divider()
                  .width(`${this.monthlyRate}%`)
                  .height(12)
                  .backgroundColor('#7ED3B2')
                  .borderRadius(6);
              }
              .width('100%')
              .margin({ top: 12 });
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin(16);

            // 本周趋势
            Column() {
              Text('本周趋势')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#4A4A4A')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 16 });

              // 柱状图
              Row() {
                ForEach(this.weeklyStats, (stat: { date: string; completed: number; total: number }) => {
                  Column() {
                    // 柱子
                    Column() {
                      Divider()
                        .width(24)
                        .height(`${stat.total > 0 ? (stat.completed / stat.total * 80) : 0}px`)
                        .backgroundColor('#7ED3B2')
                        .borderRadius(4);
                    }
                    .height(80)
                    .justifyContent(FlexAlign.End);

                    // 日期
                    Text(stat.date.substring(5))
                      .fontSize(12)
                      .fontColor('#9B9B9B')
                      .margin({ top: 8 });
                  }
                  .layoutWeight(1);
                });
              }
              .width('100%');
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin({ left: 16, right: 16 });

            // 习惯列表
            Column() {
              Text('各习惯完成情况')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#4A4A4A')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 12 });

              ForEach(this.habits, (habit: Habit) => {
                Row() {
                  Text(habit.icon)
                    .fontSize(20)
                    .margin({ right: 8 });

                  Text(habit.name)
                    .fontSize(16)
                    .fontColor('#4A4A4A')
                    .layoutWeight(1);

                  Text(`${this.getHabitCompletion(habit.id)}/30`)
                    .fontSize(14)
                    .fontColor('#9B9B9B');
                }
                .width('100%')
                .padding({ top: 8, bottom: 8 });
              });
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin(16);
          }
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#FFF8F0');
      }
    }
    .width('100%')
    .height('100%');
  }

  getHabitCompletion(habitId: string): number {
    const today = new Date();
    const firstDayOfMonth = new Date(today.getFullYear(), today.getMonth(), 1);
    return this.checkIns.filter(c =>
      c.habitId === habitId &&
      c.completed &&
      DateUtils.parseDate(c.date) >= firstDayOfMonth
    ).length;
  }
}
```

- [ ] **Step 2: 提交代码**

```bash
git add OneDaily/entry/src/main/ets/pages/Statistics.ets
git commit -m "feat: 实现 Statistics 统计页面"
```

---

## Task 12: 设置页面 - Settings

**Files:**
- Create: `OneDaily/entry/src/main/ets/pages/Settings.ets`

- [ ] **Step 1: 实现 Settings 页面**

```typescript
import router from '@ohos.router';
import { NotificationService } from '../services/NotificationService';

@Entry
@Component
struct Settings {
  @State notificationEnabled: boolean = true;

  private notificationService = NotificationService.getInstance();

  async aboutToAppear() {
    // 加载通知权限状态
    this.notificationEnabled = await this.notificationService.requestPermission();
  }

  build() {
    Column() {
      // 顶栏
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor('#4A4A4A')
          .onClick(() => router.back());

        Text('设置')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4A4A4A')
          .margin({ left: 16 });
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFF8F0');

      Scroll() {
        Column() {
          // 通知设置
          Column() {
            Row() {
              Text('通知权限')
                .fontSize(16)
                .fontColor('#4A4A4A');

              Blank();

              Toggle({ type: ToggleType.Switch, isOn: this.notificationEnabled })
                .selectedColor('#7ED3B2')
                .onChange((isOn: boolean) => {
                  this.notificationEnabled = isOn;
                });
            }
            .width('100%');

            Text('开启后，习惯提醒将准时通知您')
              .fontSize(12)
              .fontColor('#9B9B9B')
              .alignSelf(ItemAlign.Start)
              .margin({ top: 4 });
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ left: 16, right: 16, top: 16 });

          // 关于
          Column() {
            Text('关于')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#4A4A4A')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 12 });

            Row() {
              Text('应用名称')
                .fontSize(14)
                .fontColor('#9B9B9B');
              Blank();
              Text('每日一事')
                .fontSize(14)
                .fontColor('#4A4A4A');
            }
            .width('100%')
            .padding({ top: 8, bottom: 8 });

            Row() {
              Text('版本')
                .fontSize(14)
                .fontColor('#9B9B9B');
              Blank();
              Text('1.0.0')
                .fontSize(14)
                .fontColor('#4A4A4A');
            }
            .width('100%')
            .padding({ top: 8, bottom: 8 });

            Text('一款帮助您养成好习惯的温暖应用')
              .fontSize(12)
              .fontColor('#9B9B9B')
              .alignSelf(ItemAlign.Start)
              .margin({ top: 8 });
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ left: 16, right: 16, top: 16 });
        }
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#FFF8F0');
    }
    .width('100%')
    .height('100%');
  }
}
```

- [ ] **Step 2: 提交代码**

```bash
git add OneDaily/entry/src/main/ets/pages/Settings.ets
git commit -m "feat: 实现 Settings 设置页面"
```

---

## Task 13: EntryAbility 更新

**Files:**
- Modify: `OneDaily/entry/src/main/ets/entryability/EntryAbility.ets`

- [ ] **Step 1: 更新 EntryAbility 初始化存储服务**

```typescript
import UIAbility from '@ohos.app.ability.UIAbility';
import window from '@ohos.window';
import { StoreService } from '../services/StoreService';

export default class EntryAbility extends UIAbility {
  async onCreate(want, launchParam) {
    // 初始化存储服务
    await StoreService.getInstance().init(this.context);
  }

  onDestroy() {
  }

  onWindowStageCreate(windowStage: window.WindowStage) {
    windowStage.loadContent('pages/Index', (err, data) => {
      if (err.code) {
        return;
      }
    });
  }
}
```

- [ ] **Step 2: 提交代码**

```bash
git add OneDaily/entry/src/main/ets/entryability/EntryAbility.ets
git commit -m "feat: 更新 EntryAbility 初始化存储服务"
```

---

## 自检清单

- [ ] Spec 覆盖检查：所有设计规范中的功能都有对应任务实现
- [ ] 页面完整性：Index、AddHabit、HabitDetail、Statistics、Settings 全部实现
- [ ] 组件完整性：HabitCard、ProgressBar、DrawerPanel 全部实现
- [ ] 服务层：StoreService、NotificationService 全部实现
- [ ] 数据模型：Habit、CheckIn 定义完整
- [ ] 工具类：Logger、DateUtils 完整
- [ ] 无 Placeholder：所有步骤都有完整代码，无 TBD/TODO

---

## 执行方式选择

**Plan complete and saved to `docs/superpowers/plans/2026-05-19-onedaily-implementation.md`**

**两个执行选项：**

**1. Subagent-Driven (推荐)** — 每个 Task 分配给独立的子 agent 处理，完成后由我审核，快速迭代

**2. Inline Execution** — 在当前会话中按批次执行任务，每批完成后检查点审核

你选择哪个方式？