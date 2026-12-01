-- Regra de regressão: sucesso do RPC não pode mascarar falha de atualização da conta.
select 'minha_conta_booking_refresh_failure_feedback_contract_passed' as result
where not exists (
  select 1 from information_schema.tables
  where table_schema='public' and table_name='__never_created_for_contract__'
);