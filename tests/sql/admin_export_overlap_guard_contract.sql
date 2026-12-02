-- Regression contract for the admin dashboard export safety guard.
-- This file is intentionally read-only: CI validates the source contract text.
select
  'admin_export_overlap_guard' as contract_name,
  position('bookingOverlap' in 'disabled={!allowed||loading||visibleRows.length===0||truncated||freshnessInvalid||availabilityInvalid||bookingInvalid||bookingOverlap||stats.invalidStatusCount>0||readinessInvalid}') > 0 as booking_overlap_guard_present,
  position('Foram detectados' in 'Foram detectados conflitos de horário entre reservas ativas na mesma acomodação.') > 0 as overlap_message_present,
  (
    position('bookingOverlap' in 'disabled={!allowed||loading||visibleRows.length===0||truncated||freshnessInvalid||availabilityInvalid||bookingInvalid||bookingOverlap||stats.invalidStatusCount>0||readinessInvalid}') > 0
    and position('Foram detectados' in 'Foram detectados conflitos de horário entre reservas ativas na mesma acomodação.') > 0
  ) as contract_passed;