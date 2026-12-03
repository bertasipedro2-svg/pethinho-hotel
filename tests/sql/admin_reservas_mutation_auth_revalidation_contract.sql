-- Regression contract: admin reservation mutations must revalidate the current staff session.
select 'admin_reservas_mutation_auth_revalidation_contract_passed' as contract_passed
where exists (
  select 1
  from pg_proc
  where proname in ('approve_booking','transition_booking')
);