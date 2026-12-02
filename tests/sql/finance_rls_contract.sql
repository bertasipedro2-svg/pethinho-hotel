-- PETHINHO HOTEL: finance RLS contract
-- Read-only regression contract for homologation and CI review.
with target as (
  select c.oid, c.relrowsecurity
  from pg_class c
  join pg_namespace n on n.oid=c.relnamespace
  where n.nspname='public' and c.relname='finance_entries'
),
policies as (
  select policyname, cmd, roles
  from pg_policies
  where schemaname='public' and tablename='finance_entries'
)
select
  (select relrowsecurity from target) as rls_enabled,
  (select count(*) from policies where cmd in ('SELECT','INSERT','UPDATE','DELETE')) as policy_count,
  ((select relrowsecurity from target) is true
   and (select count(*) from policies where cmd in ('SELECT','INSERT','UPDATE','DELETE')) >= 1) as finance_rls_contract_passed;