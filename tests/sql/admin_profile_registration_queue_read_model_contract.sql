-- Contract: admin_profile_registration_queue_read_model
-- Expected: authenticated can SELECT; anon/public cannot.
select has_table_privilege('anon','public.admin_profile_registration_queue','select') as anon_select;
select has_table_privilege('authenticated','public.admin_profile_registration_queue','select') as authenticated_select;
select count(*) as pending_profiles
from public.admin_profile_registration_queue
where registration_status <> 'ready';
