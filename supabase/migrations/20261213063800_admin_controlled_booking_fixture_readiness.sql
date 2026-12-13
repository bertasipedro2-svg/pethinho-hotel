create or replace view public.admin_controlled_booking_fixture_readiness
with (security_invoker = true) as
with candidates as (
  select
    p.id as owner_id,
    pet.id as pet_id,
    s.id as service_id,
    a.id as accommodation_id,
    s.duration_minutes,
    s.price_cents,
    a.capacity,
    case
      when nullif(btrim(p.full_name), '') is null
        or nullif(btrim(coalesce(p.phone, '')), '') is null
        then 'owner_registration_incomplete'
      when s.id is null then 'no_active_service_with_valid_duration'
      when a.id is null then 'no_active_accommodation'
      when exists (
        select 1
        from public.bookings b
        where b.pet_id = pet.id
          and b.status in ('pending','approved','awaiting_payment','confirmed','checked_in','checked_out')
          and b.starts_at < now() + interval '2 days'
          and b.ends_at > now() + interval '1 day'
      ) then 'pet_has_operational_overlap'
      else 'ready_for_controlled_booking'
    end as reason
  from public.profiles p
  join public.pets pet on pet.owner_id = p.id
  left join lateral (
    select s1.*
    from public.services s1
    where s1.active = true
      and coalesce(s1.duration_minutes, 0) > 0
    order by s1.name
    limit 1
  ) s on true
  left join lateral (
    select a1.*
    from public.accommodations a1
    where a1.active = true
      and a1.capacity > 0
    order by a1.name
    limit 1
  ) a on true
)
select
  now() as evaluated_at,
  count(*)::int as candidate_rows,
  count(*) filter (where reason = 'ready_for_controlled_booking')::int as ready_rows,
  count(*) filter (where reason <> 'ready_for_controlled_booking')::int as blocked_rows,
  coalesce(min(reason) filter (where reason <> 'ready_for_controlled_booking'), 'ready_for_controlled_booking') as primary_reason,
  (count(*) filter (where reason = 'ready_for_controlled_booking') > 0) as controlled_booking_fixture_ready
from candidates;

revoke all on public.admin_controlled_booking_fixture_readiness from public, anon;
grant select on public.admin_controlled_booking_fixture_readiness to authenticated;