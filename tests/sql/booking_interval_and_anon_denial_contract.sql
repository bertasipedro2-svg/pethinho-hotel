-- Contract: booking interval integrity and anonymous privilege denial
select conname
from pg_constraint
where conrelid='public.bookings'::regclass
  and conname='bookings_valid_interval_ck';

select table_name, privilege_type
from information_schema.role_table_grants
where grantee='anon'
  and table_schema='public'
  and table_name in ('bookings','finance_entries','profiles','pets','services','accommodations','staff_roles','hotel_applications')
order by table_name, privilege_type;

select count(*) as invalid_booking_intervals
from public.bookings
where starts_at is null or ends_at is null or ends_at <= starts_at;
