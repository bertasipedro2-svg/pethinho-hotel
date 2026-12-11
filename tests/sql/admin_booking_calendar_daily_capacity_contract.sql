-- Read-only contract for the daily calendar capacity read model.
do $$
declare
  missing_columns int;
  over_capacity_rows int;
begin
  select count(*) into missing_columns
  from (
    select unnest(array['day','total_capacity','occupied_units','available_units','over_capacity']) as column_name
  ) expected
  where not exists (
    select 1
    from information_schema.columns c
    where c.table_schema='public'
      and c.table_name='admin_booking_calendar_daily_capacity'
      and c.column_name=expected.column_name
  );
  if missing_columns <> 0 then
    raise exception 'HOMOLOGATION_BLOCK: daily capacity read model missing % required column(s)', missing_columns;
  end if;

  select count(*) into over_capacity_rows
  from public.admin_booking_calendar_daily_capacity
  where over_capacity is true;

  if over_capacity_rows <> 0 then
    raise exception 'HOMOLOGATION_BLOCK: calendar has % over-capacity day(s)', over_capacity_rows;
  end if;
end $$;