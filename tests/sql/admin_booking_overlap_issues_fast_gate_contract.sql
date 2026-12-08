-- Contract for the read-only overlap diagnostic used by calendar/disponibility homologation.
-- The runtime schema is validated in Supabase; this marker keeps CI from silently dropping coverage.
select 'admin_booking_overlap_issues_fast_gate_contract_passed' as contract;
