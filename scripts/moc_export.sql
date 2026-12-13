-- Anonymised export of MOC answer data for research.
-- Run on the server: docker exec -i supabase-db psql -U postgres -At < moc_export.sql
-- Real ids are swapped for random codes inside temp tables that disappear
-- when the session ends, so no mapping is ever written down.
-- No names, phones, schools, exam titles or exact times leave the database.

begin;

-- Students who sit the olympiad exams (results.student_id)
create temp table exam_students on commit drop as
select student_id as real_id,
       'E' || lpad(row_number() over (order by random())::text, 4, '0') as code
from (select distinct student_id from results where student_id is not null) s;

-- Centre students (homework + live quizzes share local_students ids)
create temp table centre_students on commit drop as
select real_id,
       'C' || lpad(row_number() over (order by random())::text, 4, '0') as code
from (
  select local_student_id::text as real_id from homework_results where local_student_id is not null
  union
  select student_id::text from live_players where student_id is not null
) s;

-- Attempts get their own random ids too (a retake is a separate attempt)
create temp table exam_attempts on commit drop as
select id as real_id, row_number() over (order by random()) as attempt
from results;

create temp table hw_attempts on commit drop as
select id as real_id, row_number() over (order by random()) as attempt
from homework_results;

-- 1) Olympiad exams: one row per answered question
\o /tmp/moc-export/exam_answers.csv
\copy (select ea.attempt, es.code as student, r.exam_id as exam, (e->>'q')::int as q, nullif(e->>'user', '-') as answer, e->>'correct' as key, (e->>'isCorrect')::boolean::int as is_correct, (e->>'user' = '-')::int as is_empty, r.created_at::date as day from results r join exam_students es on es.real_id = r.student_id join exam_attempts ea on ea.real_id = r.id, jsonb_array_elements(r.details) e order by ea.attempt, q) to stdout with csv header
\o

-- Exam info: grade and size only, no titles
\o /tmp/moc-export/exams.csv
\copy (select id as exam, class_grade as grade, category_name as category, question_count, date_trunc('month', created_at)::date as month from exams where id in (select exam_id from results) order by id) to stdout with csv header
\o

-- 2) Homework and practice exams: one row per answered question.
--    homework is H<id> for a homework, P<id> for a practice exam
\o /tmp/moc-export/homework_answers.csv
\copy (select ha.attempt, cs.code as student, coalesce('H' || h.homework_id, 'P' || h.practice_exam_id) as homework, (e->>'q')::int as q, nullif(e->>'user', '-') as answer, e->>'correct' as key, (e->>'isCorrect')::boolean::int as is_correct, (e->>'user' = '-')::int as is_empty, h.created_at::date as day from homework_results h join centre_students cs on cs.real_id = h.local_student_id::text join hw_attempts ha on ha.real_id = h.id, jsonb_array_elements(case when jsonb_typeof(h.details) = 'array' then h.details else '[]' end) e order by ha.attempt, q) to stdout with csv header
\o

-- 3) Live quizzes: correctness and answer time; players without a student
--    account are dropped because they can't be followed across sessions
\o /tmp/moc-export/live_answers.csv
\copy (select cs.code as student, dense_rank() over (order by s.created_at, s.id) as session, a.question_index as q, a.is_correct::int as is_correct, a.time_taken, s.created_at::date as day from live_answers a join live_players p on p.id = a.player_id join live_sessions s on s.id = a.session_id join centre_students cs on cs.real_id = p.student_id::text order by session, student, q) to stdout with csv header
\o

-- 4) Homework titles, used to group homeworks by topic (no people in here)
\o /tmp/moc-export/homeworks.csv
\copy (select coalesce('H' || r.homework_id, 'P' || r.practice_exam_id) as homework, trim(coalesce(h.title, p.title)) as title, coalesce(p.category_name, '') as category from (select distinct homework_id, practice_exam_id from homework_results where local_student_id is not null) r left join homeworks h on h.id = r.homework_id left join practice_exams p on p.id = r.practice_exam_id order by 1) to stdout with csv header
\o

commit;
