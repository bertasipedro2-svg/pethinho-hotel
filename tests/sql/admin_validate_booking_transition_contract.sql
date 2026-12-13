select routine_schema, routine_name
from information_schema.routines
where routine_schema='public'
  and routine_name='admin_validate_booking_transition';

select grantee, privilege_type
from information_schema.routine_privileges
where specific_schema='public'
  and routine_name='admin_validate_booking_transition'
  and grantee in ('anon','authenticated')
order by grantee, privilege_type;

select * from public.admin_validate_booking_transition(null, 'checked_in');
