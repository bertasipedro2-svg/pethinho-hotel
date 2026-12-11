-- PETHINHO HOTEL: booking write-policy readiness contract
-- Read-only contract. It intentionally fails closed while bookings has no
-- authenticated INSERT/UPDATE policy. Do not treat the database as ready for
-- real reservations until the write path is explicitly approved and tested.

DO $$
DECLARE
  insert_policy_count integer;
  update_policy_count integer;
  anon_write_policy_count integer;
BEGIN
  SELECT count(*) INTO insert_policy_count
  FROM pg_policies
  WHERE schemaname='public'
    AND tablename='bookings'
    AND cmd='INSERT'
    AND roles @> ARRAY['authenticated']::name[];

  SELECT count(*) INTO update_policy_count
  FROM pg_policies
  WHERE schemaname='public'
    AND tablename='bookings'
    AND cmd='UPDATE'
    AND roles @> ARRAY['authenticated']::name[];

  SELECT count(*) INTO anon_write_policy_count
  FROM pg_policies
  WHERE schemaname='public'
    AND tablename='bookings'
    AND cmd IN ('INSERT','UPDATE','DELETE')
    AND roles @> ARRAY['anon']::name[];

  IF anon_write_policy_count > 0 THEN
    RAISE EXCEPTION 'SECURITY_BLOCK: public anon write policy exists on public.bookings';
  END IF;

  IF insert_policy_count = 0 OR update_policy_count = 0 THEN
    RAISE EXCEPTION 'HOMOLOGATION_BLOCK: bookings write path is not explicitly authorized; authenticated INSERT policies=% UPDATE policies=%',
      insert_policy_count, update_policy_count;
  END IF;
END $$;
