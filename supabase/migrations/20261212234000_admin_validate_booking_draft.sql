create or replace function public.admin_validate_booking_draft(
  p_owner_id uuid,
  p_pet_id uuid,
  p_service_id uuid,
  p_accommodation_id uuid,
  p_starts_at timestamptz,
  p_ends_at timestamptz,
  p_units integer default 1
)
returns table(
  valid boolean,
  reason text,
  owner_exists boolean,
  pet_belongs_to_owner boolean,
  service_available boolean,
  accommodation_available boolean,
  interval_valid boolean,
  capacity_available boolean,
  occupied_units integer,
  available_units integer
)
language plpgsql
security invoker
set search_path = public, extensions
as $$
declare
  v_capacity integer;
  v_occupied integer := 0;
  v_owner_exists boolean := false;
  v_pet_belongs boolean := false;
  v_service_available boolean := false;
  v_accommodation_available boolean := false;
  v_interval_valid boolean := false;
  v_capacity_available boolean := false;
begin
  v_owner_exists := exists (select 1 from public.profiles where id = p_owner_id);
  v_pet_belongs := exists (select 1 from public.pets where id = p_pet_id and owner_id = p_owner_id);
  v_service_available := exists (
    select 1 from public.services s
    where s.id = p_service_id
      and s.active = true
      and s.duration_minutes is not null
      and s.duration_minutes > 0
  );

  select a.capacity, true into v_capacity, v_accommodation_available
  from public.accommodations a
  where a.id = p_accommodation_id
    and a.active = true
    and a.capacity > 0;

  v_interval_valid := p_starts_at is not null
    and p_ends_at is not null
    and p_ends_at > p_starts_at
    and p_units > 0;

  if v_accommodation_available and v_interval_valid then
    select coalesce(sum(b.units), 0) into v_occupied
    from public.bookings b
    where b.accommodation_id = p_accommodation_id
      and b.status in ('approved','awaiting_payment','confirmed','checked_in')
      and b.starts_at < p_ends_at
      and b.ends_at > p_starts_at;
  end if;

  v_capacity_available := v_accommodation_available
    and v_interval_valid
    and v_capacity is not null
    and (v_occupied + greatest(coalesce(p_units,0),0) <= v_capacity);

  valid := v_owner_exists and v_pet_belongs and v_service_available
    and v_accommodation_available and v_interval_valid and v_capacity_available;

  reason := case
    when not v_owner_exists then 'owner_not_found'
    when not v_pet_belongs then 'pet_owner_mismatch'
    when not v_service_available then 'service_unavailable'
    when not v_accommodation_available then 'accommodation_unavailable'
    when not v_interval_valid then 'invalid_interval_or_units'
    when not v_capacity_available then 'capacity_exceeded'
    else 'valid'
  end;

  owner_exists := v_owner_exists;
  pet_belongs_to_owner := v_pet_belongs;
  service_available := v_service_available;
  accommodation_available := v_accommodation_available;
  interval_valid := v_interval_valid;
  capacity_available := v_capacity_available;
  occupied_units := v_occupied;
  available_units := greatest(coalesce(v_capacity,0) - v_occupied, 0);
  return next;
end;
$$;

revoke all on function public.admin_validate_booking_draft(uuid, uuid, uuid, uuid, timestamptz, timestamptz, integer) from public, anon;
grant execute on function public.admin_validate_booking_draft(uuid, uuid, uuid, uuid, timestamptz, timestamptz, integer) to authenticated;