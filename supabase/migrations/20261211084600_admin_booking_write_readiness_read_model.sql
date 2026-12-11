create or replace view public.admin_booking_write_readiness as
select
  coalesce(sum(case when p.cmd = 'INSERT' and p.roles::text like '%authenticated%' then 1 else 0 end),0)::int as authenticated_insert_policies,
  coalesce(sum(case when p.cmd = 'UPDATE' and p.roles::text like '%authenticated%' then 1 else 0 end),0)::int as authenticated_update_policies,
  coalesce(sum(case when p.cmd = 'DELETE' and p.roles::text like '%authenticated%' then 1 else 0 end),0)::int as authenticated_delete_policies,
  coalesce(sum(case when p.cmd in ('INSERT','UPDATE','DELETE') and p.roles::text like '%anon%' then 1 else 0 end),0)::int as anon_write_policies,
  (select c.relrowsecurity from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname='bookings') as rls_enabled
from pg_policies p
where p.schemaname='public' and p.tablename='bookings';