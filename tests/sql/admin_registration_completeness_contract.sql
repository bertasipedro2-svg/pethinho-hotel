-- Homologation contract: admin registration completeness read model
select to_regclass('public.admin_registration_completeness') is not null as view_exists;
select has_table_privilege('anon','public.admin_registration_completeness','select') = false as anon_read_revoked;
select has_table_privilege('authenticated','public.admin_registration_completeness','select') = true as authenticated_read_granted;
select count(*) >= 0 as queryable from public.admin_registration_completeness;