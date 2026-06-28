# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

OneDaily is an OpenHarmony (ArkUI/ArkTS) habit tracking app that helps users build daily habits with check-in tracking, streaks, and reminders.

**Framework:** OpenHarmony ArkUI (stage mode)
**Language:** ArkTS
**Build System:** Hvigor

## Build Commands

```bash
# Debug build
hvigor build --mode module -p product=phone -k debug

# Release build
hvigor build --mode module -p product=phone -k release

# Clean build artifacts
hvigor clean
```

## Architecture

### Entry Point
- `entry/src/main/ets/entryability/EntryAbility.ets` — App lifecycle, initializes StoreService in `onCreate`
- `entry/src/main/ets/entrybackupability/EntryBackupAbility.ets` — `BackupExtensionAbility` stub (no-op `onBackup`/`onRestore`); wired in `module.json5` via the `backup_config` profile

### Page Structure (declarative routing via `@ohos.router`)
- `pages/Index.ets` — Home screen with habit cards, drawer navigation, progress bar
- `pages/HabitDetail.ets` — Single habit calendar view, reminder settings, delete
- `pages/AddHabit.ets` — Create new habit with icon, color, reminder
- `pages/Statistics.ets` — Weekly/monthly completion stats
- `pages/Settings.ets` — Notification permission toggle, about info

### Core Services
- `services/StoreService.ets` — Singleton persistence via `@ohos.data.preferences` (prefs name `'onedaily'`). Must call `init(context)` before use; `ensureInit()` handles late callers. Public API: `getHabits / saveHabit / deleteHabit / getCheckIns / checkIn(habitId, date, completed?) / getCheckInsByHabit / isCheckedToday / getStreak / getHabitBadges / updateHabitBadges / initBadgesForHabit`. `saveHabit` auto-seeds badges for new habits; `checkIn` triggers `updateHabitBadges` so badges unlock reactively.
- `services/NotificationService.ets` — `requestPermission()`, `scheduleReminder(habitId, habitName, time)`, `cancelReminder(habitId)`. Notification id is derived from a string `hashCode(habitId)`. Uses `@ohos.notificationManager`.
- `services/TipService.ets` — Singleton (`getInstance()`) returning a 20-char tip per habit. `updateConfig(AiConfig)` swaps provider. `getTip(habit)` tries the configured AI provider over `@ohos.net.http` (5 s timeout), then falls back to `getPresetTip(habit.name)` on any error or non-string response. Default-exported.

### Data Models
- `models/Habit.ets` — Defines `Habit` and `CheckIn` interfaces, the `Badge { id, name, icon, type: 'streak' | 'count', threshold, unlockedAt }` and `HabitBadges { habitId, badges }` interfaces, the exported `BADGE_DEFINITIONS` array (streak 7/30/100 + count 30/100/365: 初起步 / 小成 / 大成 / 30次 / 100次 / 365次), `createHabit()` factory, and `createHabitBadges(habitId)` which deep-copies `BADGE_DEFINITIONS` with `unlockedAt = 0` (locked sentinel)
- `utils/DateUtils.ets` — Date formatting (`YYYY-MM-DD`), streak calculation helpers
- `utils/Logger.ets` — Wraps `console` with ` Logger.info/error`

### Configuration
- `config/AiConfig.ets` — `AiProvider = 'mock' | 'minimax' | 'wenxin' | 'openai' | 'volcengine' | 'deepseek'`. `AiConfig { provider, apiKey, baseUrl, model }`. `DEFAULT_AI_CONFIG` ships with `provider: 'deepseek'` and a hardcoded `apiKey` — **do not treat the default key as secret; rotate or externalize it before shipping any build that hits a real endpoint.**
- `config/TipPresets.ets` — `getPresetTip(habitName)` does a case-insensitive `includes` match against six Chinese keyword groups (运动/读书/早起/喝水/冥想/学习). Unmatched names fall back to `DEFAULT_TIP = '完成比完美更重要，继续加油'`.

Provider URL routing used by `TipService` (each provider has a different path/response shape):
- `minimax` → `${baseUrl}/v1/text/chatcompletion_v2` (response: `choices[0].messages[0].content`)
- `wenxin` → `${baseUrl}/rpc/2.0/ai_custom/v1/wenxinworkshop/chat/completions`
- `openai` → `${baseUrl}/v1/chat/completions`
- `volcengine` / `deepseek` → `${baseUrl}/chat/completions` (response: `choices[0].message.content`)

### Components
- `components/HabitCard.ets` — Card with icon, name, streak badge, check-in button
- `components/ProgressBar.ets` — Bottom progress indicator (completed/total)
- `components/DrawerPanel.ets` — Side drawer navigation
- `components/BadgeItem.ets` — 80vp-wide column rendered horizontally inside `HabitDetail`: emoji icon (sourced from an id→emoji map inside the component, not from `Badge.icon`), badge name, status label "已解锁" (mint `#7ED3B2`) or "进行中" (grey `#CCCCCC`). Unlocked items show the orange `#F5A623` icon. Note: the `currentValue` prop is declared but currently unused.

### Storage Keys
| Key | Type | Description |
|-----|------|-------------|
| `habits` | `Habit[]` | All habits |
| `checkins` | `CheckIn[]` | All check-in records |
| `habit_badges` | `HabitBadges[]` | All badge states, one entry per habit (seeded on habit creation) |

## Design System

**Color Palette:**
- Background: `#FFF8F0` (warm cream)
- Primary: `#F5A623` (warm orange)
- Success/Mint: `#7ED3B2`
- Text primary: `#4A4A4A`
- Text secondary: `#9B9B9B`
- Danger: `#FF6B6B`
- Card background: `#FFFFFF`

**Corner Radii:**
- Cards: 16px
- Buttons: 12px
- Input fields: 8px

## Testing

Unit tests use `@ohos/hypium`. Test files:
- `entry/src/test/` — Local unit tests
- `entry/src/ohosTest/ets/test/` — Device/ability tests

```bash
# Run tests (via hvigor)
hvigor test
```

## Code Linting

Linting is configured in `code-linter.json5` with TypeScript-ESLint rules and security plugins. Target files: `**/*.ets`, ignore `oh_modules/`, `build/`, `.preview/`.

## Known Caveats

Inconsistencies and latent bugs that future work will trip over:

- **`components/ProgressBar.ets` and `components/DrawerPanel.ets` are not used by `pages/Index.ets`.** The home page inlines its own drawer and progress bar instead. Prefer editing the inline copies when touching `Index.ets`, or refactor to the shared components before reuse.
- **`generateTimeRange()` is duplicated** in `pages/AddHabit.ets` and `pages/HabitDetail.ets` — should live in `utils/DateUtils.ets`.
- **`NotificationService.scheduleReminder` does not actually schedule.** It calls `notificationManager.publish` immediately; the `time` parameter is ignored. Any "remind me at 21:00" expectation is wrong today.
- **Committed AI API key in source.** `config/AiConfig.ets` ships `DEFAULT_AI_CONFIG.apiKey` in the repo. Treat it as exposed; externalize or rotate before real use.
- **`BadgeItem.currentValue` prop is declared but unused** — kept for a future progress bar; don't depend on it being passed or rendered.
- **`pages/Index.ets` polls `StoreService.isInitialized()`** in `aboutToAppear` because `EntryAbility.onCreate` kicks off async init. Don't collapse that wait into a single resolved promise without re-checking the flag.
- **No tests cover domain logic.** `entry/src/test/LocalUnit.test.ets` and `entry/src/ohosTest/Ability.test.ets` are template stubs (a single `assertContain` each). Add real coverage when extending services.