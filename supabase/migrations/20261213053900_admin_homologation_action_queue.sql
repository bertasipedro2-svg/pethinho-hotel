create or replace view public.admin_homologation_action_queue
with (security_invoker = true) as
with checks as (
  select 10 as priority, 'service'::text as area,
         'FIX_INVALID_ACTIVE_SERVICE'::text as action_code,
         count(*)::int as affected_count,
         'Desativar ou corrigir serviços ativos sem duração válida.'::text as description
  from public.services
  where active = true and coalesce(duration_minutes, 0) <= 0
  union all
  select 20, 'registration', 'COMPLETE_PROFILE_REGISTRATIONS', count(*)::int,
         'Completar nome e telefone dos perfis pendentes.'
  from public.profiles
  where nullif(btrim(full_name), '') is null
     or nullif(btrim(coalesce(phone, '')), '') is null
  union all
  select 30, 'booking', 'CREATE_CONTROLLED_HOMOLOGATION_BOOKING',
         case when exists (
           select 1 from public.bookings b
           where b.status in ('confirmed','awaiting_payment','approved','pending')
         ) then 0 else 1 end,
         'Criar somente uma reserva controlada de homologação; não liberar reservas reais.'
  union all
  select 40, 'transition', 'RUN_CHECKIN_CHECKOUT_HOMOLOGATION',
         case when exists (
           select 1 from public.bookings b
           where b.status in ('confirmed','awaiting_payment','approved')
         ) then 1 else 0 end,
         'Executar e validar check-in e check-out apenas após reserva controlada.'
)
select priority, area, action_code, affected_count, description,
       (affected_count > 0) as blocking, now() as evaluated_at
from checks
where affected_count > 0
order by priority;

revoke all on public.admin_homologation_action_queue from public, anon;
grant select on public.admin_homologation_action_queue to authenticated;