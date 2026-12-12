-- PETHINHO HOTEL: daily finance summary for the administrative panel.
create or replace view public.admin_finance_daily_summary
with (security_invoker = true)
as
select
  fe.due_on as day,
  count(*)::integer as entry_count,
  coalesce(sum(case when fe.kind = 'income' then fe.amount_cents else 0 end),0)::bigint as income_cents,
  coalesce(sum(case when fe.kind = 'expense' then fe.amount_cents else 0 end),0)::bigint as expense_cents,
  coalesce(sum(case when fe.kind = 'income' then fe.amount_cents else -fe.amount_cents end),0)::bigint as net_cents,
  count(*) filter (where fe.settled_on is null)::integer as open_entry_count,
  count(*) filter (where fe.settled_on is not null)::integer as settled_entry_count
from public.finance_entries fe
group by fe.due_on
order by fe.due_on;

revoke all on table public.admin_finance_daily_summary from anon;
grant select on table public.admin_finance_daily_summary to authenticated;
