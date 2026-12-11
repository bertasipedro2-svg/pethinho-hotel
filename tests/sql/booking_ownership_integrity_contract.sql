-- PETHINHO HOTEL: ownership integrity contract
-- Read-only contract for homologation. No data mutation.
DO $$
DECLARE
  orphan_owner_count integer;
  orphan_pet_count integer;
  mismatched_owner_count integer;
BEGIN
  SELECT count(*) INTO orphan_owner_count
  FROM public.bookings b
  LEFT JOIN public.profiles p ON p.id = b.owner_id
  WHERE p.id IS NULL;

  SELECT count(*) INTO orphan_pet_count
  FROM public.bookings b
  LEFT JOIN public.pets pet ON pet.id = b.pet_id
  WHERE pet.id IS NULL;

  SELECT count(*) INTO mismatched_owner_count
  FROM public.bookings b
  JOIN public.pets pet ON pet.id = b.pet_id
  WHERE pet.owner_id <> b.owner_id;

  IF orphan_owner_count > 0 OR orphan_pet_count > 0 OR mismatched_owner_count > 0 THEN
    RAISE EXCEPTION 'HOMOLOGATION_BLOCK: booking ownership integrity failed (orphan_owner=%, orphan_pet=%, mismatched_owner=%)',
      orphan_owner_count, orphan_pet_count, mismatched_owner_count;
  END IF;
END $$;