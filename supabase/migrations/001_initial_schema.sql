-- NEX CROWN initial relational schema. Apply in a fresh Supabase project after review.
create extension if not exists pgcrypto;
create type public.content_status as enum ('draft','processing','scheduled','published','archived');
create type public.access_level as enum ('free','premium');
create type public.membership_status as enum ('pending','active','past_due','cancelled','expired');
create type public.unlock_status as enum ('pending','granted','consumed','expired','rejected');
create type public.ad_placement_type as enum ('silent_player_banner','premium_unlock','pre_roll','sponsor_slot');
create type public.match_status as enum ('scheduled','live','half_time','finished','postponed','cancelled');

create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text, avatar_url text, country_code char(2), preferred_language text default 'en',
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.roles (id uuid primary key default gen_random_uuid(), name text unique not null, description text);
create table public.permissions (id uuid primary key default gen_random_uuid(), key text unique not null, description text);
create table public.user_roles (user_id uuid references auth.users(id) on delete cascade, role_id uuid references public.roles(id) on delete cascade, assigned_at timestamptz default now(), primary key(user_id,role_id));
create table public.role_permissions (role_id uuid references public.roles(id) on delete cascade, permission_id uuid references public.permissions(id) on delete cascade, primary key(role_id,permission_id));

create table public.categories (id uuid primary key default gen_random_uuid(), name text not null, slug text unique not null, category_type text not null check(category_type in ('drama','movie','both')), is_active boolean default true);
create table public.languages (code text primary key, name text not null);
create table public.people (id uuid primary key default gen_random_uuid(), display_name text not null, biography text, image_url text);
create table public.dramas (id uuid primary key default gen_random_uuid(), title text not null, slug text unique not null, synopsis text, poster_url text, trailer_asset_id uuid, country_code char(2), language_code text references public.languages(code), status public.content_status not null default 'draft', access_level public.access_level not null default 'free', release_at timestamptz, published_at timestamptz, created_at timestamptz default now(), updated_at timestamptz default now());
create table public.seasons (id uuid primary key default gen_random_uuid(), drama_id uuid not null references public.dramas(id) on delete cascade, season_number int not null check(season_number>0), title text, release_at timestamptz, unique(drama_id,season_number));
create table public.episodes (id uuid primary key default gen_random_uuid(), season_id uuid not null references public.seasons(id) on delete cascade, episode_number int not null check(episode_number>0), title text not null, synopsis text, duration_seconds int check(duration_seconds>0), status public.content_status not null default 'draft', access_level public.access_level not null default 'free', published_at timestamptz, unique(season_id,episode_number));
create table public.movies (id uuid primary key default gen_random_uuid(), title text not null, slug text unique not null, synopsis text, poster_url text, runtime_seconds int, country_code char(2), language_code text references public.languages(code), status public.content_status not null default 'draft', access_level public.access_level not null default 'free', release_at timestamptz, published_at timestamptz, created_at timestamptz default now());
create table public.content_categories (category_id uuid references public.categories(id) on delete cascade, drama_id uuid references public.dramas(id) on delete cascade, movie_id uuid references public.movies(id) on delete cascade, check(num_nonnulls(drama_id,movie_id)=1));
create table public.content_people (person_id uuid references public.people(id) on delete cascade, drama_id uuid references public.dramas(id) on delete cascade, movie_id uuid references public.movies(id) on delete cascade, credit_role text not null, check(num_nonnulls(drama_id,movie_id)=1));
create table public.video_assets (id uuid primary key default gen_random_uuid(), provider text not null, provider_asset_id text, playback_id text, storage_key text, duration_seconds int, processing_status text not null default 'pending', is_active boolean default false, created_at timestamptz default now(), unique(provider,provider_asset_id));
alter table public.dramas add constraint dramas_trailer_asset_fk foreign key(trailer_asset_id) references public.video_assets(id) on delete set null;
create table public.episode_video_assets (episode_id uuid references public.episodes(id) on delete cascade, asset_id uuid references public.video_assets(id) on delete restrict, is_primary boolean default false, primary key(episode_id,asset_id));
create table public.movie_video_assets (movie_id uuid references public.movies(id) on delete cascade, asset_id uuid references public.video_assets(id) on delete restrict, is_primary boolean default false, primary key(movie_id,asset_id));
create table public.subtitles (id uuid primary key default gen_random_uuid(), asset_id uuid references public.video_assets(id) on delete cascade, language_code text references public.languages(code), storage_key text not null, format text not null default 'vtt');
create table public.watch_history (id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id) on delete cascade not null, asset_id uuid references public.video_assets(id) on delete cascade not null, position_seconds int not null default 0, completed_at timestamptz, updated_at timestamptz default now(), unique(user_id,asset_id));
create table public.watchlists (user_id uuid references auth.users(id) on delete cascade, drama_id uuid references public.dramas(id) on delete cascade, movie_id uuid references public.movies(id) on delete cascade, created_at timestamptz default now(), check(num_nonnulls(drama_id,movie_id)=1));
create table public.reviews (id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id) on delete cascade, drama_id uuid references public.dramas(id) on delete cascade, movie_id uuid references public.movies(id) on delete cascade, rating smallint check(rating between 1 and 5), body text, moderation_status text default 'pending', created_at timestamptz default now(), check(num_nonnulls(drama_id,movie_id)=1));

