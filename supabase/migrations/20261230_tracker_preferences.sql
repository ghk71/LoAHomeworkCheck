-- Run after 20261229_growth_notes.sql. No task or legacy growth data is deleted.
begin;
create table if not exists public.tracker_preferences (
  key text primary key,
  value text,
  revision bigint not null default 1
);
grant select,insert,update on public.tracker_preferences to anon,authenticated;

-- Tombstones prevent another browser importing obsolete settings after a reset.
create or replace function public.save_tracker_preference(p_key text,p_value text,p_revision bigint)
returns bigint language plpgsql security invoker set search_path=public,pg_temp as $$
declare result bigint;
begin
  if p_revision=0 then
    insert into public.tracker_preferences(key,value) values(p_key,p_value)
      on conflict do nothing returning revision into result;
  else
    update public.tracker_preferences set value=p_value,revision=revision+1
      where key=p_key and revision=p_revision returning revision into result;
  end if;
  if result is null then raise exception '다른 기기에서 설정이 변경되었습니다. 새로고침 후 다시 시도하세요.'; end if;
  return result;
end;
$$;
grant execute on function public.save_tracker_preference(text,text,bigint) to anon,authenticated;
notify pgrst,'reload schema';
commit;
