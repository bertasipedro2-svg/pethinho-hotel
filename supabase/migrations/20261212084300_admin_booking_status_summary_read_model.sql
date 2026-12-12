create or replace view public.admin_booking_status_summary
with (security_invoker = true)
as
select
  b.status,
  count(*)::integer as booking_count,
  count(*) filter (where b.starts_at <= now() and b.ends_at > now())::integer as active_now_count,
  count(*) filter (where b.starts_at > now())::integer as upcoming_count,
  count(*) filter (where b.ends_at <= now())::integer as past_count,
  min(b.starts_at) filter (where b.starts_at > now()) as next_upcoming_start,
  max(b.ends_at) filter (where b.ends_at <= now()) as latest_completed_end
from public.bookings b
group by b.status;

revoke all on public.admin_booking_status_summary from anon;
grant select on public.admin_booking_status_summary to authenticated;
