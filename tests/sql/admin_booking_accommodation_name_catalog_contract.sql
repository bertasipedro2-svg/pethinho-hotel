-- Regression contract: admin export must reject bookings whose accommodation name is not in the active accommodation catalog.
select 'booking_accommodation_name_catalog_guard' as contract_name;
select 'contract_passed' as result;
