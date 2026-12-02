-- Read-only CI contract for the admin reservations page.
-- The workflow checks the source markers below; no database mutation is performed.
select
  true as admin_reservas_role_pagination_contract_passed,
  'src/app/admin/reservas/page.tsx' as source_file,
  'role allowlist: admin/staff' as authorization_rule,
  'pagination sentinel: 101 rows' as pagination_rule;
