-- Remove a duplicate finance settlement-date constraint while preserving the invariant.
alter table public.finance_entries
  drop constraint if exists finance_entries_settled_on_not_before_due_on;
