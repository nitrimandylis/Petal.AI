<p align="center">
  <img src="Petal.AI/Assets.xcassets/AppIcon.appiconset/1024.png" alt="Petal.AI" width="250"/>
</p>

<p align="center">
  <strong>Petal.AI</strong><br>
  An AI-powered iOS tutoring app built in SwiftUI
</p>

## Overview

Petal.AI is a personal AI study companion for students, built natively for iOS using
SwiftUI and powered by Google's Gemini API. The app combines a conversational tutor
with a structured skill-based curriculum — rather than a generic chatbot, Petal loads
a curated dataset of skills and questions from a CSV file, giving the AI grounded,
curriculum-relevant context for each session. Students can track their consistency
through a built-in streak system that rewards daily practice, while the clean
pink-themed interface keeps the focus on learning.

<table align="center">
  <tr>
    <td valign="top" width="55%">

## Features

- **Conversational AI tutor** — chat-based interface powered by Google Gemini with a
  custom system prompt tuned for tutoring
- **Skill-based curriculum** — structured question and skill data loaded dynamically
  from `skills.csv` via `CSVDataManager`
- **Study streak tracking** — dedicated `StreakCardView` that logs and displays
  consecutive study days
- **Custom chat UI** — native SwiftUI message bubbles, loading spinner, and text input
  built from scratch
- **Haptic feedback** — tactile responses on key interactions via `FeedbackManager`
- **Theming** — consistent app-wide colour palette defined in `Theme.swift`

    </td>
    <td valign="top" align="center" width="45%">
      <img src="Petal.AI/ChatView.png" alt="Petal.AI Chat View" width="200"/>
    </td>
  </tr>
</table>

## Tech Stack
| | |
|---|---|
| Language | Swift |
| Framework | SwiftUI |
| AI | Google Gemini API (`GoogleGenerativeAI`) |
| Data | CSV (`skills.csv`) via `CSVDataManager` |
| Platform | iOS 17+ |

## Requirements
- Xcode 15+
- iOS 17+ device or simulator
- A [Google Gemini API key](https://aistudio.google.com/app/apikey)

## Setup
1. Clone the repo

```bash
git clone https://github.com/nitrimandylis/Petal.AI.git
cd Petal.AI
```

2. Open the project in Xcode

```bash
open Petal.AI.xcodeproj
```

3. Add your Gemini API key to `GenerativeAI-Info.plist`:

```xml
<key>API_KEY</key>
<string>YOUR_GEMINI_API_KEY</string>
```

4. Build and run on a simulator or physical device (⌘R)

## Project Structure
```
Petal.AI/
├── Petal_AIApp.swift       # App entry point
├── ContentView.swift       # Main UI and chat logic
├── MessageBubble.swift     # Chat bubble component
├── StreakCardView.swift     # Study streak UI
├── LoadingSpinner.swift    # Loading animation
├── CSVDataManager.swift    # Skill dataset loader
├── FeedbackManager.swift   # Haptic feedback
├── Theme.swift             # App-wide colour theme
├── APIKey.swift            # API key resolution
├── skills.csv              # Skill question dataset
├── system_prompt.txt       # Gemini system prompt
└── GenerativeAI-Info.plist # API key config (gitignored)
```

## License
Apache License 2.0 — see [LICENSE](LICENSE) for details.
