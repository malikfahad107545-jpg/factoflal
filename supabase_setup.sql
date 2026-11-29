-- FACTOFLAL — Complete Supabase setup (safe to run more than once)
-- Run this whole file in Supabase > SQL Editor > New query > Run
-- It creates tables, security policies, storage buckets and helper functions.

create extension if not exists pgcrypto;

/* ============================ TABLES ============================ */
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null,
  channel_name text not null default 'New creator',
  description text not null default '',
  avatar_url text,
  banner_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.videos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  description text not null default '',
  category text not null default 'Other',
  language text not null default 'Other',
  is_short boolean not null default false,
  visibility text not null default 'public' check (visibility in ('public','unlisted','private')),
  video_url text not null,
  thumbnail_url text,
  views bigint not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.likes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  video_id uuid not null references public.videos(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(user_id,video_id)
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  video_id uuid not null references public.videos(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);

create table if not exists public.follows (
  id uuid primary key default gen_random_uuid(),
  follower_id uuid not null references public.profiles(id) on delete cascade,
  following_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(follower_id,following_id),
  check (follower_id <> following_id)
);

create table if not exists public.saved_videos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  video_id uuid not null references public.videos(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(user_id,video_id)
);

create table if not exists public.watch_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  video_id uuid not null references public.videos(id) on delete cascade,
  watched_at timestamptz not null default now(),
  unique(user_id,video_id)
);

/* ==================== AUTO PROFILE ON SIGNUP ==================== */
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare uname text;
begin
  uname := lower(regexp_replace(split_part(coalesce(new.email,'creator'), '@', 1), '[^a-zA-Z0-9_]', '', 'g'));
  if length(uname) < 3 then uname := 'creator'; end if;
  uname := left(uname, 16) || '_' || substr(replace(new.id::text,'-',''),1,6);
  insert into public.profiles(id,username,channel_name)
  values(new.id,uname,uname) on conflict (id) do nothing;
  return new;
end; $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

/* ==================== ROW LEVEL SECURITY ==================== */
alter table public.profiles enable row level security;
alter table public.videos enable row level security;
alter table public.likes enable row level security;
alter table public.comments enable row level security;
alter table public.follows enable row level security;
alter table public.saved_videos enable row level security;
alter table public.watch_history enable row level security;

-- Supabase anon/authenticated roles need explicit table privileges.
-- Row Level Security still decides which rows each user can actually see.
grant usage on schema public to anon, authenticated;
grant select on public.profiles, public.videos, public.likes, public.comments, public.follows, public.saved_videos, public.watch_history to anon, authenticated;
grant insert, update, delete on public.profiles, public.videos, public.likes, public.comments, public.follows, public.saved_videos, public.watch_history to authenticated;

-- profiles: public read, owner writes
drop policy if exists "Profiles are publicly readable" on public.profiles;
create policy "Profiles are publicly readable" on public.profiles for select using (true);
drop policy if exists "Users insert own profile" on public.profiles;
create policy "Users insert own profile" on public.profiles for insert with check (auth.uid()=id);
drop policy if exists "Users update own profile" on public.profiles;
create policy "Users update own profile" on public.profiles for update using (auth.uid()=id) with check (auth.uid()=id);

-- videos: public + unlisted readable, owner writes. Hidden videos are owner-only.
drop policy if exists "Public videos readable" on public.videos;
create policy "Public videos readable" on public.videos for select using (visibility in ('public','unlisted') or auth.uid()=user_id);
drop policy if exists "Users upload own videos" on public.videos;
create policy "Users upload own videos" on public.videos for insert with check (auth.uid()=user_id);
drop policy if exists "Users update own videos" on public.videos;
create policy "Users update own videos" on public.videos for update using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "Users delete own videos" on public.videos;
create policy "Users delete own videos" on public.videos for delete using (auth.uid()=user_id);

-- likes
drop policy if exists "Likes readable" on public.likes;
create policy "Likes readable" on public.likes for select using (true);
drop policy if exists "Users like as themselves" on public.likes;
create policy "Users like as themselves" on public.likes for insert with check (auth.uid()=user_id);
drop policy if exists "Users remove own likes" on public.likes;
create policy "Users remove own likes" on public.likes for delete using (auth.uid()=user_id);

