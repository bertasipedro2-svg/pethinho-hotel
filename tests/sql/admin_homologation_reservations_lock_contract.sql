-- Regression contract: real reservations must remain disabled until explicit homologation.
do $$
declare
  v_allowed boolean;
begin
  select reservations_activation_allowed
    into v_allowed
  from public.admin_homologation_gate
  limit 1;

  if coalesce(v_allowed, true) then
    raise exception 'admin_homologation_reservations_lock_contract_failed';
  end if;

  raise notice 'admin_homologation_reservations_lock_contract_passed';
end
$$;
