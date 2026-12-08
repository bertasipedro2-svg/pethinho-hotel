-- Regression contract for admin operational readiness read model.
do $$
declare
  missing_view integer;
  invalid_rows bigint;
begin
  select count(*) into missing_view
  from pg_views
  where schemaname='public' and viewname='admin_operational_readiness_issues';

  if missing_view <> 1 then
    raise exception 'admin_operational_readiness_issues view missing';
  end if;

  select count(*) into invalid_rows
  from public.admin_operational_readiness_issues
  where issue_code is null or length(btrim(issue_code))=0 or issue_count < 1;

  if invalid_rows <> 0 then
    raise exception 'admin operational readiness issue rows invalid';
  end if;

  raise notice 'admin_operational_readiness_issues_contract_passed';
end $$;