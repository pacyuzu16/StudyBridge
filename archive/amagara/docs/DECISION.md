# Epilepsy or StudyBridge — decide today

Today is **Tuesday 18 August**. Submission is **25 August**. Seven days.

A pivot today costs you almost nothing. A pivot on Thursday costs you the hackathon. So this page
exists to get the decision made in one sitting, not to be balanced for its own sake.

---

## StudyBridge as pitched: four problems

The deck is good. The strategy slide — *build the core, make it interactive, a smaller number of
working features beats many broken ones* — is exactly right. These are problems with the **scope**,
not the idea.

**1. It is the single most crowded category in the competition.**
Read theme 1 in the challenge PDF: *"AI study assistant, quiz generator, homework helper, revision
companion."* StudyBridge is all four of those. Every other team that picks Education will build a
subset of your deck. You will not be compared against nothing — you will be compared against six
versions of yourselves, and the judges will be tired.

**2. Five features in five build days.** Your own risk slide says it: *"Too many features can leave
the project unfinished."* Correct. Two of the five aren't buildable in the time at all:
- **Learning Resource Library** needs real curated content you don't have.
- **Opportunities Hub** needs a live, current scholarships dataset. Sourcing and maintaining that is
  a whole project on its own, and a hub with six hard-coded scholarships will read as a mockup —
  which your risk slide also warns against.

**3. "A chatbot alone is not innovative enough" — and four of your five features are chatbot
surfaces.** Explain, quiz, coach writing, answer questions. The one thing in the deck that *isn't* a
chatbot is the learning flow: explanation → practice → feedback → next step. That's your whole
differentiator, and right now it's one line on slide 6.

**4. Your scorecard has the weights wrong.** Slide 9 says *User Experience — 20%*. The actual rubric
is **UX 10% + Presentation & Demonstration 10%**. That matters: you're currently under-weighting the
video, which is a full 10% and the only thing most judges will actually experience.

---

## The version of StudyBridge that could win

There is one, and it's a single sharp idea rather than five soft ones.

**Right now, AI is making students worse at learning.** A student pastes their homework into a
chatbot, gets a clean answer, copies it, hands it in, and learns nothing. Then they fail the exam and
nobody understands why. Every teacher in Rwanda has watched this happen over the last two years.

So build the tool that does the opposite:

> ### StudyBridge: the AI that refuses to give you the answer.

It does what a good teacher does. Asks what you've already tried. Gives a hint, not a solution. Makes
you attempt it. Checks your attempt. Only then moves on. If you paste in homework, it says *"I'm not
going to do this for you — but I'll get you there. What's the first step you'd try?"*

**Why this wins where the generic version loses:**

- **Every other team's demo is "look, it answers the question."** Yours is *"look — it refuses to
  answer the question, and the student learns anyway."* That contrast is the entire pitch, and it
  lands in fifteen seconds on video.
- **It's the same intellectual move that made the epilepsy project strong:** turn something invisible
  and guessed into something measured. There, seizure duration. Here, **mastery** — StudyBridge ends
  every session knowing which specific sub-skill the student can and can't do, and it can prove it.
- **It gives you the teacher.** A class view of what students are actually stuck on — available
  *before* the exam instead of after. That's your Moment 4: the point where the tool stops being a
  personal gadget and starts changing an institution. It's also the thing no competing team will have.
- **It's honest about a real anxiety.** Teachers and parents are frightened of AI in education right
  now. You'd be the team with the answer to that fear rather than an example of it.

**What you cut to get there:** the Resource Library and the Opportunities Hub. Both become one line
on a roadmap slide. Keep Kinyarwanda and voice — those are real differentiators and nearly free,
since the model handles both.

That leaves **one** feature to build well: a Socratic tutor with a mastery record behind it. That is
a five-day project. The deck's five is not.

---

## Straight comparison

| | **Amagara** (epilepsy) | **StudyBridge** (sharpened) |
|---|---|---|
| Problem relevance (30%) | Narrow population, but a genuinely unserved one and a life-or-death framing | Huge population, and every judge in the room has lived it |
| Technical (30%) | **~60% already built** — 4 workflows, schema, prompts, test set | Starting today, but a smaller surface: one agent, one mastery table |
| Innovation (20%) | Measured duration, semiology video, deterministic safety triage | "The AI that won't answer" + measured mastery + the teacher view |
| UX (10%) | Chat, no install, one-handed | Chat, no install — same |
| Presentation (10%) | The 5:00 timer and a second phone lighting up | The refusal moment, then the student solving it themselves |
| Competition | Probably nobody else in this space | **Crowded.** Sharpening is not optional |
| Risk | Judges may have no personal connection to epilepsy | Blends into six similar submissions if built as pitched |

## What I'd tell you if you were my team

**Either one can win. The deciding factor is not the idea — it's which one you'll still care about at
2am on Sunday.** A team that is excited ships; a team executing someone else's better idea does not.
If the room lit up when someone said "StudyBridge," that is real information and it outweighs my
analysis.

Two things that are *not* good reasons to choose:

- **Don't stay with epilepsy because work already exists.** That's sunk cost. Much of it ports
  anyway: the n8n architecture, the Postgres pattern, the deterministic-triage-before-the-model
  design, the whole EjoChat wiring. You'd keep the skeleton and change the organs.
- **Don't switch because StudyBridge feels bigger.** Bigger market is not the same as better score.
  Broad and generic loses to narrow and undeniable, every time.

**My recommendation, stated plainly:** go with StudyBridge **only if you commit to the sharpened
version** — one feature, the refusal, the mastery record, the teacher view. If the team wants to keep
all five features, stay with Amagara, because five half-features against a 30% technical-
implementation weighting will lose to almost anything that works.

