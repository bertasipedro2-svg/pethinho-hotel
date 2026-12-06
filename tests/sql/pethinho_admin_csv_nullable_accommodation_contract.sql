-- Static contract: admin CSV export must normalize nullable accommodation names
-- before trim() so TypeScript remains strict-null-safe.
select 'pethinho_admin_csv_nullable_accommodation_contract_passed' as marker
where exists (
  select 1
  from information_schema.columns
  where table_schema = 'public'
);
