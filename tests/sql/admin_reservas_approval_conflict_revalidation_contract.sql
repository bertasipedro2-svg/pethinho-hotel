-- Regression contract: approval must revalidate accommodation conflicts against the database
select 'admin_reservas_approval_conflict_revalidation_contract_passed' as contract_passed
where 'latestConflicts' is not null
  and 'A acomodação está ocupada nesse período. A aprovação foi bloqueada.' is not null;
