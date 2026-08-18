# Plan to 25 August 2026

Today is **Tuesday 18 August**. Submission closes **Tuesday 25 August**. Demo day **Friday 28 August**,
Digital Transformation Centre, Kigali.

Seven days. Two go to the proposal and video. **Five build days, 2–3 people.**

## Today, before anything else

- [ ] **Lock the team roster — the deadline is TODAY, 18 August.**
- [ ] Pick the group name. It goes in the submission subject: `STP 2026 hackathon - [group_name]`.
- [ ] Push this repo to `github.com/pacyuzu16/StudyBridge`, add every teammate as a collaborator.
- [ ] Supabase project → run `db/schema.sql` then `db/seed.sql`.
- [ ] **Verify EjoChat with one curl** (below). If it isn't OpenAI-compatible you need to know today.
- [ ] **Prove browser → n8n → browser.** Import the workflow, activate it, paste the Production URL
      into `web/index.html`, open the page, send anything. This is the riskiest hour of the week —
      spend it now, not on Friday.

```bash
curl -sS https://<EJOCHAT_BASE_URL>/v1/chat/completions -H "Authorization: Bearer $EJOCHAT_API_KEY" -H "Content-Type: application/json" -d '{"model":"<model-id>","messages":[{"role":"user","content":"ping"}]}'
```

If EjoChat is *not* OpenAI-shaped, swap the two `lmChatOpenAi` nodes for HTTP Request nodes and drop
the agent's tool-calling in favour of one structured extraction call. That changes the middle of the
workflow and nothing else.

## Roles (2–3 people)

| Role | Owns |
|---|---|
| **Build** | n8n workflow, Supabase, credentials, the round trip |
| **Prompt & Test** | The tutor prompt, the 10-case test set, Kinyarwanda phrasing. **This is the product** — it is not a spare-time job |
| **Story & UI** | `web/index.html`, the proposal, the video |

With two people: Build takes the UI, Prompt takes the story. With three: one each.

**The prompt is worth more than the CSS.** Every hour on the refusal shows up in the demo; an hour
on spacing does not.

## Day by day

**Tue 18 — the pipe.** Everything in the checklist above. Nothing else.
*Done when: you type into the web page and any reply comes back from n8n.*

**Wed 19 — the refusal.** The whole day on the one thing that makes this project different. Tune
the `Classify` regexes and the prompt until cases 1, 2 and 7 pass reliably. Push it: ask five
different ways, plead, claim it's due in an hour. **If it caves on the third ask, the product doesn't
work.**
*Done when: you cannot get an answer out of it, and being refused still feels encouraging.*

**Thu 20 — mastery.** `grade_attempt` writing correct rows. Watch what the model passes: the failure
mode is grading the whole question instead of one sub-skill. Check the trigger moves the score.
*Done when: a wrong answer produces an `attempts` row with the right sub-skill code, and the mastery
number moves.*

**Fri 21 — the loop closes.** Mastery bars animate live in the sidebar. The tutor picks the next
question from the weakest sub-skill via `get_weak_subskills`.
*Done when: you can go confusion → hint → attempt → correction → mastery in one unbroken session.*

**Sat 22 — teacher view, Kinyarwanda, then FREEZE.** Class table working off the seeded students.
Kinyarwanda pass over the prompt and every fixed string. Run all 10 test cases and screenshot the
`attempts` table.
***Feature freeze Saturday evening.*** Something will break on Monday and you need the slack.

**Sun 23 — proposal.** 1–3 pages: problem, users, solution, how AI and the STP'26 tools were applied,
value and impact. Export PDF. Draft the video script and rehearse against a stopwatch.

**Mon 24 — video.** Expect 3–4 takes. Upload to YouTube (unlisted) or Drive, then **open the link in
an incognito window** — a broken share link is the most common way a good project scores zero on
presentation.

**Tue 25 — submit by midday.** Not 23:00.

## Stretch — only if you're ahead on Saturday

1. **Voice input.** Speak the attempt instead of typing. Real accessibility, and cheap.
2. **A second topic** fully populated, to show the taxonomy isn't hard-coded to one thing.
3. **Photo of an exercise book** → attempt. Highest wow, highest risk. Saturday only.

Not the Resource Library. Not the Opportunities Hub. Those are roadmap slides.

## Video script (aim 3:00)

**0:00–0:20 — team.** Names, group name, one line each. Get off screen.

**0:20–0:50 — the problem.** Say the real thing:
> "For two years students have been pasting homework into AI, copying the answer, and handing it in.
> It feels like studying. Then the exam comes and there's nothing there. Right now, AI is making
> students worse at learning."

**0:50–2:20 — demo, live product, no slides.**
1. *(0:50)* **The refusal.** Paste homework. It says no. Say *"it's due tomorrow."* **It still says
   no.** ← this is the whole video, don't rush it
2. *(1:25)* **The student works.** Give a wrong answer, take the hint, get it right. Show the mastery
   bar filling on the right *while it happens*.
3. *(1:55)* **The teacher view.** *"Twenty-two students can factorise. Three can use the discriminant.
   That's Monday's lesson — and the teacher knows before the exam, not after."*

**2:20–2:45 — technology.** n8n Cloud Pro as the entire backend, EjoChat for tutoring and grading,
Postgres for the record. Then the line that separates you from the other study bots:
> "The refusal isn't the AI choosing to be strict. Being helpful is a model's strongest instinct, so
> we don't rely on it — a deterministic check runs first, and if it fires, the request never reaches
> a code path that could produce an answer."

**2:45–3:00 — close.**
> "Every other tool in this competition answers the question. Ours is the only one that won't — and
> the student learns anyway. And we can prove they learned, because we measured it."

### Recording notes
- Screen-record the page and the Supabase `attempts` table side by side. Watching a wrong answer
  become a graded row is the pitch.
- Fabricated student data only.
- Inside 4:00 without rushing. Over-length is an easy mark to lose.

## Submission checklist

- [ ] Repo public, README explains how to run it
- [ ] Workflow JSON re-exported **after** final edits — credentials scrubbed, checked twice
- [ ] Proposal 1–3 pages, PDF
- [ ] Video 2–4 min, link tested in incognito
- [ ] Email `info@ejolabs.com`, subject exactly `STP 2026 hackathon - [group_name]`
- [ ] Sent **25 August**
