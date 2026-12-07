create or replace function public.enforce_booking_operational_references_active()
returns trigger
language plpgsql
as $$
begin
  if new.status in ('approved','awaiting_payment','confirmed','checked_in','checked_out','completed') then
    if not exists (select 1 from public.services s where s.id = new.service_id and s.active = true) then
      raise exception 'booking_service_inactive';
    end if;
    if new.accommodation_id is null or not exists (
      select 1 from public.accommodations a
      where a.id = new.accommodation_id and a.active = true
    ) then
      raise exception 'booking_accommodation_inactive';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_bookings_operational_references_active on public.bookings;
create trigger trg_bookings_operational_references_active
before insert or update of status, service_id, accommodation_id on public.bookings
for each row execute function public.enforce_booking_operational_references_active();
