-- PETHINHO HOTEL: protected homologation checklist read model
create or replace view public.admin_homologation_checklist
with (security_invoker = true)
as
select
  now() as evaluated_at,
  (
    select count(*)::int
    from public.profiles p
    where nullif(btrim(p.full_name), '') is null
       or nullif(btrim(coalesce(p.phone, '')), '') is null
  ) as incomplete_profiles,
  (
    select count(*)::int
    from public.pets p
    join public.profiles pr on pr.id = p.owner_id
    where nullif(btrim(p.name), '') is null
       or nullif(btrim(pr.full_name), '') is null
       or nullif(btrim(coalesce(pr.phone, '')), '') is null
  ) as incomplete_pet_registrations,
  (
    select count(*)::int
    from public.services s
    where s.active
      and (s.price_cents is null or s.price_cents < 0 or s.duration_minutes is null or s.duration_minutes <= 0)
  ) as invalid_active_services,
  (
    select count(*)::int
    from public.services s
    where not s.active
       or s.price_cents is null
       or s.price_cents < 0
       or s.duration_minutes is null
       or s.duration_minutes <= 0
  ) as services_not_ready,
  (
    select count(*)::int
    from public.accommodations a
    where not a.active or a.capacity <= 0
  ) as accommodations_not_ready,
  (
    select count(*)::int
    from public.bookings b
    where b.status in ('approved','awaiting_payment','confirmed','checked_in')
  ) as operational_bookings,
  (
    select count(*)::int
    from public.finance_entries f
  ) as finance_entries,
  (
    select case
      when exists (
        select 1 from public.services s
        where s.active and s.price_cents is not null and s.price_cents >= 0
          and s.duration_minutes is not null and s.duration_minutes > 0
      )
      and exists (
        select 1 from public.accommodations a
        where a.active and a.capacity > 0
      )
      and not exists (
        select 1 from public.profiles p
        where nullif(btrim(p.full_name), '') is null
           or nullif(btrim(coalesce(p.phone, '')), '') is null
      )
      and not exists (
        select 1
        from public.pets pet
        join public.profiles pr on pr.id = pet.owner_id
        where nullif(btrim(pet.name), '') is null
           or nullif(btrim(pr.full_name), '') is null
           or nullif(btrim(coalesce(pr.phone, '')), '') is null
      )
      then false
      else true
    end
  ) as release_blocked,
  (
    select case
      when not exists (
        select 1 from public.services s
        where s.active and s.price_cents is not null and s.price_cents >= 0
          and s.duration_minutes is not null and s.duration_minutes > 0
      ) then 'activate_valid_service'
      when not exists (
        select 1 from public.accommodations a
        where a.active and a.capacity > 0
      ) then 'activate_valid_accommodation'
      when exists (
        select 1 from public.profiles p
        where nullif(btrim(p.full_name), '') is null
           or nullif(btrim(coalesce(p.phone, '')), '') is null
      ) then 'complete_profile_registrations'
      when exists (
        select 1
        from public.pets pet
        join public.profiles pr on pr.id = pet.owner_id
        where nullif(btrim(pet.name), '') is null
           or nullif(btrim(pr.full_name), '') is null
           or nullif(btrim(coalesce(pr.phone, '')), '') is null
      ) then 'complete_pet_registrations'
      else 'create_controlled_booking_fixture'
    end
  ) as next_safe_action;

revoke all on public.admin_homologation_checklist from public, anon;
grant select on public.admin_homologation_checklist to authenticated;
