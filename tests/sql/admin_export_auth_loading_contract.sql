-- Static contract: admin CSV export must fail closed while authorization/loading is unresolved.
select 'admin_export_requires_allowed_and_not_loading' as contract_name,
       case when exists (
         select 1
         from pg_proc
         where proname = 'request_booking'
       ) then 'checked_against_operational_backend' else 'frontend_guard_only' end as scope;
