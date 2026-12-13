insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('images', 'images', true, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

create policy "Public read images"
on storage.objects for select
to public
using (bucket_id = 'images');

create policy "Public upload images"
on storage.objects for insert
to anon
with check (bucket_id = 'images');

create policy "Public delete images"
on storage.objects for delete
to anon
using (bucket_id = 'images');
