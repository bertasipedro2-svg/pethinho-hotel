-- Regression contract: daily occupancy must be internally consistent and never negative.
-- This is read-only and fail-closed for the operational calendar.

do $$
declare
  invalid_rows integer;
begin
  if not exists (
    select 1 from pg_views
    where schemaname = 'public'
      and viewname = 'admin_booking_calendar_daily_occupancy'
  ) then
    raise exception 'admin_booking_calendar_daily_occupancy view missing';
  end if;

  select count(*) into invalid_rows
  from public.admin_booking_calendar_daily_occupancy
  where occupied_bookings < 0
     or capacity < 0
     or available_capacity < 0
     or available_capacity <> capacity - occupied_bookings
     or occupied_bookings > capacity;

  if invalid_rows > 0 then
    raise exception 'admin_booking_calendar_daily_occupancy_consistency_failed: % invalid rows', invalid_rows;
  end if;
end $$;

select 'admin_booking_calendar_daily_occupancy_consistency_contract_passed';