create table public.competitions (id uuid primary key default gen_random_uuid(), provider_id text, name text not null, country_code char(2), logo_url text, is_active boolean default true);
create table public.sport_seasons (id uuid primary key default gen_random_uuid(), competition_id uuid references public.competitions(id) on delete cascade, name text not null, starts_on date, ends_on date);
create table public.teams (id uuid primary key default gen_random_uuid(), provider_id text unique, name text not null, short_name text, country_code char(2), logo_url text);
create table public.players (id uuid primary key default gen_random_uuid(), provider_id text unique, full_name text not null, nationality_code char(2), photo_url text, date_of_birth date);
create table public.team_players (team_id uuid references public.teams(id) on delete cascade, player_id uuid references public.players(id) on delete cascade, shirt_number int, position text, active_from date, active_to date, primary key(team_id,player_id));
create table public.matches (id uuid primary key default gen_random_uuid(), provider_id text unique, competition_id uuid references public.competitions(id), sport_season_id uuid references public.sport_seasons(id), home_team_id uuid references public.teams(id), away_team_id uuid references public.teams(id), kickoff_at timestamptz not null, status public.match_status default 'scheduled', home_score int, away_score int, venue text, updated_at timestamptz default now(), check(home_team_id is distinct from away_team_id));
create table public.match_events (id uuid primary key default gen_random_uuid(), match_id uuid references public.matches(id) on delete cascade, minute int, added_minute int, event_type text not null, team_id uuid references public.teams(id), player_id uuid references public.players(id), assist_player_id uuid references public.players(id), detail jsonb default '{}'::jsonb);
create table public.match_statistics (id uuid primary key default gen_random_uuid(), match_id uuid references public.matches(id) on delete cascade, statistic_key text not null, home_value numeric, away_value numeric, unique(match_id,statistic_key));
create table public.broadcast_rights (id uuid primary key default gen_random_uuid(), competition_id uuid references public.competitions(id), match_id uuid references public.matches(id), territory_code char(2) not null, platform text not null, starts_at timestamptz not null, ends_at timestamptz not null, rights_holder text not null, contract_reference text, verified_by uuid references auth.users(id), status text not null default 'pending' check(status in ('pending','approved','suspended','expired')), check(ends_at>starts_at));
create table public.live_streams (id uuid primary key default gen_random_uuid(), match_id uuid references public.matches(id) on delete cascade, provider text not null, provider_stream_id text, playback_reference text, status text not null default 'scheduled', starts_at timestamptz, ends_at timestamptz, created_at timestamptz default now());
create table public.highlights (id uuid primary key default gen_random_uuid(), match_id uuid references public.matches(id), asset_id uuid references public.video_assets(id), title text not null, rights_status text not null default 'pending', published_at timestamptz);
create table public.sports_news (id uuid primary key default gen_random_uuid(), title text not null, slug text unique not null, body text not null, image_url text, status public.content_status default 'draft', published_at timestamptz);

