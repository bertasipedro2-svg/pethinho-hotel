-- PETHINHO HOTEL: close invalid active service rows without inventing duration.
-- Keeps nullable duration for inactive catalog drafts and deactivates only
-- rows that cannot be safely used operationally.
alter table public.services
  drop constraint if exists services_duration_positive_not_null_ck;

update public.services
set active = false
where active = true
  and (duration_minutes is null or duration_minutes <= 0);
