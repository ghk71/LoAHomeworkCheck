-- Deploy auto-update-characters with verify_jwt=false and the dedicated secret first.
-- Vault: project_url, character_sync_secret. Edge: CHARACTER_SYNC_SECRET, LOSTARK_API_KEY.
begin;
create extension if not exists pg_cron;
create extension if not exists pg_net;
create schema if not exists private;

-- Both SQL Editor tests and Cron use the same request. No credentials in cron.job.
create or replace function private.request_character_sync()
returns bigint language plpgsql security invoker set search_path='' as $$
declare endpoint text; token text;
begin
  select decrypted_secret into endpoint from vault.decrypted_secrets where name='project_url';
  select btrim(decrypted_secret,E' \t\r\n') into token from vault.decrypted_secrets where name='character_sync_secret';
  if endpoint is null or endpoint !~ '^https://[a-z0-9]+\.supabase\.co/?$' then
    raise exception 'Vault project_url 확인 필요';
  end if;
  if coalesce(length(token),0)<32 then raise exception 'Vault character_sync_secret 확인 필요'; end if;
  return net.http_post(
    url:=rtrim(endpoint,'/')||'/functions/v1/auto-update-characters',
    headers:=jsonb_build_object('Content-Type','application/json','x-character-sync-secret',token),
    body:='{}'::jsonb,timeout_milliseconds:=140000
  );
end;
$$;
revoke all on function private.request_character_sync() from public,anon,authenticated;
do $$
begin
  if not exists (select 1 from vault.decrypted_secrets where name='project_url' and decrypted_secret ~ '^https://[a-z0-9]+\.supabase\.co/?$')
     or not exists (select 1 from vault.decrypted_secrets where name='character_sync_secret' and length(btrim(decrypted_secret,E' \t\r\n'))>=32) then
    raise exception 'Vault project_url / character_sync_secret 확인 필요';
  end if;
  perform 1 from public.character_sync_status;
  perform 1 from public.tracker_preferences limit 1;
end;
$$;
-- UTC every 3 hours = KST 00,03,06,09,12,15,18,21.
select cron.schedule('auto-update-characters-3h','0 */3 * * *',
  'select private.request_character_sync();');
commit;
