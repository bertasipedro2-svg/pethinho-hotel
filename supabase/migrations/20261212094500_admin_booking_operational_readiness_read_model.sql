create or replace view public.admin_booking_operational_readiness
with (security_invoker = true)
as
select
  b.id as booking_id,
  b.status,
  b.starts_at,
  b.ends_at,
  b.owner_id,
  p.full_name as owner_name,
  p.phone as owner_phone,
  b.pet_id,
  pet.name as pet_name,
  pet.species as pet_species,
  b.service_id,
  s.name as service_name,
  s.duration_minutes as service_duration_minutes,
  b.accommodation_id,
  a.name as accommodation_name,
  a.capacity as accommodation_capacity,
  case
    when b.status in ('cancelled','no_show','completed') then 'terminal'
    when b.starts_at > now() then 'upcoming'
    when b.ends_at <= now() then 'check_out_due'
    else 'in_stay'
  end as lifecycle_phase,
  (nullif(trim(coalesce(p.full_name,'')), '') is null) as owner_missing_name,
  (nullif(trim(coalesce(p.phone,'')), '') is null) as owner_missing_phone,
  (nullif(trim(coalesce(pet.name,'')), '') is null) as pet_missing_name,
  (nullif(trim(coalesce(pet.species,'')), '') is null) as pet_missing_species,
  (s.id is null or coalesce(s.active,false) = false) as service_unavailable,
  (s.id is null or coalesce(s.duration_minutes,0) < 1) as service_duration_invalid,
  (b.accommodation_id is null or a.id is null or coalesce(a.active,false) = false) as accommodation_unavailable,
  case
    when nullif(trim(coalesce(p.full_name,'')), '') is null
      or nullif(trim(coalesce(p.phone,'')), '') is null
      or nullif(trim(coalesce(pet.name,'')), '') is null
      or nullif(trim(coalesce(pet.species,'')), '') is null
      or s.id is null
      or coalesce(s.active,false) = false
      or coalesce(s.duration_minutes,0) < 1
      or b.accommodation_id is null
      or a.id is null
      or coalesce(a.active,false) = false
    then true else false
  end as needs_review
from public.bookings b
left join public.profiles p on p.id = b.owner_id
left join public.pets pet on pet.id = b.pet_id
left join public.services s on s.id = b.service_id
left join public.accommodations a on a.id = b.accommodation_id;

revoke all on table public.admin_booking_operational_readiness from anon;
grant select on table public.admin_booking_operational_readiness to authenticated;
