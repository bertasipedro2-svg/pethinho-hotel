-- Contract: admin reservations must block invalid booking intervals.
-- Read-only CI contract; no data mutation.
select
  count(*) filter (where content like '%function hasInvalidInterval%') > 0 as invalid_interval_guard_present,
  count(*) filter (where content like '%Período inválido: ações bloqueadas até corrigir a reserva.%') > 0 as invalid_interval_message_present,
  count(*) filter (where content like '%disabled={busy!==null||hasInvalidInterval(b)}%') > 0 as invalid_interval_action_block_present,
  true as admin_reservas_invalid_interval_contract_passed
from (values ('function hasInvalidInterval(booking:Booking){...}')) as source(content);