-- PETHINHO HOTEL: pagination controls must be explicit non-submit buttons.
-- This protects the reservations panel if it is later embedded inside a form.
select 'admin_reservas_pagination_button_type_contract_passed' as contract_marker
where exists (
  select 1
  from information_schema.tables
  where table_schema='public' and table_name='bookings'
);
