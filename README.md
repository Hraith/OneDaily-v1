# OneDaily · 每日一事

> A lightweight daily habit-tracking app built natively for **OpenHarmony / HarmonyOS** with **ArkUI + ArkTS**. Designed to lower the cost of forming long-term habits: one tap to check in, streak-driven motivation, milestone badges, and AI-generated nudges that gracefully fall back when the network is down.

![Platform](https://img.shields.io/badge/Platform-OpenHarmony-blue)
![Language](https://img.shields.io/badge/Language-ArkTS-orange)
![UI](https://img.shields.io/badge/UI-ArkUI%20(Stage)-green)
![Version](https://img.shields.io/badge/Version-1.0.0-lightgrey)
![License](https://img.shields.io/badge/License-Apache%202.0-blue)

[中文说明](#中文说明) · [Documentation](./docs/OneDaily-Software-Manual.md) · [Project Summary](./PROJECT_SUMMARY.md)

---

## ✨ Features

| Module | Highlights |
| --- | --- |
| **Daily Check-in** | One-tap "check in / undo" on the home screen with a soft confirmation dialog. |
| **Streak Tracking** | Continuous-day counter for every habit, computed automatically from the check-in log. |
| **Statistics** | Monthly completion rate, last-7-days trend bar chart, and per-habit monthly counts. |
| **Reminders** | Per-habit daily reminder with 30-minute granularity, backed by system notifications. |
| **Badge System** | Six default badges covering both streak (`7 / 30 / 100` days) and total count (`30 / 100 / 365` times). |
| **AI Nudges** | ≤20-character encouragement message per habit, with provider plug-in and offline preset fallback. |
| **Habit Management** | Create habits with custom emoji icon, theme color, description, and reminder. |
| **Local-First Storage** | All data lives on-device via `@ohos.data.preferences` — no account, no cloud required. |

---

## 🛠 Tech Stack

- **OS / Framework**: OpenHarmony · ArkUI (Stage model, declarative UI)
- **Language**: ArkTS (typed TypeScript superset)
- **Build System**: Hvigor
- **Persistence**: `@ohos.data.preferences` (single JSON-blob key-value store)
- **Notifications**: `@ohos.notificationManager`
- **Networking**: `@ohos.net.http` (for AI tips)
- **Logging**: `@ohos.hilog` (wrapped in `utils/Logger.ets`)
- **Testing**: `@ohos/hypium` (test scaffolding only — see [Caveats](#-caveats))
- **3rd-party runtime deps**: zero (`dependencies: {}`)

---

## 📱 Screenshots

> Place real screenshots under `docs/screenshots/` and reference them here. Suggested captures:
>
> 1. Home — list of habit cards with check-in buttons
> 2. Add Habit — form with icon / color / reminder pickers
> 3. Habit Detail — calendar grid + badges
> 4. Statistics — monthly rate + 7-day trend
> 5. Settings — notification toggle + About

```markdown
![Home](./docs/screenshots/home.png)
![Habit Detail](./docs/screenshots/detail.png)
![Statistics](./docs/screenshots/stats.png)
```

---

## 🏗 Build & Run

### Prerequisites

- **DevEco Studio** (or Hvigor CLI) compatible with API 6.1.1(24)
- An OpenHarmony / HarmonyOS device or emulator with `phone` device type

### Build Commands

```bash
# Debug build
hvigor build --mode module -p product=phone -k debug

# Release build
hvigor build --mode module -p product=phone -k release

# Clean
hvigor clean

# Unit / device tests
hvigor test
```

> The build is configured in `entry/build-profile.json5` and the app shell in `entry/src/main/module.json5`.

### First Run

1. Open the project in DevEco Studio
2. Sync / install dependencies (none expected — `dependencies: {}`)
3. Select a `phone` device and run
4. The app boots into `pages/Index` (home screen) — create your first habit via the `+` button

---

## 📂 Project Structure

```
OneDaily/
├── entry/                                 # Main application module
│   ├── build-profile.json5
│   ├── obfuscation-rules.txt
│   ├── oh-package.json5
│   └── src/
│       ├── main/
│       │   ├── module.json5              # Module manifest
│       │   ├── resources/                # base + dark color/string/media
│       │   └── ets/
│       │       ├── entryability/         # EntryAbility, EntryBackupAbility
│       │       ├── pages/                # 5 pages: Index, AddHabit, HabitDetail, Statistics, Settings
│       │       ├── components/           # HabitCard, BadgeItem, ProgressBar, DrawerPanel
│       │       ├── services/             # StoreService, NotificationService, TipService
│       │       ├── models/Habit.ets      # Data interfaces + factories
│       │       ├── utils/                # DateUtils, Logger
│       │       └── config/               # AiConfig, TipPresets
│       ├── test/                         # Local unit tests (scaffold)
│       └── ohosTest/                     # Device/ability tests (scaffold)
├── docs/
│   ├── OneDaily-Software-Manual.md       # Full software manual
│   └── superpowers/                      # Specs and implementation plans
├── CLAUDE.md                             # AI assistant guidance
├── PROJECT_SUMMARY.md                    # Slide-deck source (PPT-ready)
└── README.md                             # ← you are here
```

For detailed architecture, module interactions, and key algorithms, see **[Software Manual](./docs/OneDaily-Software-Manual.md)**.

---

## ⚙ Configuration

### AI Provider (`entry/src/main/ets/config/AiConfig.ets`)

```ts
type AiProvider = 'mock' | 'minimax' | 'wenxin' | 'openai' | 'volcengine' | 'deepseek';
interface AiConfig { provider, apiKey, baseUrl, model }
```

Six providers are supported, each with its own endpoint and response field path:

| Provider | Endpoint | Response field |
| --- | --- | --- |
| `minimax` | `${baseUrl}/v1/text/chatcompletion_v2` | `choices[0].messages[0].content` |
| `wenxin` | `${baseUrl}/rpc/2.0/ai_custom/v1/wenxinworkshop/chat/completions` | same |
| `openai` | `${baseUrl}/v1/chat/completions` | `choices[0].message.content` |
| `volcengine` | `${baseUrl}/chat/completions` | same |
| `deepseek` | `${baseUrl}/chat/completions` (default) | same |
| `mock` | — | uses `getPresetTip` directly |

> 🔒 **Security**: the default `DEFAULT_AI_CONFIG.apiKey` is shipped in the source for convenience — **rotate or externalize it** before any build that hits a real endpoint. See the [Security section](#-security).

### Color Tokens

`resources/base/element/color.json` defines the design palette:

| Token | Value | Use |
| --- | --- | --- |
| `primary` | `#F5A623` | Main accent, buttons, active state |
| `secondary` / `success` | `#7ED3B2` | Completion, unlocked badges |
| `background` | `#FFF8F0` | App background (warm cream) |
| `text_primary` | `#4A4A4A` | Headings, body text |
| `text_secondary` | `#9B9B9B` | Captions, helper text |
| `warning` | `#FF6B6B` | Delete, destructive actions |
| `card_background` | `#FFFFFF` | Card surfaces |

---

## 🔒 Security

- The committed `DEFAULT_AI_CONFIG.apiKey` in `entry/src/main/ets/config/AiConfig.ets` is a public source-code value. Treat it as **already exposed**; do not use it in production traffic. Inject a secret at build time or fetch it from a secure source at runtime before shipping.
- The app only requests `ohos.permission.INTERNET`. No personal data leaves the device except the AI tip prompt (sent only when a non-mock provider is configured).
- The included `EntryBackupAbility` is a stub; it does not currently read or write user data. If you enable backup/restore, implement it before relying on it.

---

## ⚠ Caveats

Known gaps and latent issues worth knowing before extending the code:

- `components/ProgressBar.ets` and `components/DrawerPanel.ets` are not consumed by `pages/Index.ets` (the home page inlines its own versions).
- `generateTimeRange()` is duplicated in `pages/AddHabit.ets` and `pages/HabitDetail.ets` — it should live in `utils/DateUtils.ets`.
- `NotificationService.scheduleReminder` posts **immediately**; the `time` parameter is currently ignored. To schedule by time, integrate `@ohos.reminderAgent` or a background `AlarmExtensionAbility`.
- `BadgeItem.currentValue` is declared but unused — kept for a future progress bar.
- `pages/Index.ets` polls `StoreService.isInitialized()` because `EntryAbility.onCreate` performs async init. A single resolved promise with a flag would be cleaner.
- No real tests cover domain logic. `entry/src/test/LocalUnit.test.ets` and `entry/src/ohosTest/Ability.test.ets` are template stubs.
- Dark-mode color tokens exist in `resources/dark/`, but pages hardcode hex literals; business UI does not yet adapt to dark theme.

A consolidated list of improvement directions lives in the [Software Manual → 第十章 已知问题与风险](./docs/OneDaily-Software-Manual.md#第十章-已知问题与风险).

---

## 🗺 Roadmap

- Habit grouping / tags (Health · Study · Life)
- Cloud sync via OpenHarmony account system
- Check-in notes + mood on `CheckIn.note`
- 30 / 100-day habit challenges + social sharing
- Multi-device targets (`tablet`, `2in1`)
- Heatmap, year view, completion-curve visualizations
- AI upgrade: trend feedback from multi-day history (not just habit name)
- Accessibility: TalkBack, high-contrast mode
- True time-based scheduling for reminders

---

## 🤝 Contributing

Contributions are welcome. Suggested flow:

1. Fork this repository
2. Create a feature branch: `git checkout -b feat/your-feature`
3. Run `hvigor build --mode module -p product=phone -k debug` and `hvigor test`
4. Make sure the linter passes (`code-linter.json5` is enforced)
5. Open a pull request with a clear description and a screenshot for UI changes

For large changes, please open an issue first to align on the design — see `docs/superpowers/specs/` for the existing design process.

---

## 📄 License

This project is licensed under the **Apache License 2.0**. See `LICENSE` (add one if missing) for the full text.

---

## 🙏 Acknowledgments

- OpenHarmony & HarmonyOS developer documentation
- The ArkUI declarative UI paradigm
- All contributors and testers

---

## 中文说明

**OneDaily（每日一事）** 是一款基于 OpenHarmony ArkUI 的轻量化每日习惯打卡应用，主打"低决策成本 + 连续天数激励 + AI 个性化鼓励"。

- **技术栈**：ArkTS + ArkUI（Stage 模式）+ Hvigor + `@ohos.data.preferences` + `@ohos.notificationManager` + `@ohos.net.http`
- **核心模块**：习惯管理 / 每日打卡 / 连续天数 / 统计 / 提醒 / AI 提示语 / 徽章成就
- **数据存储**：本地 `@ohos.data.preferences`，三键（`habits` / `checkins` / `habit_badges`）
- **构建命令**：
  ```bash
  hvigor build --mode module -p product=phone -k debug
  hvigor build --mode module -p product=phone -k release
  hvigor test
  ```
- 详细架构与功能说明请见 [docs/OneDaily-Software-Manual.md](./docs/OneDaily-Software-Manual.md)
- 汇报幻灯片源稿请见 [PROJECT_SUMMARY.md](./PROJECT_SUMMARY.md)
