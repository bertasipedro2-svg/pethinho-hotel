create or replace function public.admin_update_pet_registration(
  p_pet_id uuid,
  p_name text default null,
  p_species text default null,
  p_breed text default null,
  p_birth_date date default null,
  p_weight_kg numeric default null,
  p_care_notes text default null
)
returns table (
  pet_id uuid,
  owner_id uuid,
  name text,
  species text,
  breed text,
  birth_date date,
  weight_kg numeric,
  care_notes text
)
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_role text;
  v_name text;
  v_species text;
  v_breed text;
  v_care_notes text;
begin
  select sr.role into v_role
  from public.staff_roles sr
  where sr.user_id = auth.uid();

  if v_role not in ('admin','staff') then
    raise exception 'staff_required';
  end if;

  if p_pet_id is null then
    raise exception 'pet_id_required';
  end if;

  if p_name is not null then
    v_name := btrim(p_name);
    if length(v_name) = 0 or length(v_name) > 120 then
      raise exception 'pet_name_invalid';
    end if;
  end if;

  if p_species is not null then
    v_species := lower(btrim(p_species));
    if v_species not in ('dog','cat','other') then
      raise exception 'pet_species_invalid';
    end if;
  end if;

  if p_breed is not null then
    v_breed := nullif(btrim(p_breed), '');
    if v_breed is not null and length(v_breed) > 120 then
      raise exception 'pet_breed_invalid';
    end if;
  end if;

  if p_care_notes is not null then
    v_care_notes := nullif(btrim(p_care_notes), '');
    if v_care_notes is not null and length(v_care_notes) > 2000 then
      raise exception 'pet_care_notes_invalid';
    end if;
  end if;

  if p_birth_date is not null and p_birth_date > current_date then
    raise exception 'pet_birth_date_in_future';
  end if;

  if p_weight_kg is not null and p_weight_kg <= 0 then
    raise exception 'pet_weight_invalid';
  end if;

  if p_name is null and p_species is null and p_breed is null and p_birth_date is null
     and p_weight_kg is null and p_care_notes is null then
    raise exception 'no_changes_requested';
  end if;

  update public.pets p
  set name = coalesce(v_name, p.name),
      species = coalesce(v_species, p.species),
      breed = case when p_breed is null then p.breed else v_breed end,
      birth_date = coalesce(p_birth_date, p.birth_date),
      weight_kg = coalesce(p_weight_kg, p.weight_kg),
      care_notes = case when p_care_notes is null then p.care_notes else v_care_notes end
  where p.id = p_pet_id;

  if not found then
    raise exception 'pet_not_found';
  end if;

  return query
  select p.id, p.owner_id, p.name, p.species, p.breed, p.birth_date, p.weight_kg, p.care_notes
  from public.pets p
  where p.id = p_pet_id;
end;
$$;

revoke all on function public.admin_update_pet_registration(uuid, text, text, text, date, numeric, text) from public, anon, authenticated;
grant execute on function public.admin_update_pet_registration(uuid, text, text, text, date, numeric, text) to authenticated;
