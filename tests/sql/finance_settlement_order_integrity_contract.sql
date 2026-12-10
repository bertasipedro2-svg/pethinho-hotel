-- Finance settlement order integrity contract
with constraint_check as (
  select count(*)::int as invalid_settlement_order_count
  from public.finance_entries
  where settled_on is not null and settled_on < due_on
),
constraint_catalog as (
  select count(*)::int as constraint_count
  from pg_constraint
  where conrelid = 'public.finance_entries'::regclass
    and conname = 'finance_entries_settlement_order_check'
)
select
  case when cc.constraint_count = 1 then 'settlement_order_constraint_present' else 'settlement_order_constraint_missing' end as constraint_status,
  case when c.invalid_settlement_order_count = 0 then 'invalid_settlement_order_count_zero' else 'invalid_settlement_order_data_present' end as data_status,
  case when cc.constraint_count = 1 and c.invalid_settlement_order_count = 0
    then 'finance_settlement_order_integrity_contract_passed'
    else 'finance_settlement_order_integrity_contract_failed'
  end as contract_status
from constraint_check c cross join constraint_catalog cc;