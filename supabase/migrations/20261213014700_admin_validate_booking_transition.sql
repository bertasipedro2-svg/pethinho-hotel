create or replace function public.admin_validate_booking_transition(
  p_booking_id uuid,
  p_target_status text
)
returns table(
  booking_id uuid,
  current_status text,
  target_status text,
  allowed boolean,
  reason text
)
language plpgsql
security invoker
set search_path = public
as $$
declare
  b public.bookings%rowtype;
begin
  if p_booking_id is null then
    return query select null::uuid, null::text, p_target_status, false, 'booking_not_found';
    return;
  end if;

  select * into b from public.bookings where id = p_booking_id;
  if not found then
    return query select p_booking_id, null::text, p_target_status, false, 'booking_not_found';
    return;
  end if;

  if p_target_status not in ('checked_in','checked_out','completed') then
    return query select b.id, b.status, p_target_status, false, 'unsupported_target_status';
    return;
  end if;

  if p_target_status = 'checked_in' then
    if b.status not in ('confirmed','awaiting_payment') then
      return query select b.id, b.status, p_target_status, false, 'current_status_not_checkin_ready';
      return;
    end if;
    if now() < b.starts_at then
      return query select b.id, b.status, p_target_status, false, 'checkin_too_early';
      return;
    end if;
  elsif p_target_status = 'checked_out' then
    if b.status <> 'checked_in' then
      return query select b.id, b.status, p_target_status, false, 'current_status_not_checked_in';
      return;
    end if;
  elsif p_target_status = 'completed' then
    if b.status <> 'checked_out' then
      return query select b.id, b.status, p_target_status, false, 'current_status_not_checked_out';
      return;
    end if;
  end if;

  return query select b.id, b.status, p_target_status, true, 'allowed';
end;
$$;

revoke all on function public.admin_validate_booking_transition(uuid, text) from public, anon;
grant execute on function public.admin_validate_booking_transition(uuid, text) to authenticated;
