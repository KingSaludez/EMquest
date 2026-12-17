-- EMQuest Supabase schema
-- Run this in the Supabase SQL Editor for project rnepbfpiqpqueuitecog.

-- ---------------------------------------------------------------------------
-- Profiles: one row per Supabase Auth user.
-- ---------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text unique not null,
  display_name text not null,
  role text not null default 'student' check (role in ('student', 'teacher')),
  avatar jsonb not null default '{}'::jsonb,
  progress_points integer not null default 0,
  created_at timestamptz not null default now()
);

-- Create a profile automatically when someone signs up.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, username, display_name, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'username', split_part(new.email, '@', 1)),
    coalesce(new.raw_user_meta_data ->> 'display_name', split_part(new.email, '@', 1)),
    coalesce(new.raw_user_meta_data ->> 'role', 'student')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- Teacher check used by row-level security.
-- ---------------------------------------------------------------------------
create or replace function public.is_teacher()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'teacher'
  );
$$;

-- ---------------------------------------------------------------------------
-- Shared content managed by teachers.
-- JSON matches the app's existing Lesson / Assessment / Challenge / Group maps.
-- ---------------------------------------------------------------------------
create table if not exists public.app_content (
  id text primary key,
  lessons jsonb not null default '[]'::jsonb,
  assessments jsonb not null default '[]'::jsonb,
  challenges jsonb not null default '[]'::jsonb,
  groups jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

insert into public.app_content (id)
values ('default')
on conflict (id) do nothing;

-- ---------------------------------------------------------------------------
-- Student quiz attempts.
-- ---------------------------------------------------------------------------
create table if not exists public.progress_entries (
  id text primary key,
  student_id uuid not null references public.profiles (id) on delete cascade,
  activity_title text not null,
  kind text not null,
  score integer not null,
  total integer not null,
  completed_at timestamptz not null,
  with_members jsonb not null default '[]'::jsonb,
  activity_id text
);

create index if not exists progress_entries_student_idx
  on public.progress_entries (student_id, completed_at desc);

-- ---------------------------------------------------------------------------
-- Quest stage completion: Learn / Explore / Simulate.
-- Play completion is measured by a mastered quiz attempt.
-- ---------------------------------------------------------------------------
create table if not exists public.quest_stages (
  student_id uuid not null references public.profiles (id) on delete cascade,
  week_id text not null,
  stage text not null check (stage in ('learn', 'explore', 'simulate')),
  completed_at timestamptz not null default now(),
  primary key (student_id, week_id, stage)
);

-- ---------------------------------------------------------------------------
-- Row-Level Security.
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.app_content enable row level security;
alter table public.progress_entries enable row level security;
alter table public.quest_stages enable row level security;

drop policy if exists "profiles read" on public.profiles;
create policy "profiles read"
  on public.profiles for select
  to authenticated
  using (true);

drop policy if exists "profiles update own" on public.profiles;
create policy "profiles update own"
  on public.profiles for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop policy if exists "content read" on public.app_content;
create policy "content read"
  on public.app_content for select
  to authenticated
  using (true);

drop policy if exists "content teacher update" on public.app_content;
create policy "content teacher update"
  on public.app_content for update
  to authenticated
  using (public.is_teacher())
  with check (public.is_teacher());

drop policy if exists "progress read own or teacher" on public.progress_entries;
create policy "progress read own or teacher"
  on public.progress_entries for select
  to authenticated
  using (student_id = auth.uid() or public.is_teacher());

drop policy if exists "progress insert own" on public.progress_entries;
create policy "progress insert own"
  on public.progress_entries for insert
  to authenticated
  with check (student_id = auth.uid());

drop policy if exists "progress delete own or teacher" on public.progress_entries;
create policy "progress delete own or teacher"
  on public.progress_entries for delete
  to authenticated
  using (student_id = auth.uid() or public.is_teacher());

drop policy if exists "stages read own or teacher" on public.quest_stages;
create policy "stages read own or teacher"
  on public.quest_stages for select
  to authenticated
  using (student_id = auth.uid() or public.is_teacher());

drop policy if exists "stages insert own" on public.quest_stages;
create policy "stages insert own"
  on public.quest_stages for insert
  to authenticated
  with check (student_id = auth.uid());

drop policy if exists "stages delete own or teacher" on public.quest_stages;
create policy "stages delete own or teacher"
  on public.quest_stages for delete
  to authenticated
  using (student_id = auth.uid() or public.is_teacher());

-- Authenticated users use the tables; anonymous visitors cannot.
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.profiles to authenticated;
grant select, update on public.app_content to authenticated;
grant select, insert, delete on public.progress_entries to authenticated;
grant select, insert, delete on public.quest_stages to authenticated;
