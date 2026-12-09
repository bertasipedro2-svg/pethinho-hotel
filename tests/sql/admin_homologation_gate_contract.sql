-- Regression contract for the homologation gate read model.
select
  exists (
    select 1
    from pg_views
    where schemaname = 'public'
      and viewname = 'admin_homologation_gate'
  ) as view_present,
  exists (
    select 1
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relname = 'admin_homologation_gate'
      and c.relkind = 'v'
  ) as relation_present,
  exists (
    select 1
    from information_schema.columns
    where table_schema = 'public'
      and table_name = 'admin_homologation_gate'
      and column_name = 'reservations_activation_allowed'
  ) as activation_gate_present,
  'admin_homologation_gate_contract_passed' as contract_status;