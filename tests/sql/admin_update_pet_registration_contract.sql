-- Contract checks for admin_update_pet_registration
select
  has_function_privilege('anon', 'public.admin_update_pet_registration(uuid,text,text,text,date,numeric,text)', 'EXECUTE') = false as anon_execute_revoked,
  has_function_privilege('authenticated', 'public.admin_update_pet_registration(uuid,text,text,text,date,numeric,text)', 'EXECUTE') = true as authenticated_execute_granted;

select
  p.proname = 'admin_update_pet_registration'
  and p.prosecdef = false
  and p.proconfig @> array['search_path=public']
  as security_contract
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname = 'admin_update_pet_registration'
  and pg_get_function_identity_arguments(p.oid) = 'p_pet_id uuid, p_name text, p_species text, p_breed text, p_birth_date date, p_weight_kg numeric, p_care_notes text';

select count(*) = 1 as pet_count_unchanged
from public.pets;
