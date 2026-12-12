create or replace view public.admin_booking_transition_queue
with (security_invoker = true)
as
select
  b.id as booking_id,
  b.status,
  b.starts_at,
  b.ends_at,
  p.full_name as owner_name,
  p.phone as owner_phone,
  pet.name as pet_name,
  pet.species,
  s.name as service_name,
  s.active as service_active,
  s.duration_minutes as service_duration_minutes,
  a.name as accommodation_name,
  a.capacity as accommodation_capacity,
  case
    when b.status in ('approved','confirmed','awaiting_payment','pending')
      and b.starts_at > now() then 'check_in_pending'
    when b.status in ('approved','confirmed','awaiting_payment')
      and b.starts_at <= now()
      and b.ends_at > now() then 'check_in_due'
    when b.status = 'checked_in'
      and b.ends_at > now() then 'checked_out_pending'
    when b.status = 'checked_in'
      and b.ends_at <= now() then 'check_out_due'
    else 'not_operational'
  end as transition_stage,
  (
    b.owner_id is null
    or b.pet_id is null
    or b.service_id is null
    or b.starts_at is null
    or b.ends_at is null
    or b.ends_at <= b.starts_at
    or not coalesce(s.active,false)
    or coalesce(s.duration_minutes,0) <= 0
    or (b.accommodation_id is null and b.status in ('approved','confirmed','checked_in'))
  ) as needs_review
from public.bookings b
left join public.profiles p on p.id = b.owner_id
left join public.pets pet on pet.id = b.pet_id
left join public.services s on s.id = b.service_id
left join public.accommodations a on a.id = b.accommodation_id
where b.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
order by b.starts_at, b.ends_at, b.created_at;

revoke all on public.admin_booking_transition_queue from anon;
grant select on public.admin_booking_transition_queue to authenticated;