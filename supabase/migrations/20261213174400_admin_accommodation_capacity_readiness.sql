create or replace view public.admin_accommodation_capacity_readiness
with (security_invoker = true)
as
select
  a.id as accommodation_id,
  a.name as accommodation_name,
  a.capacity,
  a.active,
  count(b.id) filter (
    where b.status in ('approved','awaiting_payment','confirmed','checked_in')
      and b.starts_at < now()
      and b.ends_at > now()
  )::integer as occupied_now,
  greatest(
    a.capacity - count(b.id) filter (
      where b.status in ('approved','awaiting_payment','confirmed','checked_in')
        and b.starts_at < now()
        and b.ends_at > now()
    ),
    0
  )::integer as available_now,
  (
    a.active = true
    and a.capacity > 0
    and count(b.id) filter (
      where b.status in ('approved','awaiting_payment','confirmed','checked_in')
        and b.starts_at < now()
        and b.ends_at > now()
    ) < a.capacity
  ) as can_accept_controlled_booking,
  case
    when a.active = false then 'inactive_accommodation'
    when a.capacity <= 0 then 'invalid_capacity'
    when count(b.id) filter (
      where b.status in ('approved','awaiting_payment','confirmed','checked_in')
        and b.starts_at < now()
        and b.ends_at > now()
    ) >= a.capacity then 'at_capacity_now'
    else 'ready_now'
  end as readiness_state
from public.accommodations a
left join public.bookings b
  on b.accommodation_id = a.id
group by a.id, a.name, a.capacity, a.active;

revoke all on public.admin_accommodation_capacity_readiness from public, anon;
grant select on public.admin_accommodation_capacity_readiness to authenticated;