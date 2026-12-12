-- Contract: all public admin_* read models must deny anon and use security_invoker.
select count(*) as review_count
from public.admin_security_privilege_audit
where audit_state <> 'pass';

select count(*) as admin_read_models
from public.admin_security_privilege_audit;

select count(*) as anon_exposed_objects
from public.admin_security_privilege_audit
where anon_denied = false;
