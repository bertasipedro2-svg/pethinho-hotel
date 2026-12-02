-- PETHINHO HOTEL: availability view contract
-- Read-only regression contract for the development schema.
do $$
declare
  v_missing integer;
begin
  if to_regclass('public.accommodation_availability') is null then
    raise exception 'accommodation_availability view is missing';
  end if;

  select count(*) into v_missing
  from public.accommodation_availability
  where capacity < 0
     or occupied_now < 0
     or available_now < 0
     or occupied_now + available_now <> capacity;

  if v_missing <> 0 then
    raise exception 'availability view returned % inconsistent row(s)', v_missing;
  end if;

  raise notice 'availability_view_contract_passed';
end $$;
