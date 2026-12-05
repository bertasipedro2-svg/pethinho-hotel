-- PETHINHO HOTEL — finance table integrity contract
-- Read-only contract for the DEV project. It intentionally does not mutate data.
-- pethinho_finance_table_integrity_contract_passed
select
  count(*) = 1 as finance_table_exists,
  bool_and(column_name in ('id','kind','description','amount_cents','due_on','settled_on','created_by','created_at')) as expected_columns_present
from information_schema.columns
where table_schema = 'public'
  and table_name = 'finance_entries'
  and column_name in ('id','kind','description','amount_cents','due_on','settled_on','created_by','created_at');
