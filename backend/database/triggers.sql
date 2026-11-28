-- Triggers do PetMatch. Executado depois de schema.sql (02-triggers.sql no Compose).
-- Nomes: funções fn_*, triggers trg_*. Triggers do mesmo evento disparam
-- em ordem alfabética do nome.

-- =====================================================================
-- ANIMAL 1:1 PRONTUARIO (obrigatório)
-- Todo animal nasce com um prontuário, e o prontuário só pode ser
-- removido junto com o animal (pelo ON DELETE CASCADE).
-- =====================================================================

CREATE FUNCTION fn_animal_cria_prontuario() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    -- Data_abertura assume o DEFAULT (data atual)
    INSERT INTO PRONTUARIO (Id_animal) VALUES (NEW.Id);
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_animal_cria_prontuario
AFTER INSERT ON ANIMAL
FOR EACH ROW EXECUTE FUNCTION fn_animal_cria_prontuario();

CREATE FUNCTION fn_prontuario_bloqueia_exclusao() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    -- Na exclusão em cascata o animal já foi removido; fora dela, bloqueia.
    IF EXISTS (SELECT 1 FROM ANIMAL WHERE Id = OLD.Id_animal) THEN
        RAISE EXCEPTION 'O prontuário % só pode ser excluído junto com o animal %.',
            OLD.Id, OLD.Id_animal
            USING ERRCODE = 'restrict_violation';
    END IF;
    RETURN OLD;
END;
$$;

CREATE TRIGGER trg_prontuario_bloqueia_exclusao
BEFORE DELETE ON PRONTUARIO
FOR EACH ROW EXECUTE FUNCTION fn_prontuario_bloqueia_exclusao();

-- =====================================================================
-- PEDIDO_ADOCAO: data de decisão automática
-- Ao aprovar ou reprovar um pedido sem informar a data, usa a data atual.
-- =====================================================================

CREATE FUNCTION fn_pedido_data_decisao() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.Status <> 'pendente' AND NEW.Data_decisao IS NULL THEN
        NEW.Data_decisao := CURRENT_DATE;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_pedido_data_decisao
BEFORE INSERT OR UPDATE OF Status ON PEDIDO_ADOCAO
FOR EACH ROW EXECUTE FUNCTION fn_pedido_data_decisao();
