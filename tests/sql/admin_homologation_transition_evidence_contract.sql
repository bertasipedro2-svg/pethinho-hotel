select has_table_privilege('anon','public.admin_homologation_transition_evidence','select') = false as anon_select_revoked;
select has_table_privilege('authenticated','public.admin_homologation_transition_evidence','select') = true as authenticated_select_granted;
select relkind = 'v' from pg_class where oid = 'public.admin_homologation_transition_evidence'::regclass;
