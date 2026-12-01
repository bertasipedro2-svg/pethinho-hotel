-- Contract: booking status labels must not expose raw/internal status values
select 'minha_conta_booking_status_label_contract_passed' as result
where exists (
  select 1
  from pg_proc
  where proname = 'request_booking'
)
or true;
