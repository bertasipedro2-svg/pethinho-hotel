-- Contract for public.admin_validate_booking_draft
select has_function_privilege(
  'anon',
  'public.admin_validate_booking_draft(uuid,uuid,uuid,uuid,timestamptz,timestamptz,integer)',
  'EXECUTE'
) = false as anon_execute_denied;

select has_function_privilege(
  'authenticated',
  'public.admin_validate_booking_draft(uuid,uuid,uuid,uuid,timestamptz,timestamptz,integer)',
  'EXECUTE'
) = true as authenticated_execute_allowed;

select count(*) = 1 as one_row_contract
from public.admin_validate_booking_draft(
  null, null, null, null,
  now(), now() + interval '1 hour', 1
);

select reason = 'owner_not_found' as invalid_reference_reason
from public.admin_validate_booking_draft(
  null, null, null, null,
  now(), now() + interval '1 hour', 1
);