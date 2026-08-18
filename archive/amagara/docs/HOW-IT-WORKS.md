# What we're required to do, what we have, and how it reaches a person

Start here. Everything else in `docs/` assumes this.

---

## Part 1 — What the hackathon requires

From `STP26_Hackathon_Guidelines.pdf`. Three deliverables, emailed to **info@ejolabs.com** with the
subject **`STP 2026 hackathon - [group_name]`**, by **25 August 2026**.

**1. Source code.** Links to the repository or workflow — GitHub repo, n8n workflow export, any other
relevant source files.

**2. Business proposal, 1–3 pages.** Five things, and it names them explicitly:
- the problem you are solving
- your target users or customers
- your proposed solution
- **how AI and the tools/technologies from STP'26 were applied**
- the value and impact of your solution

**3. Demo video, 2–4 minutes.** Introduce the team and project, demonstrate how it works, highlight
the technologies used, explain the impact. Shared via a public link.

### How it's marked

| Weight | Criterion | What that means in practice |
|---|---|---|
| **30%** | Problem relevance & potential impact | Is this a real problem, and does solving it matter? |
| **30%** | Technical implementation | **Does the application actually work?** |
| 20% | Innovation & creativity | Is it original and well thought out? |
| 10% | User experience | Is it easy to use? |
| 10% | Presentation & demonstration | Can you explain it clearly on video? |

**Sixty percent is problem + working software.** Not slides, not ambition. A modest thing that runs
beats an impressive thing that doesn't.

Note that the proposal *requires* you to show how the STP'26 tools were applied. So you have to
visibly use their stack, not just any stack.

---

## Part 2 — What you've been given

The guidelines list: **EjoChat API**, **n8n Cloud Pro licences**, **GitHub**, session recordings and
slides, and the learning facilities.

Three of those are build tools:

### n8n — the engine
A workflow automation tool. You drag boxes (**nodes**) onto a canvas and connect them with lines.
Something starts the flow — a message arrives, or a clock ticks — and data travels along the lines
from box to box. Each box does one thing: ask a database, send a message, wait, make a decision.

You don't write a server, you don't deploy anything, and it keeps running when your laptop is closed.
**In Amagara, n8n is the entire backend.** Nothing else runs.

### EjoChat API — the understanding
A large language model behind a web address. You send it text, it sends text back. It does two
different jobs here, and they're worth separating in your head:

- **Understanding.** Turning a messy human sentence — *"yaguye ijoro, byamaze nk'iminota ibiri"* —
  into typed fields: `occurred_at`, `duration_seconds`, `seizure_type`. This is the job that actually
  requires an LLM. You could build a form instead, but nobody fills in a form at 3am with one hand.
- **Talking.** Writing warm, plain replies in the language the person wrote in.

### GitHub — the record
Where the code lives. It's also deliverable #1, so it isn't optional.

### Two more we add (free, and allowed — "any other relevant source files")

**Supabase** — a free Postgres database. Chat has no memory; a database does. Without it there's no
diary, no adherence percentage, no weekly report — just a bot that forgets you every time.

**Telegram** — the doorway. A bot token takes two minutes to get from @BotFather. WhatsApp is the
right production channel but its business verification won't reliably clear in eight days, and if it
stalls you have no demo. In n8n the channel is one trigger node and one send node, so swapping later
is trivial.

---

## Part 3 — How this reaches a person with epilepsy

This is the part that matters. Epilepsy care breaks down at **four specific moments**. Each tool
earns its place by fixing one of them.

### Moment 1 — the seizure itself. Two minutes, maybe once a month.

*What goes wrong:* the person is unconscious. A frightened relative forces a spoon between their
teeth, holds their arms down, and doesn't look at a clock. Both of those cause injury. And the one
fact that decides everything — **how long it lasted** — is lost forever, or remembered as roughly
triple what it was.

*What touches it:*
- **Telegram** — because the phone is already in her hand and WhatsApp/Telegram is already open.
- **n8n Wait nodes** — the timer. n8n can pause a running workflow for twenty seconds, then continue.
  Chain those and you have a five-minute clinical protocol that runs itself: coach at 0:20, prompt
  for video at 1:00, warn at 4:00, escalate at 5:00.
- **Plain JavaScript** — the 5-minute rule, the red-flag list, who gets alerted.

> **The language model is deliberately not involved in this moment.** Whether something is a medical
> emergency is decided by code, not by a model. This is the single most defensible decision in the
> project, and it's the line to say out loud in your video.

### Moment 2 — the minutes afterwards, while memory is fresh.

*What goes wrong:* nobody writes anything down. Paper diaries get handed out at clinics and lost.
By the appointment three months later, the details are gone.

*What touches it:*
- **EjoChat** — she types one sentence in Kinyarwanda; it becomes structured clinical fields.
- **Supabase** — that becomes a row that still exists in three months.

### Moment 3 — every day, twice a day. The medication.

*What goes wrong:* the drug works by making nothing happen. When nothing happens for two months,
people stop taking it — and stopping suddenly can trigger a life-threatening prolonged seizure.
Nobody notices the gap until seizures return.

*What touches it:*
- **n8n Schedule trigger** — a clock that fires every 30 minutes and finds doses due now.
- **Telegram** — the reminder lands where she already is.
- **Supabase** — every "taken" and every silence becomes a data point, which is how you get an
  adherence percentage instead of a feeling.

### Moment 4 — the clinic visit. Ten minutes, every one to three months.

*What goes wrong:* the nurse asks "how many seizures have you had?" and hears *"a few, I think."*
There's nothing to act on, so the dose stays the same. Another three months of seizures.

**This is where the whole treatment gap actually lives.** The medicine exists. Phenobarbital costs
almost nothing. What's missing is information reaching the person who sets the dose.

*What touches it:*
- **Supabase queries** — seizure count, trend, longest event, adherence percentage, recorded triggers.
- **EjoChat** — turns those numbers into a paragraph a nurse can read in twenty seconds.
- **Telegram** — delivers it before the appointment so she walks in holding it.

---

## Part 4 — What actually happens when she sends a message

Follow one message end to end:

```
 1. She types "arimo agwa" into Telegram
 2. Telegram Trigger        n8n wakes up
 3. Normalize Message       pull out: chat id, text, any video attached
 4. Find Patient            ask Supabase who this phone number belongs to
 5. Triage                  plain JavaScript decides the route:
                              emergency? unregistered? video? live seizure? just chat?
 6. Route                   send it down that branch
      ├ live      → start Seizure Mode: open a timed event, begin coaching
      ├ emergency → fixed "call 912" template + alert the family
      ├ chat      → hand it to EjoChat with its tools
      └ video     → attach the clip to her most recent seizure
 7. Telegram                the reply arrives on her phone
```

Steps 2–6 are **deterministic** — the same input always produces the same route. Only step 6's
`chat` branch involves the model. That separation is the architecture.

---

## Part 5 — Mapping it back to the marking scheme

| Criterion | What we point at |
|---|---|
| Problem relevance (30%) | The treatment gap is an information problem, not a drug problem. Four broken moments, named. |
| Technical implementation (30%) | Four working n8n workflows, a real Postgres schema, a live timer, structured extraction, a passing test set. |
| Innovation (20%) | Duration as a **measurement** rather than a recollection. Semiology video from a caregiver's phone. Deterministic safety triage. |
| User experience (10%) | No app install. No form. She types one sentence in her own language, one-handed. |
| Presentation (10%) | The 5:00 escalation, on screen, with a second phone lighting up beside it. |