-- comments
drop policy if exists "Comments readable" on public.comments;
create policy "Comments readable" on public.comments for select using (true);
drop policy if exists "Users comment as themselves" on public.comments;
create policy "Users comment as themselves" on public.comments for insert with check (auth.uid()=user_id);
drop policy if exists "Users delete own comments" on public.comments;
create policy "Users delete own comments" on public.comments for delete using (auth.uid()=user_id);

-- follows
drop policy if exists "Follows readable" on public.follows;
create policy "Follows readable" on public.follows for select using (true);
drop policy if exists "Users follow as themselves" on public.follows;
create policy "Users follow as themselves" on public.follows for insert with check (auth.uid()=follower_id);
drop policy if exists "Users unfollow themselves" on public.follows;
create policy "Users unfollow themselves" on public.follows for delete using (auth.uid()=follower_id);

-- saved videos (private to owner)
drop policy if exists "Users read own saved videos" on public.saved_videos;
create policy "Users read own saved videos" on public.saved_videos for select using (auth.uid()=user_id);
drop policy if exists "Users save own videos" on public.saved_videos;
create policy "Users save own videos" on public.saved_videos for insert with check (auth.uid()=user_id);
drop policy if exists "Users unsave own videos" on public.saved_videos;
create policy "Users unsave own videos" on public.saved_videos for delete using (auth.uid()=user_id);

-- watch history (private to owner)
drop policy if exists "Users read own watch history" on public.watch_history;
create policy "Users read own watch history" on public.watch_history for select using (auth.uid()=user_id);
drop policy if exists "Users insert own watch history" on public.watch_history;
create policy "Users insert own watch history" on public.watch_history for insert with check (auth.uid()=user_id);
drop policy if exists "Users update own watch history" on public.watch_history;
create policy "Users update own watch history" on public.watch_history for update using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "Users delete own watch history" on public.watch_history;
create policy "Users delete own watch history" on public.watch_history for delete using (auth.uid()=user_id);

/* ===== VIEWS COUNTER (anon viewers cannot update rows directly) ===== */
create or replace function public.increment_video_views(p_video_id uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  update public.videos
     set views = coalesce(views,0) + 1
   where id = p_video_id and visibility in ('public','unlisted');
end; $$;
revoke all on function public.increment_video_views(uuid) from public;
grant execute on function public.increment_video_views(uuid) to anon, authenticated;

/* ==================== STORAGE BUCKETS ==================== */
-- Free plan global file limit is 50 MB. Videos bucket uses that; images use 5 MB.
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values
 ('videos','videos',true,52428800,array['video/mp4','video/webm','video/quicktime','video/x-m4v','video/ogg']),
 ('thumbnails','thumbnails',true,5242880,array['image/jpeg','image/png','image/webp','image/gif']),
 ('avatars','avatars',true,5242880,array['image/jpeg','image/png','image/webp','image/gif']),
 ('banners','banners',true,5242880,array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do update
  set public = true,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Public read for all four buckets
drop policy if exists "Public read media" on storage.objects;
create policy "Public read media" on storage.objects for select
  using (bucket_id in ('videos','thumbnails','avatars','banners'));

-- Only signed-in users can write, and only inside their own user-id folder
drop policy if exists "Users upload own media" on storage.objects;
create policy "Users upload own media" on storage.objects for insert to authenticated
  with check (bucket_id in ('videos','thumbnails','avatars','banners')
              and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Users update own media" on storage.objects;
create policy "Users update own media" on storage.objects for update to authenticated
  using (bucket_id in ('videos','thumbnails','avatars','banners')
         and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id in ('videos','thumbnails','avatars','banners')
              and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Users delete own media" on storage.objects;
create policy "Users delete own media" on storage.objects for delete to authenticated
  using (bucket_id in ('videos','thumbnails','avatars','banners')
         and (storage.foldername(name))[1] = auth.uid()::text);

-- Done. Verify in Supabase: Table Editor should show 7 tables,
-- Storage should show 4 public buckets.
