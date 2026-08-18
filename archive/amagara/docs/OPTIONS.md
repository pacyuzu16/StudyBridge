# Five ways to attack epilepsy as a problem

Same theme, same tools, five genuinely different problems. These are not variations on one idea —
they have different users, different failure modes and different judges' reactions.

Read the "why it might not win" column honestly. That's the part that decides this.

---

## Option A — Seizure Mode: turn duration from a guess into a measurement
**(built, and my recommendation as the core)**

**The problem.** Epilepsy is almost unique in medicine: the patient is unconscious for the event.
The data must come from a terrified, untrained bystander; the event is over in two minutes and the
evidence is gone forever. The single most important number — **how long it lasted** — is always a
guess, and bystanders wildly overestimate. That guess is what a neurologist titrates a dose against,
and five minutes is the line between "wait" and "ambulance."

**Who it's for.** The caregiver — the mother, spouse or sibling who witnesses the seizure.

**What you build.** "She's seizing now" starts a live timer at that instant. Amagara coaches one
step at a time, prompts for a 10-second semiology video at one minute, warns at four, and hard-
escalates to 912 at five with a family alert. When it's over: `4m 12s, measured`.

**Why it can win.** No other team will have a live, timed, hands-free clinical instrument. It's a
real use of n8n's Wait nodes rather than another LLM wrapper. It has *a moment* — the timer hitting
5:00 while a second phone lights up — and moments are what judges remember at the end of a long day.

**Why it might not.** It only serves people already diagnosed and already registered — a small slice
of the epilepsy population. On its own the impact story is narrower than it sounds.

**Effort:** built. **Risk:** low.

---

## Option B — The front door: the 75% who were never diagnosed

**The problem.** The treatment gap isn't mainly people who stopped their drugs. It's people who
**never entered care at all**. A child falls and shakes; the family goes to a traditional healer, or
to nobody. Years pass. In the meantime the child is pulled out of school. The gap starts *before*
anyone has a diagnosis, which is exactly where no app is looking.

**Who it's for.** A worried family member who has just seen something frightening and has no idea
what it was.

**What you build.** An open, unregistered front door. "My child fell down and shook" →
**not a diagnosis**, but: what to do next time, what to write down, which health centre to go to,
what to say when you get there, and what it will cost. It hands them a printable description of what
happened so the nurse has something to work with. It also directly names and defuses the stigma
that's keeping them home.

**Why it can win.** It addresses the actual 75%, not the served minority. Judges will feel it —
almost everyone in the room knows a family this happened to.

**Why it might not.** It's the easiest option to build badly. Done carelessly it's "a chatbot that
answers questions about epilepsy," which is the single most generic submission in the competition.
And it walks close to the diagnosis line you've promised not to cross, so the safety framing has to
be immaculate.

**Effort:** low — it's mostly one extra branch. **Risk:** medium (generic-ness, safety framing).

---

## Option C — Bystanders, schools and stigma

**The problem.** Most seizures in public are handled by strangers, and the folk repertoire is
actively harmful: an object forced between the teeth, limbs restrained, sometimes burning. Broken
teeth, dislocated shoulders, aspiration. Then the child is expelled from school "for the safety of
the others," and the family stops going out.

**Who it's for.** Teachers, employers, moto drivers, market traders — the public, not the patient.

**What you build.** A scannable epilepsy ID card. A stranger scans it and gets, in five seconds:
what's happening, what to do, what never to do, and a one-tap call to the family. Plus a short
school first-aid certification flow for teachers.

**Why it can win.** The strongest emotional story of the five, and the widest beneficiary group.
"Nobody has to put a spoon in anyone's mouth again" is a line that lands.

**Why it might not.** Technically the thinnest — it's largely content delivery and a QR code. Against
a 30% technical-implementation weighting, that's a real cost.

**Effort:** low. **Risk:** medium — may read as a poster campaign rather than a system.

---

## Option D — Stock-out intelligence

**The problem.** Adherence doesn't only collapse because people forget. It collapses because the
health centre ran out of phenobarbital, and nobody upstream finds out for weeks. Every patient in
that catchment goes without, seizures return across a whole district, and the supply chain never
learns.

**Who it's for.** District pharmacists and health-system managers, with patients as the sensors.

**What you build.** "I've run out" becomes a structured signal. Aggregate by facility. When three
patients at the same health centre report a run-out in a week, that's a stock-out — flag it, map it,
alert the district. Adherence data you were already collecting becomes a supply-chain early warning.

**Why it can win.** The most genuinely novel idea here, and the only one that produces information
that does not currently exist anywhere. It reframes patients as a sensing network. Very cheap to
build — it's largely one query.

**Why it might not.** It's meaningless with one user, so the demo has to run on fabricated multi-user
data, and a sharp judge will notice. It's a slide-level idea more than a felt one.

**Effort:** very low. **Risk:** low technically, medium in how convincing the demo can be.

---

## Option E — Nocturnal seizures and SUDEP — *rejected, deliberately*

**The problem is real and it's the most serious one here.** Most epilepsy deaths are sudden,
unexpected, unwitnessed and nocturnal. Detecting them would save more lives than everything above.

**Why we're not building it.** It needs a validated sensor, and a false negative means someone dies
while the app says everything is fine. There is no honest way to build and validate that in eight
days, and a hackathon demo of a life-critical alarm that has never been tested against real data is
worse than not building it.

**Keep this in the deck anyway.** "We considered seizure detection and rejected it, and here's why"
is a 20-second slide that demonstrates judgement. Several teams *will* claim seizure prediction from
a phone. Being the team that explains why that's not real is a strong position to be in.

---

## Recommendation: B is the front door, A is the room

Don't pick one. Pick a spine.

```
  B  →  the front door        someone with no diagnosis, no account, first frightening event
        (unregistered users)  what it was, what to do, where to go, what to say

  A  →  the room              once they're registered and in care
        (Seizure Mode)        live timer, coaching, semiology video, 5-minute escalation,
                              measured duration, clinic summary

  D  →  the horizon           the vision slide, honestly labelled as future work
        (stock-out signal)    what this becomes at 10,000 users
```

This is one coherent product, not three. And it costs almost nothing to add B, because Workflow 1
**already has an `unregistered` branch** — right now it just says "you're not registered," which is a
dead end and a wasted route. Turning that dead end into the front door for the untreated 75% is
maybe two hours of work and it roughly doubles the size of the problem you can honestly claim to
address.

C is the best thing to add if you finish early. E is a slide.
