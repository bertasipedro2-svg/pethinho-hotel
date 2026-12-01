-- PETHINHO HOTEL booking lifecycle schema contract
do $$
declare
  status_check_ok boolean;
  accommodation_guard_ok boolean;
  interval_check_ok boolean;
begin
  select exists(
    select 1 from pg_constraint
    where conrelid='public.bookings'::regclass
      and conname='bookings_status_check'
      and pg_get_constraintdef(oid) like '%checked_in%'
      and pg_get_constraintdef(oid) like '%checked_out%'
      and pg_get_constraintdef(oid) like '%completed%'
  ) into status_check_ok;

  select exists(
    select 1 from pg_constraint
    where conrelid='public.bookings'::regclass
      and conname='bookings_operational_accommodation_required'
      and pg_get_constraintdef(oid) like '%accommodation_id IS NOT NULL%'
      and pg_get_constraintdef(oid) like '%checked_in%'
  ) into accommodation_guard_ok;

  select exists(
    select 1 from pg_constraint
    where conrelid='public.bookings'::regclass
      and conname='bookings_check'
      and pg_get_constraintdef(oid) like '%ends_at > starts_at%'
  ) into interval_check_ok;

  if not status_check_ok then raise exception 'booking_status_catalog_missing'; end if;
  if not accommodation_guard_ok then raise exception 'operational_accommodation_guard_missing'; end if;
  if not interval_check_ok then raise exception 'booking_interval_guard_missing'; end if;

  raise notice 'booking_lifecycle_schema_contract_passed';
end $$;
