select has_function_privilege('anon', 'public.admin_update_profile_contact(uuid,text)', 'EXECUTE') = false as anon_execute_revoked;
select has_function_privilege('authenticated', 'public.admin_update_profile_contact(uuid,text)', 'EXECUTE') = true as authenticated_execute_granted;
select lower(pg_get_functiondef('public.admin_update_profile_contact(uuid,text)'::regprocedure)) like '%security invoker%' as security_invoker;
