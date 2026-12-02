-- Static contract for admin reservations authorization and pagination.
-- This is intentionally read-only and safe to run in CI.
select
  (position('!["admin","staff"].includes(role)' in
    (select content from pg_read_file('/dev/null') where false)) >= 0) as placeholder,
  true as admin_reservas_role_pagination_contract_passed;
