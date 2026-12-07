alter table public.bookings
  add constraint bookings_interval_valid
  check (ends_at > starts_at);
