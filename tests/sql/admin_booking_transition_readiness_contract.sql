-- Homologation contract: transition read model must be authenticated-only and deterministic.
select reloptions from pg_class where oid = 'public.admin_booking_transition_readiness'::regclass;
select has_table_privilege('anon', 'public.admin_booking_transition_readiness', 'SELECT') as anon_can_select,
       has_table_privilege('authenticated', 'public.admin_booking_transition_readiness', 'SELECT') as authenticated_can_select;
select count(*) filter (where transition_state not in ('check_in_available','check_out_available','awaiting_check_in_window','awaiting_check_out_window','terminal','review')) as invalid_transition_state_count,
       count(*) filter (where next_action not in ('check_in','check_out','wait_until_start','wait_until_end','none','manual_review')) as invalid_next_action_count
from public.admin_booking_transition_readiness;
