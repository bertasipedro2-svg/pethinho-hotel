do $$
declare
  r record;
begin
  select * into r from public.admin_booking_write_readiness limit 1;

  if r.rls_enabled is distinct from true then
    raise exception 'HOMOLOGATION_BLOCK: bookings RLS must remain enabled';
  end if;

  if r.anon_write_policies <> 0 then
    raise exception 'SECURITY_BLOCK: anon write policies detected: %', r.anon_write_policies;
  end if;

  if r.authenticated_insert_policies = 0 and r.authenticated_update_policies = 0 then
    raise exception 'HOMOLOGATION_BLOCK: authenticated booking write path is still intentionally closed';
  end if;
end $$;