create or replace view public.admin_profile_registration_queue
with (security_invoker = true)
as
select
  p.id,
  case
    when nullif(btrim(coalesce(p.full_name, '')), '') is null then 'missing_name'
    when nullif(regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g'), '') is null then 'missing_phone'
    when length(regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g')) not in (10,11) then 'invalid_phone'
    else 'ready'
  end as registration_status,
  case
    when nullif(btrim(coalesce(p.full_name, '')), '') is null then 'high'
    when nullif(regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g'), '') is null then 'high'
    when length(regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g')) not in (10,11) then 'high'
    else 'none'
  end as priority,
  (nullif(btrim(coalesce(p.full_name, '')), '') is null) as missing_full_name,
  (
    nullif(regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g'), '') is null
    or length(regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g')) not in (10,11)
  ) as phone_needs_review,
  p.created_at
from public.profiles p
where
  nullif(btrim(coalesce(p.full_name, '')), '') is null
  or nullif(regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g'), '') is null
  or length(regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g')) not in (10,11);

revoke all on public.admin_profile_registration_queue from public, anon;
grant select on public.admin_profile_registration_queue to authenticated;
