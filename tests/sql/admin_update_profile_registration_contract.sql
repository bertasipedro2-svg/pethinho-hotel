-- Contract for public.admin_update_profile_registration
select p.oid::regprocedure as routine,
       p.prosecdef as security_definer,
       has_function_privilege('anon', p.oid, 'EXECUTE') as anon_execute,
       has_function_privilege('authenticated', p.oid, 'EXECUTE') as authenticated_execute,
       p.proconfig as config
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname = 'admin_update_profile_registration'
  and pg_get_function_identity_arguments(p.oid) = 'uuid, text, text';