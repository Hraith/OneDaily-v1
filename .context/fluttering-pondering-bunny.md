# Improve CLAUDE.md for OneDaily

## Context

`CLAUDE.md` already exists at the project root and is a solid baseline for the original habit-tracker: build commands, page structure, `StoreService` / `NotificationService`, `Habit` / `CheckIn` models, components, storage keys, design palette, testing, and linting. It was written before two features landed:

1. **AI Tips** (`TipService` + `AiConfig` + `TipPresets`) — calls an LLM provider per habit, falls back to keyword-matched Chinese tips.
2. **Badge / achievement system** (`Badge` + `HabitBadges` + `BADGE_DEFINITIONS` + `BadgeItem` + `StoreService` badge methods) — per-habit streak (7/30/100 days) and count (30/100/365) badges, unlocked on check-in.

Both features are already implemented and merged; the docs are stale. New files (`config/`, `TipService.ets`, `BadgeItem.ets`, `entrybackupability/EntryBackupAbility.ets`) are completely undocumented. Several inconsistencies and one security concern (committed API key) are also worth flagging so future Claude instances don't waste time rediscovering them.

Goal: bring `CLAUDE.md` up to date without rewriting what already works, and surface the gotchas.

## Recommended Changes

Edit `E:\Projects\openHarmony\OneDaily\CLAUDE.md` in place. Keep the existing structure and the prefix text. Apply edits to the corresponding existing sections rather than duplicating content.

### 1. Update "Entry Point" — mention backup ability

Add one bullet under the existing `EntryAbility` entry:

- `entryability/EntryAbility.ets` — App lifecycle, initializes `StoreService` in `onCreate`
- `entrybackupability/EntryBackupAbility.ets` — `BackupExtensionAbility` stub (no-op `onBackup` / `onRestore`); wired in `module.json5` via `backup_config` profile

### 2. Replace "Core Services" with the expanded set

- `services/StoreService.ets` — Singleton persistence via `@ohos.data.preferences` (prefs name `'onedaily'`). Must call `init(context)` before use; `ensureInit()` pattern handles late callers. Public API: `getHabits / saveHabit / deleteHabit / getCheckIns / checkIn(habitId, date, completed?) / getCheckInsByHabit / isCheckedToday / getStreak / getHabitBadges / updateHabitBadges / initBadgesForHabit`. `saveHabit` auto-seeds badges for new habits; `checkIn` triggers `updateHabitBadges` so badges unlock reactively.
- `services/NotificationService.ets` — `requestPermission()`, `scheduleReminder(habitId, habitName, time)`, `cancelReminder(habitId)`. Notification id is derived from a string `hashCode(habitId)`.
- `services/TipService.ets` — Singleton (`getInstance()`) returning a 20-char tip per habit. `updateConfig(AiConfig)` swaps provider. `getTip(habit)` tries the configured AI provider (5 s HTTP timeout via `@ohos.net.http`), then falls back to `getPresetTip(habit.name)` on any error or non-string response. Default-exported.

### 3. Add a new "Configuration" section between "Core Services" and "Data Models"

- `config/AiConfig.ets` — `AiProvider = 'mock' | 'minimax' | 'wenxin' | 'openai' | 'volcengine' | 'deepseek'`. `AiConfig { provider, apiKey, baseUrl, model }`. `DEFAULT_AI_CONFIG` ships with `provider: 'deepseek'` and a hardcoded `apiKey` — **do not treat the default key as secret; rotate it before shipping any build that hits a real endpoint.**
- `config/TipPresets.ets` — `getPresetTip(habitName)` does a case-insensitive `includes` match against six keyword groups (运动/读书/早起/喝水/冥想/学习). `DEFAULT_TIP = '完成比完美更重要，继续加油'` for unmatched names.

Provider URL routing (worth recording because each provider has a different path):
- `minimax` → `${baseUrl}/v1/text/chatcompletion_v2` (response: `choices[0].messages[0].content`)
- `wenxin` → `${baseUrl}/rpc/2.0/ai_custom/v1/wenxinworkshop/chat/completions`
- `openai` → `${baseUrl}/v1/chat/completions`
- `volcengine` / `deepseek` → `${baseUrl}/chat/completions` (response: `choices[0].message.content`)

### 4. Update "Data Models"

Add to `models/Habit.ets` summary:

- `Badge { id, name, icon, type: 'streak' | 'count', threshold, unlockedAt }` — `unlockedAt === 0` means locked
- `HabitBadges { habitId, badges: Badge[] }`
- `BADGE_DEFINITIONS` — exported constant: streak 7 / 30 / 100 + count 30 / 100 / 365 (`初起步 / 小成 / 大成 / 30次 / 100次 / 365次`)
- `createHabitBadges(habitId): HabitBadges` — deep-copies `BADGE_DEFINITIONS` with `unlockedAt = 0`
- `createHabit(name, icon?, color?)` factory unchanged

