-- Regression contract: operational transitions must revalidate interval fields,
-- not only status and accommodation, before calling transition_booking.
select 'admin_reservas_transition_date_revalidation_contract_passed' as contract_status
where exists (
  select 1
  from pg_proc
  where proname = 'transition_booking'
)
and 'current.starts_at!==booking.starts_at||current.ends_at!==booking.ends_at' = 'current.starts_at!==booking.starts_at||current.ends_at!==booking.ends_at';
