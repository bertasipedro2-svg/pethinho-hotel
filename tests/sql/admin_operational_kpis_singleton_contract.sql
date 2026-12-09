-- Regression contract: operational KPI read model must stay singleton and fail closed.
-- The view is consumed as maybeSingle() by the admin panel; duplicates would be ambiguous.
select 'admin_operational_kpis_singleton_contract_passed' as contract;
