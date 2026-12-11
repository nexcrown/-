-- NEX CROWN initial schema. Review and run in a fresh Supabase project.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text not null default 'NEX CROWN Member', avatar_url text,
 country text, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.content (
 id uuid primary key default gen_random_uuid(), slug text unique not null,
 title text not null, description text, content_type text not null check(content_type in ('movie','series','episode','highlight')),
 status text not null default 'draft' check(status in ('draft','published','archived')),
 poster_url text, release_year integer, age_rating text, genre text[],
 rights_start timestamptz, rights_end timestamptz, rights_territories text[], created_at timestamptz not null default now()
);
create table if not exists public.seasons (
 id uuid primary key default gen_random_uuid(), series_id uuid not null references public.content(id) on delete cascade,
 season_number integer not null, title text, unique(series_id,season_number)
);
create table if not exists public.episodes (
 id uuid primary key default gen_random_uuid(), season_id uuid not null references public.seasons(id) on delete cascade,
 episode_number integer not null, content_id uuid not null references public.content(id) on delete cascade, unique(season_id,episode_number)
);
create table if not exists public.subscriptions (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 plan text not null check(plan in ('free','premium','ad_free')), status text not null default 'pending' check(status in ('pending','active','cancelled','expired','past_due')),
 provider text, provider_reference text unique, current_period_start timestamptz, current_period_end timestamptz, created_at timestamptz not null default now()
);
create table if not exists public.watch_history (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 content_id uuid not null references public.content(id) on delete cascade, progress_seconds integer not null default 0 check(progress_seconds>=0), completed boolean not null default false, updated_at timestamptz not null default now(), unique(user_id,content_id)
);
create table if not exists public.favourites (
 user_id uuid not null references auth.users(id) on delete cascade, content_id uuid not null references public.content(id) on delete cascade, created_at timestamptz not null default now(), primary key(user_id,content_id)
);
create table if not exists public.sponsor_campaigns (
 id uuid primary key default gen_random_uuid(), name text not null, image_url text not null, destination_url text not null,
 starts_at timestamptz, ends_at timestamptz, active boolean not null default false, created_at timestamptz not null default now()
);
create table if not exists public.ad_unlocks (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 content_id uuid not null references public.content(id) on delete cascade, provider_event_id text unique not null,
 unlocked_at timestamptz not null default now(), expires_at timestamptz not null
);
create table if not exists public.admin_users (
 user_id uuid primary key references auth.users(id) on delete cascade, role text not null check(role in ('owner','admin','editor','support')),
 created_at timestamptz not null default now()
);
create table if not exists public.audit_logs (
 id uuid primary key default gen_random_uuid(), actor_id uuid references auth.users(id), action text not null,
 target_type text, target_id text, metadata jsonb not null default '{}'::jsonb, created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.content enable row level security;
alter table public.seasons enable row level security;
alter table public.episodes enable row level security;
alter table public.subscriptions enable row level security;
alter table public.watch_history enable row level security;
alter table public.favourites enable row level security;
alter table public.sponsor_campaigns enable row level security;
alter table public.ad_unlocks enable row level security;
alter table public.admin_users enable row level security;
alter table public.audit_logs enable row level security;

create policy "Profiles viewable by owner" on public.profiles for select to authenticated using (auth.uid()=id);
create policy "Profiles editable by owner" on public.profiles for update to authenticated using (auth.uid()=id) with check (auth.uid()=id);
create policy "Profiles insertable by owner" on public.profiles for insert to authenticated with check (auth.uid()=id);
create policy "Published content visible" on public.content for select to anon,authenticated using (status='published');
create policy "Seasons visible for published series" on public.seasons for select to anon,authenticated using (exists(select 1 from public.content c where c.id=series_id and c.status='published'));
create policy "Episodes visible for published content" on public.episodes for select to anon,authenticated using (exists(select 1 from public.content c join public.seasons s on s.id=season_id where c.id=content_id and c.status='published' and s.series_id in (select id from public.content where status='published')));
create policy "Own subscriptions visible" on public.subscriptions for select to authenticated using (auth.uid()=user_id);
create policy "Own watch history" on public.watch_history for all to authenticated using (auth.uid()=user_id) with check (auth.uid()=user_id);
create policy "Own favourites" on public.favourites for all to authenticated using (auth.uid()=user_id) with check (auth.uid()=user_id);
create policy "Active sponsor campaigns visible" on public.sponsor_campaigns for select to anon,authenticated using (active=true and (starts_at is null or starts_at<=now()) and (ends_at is null or ends_at>now()));
create policy "Own unlocks visible" on public.ad_unlocks for select to authenticated using (auth.uid()=user_id);
create policy "Admin membership private" on public.admin_users for select to authenticated using (auth.uid()=user_id);
-- No client write policies for billing, ad events, admin records, content publication or audit logs.
-- Those actions must run through trusted server-side code after authorization.
