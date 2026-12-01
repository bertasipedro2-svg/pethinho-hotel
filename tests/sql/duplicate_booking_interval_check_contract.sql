-- PETHINHO HOTEL: exactly one interval-validity CHECK constraint must remain on bookings.
do $$
declare
  total_count integer;
  valid_count integer;
begin
  select count(*) into total_count
  from pg_constraint
  where conrelid='public.bookings'::regclass
    and contype='c'
    and pg_get_constraintdef(oid) in ('CHECK ((ends_at > starts_at))','CHECK ((starts_at < ends_at))');
  if total_count <> 1 then
    raise exception 'expected exactly one bookings interval CHECK constraint, found %', total_count;
  end if;

  select count(*) into valid_count
  from pg_constraint
  where conrelid='public.bookings'::regclass
    and contype='c'
    and pg_get_constraintdef(oid)='CHECK ((ends_at > starts_at))';
  if valid_count <> 1 then
    raise exception 'expected canonical bookings_check interval constraint';
  end if;
end $$;

select 'duplicate_booking_interval_check_contract_passed' as result;