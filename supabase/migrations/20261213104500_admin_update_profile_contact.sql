create or replace function public.admin_update_profile_contact(
  p_profile_id uuid,
  p_phone text
)
returns public.profiles
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_is_staff boolean;
  v_phone text := regexp_replace(coalesce(p_phone, ''), '[^0-9]', '', 'g');
  v_profile public.profiles;
begin
  select exists(
    select 1 from public.staff_roles sr
    where sr.user_id = auth.uid() and sr.role in ('admin','staff')
  ) into v_is_staff;
  if not v_is_staff then raise exception 'admin_or_staff_required'; end if;
  if p_profile_id is null then raise exception 'profile_id_required'; end if;
  if v_phone !~ '^[1-9][0-9]{9,10}$' then raise exception 'invalid_phone'; end if;
  update public.profiles set phone = v_phone where id = p_profile_id returning * into v_profile;
  if not found then raise exception 'profile_not_found'; end if;
  return v_profile;
end;
$$;

revoke all on function public.admin_update_profile_contact(uuid,text) from public, anon;
grant execute on function public.admin_update_profile_contact(uuid,text) to authenticated;
