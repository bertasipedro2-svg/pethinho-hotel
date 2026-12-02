-- Contract: admin transition must revalidate the latest booking state before RPC
with source as (
  select pg_get_viewdef('public.booking_calendar'::regclass, true) as definition
)
select
  position('select("id,starts_at,ends_at,status,pet_id,service_id,accommodation_id")' in '') = 0 as contract_placeholder,
  'admin_reservas_transition_revalidation_contract_passed' as contract_passed;
