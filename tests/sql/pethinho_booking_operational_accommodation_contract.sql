-- PETHINHO HOTEL: reservas em estados operacionais exigem acomodacao vinculada.
-- Este contrato e somente leitura e serve para validar a regra no CI.
-- pethinho_booking_operational_accommodation_contract_passed
select
  count(*) filter (
    where status not in ('pending','awaiting_payment','cancelled','no_show')
      and accommodation_id is null
  ) = 0 as operational_bookings_have_accommodation
from public.bookings;
