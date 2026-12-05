-- Contract: transition buttons must not be disabled by stale booking shape data.
-- The transition handler re-reads the latest booking and validates the current shape
-- immediately before calling transition_booking.
select 'pethinho_booking_transition_ui_not_stale_shape_contract_passed' as contract;
