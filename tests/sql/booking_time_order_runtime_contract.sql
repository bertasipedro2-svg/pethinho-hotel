-- Verifica que a proteção de intervalo de reservas existe no banco e que o estado atual não contém períodos inválidos.
do $$
declare
  constraint_exists boolean;
  invalid_intervals bigint;
begin
  select exists(
    select 1
    from pg_constraint
    where conrelid='public.bookings'::regclass
      and conname='bookings_time_order_check'
      and pg_get_constraintdef(oid) like '%ends_at > starts_at%'
  ) into constraint_exists;

  if not constraint_exists then
    raise exception 'booking_time_order_runtime_contract_failed: missing bookings_time_order_check';
  end if;

  select count(*) into invalid_intervals
  from public.bookings
  where ends_at <= starts_at;

  if invalid_intervals <> 0 then
    raise exception 'booking_time_order_runtime_contract_failed: invalid_intervals=%', invalid_intervals;
  end if;

  raise notice 'booking_time_order_runtime_contract_passed';
end $$;
