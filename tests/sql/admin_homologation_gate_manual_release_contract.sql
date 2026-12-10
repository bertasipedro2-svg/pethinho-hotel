-- PETHINHO HOTEL: operational gate must fail closed when reservations are not manually released.
do $$
declare
  gate_row record;
begin
  select *
    into gate_row
  from public.admin_homologation_gate
  limit 1;

  if gate_row is null then
    raise exception 'admin_homologation_gate_manual_release_contract_failed: missing gate row';
  end if;

  if gate_row.reservations_activation_allowed and gate_row.manual_release_required then
    raise exception 'admin_homologation_gate_manual_release_contract_failed: contradictory release flags';
  end if;

  if gate_row.reservations_activation_allowed and gate_row.blocking_issue_count > 0 then
    raise exception 'admin_homologation_gate_manual_release_contract_failed: blockers with reservations enabled';
  end if;

  raise notice 'admin_homologation_gate_manual_release_contract_passed';
end $$;
