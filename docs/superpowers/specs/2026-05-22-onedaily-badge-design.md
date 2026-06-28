# 徽章成就系统设计方案

## 一、整体定位

每个习惯独立的徽章成就系统，基于该习惯的连续打卡天数和累计打卡次数解锁。展示在习惯详情页，以横向滚动列表呈现，已解锁和未解锁徽章混排。

## 二、徽章定义

### 连续天数徽章

| 徽章 ID | 名称 | 图标 | 条件（连续天数） |
|---------|------|------|------------------|
| streak_7 | 初起步 | 🏃 | 7 天 |
| streak_30 | 小成 | 🔥 | 30 天 |
| streak_100 | 大成 | 🌟 | 100 天 |

### 累计次数徽章

| 徽章 ID | 名称 | 图标 | 条件（累计次数） |
|---------|------|------|------------------|
| count_30 | 30次 | 📝 | 30 次 |
| count_100 | 100次 | 📝 | 100 次 |
| count_365 | 365次 | 📝 | 365 次 |

## 三、数据模型

```typescript
interface Badge {
  id: string;           // 格式: "streak_7", "count_30"
  name: string;         // 显示名称，如"初起步"
  icon: string;         // emoji
  type: 'streak' | 'count';
  threshold: number;    // 7, 30, 100, 30, 100, 365
  unlockedAt: number;   // 解锁时间戳，0 表示未解锁
}

interface HabitBadges {
  habitId: string;
  badges: Badge[];
}
```

### 徽章存储

在 `StoreService` 中新增 `HABIT_BADGES_KEY = 'habit_badges'`，存储结构为 `HabitBadges[]`。每次打卡后更新该习惯的徽章状态。

## 四、解锁逻辑

- **streak 类徽章**：调用 `StoreService.getStreak(habitId)`，返回值 ≥ threshold 时解锁
- **count 类徽章**：扫描 `CheckIn[]` 中该习惯 `completed=true` 的记录数，达到 threshold 时解锁
- 解锁时记录时间戳 `Date.now()`
- 已解锁徽章不解锁（状态不可逆）

## 五、徽章初始化

创建新习惯时，为其初始化一套空徽章（所有 `unlockedAt = 0`）。在 `StoreService.saveHabit()` 时一并保存徽章初始状态。

## 六、UI 布局

在 `HabitDetail.ets` 的「打卡记录卡片」下方新增「徽章成就卡片」：

```
┌─────────────────────────────────────┐
│  🏆 徽章成就                         │
├─────────────────────────────────────┤
│  🏃 初起步    🔥 小成     📝 30次   │  ← 横向滚动
│  已解锁      已解锁     进行中     │
│                        ●●○○○       │  ← 进度点（仅未解锁显示）
└─────────────────────────────────────┘
```

### 样式规则

- **已解锁徽章**：图标 + 名称正常颜色（`#4A4A4A`），图标下方显示"已解锁"小字
- **未解锁徽章**：整体灰色（`#CCCCCC`），图标下方显示进度点
  - 进度点：streak 类显示连续天数进度（如 `●●●○○○` = 3/7），count 类显示次数进度（如 `●●●○○○○○○○○○` = 3/30）
  - 圆点填充 `●` 用主色 `#F5A623`，空心 `○` 用灰色 `#E0E0E0`
- **横向滚动容器**：`List` + `listDirection(Horizontal)`，高度固定，内容超出时滚动
- **单个徽章项**：Column 布局，宽度 80vp，图标 32px，名称 12px

## 七、服务层变更

### StoreService 新增方法

```typescript
// 获取某习惯的徽章状态
async getHabitBadges(habitId: string): Promise<HabitBadges>;

// 更新某习惯的徽章状态（打卡后调用）
async updateHabitBadges(habitId: string): Promise<void>;
```

### updateHabitBadges 内部逻辑

1. 获取当前徽章列表
2. 遍历徽章，对每个 `unlockedAt === 0` 的徽章计算是否满足解锁条件
3. 满足则设置 `unlockedAt = Date.now()`
4. 保存回 preferences

## 八、文件变更

| 文件 | 变更 |
|------|------|
| `models/Habit.ets` | 新增 `Badge`、`HabitBadges` 接口 |
| `services/StoreService.ets` | 新增 `HABIT_BADGES_KEY`、`getHabitBadges`、`updateHabitBadges` |
| `pages/HabitDetail.ets` | 新增徽章展示卡片区域 |
| `components/BadgeItem.ets` | 新增单个徽章组件 |

## 九、不涉及的变更

- 不修改打卡核心逻辑
- 不修改首页和其他页面
- 不涉及数据迁移（徽章随新习惯创建）