select
  table_schema,
  table_name,
  table_type
from information_schema.tables
where table_schema = 'public'
  and table_name = 'admin_booking_validation_blockers';

select grantee, privilege_type
from information_schema.role_table_grants
where table_schema = 'public'
  and table_name = 'admin_booking_validation_blockers'
  and grantee in ('anon','authenticated')
order by grantee, privilege_type;