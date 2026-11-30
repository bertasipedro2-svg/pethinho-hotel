-- Regression contract: pet species must stay within the UI/database catalog.
select case when exists (
  select 1
  from information_schema.check_constraints cc
  join information_schema.table_constraints tc
    on tc.constraint_name = cc.constraint_name
   and tc.constraint_schema = cc.constraint_schema
  where tc.table_schema='public'
    and tc.table_name='pets'
    and tc.constraint_name='pets_species_catalog_chk'
    and cc.check_clause like '%dog%'
    and cc.check_clause like '%cat%'
    and cc.check_clause like '%other%'
) then 'pet_species_catalog_contract_passed'
else 'pet_species_catalog_contract_failed'
end as result;
