-- Admin accommodation catalog update RPC
create or replace function public.admin_update_accommodation_catalog(
  p_accommodation_id uuid,
  p_name text,
  p_capacity integer,
  p_active boolean
)
returns public.accommodations
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_row public.accommodations;
begin
  if not exists (
    select 1 from public.staff_roles sr
    where sr.user_id = auth.uid()
      and sr.role in ('admin','staff')
  ) then
    raise exception using errcode = '42501', message = 'operational_role_required';
  end if;

  if p_name is null or length(btrim(p_name)) < 2 or length(btrim(p_name)) > 120 then
    raise exception using errcode = '22023', message = 'invalid_accommodation_name';
  end if;

  if p_capacity is null or p_capacity < 1 or p_capacity > 1000 then
    raise exception using errcode = '22023', message = 'invalid_accommodation_capacity';
  end if;

  if p_accommodation_id is null then
    raise exception using errcode = '22004', message = 'accommodation_id_required';
  end if;

  update public.accommodations
     set name = btrim(p_name),
         capacity = p_capacity,
         active = coalesce(p_active, false)
   where id = p_accommodation_id
   returning * into v_row;

  if not found then
    raise exception using errcode = 'P0002', message = 'accommodation_not_found';
  end if;

  return v_row;
end;
$$;

revoke all on function public.admin_update_accommodation_catalog(uuid,text,integer,boolean) from public;
revoke all on function public.admin_update_accommodation_catalog(uuid,text,integer,boolean) from anon;
grant execute on function public.admin_update_accommodation_catalog(uuid,text,integer,boolean) to authenticated;
