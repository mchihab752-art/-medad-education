-- MEDAD security and query-performance hardening
-- Applied to the MEDAD Supabase project as migration medad_security_hardening.

revoke execute on function public.medad_is_admin() from public, anon;
revoke execute on function public.medad_is_active_teacher() from public, anon;
revoke execute on function public.medad_is_active_student() from public, anon;
grant execute on function public.medad_is_admin() to authenticated;
grant execute on function public.medad_is_active_teacher() to authenticated;
grant execute on function public.medad_is_active_student() to authenticated;

drop policy if exists "teachers manage grades" on public.grades;
create policy "teachers manage grades" on public.grades
for all to authenticated
using (
  teacher_id = (select auth.uid())
  and (select public.medad_is_active_teacher())
  and exists (
    select 1 from public.submissions s
    join public.assignments a on a.id = s.assignment_id
    where s.id = grades.submission_id
      and a.teacher_id = (select auth.uid())
  )
)
with check (
  teacher_id = (select auth.uid())
  and (select public.medad_is_active_teacher())
  and exists (
    select 1 from public.submissions s
    join public.assignments a on a.id = s.assignment_id
    where s.id = grades.submission_id
      and a.teacher_id = (select auth.uid())
  )
);

create index if not exists idx_guardian_links_student_id on public.guardian_student_links(student_id);
create index if not exists idx_courses_teacher_id on public.courses(teacher_id);
create index if not exists idx_lessons_course_id on public.lessons(course_id);
create index if not exists idx_assignments_course_id on public.assignments(course_id);
create index if not exists idx_assignments_teacher_id on public.assignments(teacher_id);
create index if not exists idx_submissions_student_id on public.submissions(student_id);
create index if not exists idx_grades_teacher_id on public.grades(teacher_id);
create index if not exists idx_announcements_author_id on public.announcements(author_id);
