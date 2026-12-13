-- Read-model contract for admin_homologation_checklist
select
  (select count(*) = 1 from information_schema.views
   where table_schema = 'public' and table_name = 'admin_homologation_checklist') as view_exists,
  (select has_table_privilege('anon', 'public.admin_homologation_checklist', 'select') = false) as anon_select_revoked,
  (select has_table_privilege('authenticated', 'public.admin_homologation_checklist', 'select') = true) as authenticated_select_granted,
  (select count(*) = 1 from public.admin_homologation_checklist) as singleton_row,
  (select release_blocked = true from public.admin_homologation_checklist
   where next_safe_action = 'activate_valid_service'
     and services_not_ready >= 1) as current_gate_matches_state;
