do $$
declare
  v_total bigint;
  v_invalid bigint;
  v_priv bigint;
begin
  select count(*) into v_total from public.admin_service_catalog_activation_plan;
  select count(*) into v_invalid from public.admin_service_catalog_activation_plan where catalog_data_valid = false;
  select has_table_privilege('anon', 'public.admin_service_catalog_activation_plan', 'select')::int into v_priv;
  if v_total <> (select count(*) from public.services) then raise exception 'row_count_mismatch'; end if;
  if v_priv <> 0 then raise exception 'anon_select_should_be_revoked'; end if;
  if v_invalid < 0 then raise exception 'invalid_count_impossible'; end if;
end $$;