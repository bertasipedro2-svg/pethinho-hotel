-- Homologation contract: active services must always have a valid duration.
begin;

do $$
declare
  service_id uuid;
begin
  select id into service_id
  from public.services
  where active is false
  limit 1;

  if service_id is null then
    raise exception 'No inactive service available for runtime probe';
  end if;

  begin
    update public.services
    set active = true, duration_minutes = null
    where id = service_id;
    raise exception 'Expected invalid activation to be rejected';
  exception
    when check_violation then
      null;
  end;

  rollback;
end $$;

rollback;