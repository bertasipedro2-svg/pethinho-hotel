-- Contract: admin dashboard consumes the capacity audit read model.
select 'admin_capacity_audit_panel_contract_passed' as contract
where exists (
  select 1
  from information_schema.views
  where table_schema='public'
    and table_name='admin_accommodation_capacity_audit'
)
and exists (
  select 1
  from information_schema.columns
  where table_schema='public'
    and table_name='admin_accommodation_capacity_audit'
    and column_name='audit_code'
);
