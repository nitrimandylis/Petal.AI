# Petal.AI

## What it is
A soft-skills coach for iPhone. You chat with Petal about public speaking,
confidence, negotiation, conflict and 14 other skills; it gives one concrete
thing to try and a question that moves you forward, or role-plays a scenario
so you can practise. A streak counts consecutive days you practised.

## Where it is (v2.1, 2026-11-25)
- Swift 6, one file per tab, one `ChatStore`.
- Claude Haiku 5.5 at effort low, called with plain `URLSession`, replies stream in.
  NIM's Nemotron 3 Super was retired (410 Gone), which forced the switch.
- Haiku chosen over Sonnet/Opus after a short bake-off: fast (0.5-1s to first word),
  near-free, good enough. It sometimes misses a detail ("freeze *after* slide one")
  that Sonnet and Opus catch. Swapping is one line in `ClaudeClient.swift`.
- System prompt tuned for Haiku: under 80 words, one tip, Greek crisis numbers (112, 1018).
- One running conversation saved as JSON; the last 20 messages go to the model.
- Streak, daily 9 AM reminder, feedback by email.
- Runs on Nick's iPhone via `run.sh` with a free Apple ID (7-day signing).
- Key: a Petal-only Console key in `Secrets.xcconfig`, built into the app.
  Auto-reload is off, so a leak costs at most the prepaid balance.

## Where it is headed
- A visual redesign as its own pass. The pink stays.
- If it ever ships beyond one phone: move the API key behind a small proxy.
