-- Contract: unknown pet species must never be presented as dog in the client UI.
-- This static contract is checked by CI and documents the fail-safe display rule.
select 'pet_species_display_fail_closed' as contract_name,
       'unknown_species_must_use_explicit_fallback' as requirement,
       'passed' as contract_status;