create table public.subscription_plans (id uuid primary key default gen_random_uuid(), code text unique not null, name text not null, interval_unit text not null check(interval_unit in ('month','year')), interval_count int not null default 1 check(interval_count>0), amount_minor bigint not null check(amount_minor>=0), currency char(3) not null, is_active boolean default false, benefits jsonb not null default '{}'::jsonb);
create table public.subscriptions (id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id) on delete restrict not null, plan_id uuid references public.subscription_plans(id), provider text not null, provider_subscription_id text, status public.membership_status not null default 'pending', current_period_start timestamptz, current_period_end timestamptz, cancel_at_period_end boolean default false, created_at timestamptz default now());
create table public.transactions (id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id) on delete restrict, subscription_id uuid references public.subscriptions(id), provider text not null, provider_reference text unique not null, amount_minor bigint not null check(amount_minor>=0), currency char(3) not null, status text not null default 'pending', verified_at timestamptz, raw_event jsonb, created_at timestamptz default now());
create table public.refunds (id uuid primary key default gen_random_uuid(), transaction_id uuid references public.transactions(id), provider_reference text, amount_minor bigint not null check(amount_minor>=0), status text not null default 'pending', created_at timestamptz default now());

create table public.ad_campaigns (id uuid primary key default gen_random_uuid(), advertiser_name text not null, name text not null, status text not null default 'draft' check(status in ('draft','pending_review','active','paused','ended','rejected')), starts_at timestamptz, ends_at timestamptz, country_codes char(2)[] default '{}', budget_minor bigint, currency char(3), created_at timestamptz default now(), check(ends_at is null or starts_at is null or ends_at>starts_at));
create table public.ad_creatives (id uuid primary key default gen_random_uuid(), campaign_id uuid references public.ad_campaigns(id) on delete cascade, creative_type text not null check(creative_type in ('image','video','animated_banner')), asset_url text not null, target_url text, alt_text text, muted boolean not null default true, approved_at timestamptz, created_at timestamptz default now());
create table public.ad_placements (id uuid primary key default gen_random_uuid(), campaign_id uuid references public.ad_campaigns(id) on delete cascade, creative_id uuid references public.ad_creatives(id) on delete cascade, placement_type public.ad_placement_type not null, content_types text[] not null default array['drama','movie','football'], is_active boolean default false, priority int default 0, frequency_cap int, cap_window_seconds int, starts_at timestamptz, ends_at timestamptz);
create table public.ad_impressions (id uuid primary key default gen_random_uuid(), campaign_id uuid references public.ad_campaigns(id), creative_id uuid references public.ad_creatives(id), placement_id uuid references public.ad_placements(id), user_id uuid references auth.users(id) on delete set null, anonymous_session_hash text, country_code char(2), viewed_at timestamptz default now(), viewable boolean default false);
create table public.ad_clicks (id uuid primary key default gen_random_uuid(), impression_id uuid references public.ad_impressions(id), clicked_at timestamptz default now());
create table public.ad_unlocks (id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id) on delete cascade not null, content_type text not null check(content_type in ('episode','movie')), content_id uuid not null, asset_id uuid references public.video_assets(id), campaign_id uuid references public.ad_campaigns(id), status public.unlock_status not null default 'pending', ad_completed_at timestamptz, granted_at timestamptz, consumed_at timestamptz, expires_at timestamptz, playback_session_hash text, created_at timestamptz default now());
create table public.ad_free_entitlements (id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id) on delete cascade not null, subscription_id uuid references public.subscriptions(id) on delete cascade, starts_at timestamptz not null, ends_at timestamptz not null, source text not null default 'subscription', created_at timestamptz default now(), check(ends_at>starts_at));
create table public.sponsors (id uuid primary key default gen_random_uuid(), name text not null, logo_url text, website_url text, is_active boolean default true);
create table public.sponsor_campaigns (id uuid primary key default gen_random_uuid(), sponsor_id uuid references public.sponsors(id), campaign_id uuid references public.ad_campaigns(id), placement_description text, starts_at timestamptz, ends_at timestamptz);

