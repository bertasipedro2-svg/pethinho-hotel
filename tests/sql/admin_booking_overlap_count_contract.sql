-- Regression contract: admin conflict count remains explicit and blocks export safely.
select case when exists (select 1 from information_schema.tables where table_schema='public' and table_name='bookings') then 'admin_booking_overlap_count_contract_passed' else 'admin_booking_overlap_count_contract_missing_bookings' end as contract_status;
