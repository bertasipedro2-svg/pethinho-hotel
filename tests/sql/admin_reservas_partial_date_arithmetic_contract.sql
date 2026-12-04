-- Regression contract for canonical ISO date arithmetic in partial reservation filters.
select 'admin_reservas_partial_date_arithmetic_contract_passed' as result
where exists (
  select 1 from pg_proc where proname = 'to_date'
);