-- Shared labels are keyed by slot, not by the character's selected main.
begin;
alter table public.characters add column if not exists guardian_frontier jsonb not null default '{}';
alter table public.characters add column if not exists show_guardian_frontier boolean not null default true;
create table if not exists public.guardian_catalog (
  id integer primary key check (id=1),
  slots jsonb not null check (jsonb_typeof(slots)='array' and jsonb_array_length(slots)=3),
  revision integer not null default 0
);

-- Prefer a custom name over placeholders; never overwrite an edited catalog on rerun.
insert into public.guardian_catalog(id,slots)
select 1,jsonb_agg(jsonb_build_object(
  'name',coalesce(picked.label,'가디언 '||(slot+1)), 'icon_url',null
) order by slot)
from generate_series(0,2) as s(slot)
left join lateral (
  select btrim(c.guardian_frontier->'rows'->slot->>'name') as label
  from public.characters c
  where nullif(btrim(c.guardian_frontier->'rows'->slot->>'name'),'') <> '가디언 '||(slot+1)
  group by 1 order by count(*) desc,1 limit 1
) picked on true
on conflict(id) do nothing;

-- A shared edit and an optional character edit must succeed together.
create or replace function public.save_guardian_catalog_atomic(
  p_revision integer, p_slots jsonb, p_character_id uuid,
  p_original jsonb, p_progress jsonb
) returns integer language plpgsql set search_path=public,pg_temp as $$
declare next_revision integer;
begin
  if exists(select 1 from jsonb_array_elements(p_slots) as entry
    where coalesce(length(btrim(entry->>'name')),0) not between 1 and 40
       or jsonb_typeof(entry->'name') <> 'string'
       or (entry->>'icon_url' is not null and entry->>'icon_url' not like 'images/%'))
  then raise exception 'Invalid guardian catalog'; end if;
  update public.guardian_catalog set slots=p_slots,revision=revision+1
    where id=1 and revision=p_revision returning revision into next_revision;
  if not found then raise exception 'Guardian catalog changed' using errcode='40001'; end if;
  if p_progress is not null then
    update public.characters set guardian_frontier=p_progress
      where id=p_character_id and guardian_frontier=p_original;
    if not found then raise exception 'Guardian progress changed' using errcode='40001'; end if;
  end if;
  return next_revision;
end;
$$;
grant select,update on public.guardian_catalog to anon,authenticated;
grant execute on function public.save_guardian_catalog_atomic(integer,jsonb,uuid,jsonb,jsonb) to anon,authenticated;
notify pgrst,'reload schema';
commit;
