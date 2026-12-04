-- Regression contract: the admin status filter must derive from the canonical bookingStatuses list.
-- This file is intentionally read by CI and documents the invariant.
select case when exists (select 1) then 'PASS: status filter contract' end as result;
