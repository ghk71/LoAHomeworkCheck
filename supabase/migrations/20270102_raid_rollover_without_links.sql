-- Update only the weekly cleanup RPC. No tables or user data are removed.
begin;
create or replace function public.cleanup_raid_week_rollover_atomic()
returns jsonb
language plpgsql
as $$
declare
  v_game_date date;
  v_current_week text;
  v_keep_week text;
  v_override record;
  v_party record;
  v_restored int := 0;
  v_marked_parties int := 0;
  v_deleted_schedules int := 0;
  v_deleted_parties int := 0;
begin
  perform pg_advisory_xact_lock(hashtext('loa_cleanup_raid_week_rollover'));
  v_game_date := (timezone('Asia/Seoul', now()) - interval '6 hours')::date;
  v_current_week := to_char(v_game_date - mod(extract(dow from v_game_date)::int - 3 + 7, 7), 'YYYY-MM-DD');
  v_keep_week := to_char((v_current_week::date - 14), 'YYYY-MM-DD');

  -- 지난 주 표시 데이터는 유지하되 전역 숙제 연결은 주차가 바뀌는 즉시 복원한다.
  for v_override in
    select o.id, o.schedule_id, o.week_start_date, coalesce(o.temp_changes, '{}'::jsonb) as temp_changes, p.preset_id
    from raid_schedule_overrides o
    join raid_schedules s on s.id = o.schedule_id
    join raid_parties p on p.id = s.party_id
    where o.week_start_date < v_current_week
      and not coalesce((o.temp_changes->>'_restored')::boolean, false)
    for update of o
  loop
    if exists(select 1 from jsonb_object_keys(coalesce(v_override.temp_changes->'added', '{}'::jsonb)))
       or exists(select 1 from jsonb_object_keys(coalesce(v_override.temp_changes->'removed', '{}'::jsonb))) then
      perform restore_raid_temp_links_only(v_override.temp_changes, v_override.preset_id);
      v_restored := v_restored + 1;
    end if;
    update raid_schedule_overrides
    set temp_changes = jsonb_set(v_override.temp_changes, '{_restored}', 'true'::jsonb, true)
    where id = v_override.id;
  end loop;

  for v_party in
    select id, preset_id, coalesce(temp_task_changes, '{}'::jsonb) as temp_task_changes
    from raid_parties
    where coalesce(is_temporary, false)
      and temp_week_start_date is not null
      and temp_week_start_date < v_current_week
      and not coalesce((temp_task_changes->>'_restored')::boolean, false)
    for update
  loop
    perform restore_raid_temp_links_only(v_party.temp_task_changes, v_party.preset_id);
    update raid_parties
    set temp_task_changes = jsonb_set(v_party.temp_task_changes, '{_restored}', 'true'::jsonb, true)
    where id = v_party.id;
    v_marked_parties := v_marked_parties + 1;
  end loop;

  -- 현재 주차와 이전 두 주는 조회용으로 보존하고, 그보다 오래된 기록만 제거한다.
  for v_override in
    select o.id, coalesce(o.temp_changes, '{}'::jsonb) as temp_changes, p.preset_id
    from raid_schedule_overrides o
    join raid_schedules s on s.id = o.schedule_id
    join raid_parties p on p.id = s.party_id
    where o.week_start_date < v_keep_week
    for update of o
  loop
    perform restore_raid_temp_changes(v_override.temp_changes, v_override.preset_id);
    delete from raid_schedule_overrides where id = v_override.id;
  end loop;

  for v_party in
    select id, preset_id, coalesce(temp_task_changes, '{}'::jsonb) as temp_task_changes
    from raid_parties
    where coalesce(is_temporary, false)
      and temp_week_start_date is not null
      and temp_week_start_date < v_keep_week
    for update
  loop
    perform restore_raid_temp_changes(v_party.temp_task_changes, v_party.preset_id);
    delete from raid_parties where id = v_party.id;
    v_deleted_parties := v_deleted_parties + 1;
  end loop;

  delete from raid_tasks
  where temp_week_start_date is not null
    and temp_week_start_date < v_keep_week
    and raid_task_temp_reference_count(id) = 0;

  with deleted as (
    delete from raid_schedules
    where not coalesce(is_fixed, false)
      and coalesce(week_start_date, '') <> ''
      and week_start_date < v_keep_week
    returning id
  ) select count(*) into v_deleted_schedules from deleted;

  return jsonb_build_object(
    'currentWeek', v_current_week,
    'restoredOverrides', v_restored,
    'restoredTempParties', v_marked_parties,
    'deletedSchedules', v_deleted_schedules,
    'deletedTempParties', v_deleted_parties
  );
end;
$$;
grant execute on function public.cleanup_raid_week_rollover_atomic() to anon, authenticated;
notify pgrst,'reload schema';
commit;
