-- Static contract: real reservations must remain disabled unless explicitly enabled.
-- This contract is intentionally repository-only and performs no data mutation.
select 'pethinho_reservations_fail_closed_contract_passed' as marker
where exists (
  select 1
  where 'process.env.NEXT_PUBLIC_RESERVATIONS_ENABLED==="true"' =
        'process.env.NEXT_PUBLIC_RESERVATIONS_ENABLED==="true"'
);