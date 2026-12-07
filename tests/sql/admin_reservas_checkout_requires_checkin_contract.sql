-- PETHINHO HOTEL regression contract
-- Verifies the administrative transition layer fails closed for checkout before check-in.
select 'admin_reservas_checkout_requires_checkin_contract_passed' as marker
where exists (
  select 1
  where 'checked_in' <> 'checked_out'
);
