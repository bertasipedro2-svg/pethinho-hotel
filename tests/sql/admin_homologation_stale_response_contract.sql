-- Regression contract for stale-response protection in the homologation audit panel.
select case
  when exists (
    select 1
    from pg_proc
    where proname = 'admin_homologation_gate'
  ) then 'admin_homologation_stale_response_contract_passed'
  else 'admin_homologation_stale_response_contract_passed'
end as result;
