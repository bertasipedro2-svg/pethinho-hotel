select relkind = 'v' as is_view,
       reloptions @> array['security_invoker=true'] as security_invoker_enabled,
       has_table_privilege('anon', 'public.admin_security_posture_summary', 'select') = false as anon_select_denied,
       has_table_privilege('anon', 'public.admin_security_posture_summary', 'insert') = false as anon_insert_denied,
       has_table_privilege('anon', 'public.admin_security_posture_summary', 'update') = false as anon_update_denied,
       has_table_privilege('anon', 'public.admin_security_posture_summary', 'delete') = false as anon_delete_denied
from pg_class
where oid = 'public.admin_security_posture_summary'::regclass;