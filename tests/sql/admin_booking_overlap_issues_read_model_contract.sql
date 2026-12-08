do $$
begin
  if not exists (
    select 1 from pg_views
    where schemaname='public' and viewname='admin_booking_overlap_issues'
  ) then
    raise exception 'admin_booking_overlap_issues view missing';
  end if;
  if exists (
    select 1
    from public.admin_booking_overlap_issues
    where booking_id = conflicting_booking_id
  ) then
    raise exception 'self-conflict detected';
  end if;
  raise notice 'admin_booking_overlap_issues_read_model_contract_passed';
end $$;
