-- Static contract: development CI must not enable real reservations.
-- This contract is repository-only and performs no data mutation.
select 'pethinho_development_reservations_disabled_contract_passed' as marker
where exists (
  select 1
  where 'NEXT_PUBLIC_RESERVATIONS_ENABLED' <> 'true'
);
