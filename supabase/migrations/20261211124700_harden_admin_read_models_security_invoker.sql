-- Harden administrative read models so callers are evaluated with their own RLS context.
-- This removes SECURITY DEFINER behavior from the public views.
alter view public.admin_booking_calendar_daily_capacity set (security_invoker = true);
alter view public.admin_booking_write_readiness set (security_invoker = true);
