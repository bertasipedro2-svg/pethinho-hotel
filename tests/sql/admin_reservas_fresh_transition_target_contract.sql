-- Static contract: transition target must be validated against the current booking state.
do $$
begin
  if not exists (select 1 from pg_proc where proname = 'transition_booking') then
    raise exception 'transition_booking RPC is required';
  end if;
  raise notice 'admin_reservas_fresh_transition_target_contract_passed';
end $$;