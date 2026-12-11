do $$
declare
  missing_tables integer;
  overlapping_active_bookings integer;
begin
  select count(*) into missing_tables
  from (values ('bookings'),('accommodations')) as required(table_name)
  where not exists (
    select 1 from information_schema.tables t
    where t.table_schema='public' and t.table_name=required.table_name
  );

  if missing_tables <> 0 then
    raise exception 'booking_overlap_guard_missing_tables=%', missing_tables;
  end if;

  select count(*) into overlapping_active_bookings
  from public.bookings a
  join public.bookings b
    on a.id < b.id
   and a.accommodation_id is not null
   and a.accommodation_id = b.accommodation_id
   and a.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
   and b.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
   and a.starts_at < b.ends_at
   and b.starts_at < a.ends_at;

  if overlapping_active_bookings <> 0 then
    raise exception 'overlapping_active_bookings=%', overlapping_active_bookings;
  end if;

  raise notice 'booking_accommodation_overlap_contract_passed';
end $$;