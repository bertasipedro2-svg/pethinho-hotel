-- PETHINHO HOTEL — safe pre-booking capacity validation
create or replace function public.admin_check_booking_capacity(
  p_accommodation_id uuid,
  p_starts_at timestamptz,
  p_ends_at timestamptz,
  p_units integer default 1
)
returns table(
  accommodation_id uuid,
  accommodation_name text,
  capacity integer,
  requested_units integer,
  overlapping_units integer,
  available_units integer,
  capacity_available boolean,
  reason text
)
language sql
security invoker
stable
set search_path = public
as $$
  with target as (
    select a.id, a.name, a.capacity, a.active
    from public.accommodations a
    where a.id = p_accommodation_id
  ),
  overlap as (
    select count(*)::integer as occupied
    from public.bookings b
    where b.accommodation_id = p_accommodation_id
      and b.starts_at < p_ends_at
      and b.ends_at > p_starts_at
      and coalesce(lower(b.status),'') not in ('cancelled','canceled','completed')
  )
  select
    t.id, t.name, t.capacity, greatest(coalesce(p_units,0),0), o.occupied,
    greatest(t.capacity - o.occupied,0),
    (t.active and p_starts_at < p_ends_at and greatest(coalesce(p_units,0),0) > 0
      and greatest(coalesce(p_units,0),0) <= greatest(t.capacity - o.occupied,0)),
    case
      when t.id is null then 'accommodation_not_found'
      when not t.active then 'accommodation_inactive'
      when p_starts_at is null or p_ends_at is null or p_ends_at <= p_starts_at then 'invalid_interval'
      when greatest(coalesce(p_units,0),0) <= 0 then 'invalid_units'
      when greatest(coalesce(p_units,0),0) > greatest(t.capacity - o.occupied,0) then 'capacity_exceeded'
      else 'available'
    end
  from target t cross join overlap o;
$$;

revoke all on function public.admin_check_booking_capacity(uuid,timestamptz,timestamptz,integer) from public, anon;
grant execute on function public.admin_check_booking_capacity(uuid,timestamptz,timestamptz,integer) to authenticated;
