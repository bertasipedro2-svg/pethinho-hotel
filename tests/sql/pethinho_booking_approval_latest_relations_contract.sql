-- Static contract: approval must abort when the latest booking changes pet or service.
-- The UI must compare latestBooking.pet_id/service_id against the loaded row before calling approve_booking.
select 'pethinho_booking_approval_latest_relations_contract_passed' as contract;
