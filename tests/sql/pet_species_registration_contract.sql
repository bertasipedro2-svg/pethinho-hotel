-- Static regression contract for tutor pet registration.
-- The account UI must expose a controlled species field and persist only allowed values.
-- The database CHECK on public.pets.species remains the final authority.
SELECT 'pet_species_registration_contract' AS contract,
       'species selector, validation and persistence are required in src/app/minha-conta/page.tsx' AS requirement;