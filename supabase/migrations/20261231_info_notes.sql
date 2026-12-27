-- Project-wide reference notes. Text and screenshots are saved as one row.
begin;
create table if not exists public.info_notes (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(btrim(title)) between 1 and 120),
  category text not null default '' check (char_length(category)<=32),
  paragraphs text[] not null default array['']::text[],
  images text[] not null default '{}'::text[],
  revision integer not null default 1,
  updated_at timestamptz not null default now(),
  check (cardinality(paragraphs)=cardinality(images)+1),
  check (cardinality(images)<=10 and octet_length(array_to_string(images,''))<=4194304),
  check (octet_length(array_to_string(paragraphs,''))<=200000)
);
grant select,insert,update,delete on public.info_notes to anon,authenticated;

create or replace function public.info_notes_revision()
returns trigger language plpgsql set search_path=public,pg_temp as $$
begin
  new.revision:=old.revision+1;
  new.updated_at:=now();
  return new;
end;
$$;
drop trigger if exists info_notes_before_update on public.info_notes;
create trigger info_notes_before_update before update on public.info_notes
  for each row execute function public.info_notes_revision();
notify pgrst,'reload schema';
commit;
