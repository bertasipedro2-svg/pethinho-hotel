-- PETHINHO HOTEL: operational booking references must be active
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger
    WHERE tgname = 'trg_bookings_operational_references_active'
  ) THEN
    RAISE EXCEPTION 'operational booking active-reference trigger is missing';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM pg_proc
    WHERE proname = 'enforce_booking_operational_references_active'
  ) THEN
    RAISE EXCEPTION 'operational booking active-reference function is missing';
  END IF;
  RAISE NOTICE 'pethinho_booking_operational_references_active_contract_passed';
END
$$;
