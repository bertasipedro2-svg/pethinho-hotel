select
  to_regclass('public.admin_booking_transition_queue') is not null as relation_present,
  exists (select 1 from pg_class c where c.oid='public.admin_booking_transition_queue'::regclass and c.relkind='v') as is_view,
  coalesce((select reloptions @> array['security_invoker=true'] from pg_class where oid='public.admin_booking_transition_queue'::regclass),false) as security_invoker,
  count(*) as queue_count,
  count(*) filter (where needs_review) as review_count,
  count(*) filter (where transition_stage='check_in_due') as check_in_due_count,
  count(*) filter (where transition_stage='check_out_due') as check_out_due_count
from public.admin_booking_transition_queue;