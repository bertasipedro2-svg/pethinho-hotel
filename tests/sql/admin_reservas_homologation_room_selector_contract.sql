-- Regression contract: homologation mode must disable room selection in the admin reservations panel.
do $$
declare
  source_text text;
begin
  select convert_from(content, 'UTF8')
    into source_text
  from http_get('https://raw.githubusercontent.com/bertasipedro2-svg/pethinho-hotel/development/src/app/admin/reservas/page.tsx');

  if position('disabled={loading||!reservationsEnabled||busy!==null}' in source_text)=0 then
    raise exception 'accommodation selector is not disabled while reservations are locked';
  end if;

  raise notice 'admin_reservas_homologation_room_selector_contract_passed';
end $$;
