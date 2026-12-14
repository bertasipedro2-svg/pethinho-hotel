
create or replace view public.admin_booking_data_quality
with (security_invoker = true)
as
select
  b.id as booking_id,
  b.owner_id,
  b.pet_id,
  b.service_id,
  b.accommodation_id,
  b.starts_at,
  b.ends_at,
  b.status,
  (b.starts_at is not null and b.ends_at is not null and b.ends_at > b.starts_at) as valid_interval,
  (p.id is not null and p.owner_id = b.owner_id) as owner_pet_match,
  (s.id is not null and s.active = true and coalesce(s.price_cents,0) >= 0 and coalesce(s.duration_minutes,0) > 0) as service_ready,
  (a.id is not null and a.active = true and coalesce(a.capacity,0) > 0) as accommodation_ready,
  case
    when b.starts_at is null or b.ends_at is null or b.ends_at <= b.starts_at then 'invalid_interval'
    when p.id is null or p.owner_id <> b.owner_id then 'owner_pet_mismatch'
    when s.id is null or not s.active or coalesce(s.duration_minutes,0) <= 0 or coalesce(s.price_cents,0) < 0 then 'service_not_ready'
    when a.id is null or not a.active or coalesce(a.capacity,0) <= 0 then 'accommodation_not_ready'
    else 'ready_for_homologation_review'
  end as quality_status,
  (
    b.starts_at is not null and b.ends_at is not null and b.ends_at > b.starts_at
    and p.id is not null and p.owner_id = b.owner_id
    and s.id is not null and s.active = true and coalesce(s.price_cents,0) >= 0 and coalesce(s.duration_minutes,0) > 0
    and a.id is not null and a.active = true and coalesce(a.capacity,0) > 0
  ) as can_enter_homologation_review
from public.bookings b
left join public.pets p on p.id = b.pet_id
left join public.services s on s.id = b.service_id
left join public.accommodations a on a.id = b.accommodation_id;

revoke all on table public.admin_booking_data_quality from anon, public;
grant select on table public.admin_booking_data_quality to authenticated;
