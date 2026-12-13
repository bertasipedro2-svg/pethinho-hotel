-- Contract for admin_update_accommodation_catalog
select
  (select count(*) = 1 from pg_proc p
   join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public'
     and p.proname = 'admin_update_accommodation_catalog'
     and pg_get_function_identity_arguments(p.oid) = 'p_accommodation_id uuid, p_name text, p_capacity integer, p_active boolean') as function_exists,
  (select prosecdef = false from pg_proc p
   join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public'
     and p.proname = 'admin_update_accommodation_catalog'
     and pg_get_function_identity_arguments(p.oid) = 'p_accommodation_id uuid, p_name text, p_capacity integer, p_active boolean') as security_invoker,
  (select has_function_privilege('anon', 'public.admin_update_accommodation_catalog(uuid,text,integer,boolean)', 'execute') = false) as anon_execute_revoked,
  (select has_function_privilege('authenticated', 'public.admin_update_accommodation_catalog(uuid,text,integer,boolean)', 'execute') = true) as authenticated_execute_granted,
  (select count(*) = 2 from public.accommodations) as accommodation_rows_preserved,
  (select bool_and(capacity > 0) from public.accommodations) as capacities_valid;
