-- PETHINHO HOTEL — RLS contract for customer-owned registration data
with
  profile_read_policy as (
    select count(*) = 1 as ok
    from pg_policies
    where schemaname='public' and tablename='profiles'
      and policyname='profiles_read'
      and roles='{authenticated}'
      and cmd='SELECT'
      and qual like '%id = %auth.uid%'
  ),
  profile_write_policy as (
    select count(*) = 2 as ok
    from pg_policies
    where schemaname='public' and tablename='profiles'
      and policyname in ('profiles_insert','profiles_update')
      and roles='{authenticated}'
      and cmd in ('INSERT','UPDATE')
  ),
  pet_owner_policies as (
    select count(*) = 4 as ok
    from pg_policies
    where schemaname='public' and tablename='pets'
      and policyname in ('pets_read','pets_insert','pets_update','pets_delete')
      and roles='{authenticated}'
  ),
  application_policies as (
    select count(*) = 3 as ok
    from pg_policies
    where schemaname='public' and tablename='hotel_applications'
      and policyname in ('hotel_applications_create','hotel_applications_read','hotel_applications_review')
      and roles='{authenticated}'
  ),
  rls_enabled as (
    select count(*) = 3 as ok
    from pg_class c
    join pg_namespace n on n.oid=c.relnamespace
    where n.nspname='public'
      and c.relname in ('profiles','pets','hotel_applications')
      and c.relrowsecurity
  )
select
  profile_read_policy.ok as profile_read_policy_present,
  profile_write_policy.ok as profile_write_policies_present,
  pet_owner_policies.ok as pet_owner_policies_present,
  application_policies.ok as application_policies_present,
  rls_enabled.ok as rls_enabled,
  (
    profile_read_policy.ok
    and profile_write_policy.ok
    and pet_owner_policies.ok
    and application_policies.ok
    and rls_enabled.ok
  ) as profile_pet_application_rls_contract_passed
from profile_read_policy, profile_write_policy, pet_owner_policies,
     application_policies, rls_enabled;
