do $$
begin
  if to_regclass('public.admin_finance_settlement_issues') is null then
    raise exception 'admin_finance_settlement_issues view missing';
  end if;
  if not exists (
    select 1 from information_schema.views
    where table_schema='public' and table_name='admin_finance_settlement_issues'
  ) then
    raise exception 'admin_finance_settlement_issues is not a view';
  end if;
  raise notice 'admin_finance_settlement_issues_contract_passed';
end $$;