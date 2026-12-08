
create or replace view public.admin_operational_kpis
with (security_invoker = true)
as
select
  (select count(*)::int from public.profiles) as profiles_count,
  (select count(*)::int from public.pets) as pets_count,
  (select count(*)::int from public.bookings) as bookings_count,
  (select count(*)::int from public.bookings where status in ('confirmed','checked_in')) as active_bookings_count,
  (select count(*)::int from public.accommodations where active = true and capacity > 0) as active_accommodations_count,
  (select coalesce(sum(capacity),0)::int from public.accommodations where active = true and capacity > 0) as active_capacity_total,
  (select count(*)::int from public.services where active = true) as active_services_count,
  (select count(*)::int from public.finance_entries) as finance_entries_count,
  (select coalesce(sum(case when kind='income' then amount_cents else 0 end),0)::bigint from public.finance_entries) as income_cents,
  (select coalesce(sum(case when kind='expense' then amount_cents else 0 end),0)::bigint from public.finance_entries) as expense_cents;
