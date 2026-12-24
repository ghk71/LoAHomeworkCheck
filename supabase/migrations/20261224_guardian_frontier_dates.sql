-- Requires 20261104_task_active_days.sql (included in 20261223_homework_update.sql).
begin;
alter table public.characters add column if not exists show_guardian_frontier boolean not null default true;
alter table public.characters add column if not exists guardian_frontier jsonb not null default '{}';
alter table public.tasks add column if not exists active_dates date[];
alter table public.expedition_tasks add column if not exists active_dates date[];
do $$
declare tab text;
begin
  foreach tab in array array['tasks','expedition_tasks'] loop
    if not exists(select 1 from pg_constraint where conrelid=('public.'||tab)::regclass and conname=tab||'_active_dates_check') then
      execute format('alter table public.%I add constraint %I check (active_dates is null or
        (reset_type=''daily'' and active_days is null and activate_day is null and
         cardinality(active_dates)>0 and array_ndims(active_dates)=1 and array_position(active_dates,null) is null))',tab,tab||'_active_dates_check');
    end if;
  end loop;
end;
$$;
create or replace function public.task_shared_config(p_row jsonb)
returns jsonb language sql immutable as $$
  select coalesce(jsonb_object_agg(key,value), '{}'::jsonb) from jsonb_each(p_row)
  where key = any(array['name','icon_url','reset_type','reset_day','activate_day','active_days','active_dates',
    'count_max','count_daily_limit','rest_enabled','rest_max','rest_charge',
    'rest_consume','rest_threshold','rest_daily_limit']);
$$;
notify pgrst,'reload schema';
commit;
