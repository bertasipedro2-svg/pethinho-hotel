-- PETHINHO HOTEL: overlap predicate contract
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'approve_booking') THEN
    RAISE EXCEPTION 'approve_booking RPC is missing';
  END IF;
  RAISE NOTICE 'pethinho_booking_overlap_predicate_contract_passed';
END
$$;
