-- Teacher access for Manage Students.
-- Run this once in the Supabase SQL Editor.

drop policy if exists "teachers update profiles" on public.profiles;
create policy "teachers update profiles"
  on public.profiles for update
  to authenticated
  using (public.is_teacher())
  with check (public.is_teacher());

drop policy if exists "teachers delete profiles" on public.profiles;
create policy "teachers delete profiles"
  on public.profiles for delete
  to authenticated
  using (public.is_teacher() and id <> auth.uid());
