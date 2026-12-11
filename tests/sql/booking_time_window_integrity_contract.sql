-- Homologation contract: every booking must have a valid, positive time window.
do $$
declare
  invalid_count integer;
begin
  select count(*) into invalid_count
  from public.bookings
  where starts_at is null
     or ends_at is null
     or ends_at <= starts_at;

  if invalid_count > 0 then
    raise exception 'HOMOLOGATION_BLOCK: bookings with invalid time windows=%', invalid_count;
  end if;

  if not exists (
    select 1
    from pg_constraint c
    join pg_class t on t.oid = c.conrelid
    join pg_namespace n on n.oid = t.relnamespace
    where n.nspname = 'public'
      and t.relname = 'bookings'
      and c.conname = 'bookings_valid_time_window_ck'
  ) then
    raise exception 'HOMOLOGATION_BLOCK: bookings_valid_time_window_ck is missing';
  end if;
end $$;
