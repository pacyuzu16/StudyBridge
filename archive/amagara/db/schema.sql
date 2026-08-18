-- Amagara — Epilepsy & Seizure Companion
-- Postgres / Supabase schema.
-- Run once in the Supabase SQL editor. Safe to re-run: everything is IF NOT EXISTS.

create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------------------
-- People
-- ---------------------------------------------------------------------------

create table if not exists patients (
  id              uuid primary key default gen_random_uuid(),
  patient_code    text unique not null,              -- display identifier, e.g. 'AMG-0142'. NOT a national ID.
  display_name    text,                              -- first name / nickname only
  birth_year      int check (birth_year between 1900 and 2100),
  sex             text check (sex in ('female','male','other','undisclosed')),
  language        text not null default 'rw' check (language in ('rw','en','fr')),
  chat_id         text unique,                       -- Telegram chat id / WhatsApp msisdn
  phone           text,
  clinic_name     text,
  clinician_name  text,
  diagnosis_notes text,
  is_pregnant     boolean not null default false,    -- drives the valproate flag in docs/SAFETY.md
  consent_at      timestamptz,                       -- null = not yet consented; block logging until set
  active          boolean not null default true,
  created_at      timestamptz not null default now()
);

create table if not exists caregivers (
  id             uuid primary key default gen_random_uuid(),
  patient_id     uuid not null references patients(id) on delete cascade,
  display_name   text,
  chat_id        text,
  phone          text,
  relationship   text,                               -- 'mother', 'spouse', 'sibling', 'chw'
  is_primary     boolean not null default false,
  receives_alerts boolean not null default true,
  created_at     timestamptz not null default now()
);

create index if not exists caregivers_patient_idx on caregivers(patient_id);
create index if not exists caregivers_chat_idx    on caregivers(chat_id);

-- ---------------------------------------------------------------------------
-- Medication
-- ---------------------------------------------------------------------------

create table if not exists medications (
  id             uuid primary key default gen_random_uuid(),
  patient_id     uuid not null references patients(id) on delete cascade,
  drug_name      text not null,                      -- 'phenobarbital', 'carbamazepine', 'sodium valproate'
  dose_text      text not null,                      -- free text as written on the prescription, e.g. '100mg'
  schedule_times time[] not null,                    -- e.g. '{08:00,20:00}' — local time
  start_date     date not null default current_date,
  end_date       date,
  active         boolean not null default true,
  notes          text,
  created_at     timestamptz not null default now()
);

create index if not exists medications_patient_idx on medications(patient_id) where active;

create table if not exists medication_logs (
  id             uuid primary key default gen_random_uuid(),
  patient_id     uuid not null references patients(id) on delete cascade,
  medication_id  uuid references medications(id) on delete set null,
  scheduled_at   timestamptz not null,
  status         text not null default 'pending'
                   check (status in ('pending','taken','missed','skipped','unknown')),
  responded_at   timestamptz,
  source         text not null default 'reminder'    -- 'reminder' | 'self_report' | 'system'
                   check (source in ('reminder','self_report','system')),
  note           text,
  created_at     timestamptz not null default now(),
  unique (medication_id, scheduled_at)               -- makes the reminder cron idempotent
);

create index if not exists medlogs_patient_time_idx on medication_logs(patient_id, scheduled_at desc);
create index if not exists medlogs_pending_idx      on medication_logs(status, scheduled_at) where status = 'pending';

-- ---------------------------------------------------------------------------
-- Seizures — the core clinical record
-- ---------------------------------------------------------------------------

create table if not exists seizure_events (
  id                 uuid primary key default gen_random_uuid(),
  patient_id         uuid not null references patients(id) on delete cascade,
  reported_by        text,                           -- chat_id of reporter
  reporter_role      text check (reporter_role in ('patient','caregiver','chw','clinician')),

  occurred_at        timestamptz not null,

  -- Seizure Mode: the timer runs from the moment the caregiver says "it's happening now",
  -- so duration is MEASURED rather than recalled. This is the core of the product.
  started_at         timestamptz,                    -- set when live mode opens
  ended_at           timestamptz,                    -- set when the caregiver says it stopped
  is_live            boolean not null default false, -- an event currently in progress
  duration_source    text not null default 'reported'
                       check (duration_source in ('measured','reported','unknown')),
  video_file_id      text,                           -- semiology clip: tells focal from generalised

  duration_seconds   int check (duration_seconds >= 0 and duration_seconds < 86400),
  seizure_type       text check (seizure_type in (
                       'tonic_clonic','focal_aware','focal_impaired','absence',
                       'myoclonic','atonic','status_epilepticus','unknown')),
  awareness          text check (awareness in ('aware','impaired','unknown')),

  aura               boolean,
  injury             boolean,
  injury_notes       text,
  incontinence       boolean,
  postictal_minutes  int check (postictal_minutes >= 0),
  suspected_triggers text[],                         -- 'missed_medication','sleep_deprivation','illness_fever',
                                                     -- 'alcohol','stress','menstruation','flashing_lights','unknown'
  rescue_med_given   boolean,
  location           text,
  emergency_called   boolean not null default false,

  raw_report         text not null,                  -- verbatim caregiver message — always keep the original
  confidence         numeric(3,2) check (confidence between 0 and 1),
  needs_review       boolean not null default false, -- true when confidence < 0.6; shown as uncertain in reports
  created_at         timestamptz not null default now()
);

