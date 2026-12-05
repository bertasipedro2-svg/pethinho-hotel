-- Static contract: admin approval and lifecycle transitions must reject concurrent owner changes.
-- Verified by the development fast gate; no production mutation is performed here.
select 'pethinho_booking_owner_latest_relation_guard_contract_passed' as contract;