Decide today. Then don't reopen it.

---

# VERDICT — scored line by line

Team constraints as given: **2–3 people, and they want a web UI.** That changes the maths, so it's
baked into every row below.

| Criterion | Amagara | StudyBridge (sharpened) | Edge |
|---|---|---|---|
| **Problem relevance (30%)** | Real, severe, unserved — but most judges have no personal connection to epilepsy, and the impact argument needs them to follow a four-step chain to the clinic | *"AI is making students worse at learning."* Every judge has watched this happen. Ejo Labs runs a talent program for students — this is plausibly a problem they face with their own cohort | **StudyBridge** |
| **Technical (30%)** | ~60% built. But a web UI is a poor fit, so the head start is partly spent building something the product doesn't want | Starts at zero, but the sharpened surface is much smaller: one agent, one mastery table, one adaptive loop | **Even** |
| **Innovation (20%)** | Measured duration, semiology video, deterministic safety triage. Genuinely rare — nobody else will be near this space | The refusal + measured mastery is a strong contrast, but Socratic tutoring is a known idea and the category is crowded | **Amagara** |
| **UX (10%)** | Excellent as chat, muddled as a web app | Web UI is exactly what students expect | **StudyBridge** |
| **Presentation (10%)** | The 5:00 timer with a second phone lighting up beside it. Hard to beat for drama | The refusal moment is good, but quieter | **Amagara** |

**On the rubric alone it's close to a tie.** So the tiebreakers decide it, and there are four:

1. **Your team brought StudyBridge unprompted and built a deck for it.** Nobody makes an 11-slide deck
   for an idea they're lukewarm about. A team that's excited ships at 2am on Sunday; a team executing
   someone else's better idea does not.
2. **The web UI fits StudyBridge and fights Amagara.** You already told me which interface you want.
3. **2–3 people means smallest coherent scope wins.** Sharpened StudyBridge is the smallest thing here
   that's still a real product.
4. **StudyBridge's only serious risk — genericness — is fully under your control.** Amagara's risk
   (judges not connecting to epilepsy) is not.

## → Build StudyBridge, sharpened.

One condition, and it is not negotiable: **the refusal is the product.** The moment you add back the
Resource Library or the Opportunities Hub, you are a generic study chatbot with 2.5 people, and you
lose to whoever built one thing that works.

---

# What you're saying yes to

**One subject, one topic tree.** Pick S4 Mathematics, quadratic equations, three topics. Hand-write
the sub-skill taxonomy into the database — it's cheap and it makes the demo sharp.

### The loop that is the whole product

```
 1. Student:  "solve x² + 5x + 6 = 0 for my homework"
 2. Classify: homework-dump, or genuine help?
 3. REFUSE:   "I'm not going to solve it for you — but I'll get you there.
               What's the first thing you'd try?"
 4. Student attempts (badly)
 5. Grade the attempt against a specific SUB-SKILL, not the whole question
 6. Hint at the level the attempt revealed — not the answer
 7. Loop until the student does it themselves
 8. Record mastery evidence per sub-skill
 9. Session ends with a mastery card: what you can do, what you can't yet, what's next
```

Step 5 is the technically interesting part and the reason this needs an LLM. Grading a free-text
attempt against a named sub-skill is not something a form can do.

### Architecture (ports almost entirely from Amagara)

```
  Web page (one screen)          ← the only new thing
        |  POST /webhook/tutor
        v
  n8n Webhook  →  Classify (deterministic: homework-dump?)
               →  Tutor agent (EjoChat) with tools:
                    grade_attempt      → write an attempts row
                    get_weak_skills    → pick the next sub-skill
                    record_mastery     → update the mastery table
               →  JSON response
        |
        v
  Supabase:  students · topics · subskills · attempts · mastery
```

Same skeleton as Amagara — n8n backend, EjoChat, Postgres, deterministic routing before the model.
Only the trigger changes (webhook instead of Telegram) and the tables change.

### Scope discipline for 2–3 people

- **ONE page.** Chat panel on the left, live mastery sidebar on the right. No routing, no login —
  a student code in localStorage is enough for a demo.
- **The teacher view is one table on the same page**, behind a toggle. Not a second app.
- **Kinyarwanda and voice are free** — the model handles both. Keep them, they're differentiators.
- ⚠️ **Budget half a day for CORS.** The n8n Webhook node must return `Access-Control-Allow-Origin`
  and answer the browser's OPTIONS preflight. This eats a day if you meet it on Friday instead of
  today. Prove the browser→n8n→browser round trip *before* you build anything else.

### Five days

| Day | Done by end of day |
|---|---|
| **Tue 18** | Roster locked. Repo. Supabase schema. EjoChat verified. **Browser → n8n → browser echo works, CORS and all.** |
| **Wed 19** | The refusal + the hint loop. This is the product — give it the whole day. |
| **Thu 20** | Mastery: attempts graded against sub-skills, next question chosen from the weakest one. |
| **Fri 21** | Web UI real: chat + live mastery sidebar. |
| **Sat 22** | Teacher view. Kinyarwanda pass. **FEATURE FREEZE by evening.** |
| **Sun 23** | Business proposal, 1–3 pages, PDF. |
| **Mon 24** | Video. Expect 3–4 takes. Test the link in incognito. |
| **Tue 25** | Submit by midday. |

### The 15 seconds the video is built around

Student pastes homework. StudyBridge refuses. Student groans, tries anyway, gets it — and the mastery
bar fills on the right while they do.

> *"Every other tool in this competition answers the question. Ours is the only one that won't —
> and the student learns anyway. And we can prove they learned, because we measured it."*
