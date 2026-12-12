begin;
select to_regclass('public.admin_booking_homologation_readiness_v2') is not null as view_present;
select c.reloptions @> array['security_invoker=true'] as security_invoker
from pg_class c join pg_namespace n on n.oid = c.relnamespace
where n.nspname='public' and c.relname='admin_booking_homologation_readiness_v2';
select count(*) >= 0 as queryable from public.admin_booking_homologation_readiness_v2;
rollback;