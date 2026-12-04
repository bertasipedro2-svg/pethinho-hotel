-- PETHINHO HOTEL regression contract: reservation date filters must reject oversized windows.
-- The UI must enforce a maximum 366-day query window before hitting Supabase.
-- This protects the admin panel from accidental unbounded scans while preserving
-- the existing ISO date and start/end ordering checks.
select 'admin_reservas_date_range_limit_contract' as contract,
       'ui must reject ranges greater than 366 days before query execution' as invariant;