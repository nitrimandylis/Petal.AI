# Petal.AI

## What it is
A soft-skills coach for iPhone. You chat with Petal about public speaking,
confidence, negotiation, conflict and 14 other skills; it gives one concrete
thing to try and a question that moves you forward, or role-plays a scenario
so you can practise. A streak counts consecutive days you practised.

## Where it is (v2.0, 2026-09-23)
- Rewritten from the Jan 2025 version: Swift 6, one file per tab, one `ChatStore`.
- NVIDIA NIM replaces Gemini, called with plain `URLSession`, replies stream in.
- One running conversation saved as JSON; the last 20 messages go to the model.
- Streak, daily 9 AM reminder, feedback by email.
- Runs on Nick's iPhone via `run.sh` with a free Apple ID (7-day signing).

## Where it is headed
- Pick the NIM model by comparing real coaching replies (currently Nemotron 3 Super).
- A visual redesign as its own pass. The pink stays.
- If it ever ships beyond one phone: move the API key behind a small proxy.
