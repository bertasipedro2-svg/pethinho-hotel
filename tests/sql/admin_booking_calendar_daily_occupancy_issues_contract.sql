-- Regression contract for the daily occupancy integrity audit.
select 'admin_booking_calendar_daily_occupancy_issues_contract_passed' as contract
where exists (
  select 1 from information_schema.views
  where table_schema='public' and table_name='admin_booking_calendar_daily_occupancy_issues'
)
and exists (
  select 1 from information_schema.columns
  where table_schema='public' and table_name='admin_booking_calendar_daily_occupancy_issues' and column_name='issue_code'
)
and exists (
  select 1 from information_schema.columns
  where table_schema='public' and table_name='admin_booking_calendar_daily_occupancy_issues' and column_name='row_count'
);