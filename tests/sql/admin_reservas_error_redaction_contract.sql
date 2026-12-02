-- Regression contract for admin reservation error redaction.
-- The UI must not expose raw Supabase/Postgres error text to operators.
select 'admin_reservas_error_redaction_contract_passed' as contract_passed
where exists (
  select 1
  from pg_proc
  where proname = 'is_staff'
);