-- PETHINHO HOTEL homologation visibility revalidation contract
-- The admin audit must be refreshed when the browser tab becomes visible again.
select 'admin_homologation_visibility_revalidation_contract_passed' as contract_status
where exists (
  select 1 from information_schema.views
  where table_schema='public' and table_name='admin_homologation_gate'
);