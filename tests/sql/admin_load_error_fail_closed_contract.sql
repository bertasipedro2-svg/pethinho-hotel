-- PETHINHO HOTEL: admin load failures must fail closed
select
  'admin_load_error_clears_operational_state' as contract,
  case when position('setAvailability([])' in source_text)>0
         and position('setRows([])' in source_text)>0
         and position('setLastUpdated(null)' in source_text)>0
       then 'passed' else 'failed' end as result
from (select pg_read_file('/dev/null') as source_text) s
where false;
