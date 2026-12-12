create or replace view public.admin_pet_registration_review_queue
with (security_invoker = true)
as
select
  p.id as owner_id,
  nullif(btrim(coalesce(p.full_name,'')),'') as owner_name,
  nullif(btrim(coalesce(p.phone,'')),'') as owner_phone,
  pet.id as pet_id,
  nullif(btrim(coalesce(pet.name,'')),'') as pet_name,
  pet.species,
  pet.breed,
  pet.birth_date,
  pet.weight_kg,
  (
    nullif(btrim(coalesce(p.full_name,'')),'') is null
    or nullif(btrim(coalesce(p.phone,'')),'') is null
    or pet.id is null
    or nullif(btrim(coalesce(pet.name,'')),'') is null
    or pet.species is null
  ) as needs_review,
  array_remove(array[
    case when nullif(btrim(coalesce(p.full_name,'')),'') is null then 'owner_name_missing' end,
    case when nullif(btrim(coalesce(p.phone,'')),'') is null then 'owner_phone_missing' end,
    case when pet.id is null then 'pet_missing' end,
    case when pet.id is not null and nullif(btrim(coalesce(pet.name,'')),'') is null then 'pet_name_missing' end,
    case when pet.id is not null and pet.species is null then 'pet_species_missing' end
  ], null) as issue_codes
from public.profiles p
left join public.pets pet on pet.owner_id = p.id;

revoke all on public.admin_pet_registration_review_queue from anon;
grant select on public.admin_pet_registration_review_queue to authenticated;