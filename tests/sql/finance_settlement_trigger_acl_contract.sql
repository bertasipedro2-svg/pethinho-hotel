-- PETHINHO HOTEL: finance settlement trigger ACL contract
-- Read-only contract for CI/manual verification.
-- The trigger function must not be directly executable by client roles.

select
  count(*) filter (
    where n.nspname='public'
      and p.proname='guard_finance_entry_settlement'
      and p.proconfig @> ARRAY['search_path=""']::text[]
      and not has_function_privilege('public',p.oid,'execute')
      and not has_function_privilege('anon',p.oid,'execute')
      and not has_function_privilege('authenticated',p.oid,'execute')
  ) = 1 as finance_settlement_trigger_acl_hardened,
  count(*) filter (
    where n.nspname='public'
      and p.proname='guard_finance_entry_settlement'
      and p.prosecdef=false
  ) = 1 as finance_settlement_trigger_invoker
from pg_proc p
join pg_namespace n on n.oid=p.pronamespace;

select
  count(*) = 1 as contract_passed
from pg_proc p
join pg_namespace n on n.oid=p.pronamespace
where n.nspname='public'
  and p.proname='guard_finance_entry_settlement'
  and p.proconfig @> ARRAY['search_path=""']::text[]
  and not has_function_privilege('authenticated',p.oid,'execute');
