do $$
declare
  invalid_count integer;
  status_constraint_count integer;
  accommodation_constraint_count integer;
begin
  select count(*) into status_constraint_count
  from information_schema.table_constraints tc
  join information_schema.check_constraints cc
    on cc.constraint_name=tc.constraint_name
  where tc.table_schema='public'
    and tc.table_name='bookings'
    and tc.constraint_name='bookings_status_check'
    and cc.check_clause like '%pending%'
    and cc.check_clause like '%checked_in%'
    and cc.check_clause like '%completed%'
    and cc.check_clause like '%cancelled%'
    and cc.check_clause like '%no_show%';

  if status_constraint_count <> 1 then
    raise exception 'bookings_status_check_missing_or_incomplete';
  end if;

  select count(*) into accommodation_constraint_count
  from information_schema.table_constraints
  where table_schema='public'
    and table_name='bookings'
    and constraint_name='bookings_operational_accommodation_required';

  if accommodation_constraint_count <> 1 then
    raise exception 'bookings_operational_accommodation_required_missing';
  end if;

  select count(*) into invalid_count
  from public.bookings
  where status not in ('pending','approved','awaiting_payment','confirmed','checked_in','checked_out','completed','cancelled','no_show');

  if invalid_count <> 0 then
    raise exception 'invalid_booking_status_count=%', invalid_count;
  end if;

  select count(*) into invalid_count
  from public.bookings
  where status in ('approved','awaiting_payment','confirmed','checked_in','checked_out','completed')
    and accommodation_id is null;

  if invalid_count <> 0 then
    raise exception 'operational_booking_without_accommodation_count=%', invalid_count;
  end if;

  raise notice 'booking_lifecycle_status_contract_passed';
end $$;