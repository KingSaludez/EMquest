-- EMQuest lesson media bucket
-- Run this once in the Supabase SQL Editor.

insert into storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
values (
  'lesson-media',
  'lesson-media',
  true,
  52428800,
  array[
    'image/png',
    'image/jpeg',
    'image/gif',
    'image/webp',
    'video/mp4',
    'video/webm',
    'video/quicktime',
    'video/x-m4v'
  ]
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Lesson media read" on storage.objects;
create policy "Lesson media read"
  on storage.objects for select
  using (bucket_id = 'lesson-media');

drop policy if exists "Teachers upload lesson media" on storage.objects;
create policy "Teachers upload lesson media"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'lesson-media' and public.is_teacher());

drop policy if exists "Teachers update lesson media" on storage.objects;
create policy "Teachers update lesson media"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'lesson-media' and public.is_teacher())
  with check (bucket_id = 'lesson-media' and public.is_teacher());

drop policy if exists "Teachers delete lesson media" on storage.objects;
create policy "Teachers delete lesson media"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'lesson-media' and public.is_teacher());
