-- Apply in a dedicated Supabase project. All public access is mediated by RLS.
create table public.incidents (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 title text not null check (char_length(title) between 3 and 100),
 description text not null check (char_length(description) between 10 and 2000),
 category text not null check (category in ('Accident','Fighting','Rioting','Fire','Other')),
 location_name text not null check (char_length(location_name) between 2 and 120),
 latitude double precision not null check (latitude between -90 and 90),
 longitude double precision not null check (longitude between -180 and 180),
 photo_path text,
 created_at timestamptz not null default now()
);
create index incidents_recent on public.incidents(created_at desc);
create index incidents_owner on public.incidents(user_id,created_at desc);
alter table public.incidents enable row level security;
create policy "Anyone can read incidents" on public.incidents for select to anon, authenticated using (true);
create policy "Reporters create their own incidents" on public.incidents for insert to authenticated with check (auth.uid() = user_id);
create table public.notifications (
 id bigint generated always as identity primary key,
 user_id uuid not null references auth.users(id) on delete cascade,
 incident_id uuid not null references public.incidents(id) on delete cascade,
 created_at timestamptz not null default now(),
 read_at timestamptz
);
create index notifications_owner on public.notifications(user_id,created_at desc);
alter table public.notifications enable row level security;
create policy "Only recipient reads notifications" on public.notifications for select to authenticated using (auth.uid() = user_id);
create policy "Only recipient marks notifications read" on public.notifications for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create or replace function public.notify_new_incident() returns trigger language plpgsql security definer set search_path = public as $$
begin
 insert into public.notifications(user_id,incident_id)
 select id,new.id from auth.users where id <> new.user_id;
 return new;
end $$;
create trigger incident_notifications after insert on public.incidents for each row execute function public.notify_new_incident();
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values ('incident-photos','incident-photos',true,5242880,array['image/jpeg','image/png','image/webp']) on conflict (id) do nothing;
create policy "Users upload to own folder" on storage.objects for insert to authenticated with check (bucket_id='incident-photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "Everyone views incident photos" on storage.objects for select to anon,authenticated using (bucket_id='incident-photos');
