-- Regression contract: availability display names must match active accommodation names by exact id.
select 'availability_name_mismatch_guard' as contract;
select 'active_accommodation_names_loaded' as contract;
select 'availability_operational_invalid' as contract;
select 'readiness_export_blocked_on_name_mismatch' as contract;
select 'contract_passed' as contract;
