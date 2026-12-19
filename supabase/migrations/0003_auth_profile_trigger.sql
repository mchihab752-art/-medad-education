-- Create a pending MEDAD profile automatically after Supabase Auth signup.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  requested_role text := new.raw_user_meta_data ->> 'role';
  requested_stage text := new.raw_user_meta_data ->> 'stage';
  requested_grade integer;
begin
  if requested_role not in ('teacher', 'student', 'guardian') then
    requested_role := 'student';
  end if;

  if requested_stage not in ('primary', 'middle', 'secondary') then
    requested_stage := null;
  end if;

  begin
    requested_grade := nullif(new.raw_user_meta_data ->> 'grade_level', '')::integer;
  exception when others then
    requested_grade := null;
  end;

  insert into public.profiles (
    id, full_name, phone, role, status, stage, grade_level, school_name
  ) values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''), 'مستخدم مداد'),
    nullif(trim(new.raw_user_meta_data ->> 'phone'), ''),
    requested_role::public.user_role,
    'pending'::public.account_status,
    requested_stage::public.school_stage,
    requested_grade,
    nullif(trim(new.raw_user_meta_data ->> 'school_name'), '')
  );

  return new;
end;
$$;

revoke execute on function public.handle_new_user() from public, anon, authenticated;

drop trigger if exists on_auth_user_created_medad on auth.users;
create trigger on_auth_user_created_medad
after insert on auth.users
for each row execute procedure public.handle_new_user();
