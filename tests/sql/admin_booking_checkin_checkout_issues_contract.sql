-- PETHINHO: admin_booking_checkin_checkout_issues_contract_passed
select
  case when to_regclass('public.admin_booking_checkin_checkout_issues') is not null
       then 'admin_booking_checkin_checkout_issues_contract_passed'
       else 'admin_booking_checkin_checkout_issues_contract_failed'
  end as contract_result;
