# StudyBridge

**The AI tutor that refuses to give you the answer.**

Ejo Labs STP'26 Hackathon — theme 1, *Education & Learning*.

---

## The problem

For two years, students have been pasting homework into AI, getting a clean answer, copying it, and
handing it in. It feels like studying. Then the exam comes and there is nothing there, because the
thinking never happened.

Right now, AI is making students worse at learning. Every teacher has watched it.

## What StudyBridge does differently

It does what a good teacher does — it makes you do the work.

```
Student:      solve x² + 5x + 6 = 0, it's due tomorrow
StudyBridge:  I'm not going to solve this one for you — copying it won't help
              you in the exam. But we'll get there. What are a, b and c here?
Student:      a=1, b=5, c=6
StudyBridge:  All three correct. Now: which two numbers multiply to 6 and add to 5?
              ↳ graded QE-03 · correct · mastery 0.40 → 0.64
```

Every piece of work the student produces is graded against **one specific sub-skill** — not "quadratic
equations" but *QE-04: can find two numbers that multiply to c and add to b*. That's the difference
between "struggling with maths" and something a teacher can act on.

**Three things fall out of that:**

| | |
|---|---|
| **The refusal** | It will not hand over an answer. Not when you ask nicely, not when it's due tomorrow, not on the third try. |
| **Measured mastery** | The session ends knowing which sub-skills you can and can't do — computed from graded attempts by the database, never asserted by the AI. |
| **The teacher view** | What the whole class is stuck on, **before** the exam instead of after. |

## Architecture

```
  web/index.html                one page, no build step, no login
        │  POST { student_code, message, topic_slug }
        ▼
  n8n  ── Webhook
       ── Parse ─► Load Student (Postgres)
       ── Classify          ◄── DETERMINISTIC homework-dump detection
             ├── refuse ─► constrained chain, no tools, no path to an answer
             └── tutor  ─► AI Agent (EjoChat) + tools:
                                grade_attempt · get_weak_subskills · list_subskills
       ── Log turn + read mastery ─► JSON back to the browser
        │
        ▼
  Supabase   students · topics · subskills · attempts · mastery
             ▲ mastery is updated by a Postgres TRIGGER, not by the model
```

**Two decisions worth defending in the video:**

**The refusal doesn't depend on the model choosing to hold the line.** Being helpful is a language
model's strongest instinct, and *"it's due tomorrow"* is exactly the pressure that breaks it. So a
plain JavaScript check runs first, and if it fires the request is routed to a constrained chain that
has no tools and no path to an answer. The model never gets the chance to cave.

**Mastery is computed by the database.** A Postgres trigger recalculates it from graded attempts as
an exponential moving average. The AI grades an individual attempt; it does not get to decide what
you know.

## Quickstart

1. **Supabase** → new project → SQL editor → run `db/schema.sql`, then `db/seed.sql`.
2. **n8n** → import `n8n/01-studybridge-tutor.json`. Add two credentials: Postgres (Supabase
   connection string) and EjoChat as an OpenAI-compatible credential. Re-select them on every node
   showing a red warning.
3. Paste the system prompt from `prompts/tutor-system-prompt.md` into the **Tutor Agent** node.
4. **Activate** the workflow, copy the Webhook node's **Production URL**.
5. Paste that URL into `ENDPOINT` at the top of the `<script>` block in `web/index.html`.
6. Open `web/index.html`. Type *"solve x² + 5x + 6 = 0"* and watch it refuse.

> **Do step 6 before you build anything else.** If the browser can't reach n8n, it's CORS — the
> Webhook node's *Allowed Origins* option must be `*` and the Respond node must return
> `Access-Control-Allow-Origin`. Both are already set in the import. Meeting this on Friday costs a
> day; meeting it today costs an hour.

## Repo map

```
db/schema.sql                    tables, the mastery trigger, the two views
db/seed.sql                      S4 maths curriculum + a fabricated class for the teacher view
prompts/tutor-system-prompt.md   the tutor prompt + a 10-case test set  ← the real IP
n8n/01-studybridge-tutor.json    the whole backend
web/index.html                   the interface, single file
docs/PLAN.md                     day by day to 25 August, role split, video script
archive/amagara/                 the epilepsy project this grew out of; see its docs/DECISION.md
```

## Deliberate limits

- It teaches **one subject, one topic tree** (S4 maths). Breadth is a content problem, not a
  technical one, and faking breadth in a demo is obvious.
- It does not mark exams, and it does not replace a teacher.
- It cannot read handwriting or a photo of an exercise book. That's the obvious next step.
