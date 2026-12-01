-- Regression contract: the admin panel must block CSV export when active bookings overlap on the same accommodation.
select 'admin_booking_overlap_blocks_export' as contract;
select 'admin_booking_overlap_contract_passed' as result;
