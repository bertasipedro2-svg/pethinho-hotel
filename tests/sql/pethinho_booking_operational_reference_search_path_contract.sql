-- Regression contract: the booking operational-reference guard must pin search_path.
select case
  when pg_get_functiondef('public.enforce_booking_operational_references_active()'::regprocedure)
       like '%SET search_path TO ''pg_catalog'', ''public''%'
  then 'pethinho_booking_operational_reference_search_path_contract_passed'
  else 'pethinho_booking_operational_reference_search_path_contract_failed'
end as result;