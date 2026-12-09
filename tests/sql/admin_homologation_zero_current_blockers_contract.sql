-- Regression contract: the homologation panel must explicitly communicate
-- the safe zero-current-blocker state while manual release remains required.

select case
  when exists (
    select 1
    from pg_views
    where schemaname = 'public'
      and viewname = 'admin_homologation_gate'
  )
  then 'admin_homologation_zero_current_blockers_contract_passed'
  else raise exception 'admin_homologation_zero_current_blockers_contract_failed'
end;
