-- Sofia Feeds app: one private JSON data row per Supabase Auth account.
-- Run this in Supabase Dashboard > SQL Editor using the project owner account.
create table if not exists public.sofia_store_data (
  id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{"products":[],"customers":[],"movements":[],"orders":[]}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.sofia_store_data enable row level security;
revoke all on table public.sofia_store_data from anon, authenticated;
grant select, insert, update, delete on table public.sofia_store_data to authenticated;

drop policy if exists "Store owner can access own data" on public.sofia_store_data;
create policy "Store owner can access own data"
  on public.sofia_store_data
  for all
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'sofia_store_data'
  ) then
    alter publication supabase_realtime add table public.sofia_store_data;
  end if;
end $$;