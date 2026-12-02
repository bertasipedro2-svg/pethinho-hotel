-- PETHINHO HOTEL: contrato de presença e integridade do módulo financeiro
with required_tables as (
  select to_regclass('public.finance_entries') as finance_entries,
         to_regclass('public.bookings') as bookings
),
checks as (
  select
    finance_entries is not null as finance_table_exists,
    bookings is not null as bookings_table_exists
  from required_tables
)
select *
from checks
where not (finance_table_exists and bookings_table_exists);

do $$
begin
  if to_regclass('public.finance_entries') is null then
    raise exception 'public.finance_entries must exist before enabling finance workflows';
  end if;
  if to_regclass('public.bookings') is null then
    raise exception 'public.bookings must exist before enabling booking workflows';
  end if;
end $$;


-- Verify validation constraints required before any finance workflow.
do $$
declare
  amount_check integer;
  kind_check integer;
  description_check integer;
begin
  select count(*) into amount_check
  from pg_constraint
  where conrelid = 'public.finance_entries'::regclass
    and pg_get_constraintdef(oid) like '%amount_cents >= 1%';
  select count(*) into kind_check
  from pg_constraint
  where conrelid = 'public.finance_entries'::regclass
    and pg_get_constraintdef(oid) like '%kind = ANY%';
  select count(*) into description_check
  from pg_constraint
  where conrelid = 'public.finance_entries'::regclass
    and pg_get_constraintdef(oid) like '%length(btrim(description)) >= 1%';
  if amount_check = 0 or kind_check = 0 or description_check = 0 then
    raise exception 'finance validation constraints missing';
  end if;
  raise notice 'finance_schema_contract_passed';
end $$;
