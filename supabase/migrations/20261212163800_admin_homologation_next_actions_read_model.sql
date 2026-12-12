
create or replace view public.admin_homologation_next_actions
with (security_invoker = true)
as
with action_rows as (
  select
    10::int as priority,
    'service_duration'::text as action_code,
    'Corrigir duração do serviço ativo'::text as title,
    'Defina duration_minutes > 0 antes de ativar ou homologar reservas.'::text as remediation,
    count(*)::bigint as affected_count
  from public.services
  where active and (duration_minutes is null or duration_minutes <= 0)
  having count(*) > 0

  union all

  select
    20,
    'registration_completion',
    'Completar cadastros de responsáveis e pets',
    'Preencha nome e telefone do responsável e os campos obrigatórios do pet.',
    count(*)::bigint
  from public.admin_pet_registration_review_queue
  where needs_review
  having count(*) > 0

  union all

  select
    30,
    'operational_booking_homologation',
    'Criar uma reserva controlada de homologação',
    'Use dados de teste, valide capacidade e exercite check-in/check-out sem liberar reservas reais.',
    1::bigint
  where not exists (
    select 1
    from public.bookings
    where status in ('pending','approved','awaiting_payment','confirmed','checked_in')
      and starts_at <= now()
      and ends_at > now()
  )
)
select
  row_number() over (order by priority, action_code)::int as action_order,
  priority,
  action_code,
  title,
  remediation,
  affected_count,
  true as blocks_release
from action_rows
order by priority, action_code;

revoke all on public.admin_homologation_next_actions from anon;
grant select on public.admin_homologation_next_actions to authenticated;
