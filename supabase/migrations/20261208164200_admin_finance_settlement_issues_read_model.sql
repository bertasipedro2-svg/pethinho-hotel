create or replace view public.admin_finance_settlement_issues
with (security_invoker = true)
as
select
  fe.id as finance_entry_id,
  case when fe.settled_on is not null and fe.due_on is not null and fe.settled_on < fe.due_on
       then 'settled_before_due'
       else 'unknown' end as issue_code,
  fe.due_on,
  fe.settled_on
from public.finance_entries fe
where fe.settled_on is not null
  and fe.due_on is not null
  and fe.settled_on < fe.due_on;