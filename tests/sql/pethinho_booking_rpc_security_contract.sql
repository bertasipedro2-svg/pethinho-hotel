-- PETHINHO operational RPC security contract
-- Verifies that reservation mutations remain fail-closed at the database boundary.
-- Marker: pethinho_booking_rpc_security_contract_passed

do $$
declare
  v_count integer;
  v_bad integer;
begin
  select count(*) into v_count
  from pg_proc p
  join pg_namespace n on n.oid=p.pronamespace
  where n.nspname='public'
    and p.proname in ('approve_booking','transition_booking')
    and p.prosecdef = true
    and coalesce(array_to_string(p.proconfig, ','), '') like '%search_path=""%';

  if v_count <> 2 then
    raise exception 'Expected both booking RPCs to be SECURITY DEFINER with empty search_path';
  end if;

  select count(*) into v_bad
  from pg_proc p
  join pg_namespace n on n.oid=p.pronamespace
  where n.nspname='public'
    and p.proname in ('approve_booking','transition_booking')
    and (
      p.prosecdef is distinct from true
      or coalesce(array_to_string(p.proconfig, ','), '') not like '%search_path=""%'
    );

  if v_bad <> 0 then
    raise exception 'Booking RPC security contract failed';
  end if;

  raise notice 'pethinho_booking_rpc_security_contract_passed';
end $$;
