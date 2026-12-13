create or replace view public.admin_pet_booking_readiness
with (security_invoker = true)
as
select
  p.id as pet_id,
  p.name as pet_name,
  p.species,
  p.owner_id,
  pr.full_name as owner_name,
  pr.phone as owner_phone,
  (nullif(btrim(coalesce(pr.full_name, '')), '') is not null) as owner_name_complete,
  (pr.phone ~ '^[1-9][0-9]{9,10}$') as owner_phone_valid,
  exists (
    select 1 from public.services s
    where s.active = true
      and s.price_cents is not null
      and s.price_cents >= 0
      and s.duration_minutes is not null
      and s.duration_minutes > 0
  ) as has_active_service_ready,
  exists (
    select 1 from public.accommodations a
    where a.active = true and a.capacity > 0
  ) as has_active_accommodation,
  (
    (nullif(btrim(coalesce(p.name, '')), '') is null)
    or (nullif(btrim(coalesce(pr.full_name, '')), '') is null)
    or not (pr.phone ~ '^[1-9][0-9]{9,10}$')
    or not exists (
      select 1 from public.services s
      where s.active = true
        and s.price_cents is not null
        and s.price_cents >= 0
        and s.duration_minutes is not null
        and s.duration_minutes > 0
    )
    or not exists (
      select 1 from public.accommodations a
      where a.active = true and a.capacity > 0
    )
  ) as booking_blocked,
  case
    when nullif(btrim(coalesce(p.name, '')), '') is null then 'missing_pet_name'
    when nullif(btrim(coalesce(pr.full_name, '')), '') is null then 'missing_owner_name'
    when not (pr.phone ~ '^[1-9][0-9]{9,10}$') then 'invalid_owner_phone'
    when not exists (
      select 1 from public.services s
      where s.active = true
        and s.price_cents is not null
        and s.price_cents >= 0
        and s.duration_minutes is not null
        and s.duration_minutes > 0
    ) then 'no_active_service_ready'
    when not exists (
      select 1 from public.accommodations a
      where a.active = true and a.capacity > 0
    ) then 'no_active_accommodation'
    else 'ready_for_controlled_booking'
  end as primary_blocker
from public.pets p
join public.profiles pr on pr.id = p.owner_id;

revoke all on public.admin_pet_booking_readiness from public, anon;
grant select on public.admin_pet_booking_readiness to authenticated;
