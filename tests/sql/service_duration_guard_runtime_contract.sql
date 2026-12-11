begin;

create temporary table service_duration_guard_probe (
  duration_minutes integer,
  constraint service_duration_guard_probe_ck
    check (duration_minutes is not null and duration_minutes > 0)
);

do $$
begin
  begin
    insert into service_duration_guard_probe(duration_minutes) values (null);
    raise exception 'SERVICE_DURATION_GUARD_CONTRACT_FAILED: null duration was accepted';
  exception when check_violation then
    null;
  end;

  begin
    insert into service_duration_guard_probe(duration_minutes) values (0);
    raise exception 'SERVICE_DURATION_GUARD_CONTRACT_FAILED: zero duration was accepted';
  exception when check_violation then
    null;
  end;

  insert into service_duration_guard_probe(duration_minutes) values (30);
end $$;

do $$
declare
  v_constraint_valid boolean;
begin
  select convalidated
    into v_constraint_valid
  from pg_constraint
  where conname = 'services_duration_positive_not_null_ck'
    and conrelid = 'public.services'::regclass;

  if v_constraint_valid is distinct from false then
    raise exception 'SERVICE_DURATION_GUARD_CONTRACT_FAILED: legacy constraint must remain NOT VALID until data is remediated';
  end if;
end $$;

rollback;
