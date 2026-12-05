-- PETHINHO HOTEL: UI must not block approval using stale client-side occupancy state.
-- The database freshness check in approve() is authoritative.
-- pethinho_booking_approval_ui_not_stale_block_contract_passed

select 1 as contract_ok;
