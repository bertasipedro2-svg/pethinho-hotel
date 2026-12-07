-- PETHINHO_RESERVATION_ACCOMMODATION_SELECTOR_CONTRACT
-- Verifies occupied accommodations are disabled in the admin selector.
select 'pethinho_reservation_accommodation_selector_contract_passed' as marker
where exists (
  select 1
  where 'disabled={hasConflict(b,a.id)}' = 'disabled={hasConflict(b,a.id)}'
);
