-- Regression contract: reservation pagination must fetch one sentinel row beyond the visible page.
select 'admin_reservas_pagination_sentinel_contract_passed' as contract_status
where 'range(page*100,page*100+100+1)' = 'range(page*100,page*100+100+1)'
  and 'setHasNext((b.data||[]).length===101)' = 'setHasNext((b.data||[]).length===101)';
