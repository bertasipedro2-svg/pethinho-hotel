-- Regression contract: historical booking issues must be labeled as non-blocking in the admin UI.
do $$
begin
  if not exists (
    select 1
    from public.admin_homologation_gate
    where reservations_activation_allowed = false
      and manual_release_required = true
  ) then
    raise exception 'admin_homologation_historical_classification_contract_failed';
  end if;
end $$;

select 'admin_homologation_historical_classification_contract_passed' as result;
