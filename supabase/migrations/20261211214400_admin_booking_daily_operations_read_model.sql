create or replace view public.admin_booking_daily_operations
with (security_invoker = true)
as
select
  b.id as booking_id,
  b.starts_at::date as operation_date,
  b.starts_at,
  b.ends_at,
  b.status,
  p.name as pet_name,
  s.name as service_name,
  a.name as accommodation_name,
  case
    when b.status in ('pending','approved','awaiting_payment','confirmed')
      and b.starts_at > now()
      then 'upcoming'
    when b.status = 'confirmed'
      and b.starts_at <= now()
      and b.ends_at > now()
      then 'check_in_due'
    when b.status = 'checked_in'
      and b.ends_at > now()
      then 'in_stay'
    when b.status = 'checked_in'
      and b.ends_at <= now()
      then 'check_out_due'
    when b.status = 'checked_out'
      then 'completed_today'
    else 'review'
  end as action_code,
  greatest(0, floor(extract(epoch from (b.starts_at - now())) / 60))::integer as minutes_until_start,
  greatest(0, floor(extract(epoch from (b.ends_at - now())) / 60))::integer as minutes_until_end
from public.bookings b
join public.pets p on p.id = b.pet_id
join public.services s on s.id = b.service_id
left join public.accommodations a on a.id = b.accommodation_id
where b.starts_at >= now() - interval '1 day'
  and b.starts_at < now() + interval '30 days'
order by b.starts_at asc;

grant select on public.admin_booking_daily_operations to authenticated;
revoke all on public.admin_booking_daily_operations from anon;