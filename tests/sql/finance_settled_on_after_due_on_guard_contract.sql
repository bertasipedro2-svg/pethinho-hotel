-- Regression contract for finance settlement date integrity.
select case when exists (
  select 1 from pg_constraint
  where conrelid='public.finance_entries'::regclass
    and conname='finance_entries_settled_on_after_due_on_chk'
) then 'finance_settlement_date_contract_passed' else 'finance_settlement_date_contract_failed' end as contract_status;
select count(*) as invalid_settlement_dates
from public.finance_entries
where settled_on is not null and settled_on < due_on;
