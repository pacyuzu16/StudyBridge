# Amagara — Epilepsy & Seizure Companion

> *Amagara* (Kinyarwanda: health, wellbeing)

An AI companion on WhatsApp/Telegram that helps people living with epilepsy in Rwanda
**take their medication**, **keep a seizure diary they can actually show a doctor**, and
**get correct first aid guidance during a seizure**.

Built for the Ejo Labs STP'26 Hackathon — theme 3, *Healthcare & Well-being*.

---

## The one-sentence problem

Epilepsy is almost unique in medicine: **the patient is unconscious for the event.** So the clinical
record has to come from a terrified, untrained bystander — and the most important number of all,
*how long it lasted*, is always a guess.

> **Today, seizure duration is a guess. Amagara makes it a measurement.**

That number sets the dose. It also defines the emergency: five minutes.

## What Amagara does

**Seizure Mode** is the core. The caregiver types *"arimo agwa"* — she's seizing:

| Clock | |
|---|---|
| **0:00** | Timer starts at that instant. Nothing to press. *"I'm timing it. Tell me the moment it stops."* |
| **0:20** | *"Something soft under her head. Nothing in her mouth. Don't hold her down."* One step at a time — she's reading one-handed. |
| **1:00** | *"Record 10 seconds of video."* Semiology — what the body does — is how a doctor tells focal from generalised, and that decides **which drug**. |
| **2:00** | *"Two minutes. I'm still counting."* |
| **4:00** | *"Get ready to dial 912."* |
| **5:00** | **Hard escalation.** Status epilepticus. Every caregiver's phone lights up. |
| *"it stopped"* | **4m 12s, measured.** Not "a few minutes, I think." |

Around that core: medication reminders that log adherence, a conversational diary for seizures that
weren't timed live, caregiver alerts on missed-dose streaks, and an auto-generated one-page clinic
summary the patient carries to their appointment.

**Amagara does not diagnose, does not predict seizures, and never changes a dose.** See
[docs/SAFETY.md](docs/SAFETY.md) — the boundary is deliberate and is part of the pitch.

Other directions we considered, and why: [docs/OPTIONS.md](docs/OPTIONS.md).

---

## Repo map

```
docs/OPTIONS.md        Five ways to attack epilepsy, and why we chose this one
docs/CONCEPT.md        Problem, users, solution, impact — source text for the business proposal
docs/ARCHITECTURE.md   How the pieces fit; what runs in n8n vs elsewhere
docs/SAFETY.md         Clinical guardrails, red flags, escalation rules, disclaimer text
docs/PLAN.md           Day-by-day plan to 25 Aug, role split, demo video script
db/schema.sql          Postgres/Supabase schema
prompts/system-prompt.md   The agent's system prompt (the real IP)
n8n/01-companion-agent.json          Triage + conversational agent
n8n/02-medication-reminders.json     Scheduled reminder + adherence workflow
n8n/03-weekly-clinician-report.json  Weekly clinic summary
n8n/04-seizure-mode.json             ⭐ The live timer. This is the project.
```

### Two things to know before you open the workflows

**Triage is deterministic, and that's the point.** Workflow 1 routes every message through a plain
JavaScript scan — red flags, live-seizure detection, registration — *before* the model sees it. The
LLM never decides what counts as an emergency. That's the one path where being wrong is fatal, so it
doesn't get to be probabilistic.

**`DEMO_MODE` is on.** The first line of *Init Timing* in Workflow 4 compresses the full five-minute
escalation into about thirty seconds, so the whole sequence fits inside a 3-minute demo video. Set it
to `false` for real use.

## Quickstart

1. Create a free [Supabase](https://supabase.com) project → SQL Editor → paste `db/schema.sql` → Run.
2. In n8n Cloud, add credentials: **Postgres** (Supabase connection string), **Telegram** (bot token from
   [@BotFather](https://t.me/botfather)), and your **EjoChat API** key as an OpenAI-compatible credential.
3. Import the three JSON files from `n8n/`.
4. Open each workflow, re-select the credentials on every node that shows a red warning triangle.
5. Insert yourself as a test patient (see the seed block at the bottom of `db/schema.sql`), then
   message your bot.

> **On import:** n8n pins `typeVersion` per node. If a node imports with a warning, open it,
> re-pick the operation, and save. This is normal and takes ~30 seconds per node.

## Status

Scaffold. Nothing has been run against a live n8n instance yet — see `docs/PLAN.md` Day 1.