### 5. Update "Components"

Add `components/BadgeItem.ets` — 80vp-wide column: icon (emoji from id → 🏃/🔥/🌟/📝 map, not from `Badge.icon`), name, status label "已解锁" (mint `#7ED3B2`) or "进行中" (grey `#CCCCCC`). Locked items greyed out; unlocked items show orange `#F5A623` icon.

Note: `BadgeItem` accepts a `currentValue` prop that is currently unused — don't rely on it being passed.

### 6. Extend "Storage Keys" table

Append one row:

| Key | Type | Description |
|-----|------|-------------|
| `habit_badges` | `HabitBadges[]` | All badge states, one entry per habit |

### 7. Add a new "Known Caveats" section at the end

Brief, scannable list of inconsistencies that future instances will trip over:

- **`components/ProgressBar.ets` and `components/DrawerPanel.ets` are not used.** `pages/Index.ets` re-implements both inline (drawer ~lines 230–287, progress bar ~lines 340–363). Prefer updating the inline copies when touching that page, or extract before reusing.
- **`generateTimeRange()` is duplicated** in `pages/AddHabit.ets` and `pages/HabitDetail.ets` — should live in `utils/DateUtils.ets`.
- **`NotificationService.scheduleReminder` does not actually schedule.** It calls `notificationManager.publish` immediately; the `time` parameter is ignored. Any "remind me at 21:00" expectation is wrong.
- **Committed AI API key.** `config/AiConfig.ets` ships `DEFAULT_AI_CONFIG.apiKey` in source. Treat it as exposed; externalize or rotate before real use.
- **`BadgeItem.currentValue` prop is unused** — kept for a future progress bar, don't depend on it.
- **`Index.ets` polls `StoreService.isInitialized()`** in `aboutToAppear` — `EntryAbility.onCreate` kicks off `init`, but the home page must still wait. Don't move that wait into a one-shot promise without re-checking the flag.
- **No tests cover domain logic.** `entry/src/test/LocalUnit.test.ets` and `entry/src/ohosTest/Ability.test.ets` are template stubs (single `assertContain`). Add real coverage when extending services.

### 8. Items to explicitly NOT add

Per `/init` guidance ("avoid obvious / easily discoverable / generic" content), keep these out:

- Per-component prop tables and per-file line ranges (the file map already tells future instances where to look; the API summary in §2 is enough).
- "Run a single test" commands — only `hvigor test` works, and the test suite is empty.
- README content — there is no project README.
- Cursor / Copilot rules — none exist in the repo.
- The full `module.json5` / `build-profile.json5` contents — visible via standard tools.
- Generic OpenHarmony / ArkTS tips.

## Files to Modify

Only one file changes: `E:\Projects\openHarmony\OneDaily\CLAUDE.md`.

Reference files (read-only, used to validate the changes):

- `entry/src/main/ets/services/StoreService.ets` — confirms storage keys and badge methods
- `entry/src/main/ets/services/TipService.ets` — confirms provider routing
- `entry/src/main/ets/config/AiConfig.ets` and `config/TipPresets.ets` — confirms AI config surface
- `entry/src/main/ets/models/Habit.ets` — confirms Badge / HabitBadges / BADGE_DEFINITIONS
- `entry/src/main/ets/components/BadgeItem.ets` — confirms icon override behavior
- `entry/src/main/ets/entrybackupability/EntryBackupAbility.ets` — confirms backup ability stub
- `docs/superpowers/specs/2026-05-22-onedaily-ai-tips-design.md` and `2026-05-22-onedaily-badge-design.md` — source of truth for feature intent

## Verification

After the edit:

1. **Read the file back** end-to-end (`Read CLAUDE.md`) and confirm:
   - Existing sections (build commands, design palette, storage keys table) are intact
   - New "Configuration" section is present between "Core Services" and "Data Models"
   - "Storage Keys" table now has 3 rows (`habits`, `checkins`, `habit_badges`)
   - "Known Caveats" section is at the bottom
   - No stale claims (e.g., no claim that `NotificationService.scheduleReminder` honors `time`)
2. **Spot-check claims against source** — confirm `HABIT_BADGES_KEY = 'habit_badges'`, `DEFAULT_AI_CONFIG.provider = 'deepseek'`, `BadgeItem` ignored prop, and the `generateTimeRange` duplication by re-reading the listed files.
3. **Confirm no fabricated info** — every line in the new content traces to a file read in this planning pass.