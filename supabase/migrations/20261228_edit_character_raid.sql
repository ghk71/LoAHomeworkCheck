-- Requires 20261226_raid_entry_requirements.sql and the existing raid integrity RPCs.
begin;
create or replace function public.edit_character_raid_atomic(
  p_task_id uuid, p_character_id uuid, p_previous_preset_id uuid, p_preset_id uuid
) returns jsonb language plpgsql security invoker set search_path=public,pg_temp as $$
declare
  t public.raid_tasks%rowtype;
  target public.raid_presets%rowtype;
  previous_name text;
  power numeric;
  cid text := p_character_id::text;
  draft public.party_generation_drafts%rowtype;
  choices jsonb;
  parties jsonb;
  detached int;
begin
  select combat_power into power from public.characters where id=p_character_id for update;
  if not found then raise exception '캐릭터를 찾지 못했습니다'; end if;
  select * into t from public.raid_tasks where id=p_task_id and character_id=p_character_id for update;
  if not found or t.preset_id is distinct from p_previous_preset_id then
    raise exception '레이드가 변경됐습니다. 새로고침 후 다시 시도하세요';
  end if;
  if t.temp_week_start_date is not null or public.raid_task_temp_reference_count(t.id)>0 then
    raise exception '임시 배치 또는 해제를 먼저 원복해주세요';
  end if;
  select * into target from public.raid_presets where id=p_preset_id for share;
  if not found then raise exception '난이도를 찾지 못했습니다'; end if;
  if coalesce(power,0)<target.min_combat_power then raise exception '전투력이 부족합니다'; end if;
  if target.id=t.preset_id then raise exception '현재 선택한 난이도입니다'; end if;
  if exists(
    select 1 from public.raid_tasks other left join public.raid_presets r on r.id=other.preset_id
    where other.character_id=p_character_id and other.id<>t.id and other.temp_week_start_date is null
      and (r.name=target.name or (other.preset_id is null and
        (other.name=target.name or other.name=target.name||' '||other.difficulty)))
  ) then raise exception '이미 등록된 레이드입니다'; end if;
  select name into previous_name from public.raid_presets where id=t.preset_id;
  previous_name:=coalesce(previous_name,t.name);

  -- Only free this character's old permanent slot. Never delete the party or the schedule.
  delete from public.raid_party_members m using public.raid_parties p
    where p.id=m.party_id and not coalesce(p.is_temporary,false)
      and m.character_id=p_character_id and p.preset_id=t.preset_id;
  get diagnostics detached = row_count;
  update public.raid_tasks set preset_id=target.id, name=target.name, difficulty=target.difficulty,
    entry_level=0,clear_gold=target.clear_gold,bound_gold=target.bound_gold,bonus_gold=target.bonus_gold
    where id=t.id returning * into t;

  -- Patch only the affected groups in the active workbench, preserving unrelated edits.
  select * into draft from public.party_generation_drafts order by updated_at desc limit 1 for update;
  if not found then
    insert into public.party_generation_drafts(id,data) values(gen_random_uuid(),'{}'::jsonb)
      returning * into draft;
  end if;
  choices:=coalesce(draft.data->'candidateMap'->cid,'{}'::jsonb);
  if previous_name<>target.name then
    choices:=choices||jsonb_build_object(previous_name,jsonb_build_object(
      'checked',false,'manual',true,'presetId',p_previous_preset_id));
  end if;
  choices:=choices||jsonb_build_object(target.name,jsonb_build_object(
    'checked',true,'manual',true,'presetId',target.id));
  select coalesce(jsonb_agg(
    case when r.name in (previous_name,target.name) and r.id<>target.id then
      jsonb_set(item,'{slots}',coalesce((select jsonb_agg(
        case when slot=to_jsonb(cid) then 'null'::jsonb else slot end order by n)
        from jsonb_array_elements(item->'slots') with ordinality as s(slot,n)),'[]'::jsonb))
    else item end order by pos),'[]'::jsonb) into parties
  from jsonb_array_elements(draft.data->'parties') with ordinality as d(item,pos)
  left join public.raid_presets r on r.id::text=item->>'preset_id';
  update public.party_generation_drafts set updated_at=clock_timestamp(),
    data=coalesce(draft.data,'{}'::jsonb)||jsonb_build_object(
      'candidateMap',coalesce(draft.data->'candidateMap','{}'::jsonb)||jsonb_build_object(cid,choices),
      'candidateChanges',coalesce(draft.data->'candidateChanges','{}'::jsonb)
        #- array[cid,previous_name] #- array[cid,target.name],
      'parties',parties)
  where id=draft.id;
  return jsonb_build_object('task',to_jsonb(t),'previousName',previous_name,'detached',detached,'draftId',draft.id);
end;
$$;
grant execute on function public.edit_character_raid_atomic(uuid,uuid,uuid,uuid) to anon,authenticated;
notify pgrst,'reload schema';
commit;
