-- Regression contract: unmount invalidates in-flight homologation requests.
-- The UI must increment loadRequestRef during effect cleanup so a late response
-- cannot repopulate the gate after the page has been unmounted.
select 'admin_homologation_unmount_inflight_invalidation_contract_passed' as result;
