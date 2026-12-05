-- PETHINHO HOTEL: booking owner/pet relationship integrity contract
-- Read-only contract: every booking must point to a pet owned by the same owner.
-- pethinho_booking_owner_pet_integrity_contract_passed
SELECT COUNT(*) AS invalid_booking_owner_pet_links
FROM public.bookings b
LEFT JOIN public.pets p
  ON p.id = b.pet_id
 AND p.owner_id = b.owner_id
WHERE p.id IS NULL;