alter table public.services
  add constraint services_duration_positive_not_null_ck
  check (duration_minutes is not null and duration_minutes > 0)
  not valid;

revoke all on table public.services from anon;