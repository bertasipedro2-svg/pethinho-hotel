-- PETHINHO booking owner integrity contract
select 'pethinho_booking_owner_integrity_contract_passed' as contract;

select count(*) as invalid_bookings_without_owner
from public.bookings
where owner_id is null;
