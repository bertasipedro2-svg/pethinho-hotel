-- PETHINHO HOTEL: booking write-path diagnostic contract
-- Read-only diagnostic. It never creates or alters reservations.
-- It distinguishes a safe deny-by-default state from an unsafe anon write path.

DO $$
DECLARE
  has_rls boolean;
  authenticated_insert_count integer;
  authenticated_update_count integer;
  anon_write_count integer;
BEGIN
  SELECT c.relrowsecurity
    INTO has_rls
  FROM pg_class c
  JOIN pg_namespace n ON n.oid = c.relnamespace
  WHERE n.nspname = 'public'
    AND c.relname = 'bookings';

  IF coalesce(has_rls, false) = false THEN
    RAISE EXCEPTION 'SECURITY_BLOCK: public.bookings must keep RLS enabled';
  END IF;

  SELECT count(*) INTO authenticated_insert_count
  FROM pg_policies
  WHERE schemaname='public' AND tablename='bookings'
    AND cmd='INSERT' AND roles @> ARRAY['authenticated']::name[];

  SELECT count(*) INTO authenticated_update_count
  FROM pg_policies
  WHERE schemaname='public' AND tablename='bookings'
    AND cmd='UPDATE' AND roles @> ARRAY['authenticated']::name[];

  SELECT count(*) INTO anon_write_count
  FROM pg_policies
  WHERE schemaname='public' AND tablename='bookings'
    AND cmd IN ('INSERT','UPDATE','DELETE')
    AND roles @> ARRAY['anon']::name[];

  IF anon_write_count > 0 THEN
    RAISE EXCEPTION 'SECURITY_BLOCK: anon write policy detected on public.bookings';
  END IF;

  IF authenticated_insert_count = 0 OR authenticated_update_count = 0 THEN
    RAISE EXCEPTION 'HOMOLOGATION_BLOCK: safe deny-by-default; authenticated INSERT=% UPDATE=%',
      authenticated_insert_count, authenticated_update_count;
  END IF;
END $$;
