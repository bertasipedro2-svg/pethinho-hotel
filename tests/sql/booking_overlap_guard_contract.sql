-- PETHINHO HOTEL: contract for non-overlapping operational booking windows.
-- This contract is read-only and safe to run in CI or against homologation.

DO $$
DECLARE
  accommodation_guard text;
  pet_guard text;
  invalid_intervals integer;
  accommodation_overlaps integer;
  pet_overlaps integer;
BEGIN
  SELECT pg_get_constraintdef(oid)
    INTO accommodation_guard
  FROM pg_constraint
  WHERE conrelid='public.bookings'::regclass
    AND conname='bookings_active_accommodation_no_overlap';

  SELECT pg_get_constraintdef(oid)
    INTO pet_guard
  FROM pg_constraint
  WHERE conrelid='public.bookings'::regclass
    AND conname='bookings_no_overlapping_pet_stays';

  IF accommodation_guard IS NULL OR position('EXCLUDE USING gist' IN accommodation_guard)=0 THEN
    RAISE EXCEPTION 'accommodation overlap guard missing';
  END IF;
  IF pet_guard IS NULL OR position('EXCLUDE USING gist' IN pet_guard)=0 THEN
    RAISE EXCEPTION 'pet overlap guard missing';
  END IF;

  SELECT count(*)::int INTO invalid_intervals
  FROM public.bookings
  WHERE ends_at <= starts_at;

  SELECT count(*)::int INTO accommodation_overlaps
  FROM public.bookings a
  JOIN public.bookings b
    ON a.id < b.id
   AND a.accommodation_id IS NOT NULL
   AND a.accommodation_id = b.accommodation_id
   AND a.status IN ('pending','approved','awaiting_payment','confirmed','checked_in')
   AND b.status IN ('pending','approved','awaiting_payment','confirmed','checked_in')
   AND tstzrange(a.starts_at,a.ends_at,'[)') && tstzrange(b.starts_at,b.ends_at,'[)');

  SELECT count(*)::int INTO pet_overlaps
  FROM public.bookings a
  JOIN public.bookings b
    ON a.id < b.id
   AND a.pet_id = b.pet_id
   AND a.status IN ('approved','awaiting_payment','confirmed','checked_in')
   AND b.status IN ('approved','awaiting_payment','confirmed','checked_in')
   AND tstzrange(a.starts_at,a.ends_at,'[)') && tstzrange(b.starts_at,b.ends_at,'[)');

  IF invalid_intervals <> 0 OR accommodation_overlaps <> 0 OR pet_overlaps <> 0 THEN
    RAISE EXCEPTION 'overlap contract failed: intervals %, accommodation overlaps %, pet overlaps %',
      invalid_intervals, accommodation_overlaps, pet_overlaps;
  END IF;

  RAISE NOTICE 'booking_overlap_guard_contract_passed';
END $$;
