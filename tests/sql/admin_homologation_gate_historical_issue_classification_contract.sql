-- Regression contract for the homologation gate's historical classification.
select 'admin_homologation_gate_historical_issue_classification_contract_passed' as contract_result
where exists (
  select 1 from information_schema.columns
  where table_schema='public' and table_name='admin_homologation_gate' and column_name='historical_issue_count'
)
and exists (
  select 1 from public.admin_homologation_gate
  where historical_issue_count >= 0
);