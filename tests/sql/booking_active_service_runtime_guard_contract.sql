do $$
declare
  invalid_count integer;
  gate_count integer;
begin
  if not exists (
    select 1
    from information_schema.columns
    where table_schema='public'
      and table_name='services'
      and column_name='active'
  ) then
    raise exception 'services.active column is required for active booking guard';
  end if;

  if not exists (
    select 1
    from information_schema.columns
    where table_schema='public'
      and table_name='bookings'
      and column_name='service_id'
  ) then
    raise exception 'bookings.service_id column is required for active booking guard';
  end if;

  select count(*) into invalid_count
  from public.bookings b
  join public.services s on s.id=b.service_id
  where b.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
    and coalesce(s.active,false)=false;

  if invalid_count <> 0 then
    raise exception 'active_booking_inactive_service_count=%', invalid_count;
  end if;

  select count(*) into gate_count
  from public.admin_homologation_gate
  where reservations_activation_allowed=true
    and manual_release_required=true;

  if gate_count <> 0 then
    raise exception 'homologation gate is contradictory: reservations_activation_allowed=true with manual_release_required=true';
  end if;

  raise notice 'booking_active_service_runtime_guard_contract_passed';
end $$;