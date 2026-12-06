-- Verifica que os guards operacionais usam as colunas reais do schema DEV.
-- Evita regressões que troquem services.active/accommodations.active por is_active.
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='public' AND table_name='services' AND column_name='active'
  ) THEN
    RAISE EXCEPTION 'services.active is required';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='public' AND table_name='accommodations' AND column_name='active'
  ) THEN
    RAISE EXCEPTION 'accommodations.active is required';
  END IF;
  RAISE NOTICE 'pethinho_operational_active_column_contract_passed';
END $$;