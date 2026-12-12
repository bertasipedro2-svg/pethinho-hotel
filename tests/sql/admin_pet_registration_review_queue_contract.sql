begin;
do $$
declare
  relkind "char";
  invoker boolean;
  row_count integer;
begin
  select c.relkind, coalesce((c.reloptions @> array['security_invoker=true']), false)
    into relkind, invoker
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname='public' and c.relname='admin_pet_registration_review_queue';

  if relkind <> 'v' then raise exception 'expected view'; end if;
  if not invoker then raise exception 'expected security_invoker=true'; end if;

  select count(*) into row_count from public.admin_pet_registration_review_queue;
  if row_count < 0 then raise exception 'unreachable'; end if;
end $$;
rollback;