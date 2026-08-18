# Plan to 25 August 2026

Today is **Tuesday 18 August**. Submission closes **Tuesday 25 August**. Demo day **Friday 28 August**,
Digital Transformation Centre, Kigali.

That is **seven days**, and two of them go to the video and proposal. Assume five build days.

> ⚠️ If the team is switching to StudyBridge, read `docs/DECISION.md` first. That call has to be made
> today, and this plan then needs re-pointing at the new build.

## Do today, before anything else

- [ ] **Lock the team roster — the deadline is TODAY, 18 August.** Nothing else on this list matters
      if the roster is wrong.
- [ ] **Settle the theme — epilepsy or StudyBridge.** Not tomorrow. Today.
- [ ] Pick a group name. It goes in the submission subject line: `STP 2026 hackathon - [group_name]`.
- [ ] Create the GitHub repo, push this scaffold, add every teammate as a collaborator.
- [ ] **Verify the EjoChat API works** — one `curl`, see `docs/ARCHITECTURE.md`. If it isn't
      OpenAI-compatible you need to know today, not on Friday.

## Role split

Four roles. If you have three people, one person takes Build + Data. If you have five, the extra
person owns Kinyarwanda testing full-time — it is worth a whole person.

| Role | Owns | Deliverable |
|---|---|---|
| **Build** | The three n8n workflows, credentials, Telegram bot | Working demo |
| **Data** | Supabase schema, seed data, queries, report views | Real rows in real tables |
| **Prompt & Test** | System prompt, the 10-case test set, Kinyarwanda phrasing | A passing test table |
| **Story** | Business proposal, video, slides, research citations | Submission email |

**Story must not be a leftover job for whoever finishes last.** It's 40% of the marks
(problem relevance 30% + presentation 10%) and it takes real time.

## Day by day

**Tue 18 — Setup.** Roster locked. Repo up. Supabase project created and `db/schema.sql` run.
Telegram bot created with @BotFather. EjoChat verified. Seed yourself as patient `AMG-0001`.
*End of day: you can send your bot a message and see it arrive in an n8n execution log.*

**Wed 19 — First conversation.** Import `01-companion-agent.json`. Fix every credential.
Get the round trip working end to end: message in → patient found → agent replies → reply arrives
in Telegram. Don't tune the prompt yet, just make the pipe work.
*End of day: the bot talks back.*

**Thu 20 — The core feature.** Get `log_seizure` writing correct rows. This is the project; give it
a full day. Work through test cases 1, 4, 7 from `prompts/system-prompt.md`. Watch what the model
actually passes to the tool — the failure mode is invented durations, so check for those specifically.
*End of day: you describe a seizure in a sentence and a correct row appears in Postgres.*

**Fri 21 — Safety paths.** Emergency branch and the red-flag scan. Run cases 2, 3, 5, 8, 9, 10.
Then import `02-medication-reminders.json`; set a medication schedule a few minutes ahead and watch
a reminder fire and log.
*End of day: "it's been going 6 minutes" produces the 912 message and a caregiver alert.*

**Sat 22 (day) — The report.** Import `03-weekly-clinician-report.json`. Backfill 3–4 weeks of realistic
fabricated seizure and dose data so the summary has something to say — an empty report demos badly.
Run the workflow manually.
*End of day: a plausible weekly summary lands in Telegram.*

**Sat 22 (evening) — FEATURE FREEZE. Polish only.** Kinyarwanda pass over every canned string. Fix awkward
replies. Run the full 10-case test set and screenshot the results table.
*From here on, no new features. Something will break on Monday and you need the slack.*

**Sun 23 — Proposal.** Cut `docs/CONCEPT.md` down to 3 pages. Find and cite the real WHO figures.
Export to PDF. Draft the video script and rehearse it against a stopwatch.

**Mon 24 — Video.** Record. Expect 3–4 takes. Upload to YouTube (unlisted) or Drive and
**test the link in an incognito window** — a broken share link is the most common way a good
project scores zero on presentation.

**Tue 25 — Submit early.** Send by midday, not at 23:00. Then prepare for demo day on the 28th.

## Stretch goals — only if you are ahead by Saturday

In priority order. Each is a genuine differentiator, and none is worth risking the core demo for.

1. **Voice notes.** Transcribe Telegram audio, feed the text into the same path. Highest real-world
   value, because caregivers won't type paragraphs.
2. **Clinic summary as a PDF** with a QR code, instead of a chat message.
3. **A read-only clinician dashboard** on Supabase's REST API — one page, one table.
4. **WhatsApp channel** alongside Telegram.

## Demo video script (2–4 minutes)

Aim for **3:00**. Show the product working; don't narrate slides.

**0:00–0:20 — The team.** Names, group name, one line each. Get off screen fast.

**0:20–0:50 — The problem.** One statistic, one human sentence. Something like:
> "About 80% of people with epilepsy live in countries like ours, and up to three quarters of them
> get no proper treatment. It's usually not because the medicine is missing — phenobarbital costs
> almost nothing. It's because when a patient reaches the clinic, nobody can say how many seizures
> they had, or when. So the dose never gets corrected."

**0:50–2:20 — The demo. Screen recording, live product, no slides.** In this order:

1. *(0:50)* **The emergency.** Type "she is shaking now, it's been 6 minutes." Show the 912 reply
   land, and the caregiver's phone lighting up beside it. **Lead with this** — it is the most
   arresting thing you have.
2. *(1:20)* **The diary.** Send a natural Kinyarwanda sentence about last night's seizure. Cut to
   the Supabase table and show the structured row that appeared. *"No form. She just told it what
   happened."*
3. *(1:50)* **The reminder** firing, and the "taken" reply being logged.
4. *(2:05)* **The clinic summary** — the one-pager the patient carries to the appointment.
   *"This is what the nurse has never had before."*

**2:20–2:45 — The technology.** n8n Cloud Pro for the whole backend, EjoChat for language and
structured extraction, Postgres for the record. Then say the line that separates you from the other
chatbot submissions:
> "The AI never decides what an emergency is. That check is deterministic code, because it's the one
> place where being wrong is fatal."

**2:45–3:00 — Impact and honesty.**
> "Amagara doesn't diagnose, doesn't predict seizures, and never changes a dose. It makes sure that
> when a family finally reaches a clinician, the clinician has something to work with."

### Recording notes

- **Fabricated patient data only.** Never film a real person's record.
- Record the phone screen and the database side by side. Seeing a sentence become a row is the whole pitch.
- Rehearse until you're inside 4:00 without rushing. Over-length is an easy mark to lose.
- Show the 912 number on screen when it appears.

## Submission checklist

- [ ] GitHub repo public, README explains how to run it
- [ ] All three n8n workflow JSONs exported **after** your final edits, committed
- [ ] Credentials scrubbed from every export — **check this twice**
- [ ] Business proposal, 1–3 pages, PDF, with real citations
- [ ] Video 2–4 min, link tested in incognito
- [ ] Email to `info@ejolabs.com`, subject exactly `STP 2026 hackathon - [group_name]`
- [ ] Sent by **25 August**
