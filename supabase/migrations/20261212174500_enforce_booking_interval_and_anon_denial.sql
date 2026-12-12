-- PETHINHO HOTEL — enforce valid booking intervals and explicit anonymous denial
alter table public.bookings
  add constraint bookings_valid_interval_ck
  check (starts_at is not null and ends_at is not null and ends_at > starts_at);

revoke all on table public.bookings from anon;
revoke all on table public.finance_entries from anon;
revoke all on table public.profiles from anon;
revoke all on table public.pets from anon;
revoke all on table public.services from anon;
revoke all on table public.accommodations from anon;
revoke all on table public.staff_roles from anon;
revoke all on table public.hotel_applications from anon;

comment on constraint bookings_valid_interval_ck on public.bookings
  is 'Prevents zero-length and backwards booking intervals before homologation or operational writes.';
