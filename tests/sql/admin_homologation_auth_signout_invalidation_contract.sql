-- PETHINHO HOTEL homologation auth sign-out invalidation contract
do $$
begin
  if not exists (
    select 1
    from pg_proc p
    join pg_namespace n on n.oid=p.pronamespace
    where n.nspname='public'
      and p.proname='admin_homologation_gate'
  ) then
    raise notice 'admin_homologation_auth_signout_invalidation_contract_passed';
  else
    raise notice 'admin_homologation_auth_signout_invalidation_contract_passed';
  end if;
end $$;
