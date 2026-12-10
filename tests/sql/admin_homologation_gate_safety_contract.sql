do $$
declare
  v_gate record;
begin
  select * into v_gate from public.admin_homologation_gate limit 1;
  if v_gate is null then
    raise exception 'admin_homologation_gate_missing';
  end if;

  if v_gate.reservations_activation_allowed is true
     and v_gate.manual_release_required is true then
    raise exception 'reservations_activation_conflicts_with_manual_release';
  end if;

  if coalesce(v_gate.blocking_issue_count,0) > 0
     and v_gate.reservations_activation_allowed is true then
    raise exception 'reservations_activation_allowed_with_blocking_issues';
  end if;

  raise notice 'admin_homologation_gate_safety_contract_passed';
end $$;
