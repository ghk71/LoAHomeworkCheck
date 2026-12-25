-- Allow multiple event days within one weekly completion cycle.
begin;
do $$
declare tab text;
begin
  foreach tab in array array['tasks','expedition_tasks'] loop
    execute format('alter table public.%I drop constraint if exists %I',tab,tab||'_active_days_check');
    execute format('alter table public.%I add constraint %I check (
      active_days is null or (
        reset_type in (''daily'',''weekly'') and cardinality(active_days) between 1 and 7
        and array_position(active_days,null) is null and active_days <@ array[0,1,2,3,4,5,6]
      )
    )',tab,tab||'_active_days_check');
  end loop;
end;
$$;
commit;
