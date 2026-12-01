-- Somente no banco isolado: falha após inserir ANIMAL e abrir PRONTUARIO.
CREATE FUNCTION fn_validacao_falha() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NEW.Observacoes = 'VALIDACAO_ROLLBACK' THEN
   RAISE EXCEPTION 'Falha controlada de validação: operação revertida.' USING ERRCODE='check_violation';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_validacao_falha BEFORE UPDATE ON PRONTUARIO
FOR EACH ROW EXECUTE FUNCTION fn_validacao_falha();
