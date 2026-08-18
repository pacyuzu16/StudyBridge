# Amagara — Concept

Source text for the 1–3 page business proposal deliverable. Trim to fit; don't pad.

---

## 1. The problem

Epilepsy is the most common serious neurological condition in the world. WHO's headline figures:
roughly **50 million people** live with epilepsy, about **80% of them in low- and middle-income
countries**, and in low-income settings **up to three quarters receive no appropriate treatment** —
the "epilepsy treatment gap." Up to **70% of people with epilepsy could become seizure-free** on
correctly dosed, consistently taken medication.

> **Verify before submitting.** Pull the current numbers from the WHO epilepsy fact sheet and, if you
> can find one, a Rwanda- or East-Africa-specific prevalence study. Cite them in the proposal.
> Judges notice invented statistics, and a real citation is cheap credibility. Do not guess a
> Rwanda-specific figure — either source it or write "approximately 1% prevalence, consistent with
> regional estimates."

That gap is not mainly a drug-availability problem. Phenobarbital and carbamazepine are on the
essential medicines list and are cheap. The gap is an **information and follow-through** problem,
and it shows up in four places:

**a) The seizure record does not exist.**
A neurologist decides whether to raise a dose, switch drugs, or investigate further based on seizure
frequency, timing, duration and type. The patient cannot supply this — during a convulsive seizure
they are unconscious, and afterwards they are post-ictally confused. The caregiver who witnessed it
was frightened and not taking notes. Paper diaries are handed out and lost. So consultations run on
"a few, I think" — and the dose stays wrong for another three months.

**b) Adherence collapses quietly.**
Anti-seizure medication is daily, indefinite, and works by making nothing happen. When nothing
happens for two months, people stop. Stopping abruptly can trigger *status epilepticus* — a
life-threatening prolonged seizure. Nobody is watching the gap between refills.

**c) Bystander first aid is often actively harmful.**
The folk repertoire in much of the region includes forcing an object between the teeth, restraining
limbs, and applying heat or burning substances. These cause broken teeth, dislocated shoulders,
aspiration and burns. Meanwhile the one thing that actually saves a life — recognising that a
seizure past **5 minutes** is a medical emergency and calling an ambulance — is not widely known.

**d) Stigma keeps people out of the clinic.**
Epilepsy is still widely read as spirit possession, curse, or a contagious illness spread by saliva.
People are pulled out of school, refused work, and taken to traditional healers instead of a health
centre. A private channel that answers questions without a face-to-face judgement has real value.

## 2. Target users

**Primary — the dyad, not the individual.** Epilepsy care in Rwanda is family care.
- **The person with epilepsy**, typically diagnosed young, on one or two daily drugs, seen at a
  health centre with referral upward to a district hospital or Ndera Neuropsychiatric Hospital.
- **The caregiver** — a parent, spouse or sibling who witnesses the seizures. *This is the person who
  reports events.* Designing for the patient alone is the mistake most seizure-diary apps make.

**Secondary — the clinicians.** Health-centre nurses and district clinicians who manage epilepsy in
short visits, and the small number of neurologists at referral level. They are the consumers of the
clinic summary, not users of the chat.

**Tertiary — Community Health Workers.** Rwanda's CHW network already does household-level follow-up.
Aggregate adherence flags are the natural route to a real deployment after the hackathon.

**Why this population and this channel:** WhatsApp is already how Rwandan families communicate.
Adoption cost is a phone number, not an app install, an app store account, or storage on a shared
handset. Voice notes carry users who don't type comfortably.

## 3. The solution

A chat companion on WhatsApp/Telegram with four jobs.

**Seizure diary by conversation.** The caregiver types or sends a voice note: *"Uwase yaguye saa
tatu z'ijoro, byamaze nk'iminota ibiri, yarumye ururimi."* The agent extracts structured fields —
time, duration, type, awareness, injury, incontinence, post-ictal duration, suspected trigger — and
writes a row to the database. What it cannot infer it *asks*, one question at a time, and it never
invents a value. Low-confidence extractions are flagged `needs_review` rather than silently trusted.

**Medication reminders that produce data.** Scheduled messages at the patient's own dosing times.
The reply — "taken" / "not yet" — is logged. A missed-dose streak raises a caregiver alert. The
adherence percentage becomes a line in the clinic summary, which is the first time most clinicians
will have seen a real adherence number for that patient.

**First-aid coach.** "He is seizing now" switches the agent into a short, imperative, one-step-at-a-
time protocol: time it, clear the space, cushion the head, nothing in the mouth, do not restrain,
recovery position once convulsions stop. It starts a 5-minute timer, and at 5 minutes it says to
call an ambulance and pushes an alert to the registered caregiver. This is the feature that can
save a life, and it is the one to demo first.

**Clinic summary.** A generated one-pager: seizure count and trend, timing pattern, longest event,
adherence percentage, missed-dose streaks, recorded triggers, and flagged red flags. The patient
brings it to their appointment. This is the piece that makes the project a *health-system*
intervention rather than a personal-tracking app.

## 4. How AI and STP'26 tools were applied

*(The rubric asks for this explicitly — be concrete, name the tools.)*

- **n8n Cloud Pro** is the entire backend: chat triggers, the AI agent and its tools, the reminder
  cron, the weekly report generator, and the alert escalation. There is no separate server.
- **EjoChat API** provides the language model, in two distinct roles:
  1. *Conversational* — empathetic, plain-language replies in Kinyarwanda or English.
  2. *Structured extraction* — turning free-form narrative into typed clinical fields. This is
     the technically interesting part and the reason this needs an LLM at all. A form would be
     faster to build and nobody would fill it in mid-crisis.
- **Postgres (Supabase)** as the clinical record, so the data outlives the chat session and can be
  queried for reports.
- **GitHub** for source, workflow exports, schema and documentation.

The design principle: **AI for understanding messy human input, deterministic code for anything
clinical.** Dose schedules, the 5-minute threshold, red-flag rules and escalation are hard-coded in
n8n logic — never left to the model's judgement. This is a defensible engineering choice and worth
saying out loud in the video.

## 5. Value and impact

**For the family.** A record that exists. A reminder that lands. Correct instructions in the ninety
seconds when it matters. Somewhere to ask "is it contagious?" without being seen asking.

**For the clinician.** A patient who arrives with seizure counts, timings and an adherence figure
turns a guessing consultation into a titration decision. This is the highest-leverage effect: the
drugs already work: the dosing information doesn't reach the person who sets the dose.

**For the health system (the vision slide).** Consented, de-identified aggregate data — seizure
burden by district, adherence rates, stock-out signals when adherence drops across a catchment at
once — is epilepsy surveillance data that does not currently exist. Say this as a *future* direction,
honestly labelled.

**Honest limits — state these; they raise your score rather than lower it.**
- Amagara does not detect seizures. It records what a human reports. Automatic detection needs a
  wearable and clinical validation, and any team claiming it in a week is overclaiming.
- It does not predict seizures. Reliable prediction is an open research problem.
- It does not replace a clinician, and it will not tell anyone to change a dose.
- Self-reported data is imperfect; unwitnessed nocturnal seizures are systematically under-counted.

## 6. What would make this real after the hackathon

1. Kinyarwanda accuracy testing with actual caregivers, not with the team's own phrasing.
2. A pilot with one health centre's epilepsy clinic — 20 patients, 3 months, measuring whether
   consultations change.
3. Ethics approval and a proper data-protection posture under Rwanda's Law No. 058/2021 on personal
   data protection. Health data is special-category; consent, minimisation and deletion need to be
   real, not a checkbox.
4. WhatsApp Business API verification for the production channel.
