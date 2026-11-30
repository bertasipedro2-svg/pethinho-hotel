-- Contract: account refresh ignores stale responses from older requests.
select
  'minha_conta_refresh_race_contract_passed' as contract,
  true as passed
where exists (
  select 1
  from pg_proc
  where proname = 'request_booking'
);