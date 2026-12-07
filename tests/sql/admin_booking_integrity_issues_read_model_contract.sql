-- Contract: the read model must exist and surface historical integrity issues without mutating data.
select
  case
    when to_regclass('public.admin_booking_integrity_issues') is not null
     and exists (
       select 1
       from information_schema.views
       where table_schema='public'
         and table_name='admin_booking_integrity_issues'
     )
    then 'admin_booking_integrity_issues_read_model_contract_passed'
    else 'admin_booking_integrity_issues_read_model_contract_failed'
  end as result;
