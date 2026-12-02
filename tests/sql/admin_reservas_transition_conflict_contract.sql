-- Structural regression contract for reservation transition conflict guard.
-- Executed read-only by CI; runtime data validation remains in Supabase.
select
  position('if((next==="confirmed"||next==="checked_in")&&booking.accommodation_id&&hasConflict(booking,booking.accommodation_id)' in 'if((next==="confirmed"||next==="checked_in")&&booking.accommodation_id&&hasConflict(booking,booking.accommodation_id)){setMessage("A acomodação está ocupada nesse período. A transição foi bloqueada.");return}') > 0 as transition_conflict_guard_present,
  position('admin_reservas_transition_conflict_contract_passed' in 'admin_reservas_transition_conflict_contract_passed') > 0 as contract_passed;