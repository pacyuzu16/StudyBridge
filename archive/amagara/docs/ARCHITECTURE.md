# Architecture

## Principle

**AI for understanding messy human input. Deterministic code for everything clinical.**

The model reads a panicked voice note and turns it into typed fields. It does not decide what
counts as an emergency, when a dose is due, or who gets alerted — those are hard-coded n8n
branches. Say this in the video; it is the difference between a demo and a system.

## Diagram

```
  Caregiver / patient
  (Telegram or WhatsApp)
          |
          v
  ┌───────────────────────────────────────────────────────────┐
  │ WORKFLOW 1 — Companion agent            (n8n, event)      │
  │                                                           │
  │  Chat trigger                                             │
  │      -> transcribe voice note (if any)                    │
  │      -> look up patient by chat_id ──> unknown? onboard   │
  │      -> RED-FLAG SCAN  (deterministic keyword + rules)    │
  │            |                                              │
  │            +-- hit --> EMERGENCY branch:                  │
  │            |            "Call 912 now" + first aid        │
  │            |            + alert all caregivers            │
  │            |                                              │
  │            +-- no --> AI AGENT (EjoChat)                  │
  │                        tools:                             │
  │                          log_seizure                      │
  │                          log_medication_dose              │
  │                          get_recent_history               │
  │                        memory: last N turns per chat      │
  │      -> reply                                             │
  └───────────────────────────────────────────────────────────┘
          |                              |
          v                              v
  ┌──────────────────┐        ┌──────────────────────────────┐
  │ Postgres         │        │ WORKFLOW 2 — Reminders       │
  │ (Supabase)       │<------>│ cron every 30 min            │
  │                  │        │  find doses due now          │
  │ patients         │        │  send reminder               │
  │ caregivers       │        │  no reply in 2h -> missed    │
  │ medications      │        │  3 missed in a row -> alert  │
  │ medication_logs  │        └──────────────────────────────┘
  │ seizure_events   │                     |
  │ alerts           │        ┌──────────────────────────────┐
  │ reports          │<------>│ WORKFLOW 3 — Weekly report   │
  │ conversations    │        │ cron Sunday 18:00            │
  └──────────────────┘        │  aggregate 7d per patient    │
                              │  detect seizure cluster      │
                              │  AI writes plain-language    │
                              │    summary from the numbers  │
                              │  send to patient + caregiver │
                              └──────────────────────────────┘
```

## Why this shape

**Everything in n8n.** The hackathon provides n8n Cloud Pro; there is no reason to run a server.
It also means the "source code" deliverable is three importable JSON files plus a schema — a judge
can actually run it.

**Postgres, not Google Sheets.** Sheets is faster to wire up, but this is a clinical record with
relationships (a patient has caregivers, medications, doses, events) and the reports need real
aggregate queries. Supabase's free tier gives you Postgres plus a REST API you get for nothing if
you later want a dashboard. *If you fall behind schedule, Sheets is an acceptable retreat — but
retreat late, not on day 1.*

**The red-flag scan runs before the agent, not inside it.** A deterministic check on duration
phrases, "not breathing", "won't wake up", "second seizure", "first time", "in water", "pregnant".
If it fires, the emergency reply is emitted from a fixed template. The model is not in the loop for
the one path where being wrong is fatal. This is the single most defensible decision in the build.

**Voice notes are first-class.** Many caregivers won't type a paragraph, and voice is how people
actually use WhatsApp here. Telegram gives you the audio file directly; transcribe it and treat the
text identically from that point on. Treat this as a stretch goal — ship text first.

## Channel choice

Build on **Telegram** and demo on Telegram.

WhatsApp Business API requires a Meta Business account, a verified business, and a phone number that
isn't already on consumer WhatsApp. That approval does not reliably complete in eight days, and if
it stalls you have no demo. Telegram is a bot token from @BotFather, available in two minutes, and
n8n has first-class trigger and send nodes for it.

The workflows are structured so the channel is one trigger node and one send node. Say in the pitch:
*"WhatsApp is the production channel; we built on Telegram so the logic is provable today, and the
swap is two nodes."* That is an honest engineering answer, not an excuse.

## The EjoChat API in n8n

If EjoChat is OpenAI-compatible (most such APIs are), use the **OpenAI Chat Model** node and
override the base URL in the credential — no custom code needed. Verify this on Day 1: send one
`curl` to the endpoint and look at the response shape.

```bash
curl -sS https://<EJOCHAT_BASE_URL>/v1/chat/completions \
  -H "Authorization: Bearer $EJOCHAT_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"<model-id>","messages":[{"role":"user","content":"ping"}]}'
```

If it is **not** OpenAI-shaped, replace the model node with an **HTTP Request** node and do
extraction as a single structured call rather than using the agent's tool-calling loop. Decide this
on Day 1 — it changes Workflow 1's middle section and nothing else.

Whichever way it goes, **use EjoChat somewhere real** and name it in the proposal. The rubric asks
how STP'26 tools were applied.

## Structured extraction contract

The agent's `log_seizure` tool takes this shape. Unknown fields stay null — an invented duration is
worse than a missing one.

```json
{
  "occurred_at": "2026-08-17T21:00:00+02:00",
  "duration_seconds": 120,
  "seizure_type": "tonic_clonic",
  "awareness": "impaired",
  "injury": true,
  "injury_notes": "bit tongue",
  "incontinence": false,
  "postictal_minutes": 20,
  "suspected_triggers": ["missed_medication", "sleep_deprivation"],
  "rescue_med_given": false,
  "location": "home",
  "confidence": 0.8,
  "needs_review": false
}
```

`confidence < 0.6` sets `needs_review = true`, and those rows are marked in the clinic summary
rather than silently presented as fact.
