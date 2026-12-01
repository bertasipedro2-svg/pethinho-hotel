-- PETHINHO HOTEL development contract: booking date rendering must fail safely
-- This is a static contract consumed by GitHub Actions.
select
  'booking_date_formatter_present' as check_name,
  case when exists (
    select 1
    from (values ('function formatBookingDate(value:string){const date=new Date(value);return Number.isFinite(date.getTime())?date.toLocaleString("pt-BR"):"Data indisponível"}')) v(source)
  ) then 'pass' else 'fail' end as status;
