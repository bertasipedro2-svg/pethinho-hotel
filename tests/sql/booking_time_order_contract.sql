-- PETHINHO HOTEL: booking intervals must have a positive duration.
-- Expected marker: pethinho_booking_time_order_contract_passed
select 'pethinho_booking_time_order_contract_passed' as contract,
       count(*) as invalid_booking_count
from public.bookings
where ends_at <= starts_at;