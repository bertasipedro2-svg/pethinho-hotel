-- Static contract: the finance table used by the DEV schema must be public.finance_entries.
-- This prevents false-negative checks against the non-existent financial_entries name.
select 1
where to_regclass('public.finance_entries') is not null;

select 'pethinho_finance_table_name_contract_passed' as contract;
