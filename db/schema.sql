-- StudyBridge — schema
-- Postgres / Supabase. Run once in the SQL editor, then run db/seed.sql.
-- Safe to re-run.

create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------------------
-- Curriculum: subject -> topic -> subskill
-- The sub-skill is the unit everything is measured against. A student does not
-- "know quadratics" — they can factorise but can't handle the discriminant.
-- ---------------------------------------------------------------------------

create table if not exists topics (
  id          uuid primary key default gen_random_uuid(),
  slug        text unique not null,          -- 'quadratic-equations'
  subject     text not null default 'Mathematics',
  name        text not null,
  level       text not null default 'S4',
  description text,
  order_index int  not null default 0
);

create table if not exists subskills (
  id          uuid primary key default gen_random_uuid(),
  topic_id    uuid not null references topics(id) on delete cascade,
  code        text unique not null,          -- 'QE-03' — the agent refers to skills by code
  name        text not null,
  description text,                          -- what "can do this" actually means
  order_index int not null default 0
);

create index if not exists subskills_topic_idx on subskills(topic_id, order_index);

-- ---------------------------------------------------------------------------
-- Students and their work
-- ---------------------------------------------------------------------------

create table if not exists students (
  id           uuid primary key default gen_random_uuid(),
  student_code text unique not null,         -- no login for the demo; a code is enough
  display_name text,
  level        text not null default 'S4',
  language     text not null default 'en' check (language in ('en','rw','fr')),
  created_at   timestamptz not null default now(),
  last_seen_at timestamptz not null default now()
);

create table if not exists sessions (
  id                uuid primary key default gen_random_uuid(),
  student_id        uuid not null references students(id) on delete cascade,
  topic_id          uuid references topics(id) on delete set null,
  refusal_triggered boolean not null default false,
  started_at        timestamptz not null default now(),
  ended_at          timestamptz
);

create table if not exists turns (
  id         uuid primary key default gen_random_uuid(),
  session_id uuid references sessions(id) on delete cascade,
  student_id uuid references students(id) on delete cascade,
  role       text not null check (role in ('student','tutor')),
  message    text not null,
  mode       text,                            -- 'refuse' | 'tutor'
  created_at timestamptz not null default now()
);

create index if not exists turns_student_idx on turns(student_id, created_at desc);

-- Every graded attempt. This table is the evidence: it is what lets StudyBridge
-- claim a student learned something rather than merely felt helped.
create table if not exists attempts (
  id             uuid primary key default gen_random_uuid(),
  session_id     uuid references sessions(id) on delete set null,
  student_id     uuid not null references students(id) on delete cascade,
  subskill_id    uuid not null references subskills(id) on delete cascade,
  question       text,
  student_answer text,
  verdict        text not null check (verdict in ('correct','partial','incorrect')),
  evidence       text,                         -- why the tutor judged it that way
  hint_level     int  default 0,               -- how much help was needed to get there
  created_at     timestamptz not null default now()
);

create index if not exists attempts_student_idx on attempts(student_id, created_at desc);
create index if not exists attempts_subskill_idx on attempts(subskill_id);

-- ---------------------------------------------------------------------------
-- Mastery
--
-- Computed by the DATABASE, from graded attempts — never asserted by the model.
-- Same principle as the safety triage in the archived epilepsy build: the thing
-- that must be trustworthy is not left to a language model's judgement.
-- ---------------------------------------------------------------------------

create table if not exists mastery (
  student_id      uuid not null references students(id) on delete cascade,
  subskill_id     uuid not null references subskills(id) on delete cascade,
  attempts_count  int  not null default 0,
  correct_count   int  not null default 0,
  score           numeric(4,3) not null default 0,   -- 0.000 - 1.000
  last_attempt_at timestamptz,
  primary key (student_id, subskill_id)
);

-- Exponential moving average, alpha = 0.4. Recent work counts more than old work,
-- and one lucky answer is not mastery.
create or replace function fn_update_mastery() returns trigger as $$
declare v numeric;
begin
  v := case new.verdict when 'correct' then 1.0 when 'partial' then 0.5 else 0.0 end;

  insert into mastery (student_id, subskill_id, attempts_count, correct_count, score, last_attempt_at)
  values (new.student_id, new.subskill_id, 1,
          case when new.verdict = 'correct' then 1 else 0 end,
          round(v * 0.4, 3), now())
  on conflict (student_id, subskill_id) do update
    set attempts_count  = mastery.attempts_count + 1,
        correct_count   = mastery.correct_count + case when new.verdict = 'correct' then 1 else 0 end,
        score           = round(mastery.score + (v - mastery.score) * 0.4, 3),
        last_attempt_at = now();

  return new;
end;
$$ language plpgsql;

drop trigger if exists trg_update_mastery on attempts;
create trigger trg_update_mastery after insert on attempts
  for each row execute function fn_update_mastery();

-- "Mastered" = consistently right, and more than once.
create or replace view v_student_mastery as
select st.id as student_id, st.student_code,
       t.slug as topic_slug, t.name as topic,
       sk.code, sk.name as subskill, sk.order_index,
       coalesce(m.score, 0)          as score,
       coalesce(m.attempts_count, 0) as attempts,
       (coalesce(m.score,0) >= 0.75 and coalesce(m.attempts_count,0) >= 2) as mastered
from students st
cross join subskills sk
join topics t on t.id = sk.topic_id
left join mastery m on m.student_id = st.id and m.subskill_id = sk.id;

-- The teacher view: what the class is stuck on, before the exam instead of after.
create or replace view v_class_gaps as
select sk.code, sk.name as subskill, t.name as topic, sk.order_index,
       count(distinct m.student_id)                                as students_practised,
       coalesce(round(avg(m.score), 2), 0)                          as avg_score,
       count(distinct m.student_id) filter (where m.score < 0.5)    as struggling,
       count(a.id)                                                  as total_attempts
from subskills sk
join topics t on t.id = sk.topic_id
left join mastery  m on m.subskill_id = sk.id
left join attempts a on a.subskill_id = sk.id
group by sk.code, sk.name, t.name, sk.order_index
order by avg_score asc, sk.order_index;
