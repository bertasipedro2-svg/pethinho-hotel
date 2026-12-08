create or replace view public.admin_accommodation_capacity_audit
with (security_invoker = true)
as
select
  a.id as accommodation_id,
  a.name as accommodation_name,
  a.capacity,
  count(b.id)::integer as occupied_now,
  greatest(a.capacity - count(b.id)::integer, 0) as available_now,
  case
    when count(b.id) > a.capacity then 'over_capacity'
    when a.active = false then 'inactive_accommodation'
    else 'ok'
  end as audit_code
from public.accommodations a
left join public.bookings b
  on b.accommodation_id = a.id
 and b.status in ('approved','awaiting_payment','confirmed','checked_in')
 and b.starts_at < now()
 and b.ends_at > now()
group by a.id, a.name, a.capacity, a.active
order by a.name;
