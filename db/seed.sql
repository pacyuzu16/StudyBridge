-- StudyBridge — curriculum seed
-- S4 Mathematics. One topic is fleshed out properly (quadratics); the neighbours
-- exist so "what should I work on next" can point somewhere real.
-- Run after db/schema.sql. Safe to re-run.

insert into topics (slug, subject, name, level, description, order_index) values
  ('linear-equations',       'Mathematics', 'Linear Equations',       'S4', 'Solving equations of the form ax + b = c', 1),
  ('quadratic-equations',    'Mathematics', 'Quadratic Equations',    'S4', 'Solving equations where the highest power of x is 2', 2),
  ('simultaneous-equations', 'Mathematics', 'Simultaneous Equations', 'S4', 'Solving two equations with two unknowns', 3)
on conflict (slug) do nothing;

-- --- Quadratic equations: the demo topic ------------------------------------
-- Ordered roughly by dependency. The tutor uses `code` to refer to a skill.
insert into subskills (topic_id, code, name, description, order_index)
select id, v.code, v.name, v.description, v.ord
from topics, (values
  ('QE-01', 'Recognise a quadratic',        'Can tell a quadratic from a linear equation by spotting the x² term', 1),
  ('QE-02', 'Rearrange to standard form',   'Can rewrite any quadratic as ax² + bx + c = 0 before solving', 2),
  ('QE-03', 'Identify a, b and c',          'Can read off the coefficients correctly, including signs and a=1 cases', 3),
  ('QE-04', 'Factorise when a = 1',         'Can find two numbers that multiply to c and add to b', 4),
  ('QE-05', 'Solve by factorising',         'Can apply the zero-product rule: if AB = 0 then A = 0 or B = 0', 5),
  ('QE-06', 'Apply the quadratic formula',  'Can substitute into x = (-b ± √(b²-4ac)) / 2a without sign errors', 6),
  ('QE-07', 'Use the discriminant',         'Can compute b²-4ac and say how many real roots there are', 7),
  ('QE-08', 'Simplify surds in an answer',  'Can leave an answer as an exact simplified surd rather than a decimal', 8),
  ('QE-09', 'Interpret the two roots',      'Can explain what two solutions mean in a word problem, and reject impossible ones', 9)
) as v(code, name, description, ord)
where topics.slug = 'quadratic-equations'
on conflict (code) do nothing;

-- --- Linear equations: prerequisite -----------------------------------------
insert into subskills (topic_id, code, name, description, order_index)
select id, v.code, v.name, v.description, v.ord
from topics, (values
  ('LE-01', 'Collect like terms',      'Can gather x terms on one side and numbers on the other', 1),
  ('LE-02', 'Balance both sides',      'Understands that whatever is done to one side must be done to the other', 2),
  ('LE-03', 'Handle negative signs',   'Can subtract and divide by negatives without losing a sign', 3),
  ('LE-04', 'Check a solution',        'Can substitute the answer back in to verify it', 4)
) as v(code, name, description, ord)
where topics.slug = 'linear-equations'
on conflict (code) do nothing;

-- --- Simultaneous equations: what comes next --------------------------------
insert into subskills (topic_id, code, name, description, order_index)
select id, v.code, v.name, v.description, v.ord
from topics, (values
  ('SE-01', 'Solve by substitution',   'Can rearrange one equation and substitute into the other', 1),
  ('SE-02', 'Solve by elimination',    'Can scale equations so one variable cancels', 2),
  ('SE-03', 'Interpret graphically',   'Understands the solution is where the two lines cross', 3),
  ('SE-04', 'Spot no/infinite solutions', 'Recognises parallel and identical lines', 4)
) as v(code, name, description, ord)
where topics.slug = 'simultaneous-equations'
on conflict (code) do nothing;

-- --- Demo classmates --------------------------------------------------------
-- The teacher view needs a class. These are fabricated students so the "what is
-- the class stuck on" screen has something real to show in the video.
insert into students (student_code, display_name, level) values
  ('S4-001', 'Keza',    'S4'),
  ('S4-002', 'Mugisha', 'S4'),
  ('S4-003', 'Uwase',   'S4'),
  ('S4-004', 'Ishimwe', 'S4'),
  ('S4-005', 'Gasore',  'S4')
on conflict (student_code) do nothing;

-- Give them a believable spread: most can factorise, almost nobody can handle
-- the discriminant. That gap is the story the teacher view tells.
insert into attempts (student_id, subskill_id, question, student_answer, verdict, evidence)
select st.id, sk.id, 'seed', 'seed', v.verdict, 'seeded demo data'
from students st
join subskills sk on sk.code = v.code
join (values
  ('S4-001','QE-04','correct'),  ('S4-001','QE-05','correct'),  ('S4-001','QE-07','incorrect'),
  ('S4-002','QE-04','correct'),  ('S4-002','QE-05','partial'),  ('S4-002','QE-07','incorrect'),
  ('S4-003','QE-04','partial'),  ('S4-003','QE-05','correct'),  ('S4-003','QE-07','incorrect'),
  ('S4-004','QE-04','correct'),  ('S4-004','QE-05','correct'),  ('S4-004','QE-07','partial'),
  ('S4-005','QE-04','incorrect'),('S4-005','QE-05','partial'),  ('S4-005','QE-07','incorrect')
) as v(scode, code, verdict) on v.scode = st.student_code
where not exists (select 1 from attempts a where a.question = 'seed' and a.student_id = st.id and a.subskill_id = sk.id);
