create or replace function public.transition_booking(p_booking_id uuid, p_new_status text)
returns void
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_old text;
  v_accommodation_id uuid;
  v_starts_at timestamptz;
  v_ends_at timestamptz;
begin
  if auth.uid() is null or not public.is_staff() then raise exception 'Not authorized'; end if;
  if p_new_status not in ('confirmed','checked_in','checked_out','completed','cancelled','no_show') then raise exception 'Unsupported transition'; end if;
  select status, accommodation_id, starts_at, ends_at into v_old, v_accommodation_id, v_starts_at, v_ends_at
  from public.bookings where id = p_booking_id for update;
  if not found then raise exception 'Booking not found'; end if;
  if not (
    (v_old='approved' and p_new_status in ('confirmed','cancelled')) or
    (v_old='confirmed' and p_new_status in ('checked_in','cancelled','no_show')) or
    (v_old='checked_in' and p_new_status='checked_out') or
    (v_old='checked_out' and p_new_status='completed') or
    (v_old='pending' and p_new_status='cancelled')
  ) then raise exception 'Invalid booking transition'; end if;
  if p_new_status='checked_in' and now() < v_starts_at then raise exception 'Check-in before reservation start'; end if;
  if p_new_status='checked_out' and v_old <> 'checked_in' then raise exception 'Check-out requires check-in'; end if;
  if p_new_status='no_show' and now() < v_ends_at then raise exception 'No-show before reservation end'; end if;
  if p_new_status='confirmed' then
    if v_accommodation_id is null then raise exception 'Accommodation required'; end if;
    perform pg_advisory_xact_lock(hashtextextended(v_accommodation_id::text, 0));
    perform public.assert_booking_capacity_available(v_accommodation_id, p_booking_id, v_starts_at, v_ends_at);
  end if;
  update public.bookings set status = p_new_status where id = p_booking_id;
end
$function$;