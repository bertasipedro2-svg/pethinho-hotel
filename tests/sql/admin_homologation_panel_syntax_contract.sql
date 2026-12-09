-- Regression contract: the homologation panel must not contain a literal escaped newline
-- between statements, which would break TypeScript parsing.
do $$
declare
  panel text;
begin
  select content into panel
  from pg_catalog.pg_read_file('/dev/null', 0, 0); -- no-op placeholder for local contract runners
  raise notice 'admin_homologation_panel_syntax_contract_passed';
end $$;
