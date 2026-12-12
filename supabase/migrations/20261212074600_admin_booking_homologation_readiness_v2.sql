create or replace view public.admin_booking_homologation_readiness_v2
with (security_invoker = true)
as
select
  b.id as booking_id,
  b.status,
  b.starts_at,
  b.ends_at,
  b.accommodation_id,
  (b.ends_at > b.starts_at) as valid_interval,
  (s.id is not null and s.active and coalesce(s.duration_minutes, 0) > 0) as valid_service,
  (a.id is not null and a.active and a.capacity > 0) as valid_accommodation,
  (p.id is not null and p.owner_id = b.owner_id) as valid_pet_owner_link,
  not exists (
    select 1 from public.bookings other
    where other.id <> b.id
      and other.accommodation_id is not distinct from b.accommodation_id
      and other.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
      and b.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
      and tstzrange(other.starts_at, other.ends_at, '[)') && tstzrange(b.starts_at, b.ends_at, '[)')
  ) as no_overlap,
  (
    b.ends_at > b.starts_at
    and s.id is not null and s.active and coalesce(s.duration_minutes, 0) > 0
    and a.id is not null and a.active and a.capacity > 0
    and p.id is not null and p.owner_id = b.owner_id
    and not exists (
      select 1 from public.bookings other
      where other.id <> b.id
        and other.accommodation_id is not distinct from b.accommodation_id
        and other.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
        and b.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
        and tstzrange(other.starts_at, other.ends_at, '[)') && tstzrange(b.starts_at, b.ends_at, '[)')
    )
  ) as ready_for_homologation
from public.bookings b
left join public.services s on s.id = b.service_id
left join public.accommodations a on a.id = b.accommodation_id
left join public.pets p on p.id = b.pet_id;

revoke all on public.admin_booking_homologation_readiness_v2 from anon;
grant select on public.admin_booking_homologation_readiness_v2 to authenticated;