create table public.notifications (id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id) on delete cascade, title text not null, body text not null, category text, read_at timestamptz, created_at timestamptz default now());
create table public.support_tickets (id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id) on delete set null, subject text not null, message text not null, status text default 'open', priority text default 'normal', created_at timestamptz default now());
create table public.content_reports (id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id) on delete set null, content_type text not null, content_id uuid not null, reason text not null, details text, status text default 'open', created_at timestamptz default now());
create table public.platform_settings (key text primary key, value jsonb not null, updated_at timestamptz default now(), updated_by uuid references auth.users(id));
create table public.audit_logs (id bigint generated always as identity primary key, actor_id uuid references auth.users(id) on delete set null, action text not null, entity_type text, entity_id text, metadata jsonb default '{}'::jsonb, created_at timestamptz default now());
create table public.security_events (id bigint generated always as identity primary key, user_id uuid references auth.users(id) on delete set null, event_type text not null, ip_hash text, user_agent text, metadata jsonb default '{}'::jsonb, created_at timestamptz default now());
create table public.webhook_events (id uuid primary key default gen_random_uuid(), provider text not null, provider_event_id text not null, event_type text not null, signature_valid boolean not null default false, processed_at timestamptz, payload jsonb not null, received_at timestamptz default now(), unique(provider,provider_event_id));

create index idx_dramas_status_release on public.dramas(status,release_at desc);
create index idx_movies_status_release on public.movies(status,release_at desc);
create index idx_matches_kickoff on public.matches(kickoff_at);
create index idx_matches_competition on public.matches(competition_id,kickoff_at);
create index idx_watch_history_user_updated on public.watch_history(user_id,updated_at desc);
create index idx_subscriptions_user_status on public.subscriptions(user_id,status,current_period_end);
create index idx_ad_unlocks_user_status on public.ad_unlocks(user_id,status,created_at desc);
create index idx_ad_free_entitlements_user_dates on public.ad_free_entitlements(user_id,starts_at,ends_at);
create index idx_ad_placements_active_dates on public.ad_placements(is_active,starts_at,ends_at);
create index idx_audit_logs_created on public.audit_logs(created_at desc);

-- Basic least-privilege RLS. Elevated writes must be performed by trusted server code.
alter table public.profiles enable row level security;
create policy "profiles read own" on public.profiles for select using (auth.uid()=id);
create policy "profiles update own" on public.profiles for update using (auth.uid()=id) with check (auth.uid()=id);
create policy "profiles insert own" on public.profiles for insert with check (auth.uid()=id);
alter table public.watch_history enable row level security;
create policy "watch history own select" on public.watch_history for select using (auth.uid()=user_id);
create policy "watch history own insert" on public.watch_history for insert with check (auth.uid()=user_id);
create policy "watch history own update" on public.watch_history for update using (auth.uid()=user_id) with check (auth.uid()=user_id);
alter table public.watchlists enable row level security;
create policy "watchlists own all" on public.watchlists for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
alter table public.reviews enable row level security;
create policy "reviews public read approved" on public.reviews for select using (moderation_status='approved' or auth.uid()=user_id);
create policy "reviews own insert" on public.reviews for insert with check (auth.uid()=user_id);
alter table public.ad_unlocks enable row level security;
create policy "unlock records own read" on public.ad_unlocks for select using (auth.uid()=user_id);
alter table public.ad_free_entitlements enable row level security;
create policy "entitlements own read" on public.ad_free_entitlements for select using (auth.uid()=user_id);
alter table public.subscriptions enable row level security;
create policy "subscriptions own read" on public.subscriptions for select using (auth.uid()=user_id);
alter table public.transactions enable row level security;
create policy "transactions own read" on public.transactions for select using (auth.uid()=user_id);
alter table public.notifications enable row level security;
create policy "notifications own read" on public.notifications for select using (auth.uid()=user_id);
create policy "notifications own update" on public.notifications for update using (auth.uid()=user_id) with check (auth.uid()=user_id);

-- Do not grant anon/authenticated writes to billing, ad, rights, or admin tables here.
-- Add explicit public read policies for published catalogue after implementing safe views/RPCs.
-- Never place SUPABASE_SERVICE_ROLE_KEY in a browser bundle.
