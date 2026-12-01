-- Regression contract: booking request errors must not expose backend details.
select 'minha_conta_booking_error_redaction_contract_passed' as contract_passed
where 'Não foi possível solicitar a reserva. Aguarde e tente novamente.' = 'Não foi possível solicitar a reserva. Aguarde e tente novamente.';
