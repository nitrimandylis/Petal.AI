<div align="center">

<img src="Petal.AI/Assets.xcassets/AppIcon.appiconset/icon-light.png" alt="Petal.AI" width="160"/>

### `PETAL.AI // TUTOR IN YOUR POCKET`

*an AI soft-skills coach for iOS: SwiftUI, Claude Haiku, and a streak system powered by gentle guilt*

![platform](https://img.shields.io/badge/platform-iOS_17%2B-ff7aa2?style=flat-square&labelColor=111111)
![theme](https://img.shields.io/badge/theme-pink_(non--negotiable)-ff7aa2?style=flat-square&labelColor=111111)
![topics](https://img.shields.io/badge/topics-18_soft_skills-ffd1dc?style=flat-square&labelColor=111111)
![streaks](https://img.shields.io/badge/streaks-guilt_powered-ffd1dc?style=flat-square&labelColor=111111)
![haptics](https://img.shields.io/badge/haptics-yes,_it_buzzes_encouragingly-ff7aa2?style=flat-square&labelColor=111111)

</div>

---

## 🌸 What is this

A personal soft-skills coach built natively for iOS in **SwiftUI**, running on
**Claude Haiku 5.5**. Petal coaches public speaking, confidence, negotiation, conflict,
time management and a dozen more: one concrete thing to try, then a question
that moves you forward, or a role-play when you want to practise. Replies
stream in word by word, the conversation is remembered, a streak tracks
consecutive practice days, and the pink theme keeps morale up.

```console
nick@petal:~$ tutor --session
[✓] system prompt armed. haiku awake. streaming.
[i] streak: 12 days. the card knows if you skip. it always knows.
```

## 📚 The features

<table align="center">
  <tr>
    <td valign="top" width="55%">

| | feature | what it actually does |
|---|---|---|
| 01 | **AI coach chat** | Claude Haiku behind a coaching system prompt, revealed word by word, remembers the conversation |
| 02 | **18 soft skills** | public speaking to time management, listed in `system_prompt.txt` |
| 03 | **streak tracking** | the flame in the nav bar counts consecutive days; tap it for the week. motivation through mild surveillance |
| 04 | **chat-first UI** | one screen, native SwiftUI bubbles, streaming reply, tap to retry a failed reply, dark mode |
| 05 | **daily reminder** | a 9 AM nudge, toggled in Settings |
| 06 | **theming** | one pink accent on system colours, defined in `Theme.swift` |

    </td>
    <td valign="top" align="center" width="45%">
      <img src="ChatView.png" alt="Petal.AI Chat View" width="200"/>
      <br/><sub><i>the chat view. yes, it's pink. see badge two.</i></sub>
    </td>
  </tr>
</table>

## 🧪 The model that didn't ship

Petal was supposed to run on device. The original plan was to fine-tune
**GPT-2** on `skills.csv`, convert it to CoreML, and bundle it in the app: no
API key, no network, no per-request cost. That work lives in a separate repo,
`Petal.AI-finetuning`, and it failed for two reasons worth separating.

The **recipe** was broken. Loss was computed over the padding and over the
prompt, the effective batch size was 64 against a dataset of 84 rows (about one
weight update per epoch), and there was no validation split to make any of that
visible. The dataset was also malformed enough that the loader silently dropped
17 rows and truncated others mid-sentence.

The **model** was the wrong size, and that part was not fixable. GPT-2 124M has
no instruction tuning and almost no world knowledge, so 84 examples were being
asked to install a format, a task, and a personality at once. Fixing every bug
above produces a correct training run and still not a usable tutor.

So Petal shipped Gemini, then NVIDIA NIM until its Nemotron model was retired, and now runs on Claude Haiku. The on-device version waits for a base model that
can actually do the job. The fine-tuning repo keeps the full post-mortem.

## 🚀 Run it

Requires **Xcode 26+**, an **iOS 17+** device or simulator, and a free
[Claude API key](https://platform.claude.com).

```bash
git clone https://github.com/nitrimandylis/Petal.AI.git
cd Petal.AI
cp Secrets.example.xcconfig Secrets.xcconfig   # paste your key in, it's gitignored
open Petal.AI.xcodeproj
```

Then <kbd>⌘R</kbd>. The petal blooms. Or skip the IDE: `./run.sh` builds,
installs and launches on your iPhone over cable or Wi-Fi (set `DEVICE` inside it
first, and keep the phone unlocked).

## 🔩 Under the hood

| file | job |
|---|---|
| `Petal_AIApp.swift` | app entry point |
| `ChatView.swift` | the whole app: chat, nav bar, empty state, composer |
| `MessageBubble.swift` | one bubble, including the typing dots and the failed-reply row |
| `StreakSheet.swift` / `SettingsView.swift` | the two sheets |
| `ChatStore.swift` | the one running conversation, saved as JSON |
| `ClaudeClient.swift` | the streaming call to Claude, plain `URLSession` |
| `Streak.swift` | the streak ledger. it remembers |
| `Reminders.swift` | the daily 9 AM notification |
| `Theme.swift` | the pink. the only colour |
| `system_prompt.txt` | the coach's personality and topics |

**Stack:** Swift 6 · SwiftUI · Claude Messages API (no SDK) ·
iOS 17+. Tests: `xcodebuild test` runs the streak, stream-parsing, history and saved-chat checks.

---

<div align="center">

**[Nick Trimandylis](https://github.com/nitrimandylis)**

`STUDY DAILY OR THE STREAK CARD GETS SAD`

</div>
