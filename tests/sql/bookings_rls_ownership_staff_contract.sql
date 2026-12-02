-- PETHINHO HOTEL: bookings RLS ownership/staff contract
select
  (
    exists (
      select 1 from pg_policies
      where schemaname='public' and tablename='bookings'
        and policyname='bookings_read'
        and roles @> array['authenticated']::name[]
        and cmd='SELECT'
        and qual ilike '%owner_id%'
        and qual ilike '%is_staff%'
    )
    and not exists (
      select 1 from pg_policies
      where schemaname='public' and tablename='bookings'
        and roles @> array['anon']::name[]
    )
    and not exists (
      select 1 from pg_policies
      where schemaname='public' and tablename='bookings'
        and roles @> array['public']::name[]
    )
  ) as bookings_rls_ownership_staff_contract_passed;
