create or replace view public.admin_registration_completeness
with (security_invoker = true)
as
select
  p.id as owner_id,
  p.full_name,
  p.phone,
  count(pt.id)::int as pet_count,
  count(pt.id) filter (where nullif(btrim(pt.name), '') is null)::int as pets_missing_name,
  count(pt.id) filter (where pt.species is null)::int as pets_missing_species,
  (
    nullif(btrim(p.full_name), '') is null
    or nullif(btrim(coalesce(p.phone, '')), '') is null
    or count(pt.id) = 0
    or count(pt.id) filter (where nullif(btrim(pt.name), '') is null) > 0
    or count(pt.id) filter (where pt.species is null) > 0
  ) as needs_review
from public.profiles p
left join public.pets pt on pt.owner_id = p.id
group by p.id, p.full_name, p.phone;

revoke all on public.admin_registration_completeness from anon;
grant select on public.admin_registration_completeness to authenticated;