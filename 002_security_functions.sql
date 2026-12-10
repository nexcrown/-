-- Security helpers. Review and test in staging before production.
create or replace function public.has_active_ad_free_membership(p_user_id uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.subscriptions s
    where s.user_id=p_user_id and s.status='active'
      and s.current_period_start <= now() and s.current_period_end > now()
  );
$$;
revoke all on function public.has_active_ad_free_membership(uuid) from public;
grant execute on function public.has_active_ad_free_membership(uuid) to authenticated;

create or replace function public.current_user_is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.user_roles ur join public.roles r on r.id=ur.role_id
    where ur.user_id=auth.uid() and r.name in ('owner','super_admin','admin')
  );
$$;
revoke all on function public.current_user_is_admin() from public;
grant execute on function public.current_user_is_admin() to authenticated;

-- Atomically claims one completed, unused ad unlock for a single playback session.
-- The ad provider's signed server callback must create status='granted'; clients cannot grant it.
create or replace function public.claim_one_view_unlock(p_unlock_id uuid, p_session_hash text)
returns boolean language plpgsql security definer set search_path = public as $$
declare claimed_count integer;
begin
  if auth.uid() is null or p_session_hash is null or length(p_session_hash)<32 then return false; end if;
  update public.ad_unlocks
     set status='consumed', consumed_at=now(), playback_session_hash=p_session_hash
   where id=p_unlock_id and user_id=auth.uid() and status='granted'
     and granted_at is not null and (expires_at is null or expires_at>now());
  get diagnostics claimed_count = row_count;
  return claimed_count=1;
end;
$$;
revoke all on function public.claim_one_view_unlock(uuid,text) from public;
grant execute on function public.claim_one_view_unlock(uuid,text) to authenticated;

-- Seed minimum roles. Assign owner only through a trusted operator after verifying the account.
insert into public.roles(name,description) values
 ('owner','Platform owner; assign only through trusted setup'),
 ('super_admin','Full operational administration'),
 ('content_editor','Manage editorial catalogue'),
 ('sports_editor','Manage football data and editorial content'),
 ('ad_manager','Manage campaigns and sponsor placements'),
 ('support_agent','Handle customer support'),
 ('analyst','Read approved analytics')
on conflict(name) do nothing;

-- Storage buckets: public imagery only; source video and subtitle files remain private.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values
 ('posters','posters',true,10485760,array['image/jpeg','image/png','image/webp','image/avif']),
 ('ad-creatives','ad-creatives',true,20971520,array['image/jpeg','image/png','image/webp','image/gif','video/mp4']),
 ('private-videos','private-videos',false,53687091200,array['video/mp4','video/quicktime','video/webm']),
 ('subtitles','subtitles',false,5242880,array['text/vtt','application/x-subrip'])
on conflict(id) do nothing;
create policy "public read posters" on storage.objects for select using (bucket_id='posters');
create policy "public read approved ad assets" on storage.objects for select using (bucket_id='ad-creatives');
create policy "admins upload posters" on storage.objects for insert to authenticated with check (bucket_id='posters' and public.current_user_is_admin());
create policy "admins update posters" on storage.objects for update to authenticated using (bucket_id='posters' and public.current_user_is_admin()) with check (bucket_id='posters' and public.current_user_is_admin());
create policy "admins upload ad creatives" on storage.objects for insert to authenticated with check (bucket_id='ad-creatives' and public.current_user_is_admin());
create policy "admins manage private video objects" on storage.objects for all to authenticated using (bucket_id in ('private-videos','subtitles') and public.current_user_is_admin()) with check (bucket_id in ('private-videos','subtitles') and public.current_user_is_admin());
