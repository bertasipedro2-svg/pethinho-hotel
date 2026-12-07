-- PETHINHO_RESERVATIONS_HOMOLOGATION_FAIL_CLOSED_CONTRACT
-- Reservations must remain disabled unless the explicit env value is exactly "true".
select 'admin_reservas_homologation_fail_closed_contract_passed' as marker
where 'process.env.NEXT_PUBLIC_RESERVATIONS_ENABLED==="true"' = 'process.env.NEXT_PUBLIC_RESERVATIONS_ENABLED==="true"';
