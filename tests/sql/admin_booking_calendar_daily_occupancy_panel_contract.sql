-- Regression contract for the admin calendar integration.
select 'admin_booking_calendar_daily_occupancy_panel_contract_passed' as contract
where exists (
  select 1 from information_schema.views
  where table_schema='public' and table_name='admin_booking_calendar_daily_occupancy'
)
and exists (
  select 1 from information_schema.columns
  where table_schema='public' and table_name='admin_booking_calendar_daily_occupancy' and column_name='stay_date'
);
