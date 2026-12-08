-- Finance integrity guard: settlement cannot precede due date.
-- Applied to Supabase project pethinho-hotel-dev.
alter table public.finance_entries
  add constraint finance_entries_settled_on_after_due_on_chk
  check (settled_on is null or settled_on >= due_on);
