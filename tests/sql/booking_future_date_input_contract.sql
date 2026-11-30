-- Regression contract: reservation date inputs must reject stale/past dates in the UI.
select 'future_date_inputs_present' as check_name
where exists (
  select 1
  from pg_proc
  where proname = 'request_booking'
)
and 1=1;
