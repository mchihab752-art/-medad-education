-- MEDAD initial database schema
-- Apply with Supabase SQL Editor or Supabase CLI.
create extension if not exists pgcrypto;

do $$ begin
  create type public.user_role as enum ('admin','teacher','student','guardian');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.account_status as enum ('pending','active','rejected','suspended');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.school_stage as enum ('primary','middle','secondary');
exception when duplicate_object then null; end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  phone text,
  role public.user_role not null default 'student',
  status public.account_status not null default 'pending',
  stage public.school_stage,
  grade_level smallint,
  school_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint grade_level_valid check (
    grade_level is null or
    (stage = 'primary' and grade_level between 1 and 5) or
    (stage = 'middle' and grade_level between 1 and 4) or
    (stage = 'secondary' and grade_level between 1 and 3)
  )
);

create table if not exists public.guardian_student_links (
  id uuid primary key default gen_random_uuid(),
  guardian_id uuid not null references public.profiles(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  status public.account_status not null default 'pending',
  created_at timestamptz not null default now(),
  unique (guardian_id, student_id),
  check (guardian_id <> student_id)
);

create table if not exists public.courses (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.profiles(id) on delete restrict,
  title text not null,
  description text,
  stage public.school_stage not null,
  grade_level smallint not null,
  subject text not null,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  constraint course_grade_valid check (
    (stage = 'primary' and grade_level between 1 and 5) or
    (stage = 'middle' and grade_level between 1 and 4) or
    (stage = 'secondary' and grade_level between 1 and 3)
  )
);

create table if not exists public.lessons (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses(id) on delete cascade,
  title text not null,
  body text,
  video_url text,
  attachment_url text,
  sort_order integer not null default 0,
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.assignments (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses(id) on delete cascade,
  teacher_id uuid not null references public.profiles(id) on delete restrict,
  title text not null,
  instructions text,
  due_at timestamptz,
  max_score numeric(7,2) not null default 20 check (max_score > 0),
  created_at timestamptz not null default now()
);

create table if not exists public.submissions (
  id uuid primary key default gen_random_uuid(),
  assignment_id uuid not null references public.assignments(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  answer_text text,
  attachment_url text,
  submitted_at timestamptz not null default now(),
  unique (assignment_id, student_id)
);

create table if not exists public.grades (
  id uuid primary key default gen_random_uuid(),
  submission_id uuid not null unique references public.submissions(id) on delete cascade,
  teacher_id uuid not null references public.profiles(id) on delete restrict,
  score numeric(7,2) not null check (score >= 0),
  feedback text,
  graded_at timestamptz not null default now()
);

create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles(id) on delete restrict,
  title text not null,
  body text not null,
  stage public.school_stage,
  grade_level smallint,
  published_at timestamptz,
  created_at timestamptz not null default now()
);

create or replace function public.medad_is_admin()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin' and status = 'active'
  );
$$;

create or replace function public.medad_is_active_teacher()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'teacher' and status = 'active'
  );
$$;

create or replace function public.medad_is_active_student()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'student' and status = 'active'
  );
$$;

alter table public.profiles enable row level security;
alter table public.guardian_student_links enable row level security;
alter table public.courses enable row level security;
alter table public.lessons enable row level security;
alter table public.assignments enable row level security;
alter table public.submissions enable row level security;
alter table public.grades enable row level security;
alter table public.announcements enable row level security;

drop policy if exists "profiles read self or admin" on public.profiles;
create policy "profiles read self or admin" on public.profiles
for select to authenticated using (id = auth.uid() or public.medad_is_admin());

drop policy if exists "profiles create pending non-admin" on public.profiles;
create policy "profiles create pending non-admin" on public.profiles
for insert to authenticated with check (
  id = auth.uid() and role in ('teacher','student','guardian') and status = 'pending'
);

drop policy if exists "guardians read own links" on public.guardian_student_links;
create policy "guardians read own links" on public.guardian_student_links
for select to authenticated using (
  guardian_id = auth.uid() or student_id = auth.uid() or public.medad_is_admin()
);

drop policy if exists "guardian request link" on public.guardian_student_links;
create policy "guardian request link" on public.guardian_student_links
for insert to authenticated with check (
  guardian_id = auth.uid() and status = 'pending'
  and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'guardian' and p.status = 'active')
);

