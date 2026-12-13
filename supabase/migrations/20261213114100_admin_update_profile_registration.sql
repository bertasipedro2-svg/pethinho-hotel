create or replace function public.admin_update_profile_registration(
  p_profile_id uuid,
  p_full_name text,
  p_phone text
)
returns public.profiles
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_row public.profiles;
  v_normalized_name text;
  v_normalized_phone text;
begin
  if not exists (
    select 1 from public.staff_roles sr
    where sr.user_id = auth.uid() and sr.role in ('admin','staff')
  ) then
    raise exception 'admin_or_staff_role_required';
  end if;

  v_normalized_name := btrim(coalesce(p_full_name, ''));
  v_normalized_phone := regexp_replace(coalesce(p_phone, ''), '[^0-9]', '', 'g');

  if p_profile_id is null then raise exception 'profile_id_required'; end if;
  if length(v_normalized_name) < 2 or length(v_normalized_name) > 120 then raise exception 'full_name_invalid'; end if;
  if v_normalized_phone !~ '^[1-9][0-9]{9,10}$' then raise exception 'phone_invalid'; end if;

  update public.profiles
     set full_name = v_normalized_name,
         phone = v_normalized_phone
   where id = p_profile_id
   returning * into v_row;

  if not found then raise exception 'profile_not_found'; end if;
  return v_row;
end;
$$;

revoke all on function public.admin_update_profile_registration(uuid, text, text) from public;
revoke all on function public.admin_update_profile_registration(uuid, text, text) from anon;
grant execute on function public.admin_update_profile_registration(uuid, text, text) to authenticated;