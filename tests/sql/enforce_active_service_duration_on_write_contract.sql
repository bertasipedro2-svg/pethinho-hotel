-- Homologation contract: invalid active service writes must be blocked.
do $$
declare
  v_id uuid;
  v_blocked boolean := false;
begin
  select id into v_id from public.services where active = true limit 1;
  begin
    update public.services
       set active = true,
           duration_minutes = null
     where id = v_id;
  exception when check_violation then
    v_blocked := true;
  end;

  if not v_blocked then
    raise exception 'trigger test failed: invalid active service write was not blocked';
  end if;
end $$;

select
  (select count(*)
     from public.services
    where active
      and (duration_minutes is null or duration_minutes <= 0)) as existing_invalid_active_services,
  exists(
    select 1
      from pg_trigger
     where tgrelid = 'public.services'::regclass
       and tgname = 'trg_enforce_active_service_duration'
       and tgenabled <> 'D'
  ) as trigger_enabled;
