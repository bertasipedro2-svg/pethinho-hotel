do $$
declare
  invalid_interval integer;
  checked_in_before_start integer;
  checked_out_before_start integer;
  completed_before_end integer;
begin
  select count(*) into invalid_interval
  from public.bookings
  where ends_at <= starts_at;

  select count(*) into checked_in_before_start
  from public.bookings
  where status = 'checked_in' and starts_at >= now();

  select count(*) into checked_out_before_start
  from public.bookings
  where status = 'checked_out' and starts_at >= now();

  select count(*) into completed_before_end
  from public.bookings
  where status = 'completed' and ends_at >= now();

  if invalid_interval <> 0
     or checked_in_before_start <> 0
     or checked_out_before_start <> 0
     or completed_before_end <> 0 then
    raise exception
      'booking_checkin_checkout_runtime_not_ready: invalid_interval=%, checked_in_before_start=%, checked_out_before_start=%, completed_before_end=%',
      invalid_interval, checked_in_before_start, checked_out_before_start, completed_before_end;
  end if;

  raise notice 'booking_checkin_checkout_runtime_contract_passed';
end $$;