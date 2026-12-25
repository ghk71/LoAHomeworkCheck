-- https://cdn-lostark.game.onstove.com/uploadfiles/97f8fbe1de1f40a4ad8fd25d347c96f4.html
-- Prerequisite: 20260813_raid_integrity_followup.sql. Totals cover both gates.
begin;
alter table public.raid_presets add column if not exists min_combat_power numeric not null default 0 check (min_combat_power >= 0);

-- Keep the old RPC available to older clients. The preset owns the power requirement.
create or replace function public.save_raid_entry_atomic(
  p_preset_id uuid, p_name text, p_difficulty text, p_short_name text,
  p_entry_level numeric, p_min_combat_power numeric, p_clear_gold numeric,
  p_bound_gold numeric, p_bonus_gold numeric, p_sort_order int
) returns jsonb language plpgsql as $$
declare
  saved jsonb;
begin
  if p_entry_level < 0 or p_min_combat_power < 0 then raise exception 'Invalid raid requirement'; end if;
  if p_difficulty like '동료 %' and exists(select 1 from public.raid_parties where preset_id=p_preset_id) then
    raise exception '파티가 연결된 난이도는 동료 전용으로 변경할 수 없습니다';
  end if;
  saved := public.save_raid_preset_atomic(p_preset_id,p_name,p_difficulty,p_short_name,
    p_entry_level,p_clear_gold,p_bound_gold,p_bonus_gold,p_sort_order);
  update public.raid_presets r set min_combat_power=coalesce(p_min_combat_power,0)
    where r.id=(saved->>'id')::uuid returning to_jsonb(r) into saved;
  return saved;
end;
$$;
grant execute on function public.save_raid_entry_atomic(uuid,text,text,text,numeric,numeric,numeric,numeric,numeric,int) to anon,authenticated;

-- Party mode keeps the existing difficulty labels. Companion mode is never a party slot.
-- Match legacy presets in place so parties, schedules, hidden flags and short names survive.
lock table public.raid_presets in share row exclusive mode;
do $$
declare
  s record;
  old public.raid_presets%rowtype;
  rid uuid;
begin
  for s in select * from (values
    ('지평의 성당','마스터',     '3단계',1740,3900,50000,50000,16000,0),
    ('지평의 성당','하드',       '2단계',1715,2350,40000,40000,12800,1),
    ('지평의 성당','동료 마스터',null,  1740,3900,50000,50000,16000,2),
    ('지평의 성당','동료 하드',  null,  1715,2350,40000,40000,12800,3),
    ('지평의 성당','동료 노말',  '1단계',1700,1000,30000,30000, 9600,4),
    ('세르카','나이트메어',null,1765,6900,64000,16000,20480,0),
    ('세르카','마스터',    null,1740,4400,50000,25000,16000,1),
    ('세르카','하드',      null,1715,2650,42000,31500,13440,2),
    ('세르카','동료 마스터',null,1740,4400,50000,50000,16000,3),
    ('세르카','동료 하드',  null,1715,2650,42000,42000,13440,4),
    ('세르카','동료 노말','노말',1700,1250,30000,30000, 9600,5),
    ('벨가르딘','나이트메어',null,1790,8800,75000,    0,24000,0),
    ('벨가르딘','마스터',    null,1765,5700,62000,15500,19840,1),
    ('벨가르딘','하드',      null,1740,3400,50000,25000,16000,2),
    ('벨가르딘','동료 마스터',null,1765,5700,62000,62000,19840,3),
    ('벨가르딘','동료 하드',  null,1740,3400,50000,50000,16000,4),
    ('벨가르딘','동료 노말','노말',1715,2000,40000,40000,12800,5)
  ) as v(raid,diff,legacy,lv,power,total,bound,bonus,pos)
  loop
    if (select count(*) from public.raid_presets where name=s.raid and difficulty in (s.diff,s.legacy))>1 then
      raise exception '중복 난이도 확인 필요: % %',s.raid,s.diff;
    end if;
    select * into old from public.raid_presets where name=s.raid and difficulty in (s.diff,s.legacy);
    if old.id is not null and s.diff like '동료 %' and exists(select 1 from public.raid_parties where preset_id=old.id) then
      raise exception '기존 파티 확인 필요: % %',s.raid,old.difficulty;
    end if;
    rid:=coalesce(old.id,pg_catalog.gen_random_uuid());
    insert into public.raid_presets(id,name,difficulty,entry_level,min_combat_power,clear_gold,bound_gold,bonus_gold,sort_order)
      values(rid,s.raid,s.diff,s.lv,s.power,s.total,s.bound,s.bonus,s.pos)
      on conflict(id) do update set difficulty=excluded.difficulty,entry_level=excluded.entry_level,
        min_combat_power=excluded.min_combat_power,clear_gold=excluded.clear_gold,
        bound_gold=excluded.bound_gold,bonus_gold=excluded.bonus_gold,sort_order=excluded.sort_order;
    update public.raid_tasks t set name=s.raid,difficulty=s.diff,entry_level=s.lv,
      clear_gold=s.total,bound_gold=s.bound,bonus_gold=s.bonus
    where t.preset_id=rid or (t.preset_id is null and exists(
      select 1 from public.raid_schedule_overrides o
      join public.raid_schedules sch on sch.id=o.schedule_id
      join public.raid_parties p on p.id=sch.party_id
      cross join lateral jsonb_each(o.temp_changes->'removed') e
      where p.preset_id=rid and coalesce(e.value->>'taskId',e.value->>'task_id')=t.id::text
        and t.difficulty in (s.diff,s.legacy)
    ));
  end loop;
end;
$$;
notify pgrst,'reload schema';
commit;
