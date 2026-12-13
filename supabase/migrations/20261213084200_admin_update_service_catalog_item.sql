create or replace function public.admin_update_service_catalog_item(
  p_service_id uuid,
  p_duration_minutes integer default null,
  p_active boolean default null
)
returns table (
  service_id uuid,
  service_name text,
  duration_minutes integer,
  active boolean
)
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_role text;
begin
  select sr.role into v_role
  from public.staff_roles sr
  where sr.user_id = auth.uid();

  if v_role is null then
    raise exception 'staff_required';
  end if;

  if p_service_id is null then
    raise exception 'service_id_required';
  end if;

  if p_duration_minutes is null and p_active is null then
    raise exception 'no_changes_requested';
  end if;

  if p_duration_minutes is not null and p_duration_minutes <= 0 then
    raise exception 'duration_must_be_positive';
  end if;

  if p_active = true and p_duration_minutes is null then
    if exists (
      select 1 from public.services s
      where s.id = p_service_id
        and (s.duration_minutes is null or s.duration_minutes <= 0)
    ) then
      raise exception 'valid_duration_required_before_activation';
    end if;
  end if;

  update public.services s
  set duration_minutes = coalesce(p_duration_minutes, s.duration_minutes),
      active = coalesce(p_active, s.active)
  where s.id = p_service_id;

  if not found then
    raise exception 'service_not_found';
  end if;

  return query
  select s.id, s.name, s.duration_minutes, s.active
  from public.services s
  where s.id = p_service_id;
end;
$$;

revoke all on function public.admin_update_service_catalog_item(uuid, integer, boolean) from public, anon, authenticated;
grant execute on function public.admin_update_service_catalog_item(uuid, integer, boolean) to authenticated;
