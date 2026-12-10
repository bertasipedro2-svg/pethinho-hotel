-- Prevent manual-release drift from ever exposing reservations while the gate still requires approval.
DO $$
DECLARE
  unsafe_gate_count integer;
  current_issue_count integer;
BEGIN
  SELECT count(*)
    INTO unsafe_gate_count
    FROM public.admin_homologation_gate
   WHERE reservations_activation_allowed
     AND manual_release_required;

  IF unsafe_gate_count > 0 THEN
    RAISE EXCEPTION 'unsafe manual release gate detected: % row(s)', unsafe_gate_count;
  END IF;

  SELECT count(*)
    INTO current_issue_count
    FROM public.admin_booking_integrity_issues
   WHERE status NOT IN ('completed','cancelled','rejected');

  IF current_issue_count > 0 THEN
    RAISE EXCEPTION 'current booking integrity issues remain: %', current_issue_count;
  END IF;

  RAISE NOTICE 'admin_homologation_manual_release_consistency_contract_passed';
END $$;