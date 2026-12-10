-- Regression contract: staff roles must remain tied to real auth identities.
select
  case
    when exists (
      select 1
      from information_schema.table_constraints tc
      join information_schema.key_column_usage kcu
        on kcu.constraint_name=tc.constraint_name
       and kcu.table_schema=tc.table_schema
       and kcu.table_name=tc.table_name
      where tc.table_schema='public'
        and tc.table_name='staff_roles'
        and tc.constraint_type='FOREIGN KEY'
        and kcu.column_name='user_id'
    )
    and not exists (
      select 1
      from public.staff_roles sr
      left join auth.users u on u.id=sr.user_id
      where u.id is null
    )
    then 'staff_role_identity_guard_contract_passed'
    else 'staff_role_identity_guard_contract_failed'
  end as result;
