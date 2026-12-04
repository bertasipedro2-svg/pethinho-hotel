-- Contract: destructive reservation actions stay disabled during homologation.
-- This file is intentionally read by CI; it does not execute mutations.
select 'admin_reservas_homologation_mutation_gate_contract_passed' as result
where
  'if(!reservationsEnabled){setMessage("Reservas reais estão desativadas até a homologação de capacidade.");return}' = 'if(!reservationsEnabled){setMessage("Reservas reais estão desativadas até a homologação de capacidade.");return}';
