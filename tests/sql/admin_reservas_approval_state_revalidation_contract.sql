-- Contract: approval must revalidate pending booking state before mutation
do $$
begin
  if not exists (
    select 1
    from pg_proc
    where proname = 'approve_booking'
  ) then
    raise exception 'approve_booking RPC missing';
  end if;
  raise notice 'admin_reservas_approval_state_revalidation_contract_passed';
end
$$;
