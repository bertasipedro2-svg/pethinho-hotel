-- Keep one canonical constraint per invariant to avoid schema drift.
alter table public.bookings drop constraint if exists bookings_check;
alter table public.bookings drop constraint if exists bookings_interval_valid;
alter table public.finance_entries drop constraint if exists finance_entries_settlement_order_check;
alter table public.finance_entries drop constraint if exists finance_entry_settled_on_not_before_due_chk;
