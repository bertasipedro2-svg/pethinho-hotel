-- PETHINHO HOTEL: contrato de integridade do calendário administrativo
with required_columns as (
  select count(*)::int as n
  from information_schema.columns
  where table_schema='public'
    and table_name='booking_calendar'
    and column_name in ('booking_id','starts_at','ends_at','status','pet_name','accommodation_name')
), invalid_intervals as (
  select count(*)::int as n
  from public.booking_calendar
  where starts_at is null or ends_at is null or ends_at <= starts_at
), missing_identity as (
  select count(*)::int as n
  from public.booking_calendar
  where booking_id is null
     or pet_name is null or length(btrim(pet_name)) = 0
), contract as (
  select
    (select n from required_columns) = 6 as required_schema_present,
    (select n from invalid_intervals) = 0 as invalid_booking_intervals,
    (select n from missing_identity) = 0 as missing_booking_identity
)
select *,
       (required_schema_present and invalid_booking_intervals and missing_booking_identity)
       as booking_calendar_contract_passed
from contract;
