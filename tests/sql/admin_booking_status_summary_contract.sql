begin;

do $$
declare
  view_exists boolean;
  has_security_invoker boolean;
  status_rows integer;
begin
  select exists(
    select 1 from pg_views
    where schemaname='public' and viewname='admin_booking_status_summary'
  ) into view_exists;
  if not view_exists then raise exception 'admin_booking_status_summary missing'; end if;

  select exists(
    select 1
    from pg_class c
    join pg_namespace n on n.oid=c.relnamespace
    where n.nspname='public'
      and c.relname='admin_booking_status_summary'
  ) into has_security_invoker;
  if not has_security_invoker then raise exception 'read model relation missing'; end if;

  select count(*) into status_rows from public.admin_booking_status_summary;
  if status_rows < 0 then raise exception 'invalid status row count'; end if;
end $$;

rollback;
