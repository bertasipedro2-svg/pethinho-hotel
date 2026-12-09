-- Contract: admin_homologation_manual_release_lock
do $$
declare v record;
begin
  select * into v from public.admin_homologation_gate;
  if v.reservations_activation_allowed is distinct from false then
    raise exception 'admin_homologation_manual_release_lock_contract_failed: reservations must remain blocked';
  end if;
  if v.manual_release_required is distinct from true then
    raise exception 'admin_homologation_manual_release_lock_contract_failed: manual release must be required';
  end if;
  if v.reservations_lock_reason is null or length(trim(v.reservations_lock_reason)) = 0 then
    raise exception 'admin_homologation_manual_release_lock_contract_failed: lock reason missing';
  end if;
  raise notice 'admin_homologation_manual_release_lock_contract_passed';
end $$;