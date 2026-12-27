-- Growth checklists and extended skill settings. NULL uses the initial checklist; [] stays empty.
begin;
alter table public.characters add column if not exists skill_settings jsonb not null default '[]'::jsonb;
alter table public.characters add column if not exists growth_items jsonb;
alter table public.accounts add column if not exists skill_settings jsonb not null default '[]'::jsonb;
alter table public.accounts add column if not exists growth_items jsonb;

-- Compare in the request body rather than sending long skill codes in a URL filter.
create or replace function public.save_growth_list_atomic(
  p_scope text, p_owner_id uuid, p_field text, p_before jsonb, p_after jsonb
) returns void language plpgsql security invoker set search_path=public,pg_temp as $$
begin
  if jsonb_typeof(p_after) is distinct from 'array' then
    raise exception '목록 형식이 올바르지 않습니다';
  end if;
  if p_scope='character' and p_field='growth_items' then
    update public.characters set growth_items=p_after
    where id=p_owner_id and growth_items is not distinct from p_before;
  elsif p_scope='character' and p_field='skill_settings' then
    update public.characters set skill_settings=p_after
    where id=p_owner_id and skill_settings=p_before;
  elsif p_scope='account' and p_field='growth_items' then
    update public.accounts set growth_items=p_after
    where id=p_owner_id and growth_items is not distinct from p_before;
  elsif p_scope='account' and p_field='skill_settings' then
    update public.accounts set skill_settings=p_after
    where id=p_owner_id and skill_settings=p_before;
  else
    raise exception '저장 대상이 올바르지 않습니다';
  end if;
  if not found then
    raise exception '다른 창에서 변경된 목록입니다. 새로고침 후 다시 시도해주세요.';
  end if;
end;
$$;
grant execute on function public.save_growth_list_atomic(text,uuid,text,jsonb,jsonb) to anon,authenticated;
notify pgrst,'reload schema';
commit;
