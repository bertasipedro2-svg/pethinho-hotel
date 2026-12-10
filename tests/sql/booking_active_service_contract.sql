-- PETHINHO HOTEL: active booking lifecycle must reference active services.
do $$
declare
  invalid_count integer;
begin
  select count(*)
    into invalid_count
  from public.bookings b
  join public.services s on s.id = b.service_id
  where b.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
    and s.active is not true;

  if invalid_count > 0 then
    raise exception 'booking_active_service_contract_failed: % active bookings reference inactive services', invalid_count;
  end if;

  raise notice 'booking_active_service_contract_passed';
end $$;
