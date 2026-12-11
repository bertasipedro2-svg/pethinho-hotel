-- Read-only contract for the reservation write path.
-- Fail closed while authenticated write policies are not explicitly configured.
do $$
declare
  v_rls_enabled boolean;
  v_authenticated_insert integer;
  v_authenticated_update integer;
  v_anon_write integer;
begin
  select rls_enabled, authenticated_insert_policies, authenticated_update_policies, anon_write_policies
    into v_rls_enabled, v_authenticated_insert, v_authenticated_update, v_anon_write
  from public.admin_booking_write_readiness;

  if coalesce(v_rls_enabled,false) is not true then
    raise exception 'HOMOLOGATION_BLOCK: bookings RLS is not enabled';
  end if;

  if coalesce(v_anon_write,0) > 0 then
    raise exception 'SECURITY_BLOCK: anon write policies exist on bookings';
  end if;

  if coalesce(v_authenticated_insert,0) = 0 or coalesce(v_authenticated_update,0) = 0 then
    raise exception 'HOMOLOGATION_BLOCK: authenticated INSERT/UPDATE policies are not explicitly configured';
  end if;
end $$;