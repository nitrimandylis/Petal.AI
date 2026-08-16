<div align="center">

<img src="Petal.AI/Assets.xcassets/AppIcon.appiconset/1024.png" alt="Petal.AI" width="160"/>

### `PETAL.AI // TUTOR IN YOUR POCKET`

*an AI study companion for iOS — SwiftUI, Gemini, and a streak system powered by gentle guilt*

![platform](https://img.shields.io/badge/platform-iOS_17%2B-ff7aa2?style=flat-square&labelColor=111111)
![theme](https://img.shields.io/badge/theme-pink_(non--negotiable)-ff7aa2?style=flat-square&labelColor=111111)
![curriculum](https://img.shields.io/badge/curriculum-one_csv,_fully_loaded-ffd1dc?style=flat-square&labelColor=111111)
![streaks](https://img.shields.io/badge/streaks-guilt_powered-ffd1dc?style=flat-square&labelColor=111111)
![haptics](https://img.shields.io/badge/haptics-yes,_it_buzzes_encouragingly-ff7aa2?style=flat-square&labelColor=111111)

</div>

---

## 🌸 What is this

A personal AI tutor built natively for iOS in **SwiftUI**, powered by
**Google's Gemini API**. Not a generic chatbot with a school uniform on —
Petal loads a curated dataset of skills and questions from a CSV via
`CSVDataManager`, so the AI walks into every session already knowing the
curriculum. A streak system tracks consecutive study days, haptics reward the
taps, and the pink theme keeps morale up while the questions don't.

```console
nick@petal:~$ tutor --session
[✓] skills.csv loaded. system prompt armed. gemini awake.
[i] streak: 12 days. the card knows if you skip. it always knows.
```

## 📚 The features

<table align="center">
  <tr>
    <td valign="top" width="55%">

| | feature | what it actually does |
|---|---|---|
| 01 | **AI tutor chat** | Gemini behind a custom tutoring system prompt — explains, quizzes, doesn't just answer |
| 02 | **skill curriculum** | structured questions and skills loaded from `skills.csv` via `CSVDataManager` |
| 03 | **streak tracking** | `StreakCardView` logs consecutive study days. motivation through mild surveillance |
| 04 | **custom chat UI** | native SwiftUI bubbles, loading spinner, input bar — built from scratch |
| 05 | **haptic feedback** | `FeedbackManager` makes key interactions physically satisfying |
| 06 | **theming** | one palette to rule them all, defined in `Theme.swift` |

    </td>
    <td valign="top" align="center" width="45%">
      <img src="Petal.AI/ChatView.png" alt="Petal.AI Chat View" width="200"/>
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

So Petal ships Gemini, and the on-device version waits for a base model that
can actually do the job. The fine-tuning repo keeps the full post-mortem.

## 🚀 Run it

Requires **Xcode 15+**, an **iOS 17+** device or simulator, and a
[Google Gemini API key](https://aistudio.google.com/app/apikey).

```bash
git clone https://github.com/nitrimandylis/Petal.AI.git
cd Petal.AI
open Petal.AI.xcodeproj
```

Add your key to `GenerativeAI-Info.plist`:

```xml
<key>API_KEY</key>
<string>YOUR_GEMINI_API_KEY</string>
```

Then <kbd>⌘R</kbd>. The petal blooms.

## 🔩 Under the hood

| file | job |
|---|---|
| `Petal_AIApp.swift` | app entry point |
| `ContentView.swift` | the main stage |
| `CSVDataManager.swift` | parses `skills.csv` into the curriculum the tutor teaches from |
| `MessageBubble.swift` / `LoadingSpinner.swift` | the hand-built chat UI |
| `StreakCardView.swift` | the streak ledger. it remembers |
| `FeedbackManager.swift` | haptics |
| `Theme.swift` | the pink. centralized |
| `system_prompt.txt` | the tutor's personality and pedagogy |

**Stack:** Swift · SwiftUI · Google Gemini API (`GoogleGenerativeAI`) ·
CSV-grounded context · iOS 17+.

> **Note on the SDK.** Petal pins `google/generative-ai-swift` 0.5.6, which
> Google has since archived in favour of Firebase AI Logic. The pinned version
> still works against the Gemini API, but the package will not receive updates.
> A future version either moves to Firebase AI Logic or drops the dependency
> for a direct `URLSession` call.

---

<div align="center">

**[Nick Trimandylis](https://github.com/nitrimandylis)**

`STUDY DAILY OR THE STREAK CARD GETS SAD`

</div>
