-- W0ND3RL4ND // jⒶ883rw0c%7C<
-- Schema for a NEW archive in a project already configured with ledger_members.
-- The deployed database is already migrated; do not run this script again.
-- Data and source files reside in the access-controlled database, not public Git.
create table public.wonderland_records (
  id text primary key check (char_length(id) between 1 and 90),
  section text not null check (section in ('captures','procedures','containment','subjects','personnel','sources')),
  title text not null check (char_length(btrim(title)) between 1 and 240),
  record_type text not null default 'Unclassified' check(char_length(record_type)<=100),
  status text not null default 'Pending' check(char_length(status)<=100),
  risk text not null default 'Unknown' check(risk in ('Unknown','Low','Moderate','High','Critical','Extreme')),
  record_date text not null default '' check(char_length(record_date)<=100),
  summary text not null default '' check(char_length(summary)<=5000),
  details jsonb not null default '{}'::jsonb check(jsonb_typeof(details)='object' and octet_length(details::text)<=100000),
  tags text[] not null default '{}' check(cardinality(tags)<=50),
  links text[] not null default '{}' check(cardinality(links)<=100),
  archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  updated_by uuid default auth.uid()
);
alter table public.wonderland_records enable row level security;
revoke all on public.wonderland_records from public, anon, authenticated;
grant select, insert, update on public.wonderland_records to authenticated;
create policy "Wonderland authorized member read" on public.wonderland_records for select to authenticated using (exists(select 1 from public.ledger_members where user_id=(select auth.uid())));
create policy "Wonderland authorized member insert" on public.wonderland_records for insert to authenticated with check (exists(select 1 from public.ledger_members where user_id=(select auth.uid())));
create policy "Wonderland authorized member update" on public.wonderland_records for update to authenticated using (exists(select 1 from public.ledger_members where user_id=(select auth.uid()))) with check (exists(select 1 from public.ledger_members where user_id=(select auth.uid())));
create index wonderland_section_active_idx on public.wonderland_records(section, archived);
create function public.wonderland_record_stamp() returns trigger language plpgsql security invoker set search_path='' as $$ begin new.updated_at=now(); new.updated_by=auth.uid(); return new; end; $$;
revoke execute on function public.wonderland_record_stamp() from public, anon, authenticated;
create trigger wonderland_record_stamp before update on public.wonderland_records for each row execute function public.wonderland_record_stamp();