create index if not exists seizures_patient_time_idx on seizure_events(patient_id, occurred_at desc);
create index if not exists seizures_live_idx on seizure_events(patient_id) where is_live;

-- A patient can only have one seizure in progress at a time.
create unique index if not exists seizures_one_live_per_patient on seizure_events(patient_id) where is_live;

-- ---------------------------------------------------------------------------
-- Alerts, reports, transcript
-- ---------------------------------------------------------------------------

create table if not exists alerts (
  id          uuid primary key default gen_random_uuid(),
  patient_id  uuid not null references patients(id) on delete cascade,
  alert_type  text not null,                         -- 'emergency','seizure_cluster','missed_dose_streak',
                                                     -- 'pregnancy_valproate','safeguarding'
  severity    text not null default 'info' check (severity in ('info','warning','critical')),
  details     text,
  sent_to     text[],
  sent_at     timestamptz not null default now(),
  resolved_at timestamptz
);

create index if not exists alerts_patient_idx on alerts(patient_id, sent_at desc);

create table if not exists reports (
  id           uuid primary key default gen_random_uuid(),
  patient_id   uuid not null references patients(id) on delete cascade,
  period_start date not null,
  period_end   date not null,
  metrics      jsonb not null default '{}'::jsonb,
  summary_text text,
  created_at   timestamptz not null default now()
);

create table if not exists conversations (
  id          uuid primary key default gen_random_uuid(),
  patient_id  uuid references patients(id) on delete cascade,
  chat_id     text,
  direction   text not null check (direction in ('inbound','outbound')),
  channel     text not null default 'telegram',
  message     text,
  intent      text,                                  -- 'seizure_report','med_log','first_aid','question','other'
  created_at  timestamptz not null default now()
);

create index if not exists conversations_chat_idx on conversations(chat_id, created_at desc);

-- ---------------------------------------------------------------------------
-- Views used by the weekly report (Workflow 3)
-- ---------------------------------------------------------------------------

create or replace view v_weekly_seizure_summary as
select
  p.id                                as patient_id,
  p.patient_code,
  p.display_name,
  p.chat_id,
  count(s.id)                         as seizures_7d,
  max(s.duration_seconds)             as longest_seconds,
  count(*) filter (where s.injury)    as injuries_7d,
  count(*) filter (where s.needs_review) as uncertain_7d,
  min(s.occurred_at)                  as first_event,
  max(s.occurred_at)                  as last_event
from patients p
left join seizure_events s
  on s.patient_id = p.id
 and s.occurred_at >= now() - interval '7 days'
where p.active
group by p.id, p.patient_code, p.display_name, p.chat_id;

create or replace view v_weekly_adherence as
select
  p.id as patient_id,
  count(m.id)                                       as doses_scheduled_7d,
  count(*) filter (where m.status = 'taken')        as doses_taken_7d,
  case when count(m.id) = 0 then null
       else round(100.0 * count(*) filter (where m.status = 'taken') / count(m.id))
  end                                               as adherence_pct_7d
from patients p
left join medication_logs m
  on m.patient_id = p.id
 and m.scheduled_at >= now() - interval '7 days'
 and m.scheduled_at <  now()
where p.active
group by p.id;

-- ---------------------------------------------------------------------------
-- Demo seed. Replace the chat_id with your own Telegram chat id before testing.
-- Everything below is fabricated. Never seed a real person's clinical data.
-- ---------------------------------------------------------------------------

-- insert into patients (patient_code, display_name, birth_year, sex, language, chat_id, clinic_name, consent_at)
-- values ('AMG-0001', 'Uwase', 2009, 'female', 'rw', 'YOUR_TELEGRAM_CHAT_ID', 'Kacyiru Health Centre', now())
-- on conflict (patient_code) do nothing;
--
-- insert into caregivers (patient_id, display_name, chat_id, relationship, is_primary)
-- select id, 'Mukamana', 'YOUR_SECOND_CHAT_ID', 'mother', true from patients where patient_code = 'AMG-0001';
--
-- insert into medications (patient_id, drug_name, dose_text, schedule_times)
-- select id, 'carbamazepine', '200mg', '{08:00,20:00}'::time[] from patients where patient_code = 'AMG-0001';
