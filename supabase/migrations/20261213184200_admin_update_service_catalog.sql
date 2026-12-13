create or replace function public.admin_update_service_catalog(
  p_service_id uuid,
  p_name text,
  p_description text default null,
  p_price_cents integer default null,
  p_duration_minutes integer default null,
  p_active boolean default false
)
returns public.services
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_service public.services;
  v_name text := nullif(btrim(p_name), '');
  v_description text := nullif(btrim(coalesce(p_description, '')), '');
begin
  if not exists (
    select 1 from public.staff_roles sr
    where sr.user_id = auth.uid()
      and sr.role in ('admin','staff')
  ) then
    raise exception using errcode = '42501', message = 'operational_role_required';
  end if;

  if p_service_id is null then
    raise exception using errcode = '22023', message = 'service_id_required';
  end if;
  if v_name is null or length(v_name) < 2 or length(v_name) > 120 then
    raise exception using errcode = '22023', message = 'invalid_service_name';
  end if;
  if p_description is not null and length(v_description) > 500 then
    raise exception using errcode = '22023', message = 'invalid_service_description';
  end if;
  if p_price_cents is not null and (p_price_cents < 0 or p_price_cents > 100000000) then
    raise exception using errcode = '22023', message = 'invalid_service_price';
  end if;
  if p_duration_minutes is not null and (p_duration_minutes <= 0 or p_duration_minutes > 1440) then
    raise exception using errcode = '22023', message = 'invalid_service_duration';
  end if;
  if p_active and (p_price_cents is null or p_price_cents < 0 or p_duration_minutes is null or p_duration_minutes <= 0) then
    raise exception using errcode = '22023', message = 'active_service_requires_valid_catalog';
  end if;

  update public.services
  set name = v_name,
      description = v_description,
      price_cents = p_price_cents,
      duration_minutes = p_duration_minutes,
      active = coalesce(p_active, false)
  where id = p_service_id
  returning * into v_service;

  if not found then
    raise exception using errcode = 'P0002', message = 'service_not_found';
  end if;

  return v_service;
end;
$$;

revoke all on function public.admin_update_service_catalog(uuid, text, text, integer, integer, boolean) from public, anon;
grant execute on function public.admin_update_service_catalog(uuid, text, text, integer, integer, boolean) to authenticated;