drop policy if exists "course read published or owner" on public.courses;
create policy "course read published or owner" on public.courses
for select to authenticated using (
  (is_published and exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.status = 'active'
      and p.stage = courses.stage and p.grade_level = courses.grade_level
  ))
  or teacher_id = auth.uid() or public.medad_is_admin()
);

drop policy if exists "active teachers create courses" on public.courses;
create policy "active teachers create courses" on public.courses
for insert to authenticated with check (
  teacher_id = auth.uid() and public.medad_is_active_teacher()
);

drop policy if exists "teachers update own courses" on public.courses;
create policy "teachers update own courses" on public.courses
for update to authenticated using (
  teacher_id = auth.uid() and public.medad_is_active_teacher()
) with check (teacher_id = auth.uid() and public.medad_is_active_teacher());

drop policy if exists "lesson read published course" on public.lessons;
create policy "lesson read published course" on public.lessons
for select to authenticated using (
  public.medad_is_admin() or exists (
    select 1 from public.courses c
    where c.id = lessons.course_id and (
      c.teacher_id = auth.uid() or
      (c.is_published and lessons.is_published and exists (
        select 1 from public.profiles p
        where p.id = auth.uid() and p.status = 'active'
          and p.stage = c.stage and p.grade_level = c.grade_level
      ))
    )
  )
);

drop policy if exists "course teachers manage lessons" on public.lessons;
create policy "course teachers manage lessons" on public.lessons
for all to authenticated using (
  public.medad_is_admin() or exists (
    select 1 from public.courses c
    where c.id = lessons.course_id and c.teacher_id = auth.uid()
      and public.medad_is_active_teacher()
  )
) with check (
  public.medad_is_admin() or exists (
    select 1 from public.courses c
    where c.id = lessons.course_id and c.teacher_id = auth.uid()
      and public.medad_is_active_teacher()
  )
);

drop policy if exists "assignments read course members" on public.assignments;
create policy "assignments read course members" on public.assignments
for select to authenticated using (
  teacher_id = auth.uid() or public.medad_is_admin() or exists (
    select 1 from public.courses c
    join public.profiles p on p.id = auth.uid()
    where c.id = assignments.course_id and c.is_published
      and p.status = 'active' and p.stage = c.stage and p.grade_level = c.grade_level
  )
);

drop policy if exists "teachers manage own assignments" on public.assignments;
create policy "teachers manage own assignments" on public.assignments
for all to authenticated using (
  teacher_id = auth.uid() and public.medad_is_active_teacher()
) with check (
  teacher_id = auth.uid() and public.medad_is_active_teacher()
);

drop policy if exists "students read own submissions" on public.submissions;
create policy "students read own submissions" on public.submissions
for select to authenticated using (
  student_id = auth.uid() or public.medad_is_admin() or exists (
    select 1 from public.assignments a where a.id = submissions.assignment_id and a.teacher_id = auth.uid()
  )
);

drop policy if exists "active students submit own work" on public.submissions;
create policy "active students submit own work" on public.submissions
for insert to authenticated with check (
  student_id = auth.uid() and public.medad_is_active_student()
);

drop policy if exists "students read grades self" on public.grades;
create policy "students read grades self" on public.grades
for select to authenticated using (
  public.medad_is_admin() or exists (
    select 1 from public.submissions s
    where s.id = grades.submission_id and s.student_id = auth.uid()
  ) or teacher_id = auth.uid()
);

drop policy if exists "teachers manage grades" on public.grades;
create policy "teachers manage grades" on public.grades
for all to authenticated using (
  teacher_id = auth.uid() and public.medad_is_active_teacher()
) with check (
  teacher_id = auth.uid() and public.medad_is_active_teacher()
);

drop policy if exists "announcements read published" on public.announcements;
create policy "announcements read published" on public.announcements
for select to authenticated using (
  public.medad_is_admin() or (published_at is not null and exists (
    select 1 from public.profiles p where p.id = auth.uid()
      and p.status = 'active'
      and (announcements.stage is null or p.stage = announcements.stage)
      and (announcements.grade_level is null or p.grade_level = announcements.grade_level)
  ))
);

drop policy if exists "admins manage announcements" on public.announcements;
create policy "admins manage announcements" on public.announcements
for all to authenticated using (public.medad_is_admin())
with check (public.medad_is_admin());

-- Deliberately no public signup path can create an administrator.
-- Create the first admin manually from a trusted Supabase SQL session after signup.
