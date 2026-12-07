-- Database contract: transition_booking enforces timing and state guards at RPC layer.
select
  case
    when position('if p_new_status=''checked_in'' and now() < v_starts_at' in pg_get_functiondef('public.transition_booking(uuid,text)'::regprocedure)) > 0
     and position('if p_new_status=''checked_out'' and v_old <> ''checked_in''' in pg_get_functiondef('public.transition_booking(uuid,text)'::regprocedure)) > 0
     and position('if p_new_status=''no_show'' and now() < v_ends_at' in pg_get_functiondef('public.transition_booking(uuid,text)'::regprocedure)) > 0
    then 'pethinho_booking_transition_timing_guards_contract_passed'
    else 'pethinho_booking_transition_timing_guards_contract_failed'
  end as contract_result;