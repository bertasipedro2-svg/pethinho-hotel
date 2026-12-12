create or replace view public.admin_service_duration_correction_queue
with (security_invoker = true)
as
select
  s.id as service_id,
  s.name,
  s.active,
  s.duration_minutes,
  s.price_cents,
  case
    when s.duration_minutes is null then 'missing_duration'
    when s.duration_minutes <= 0 then 'invalid_duration'
    when s.active then 'ok'
    else 'inactive'
  end as readiness_state,
  case
    when s.duration_minutes is null or s.duration_minutes <= 0 then 'block_activation'
    when s.active then 'ready'
    else 'inactive_service'
  end as operational_action,
  (s.duration_minutes is null or s.duration_minutes <= 0) as blocks_activation
from public.services s
where s.duration_minutes is null
   or s.duration_minutes <= 0
   or s.active = false
order by
  blocks_activation desc,
  s.active desc,
  s.name asc;

revoke all on public.admin_service_duration_correction_queue from anon;
grant select on public.admin_service_duration_correction_queue to authenticated;