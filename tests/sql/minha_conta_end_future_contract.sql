-- Read-only regression contract for future booking intervals.
select 'request_booking_present' as check_name
where exists (select 1 from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and p.proname='request_booking')
union all
select 'valid_interval_constraint_present'
where exists (select 1 from pg_constraint where conname='bookings_valid_interval_chk')
union all
select 'contract_passed'
where exists (select 1 from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and p.proname='request_booking')
and exists (select 1 from pg_constraint where conname='bookings_valid_interval_chk');