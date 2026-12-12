-- Prevent invalid activation of services without changing existing operational data.
create or replace function public.enforce_active_service_duration()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if new.active is true and (new.duration_minutes is null or new.duration_minutes <= 0) then
    raise exception using
      errcode = '23514',
      message = 'Active services require duration_minutes > 0',
      detail = 'Set duration_minutes before activating this service.';
  end if;
  return new;
end;
$$;

drop trigger if exists trg_enforce_active_service_duration on public.services;
create trigger trg_enforce_active_service_duration
before insert or update of active, duration_minutes on public.services
for each row execute function public.enforce_active_service_duration();

revoke all on function public.enforce_active_service_duration() from public;
revoke all on function public.enforce_active_service_duration() from anon;
revoke all on function public.enforce_active_service_duration() from authenticated;
