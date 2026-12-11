-- Enforce a non-empty, forward-moving booking window at the database boundary.
-- Safe: existing data was checked before applying this migration.
alter table public.bookings
  add constraint bookings_valid_time_window_ck
  check (starts_at is not null and ends_at is not null and ends_at > starts_at);
