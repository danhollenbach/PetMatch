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

-- =====================================================================
-- PEDIDO_ADOCAO: todo pedido nasce pendente e só para animal disponível
-- =====================================================================
CREATE FUNCTION fn_pedido_exige_animal_disponivel() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    v_status ANIMAL.Status%TYPE;
BEGIN
    IF NEW.Status <> 'pendente' THEN
        RAISE EXCEPTION 'Todo pedido de adoação começa como pendente.'
            USING ERRCODE = 'check_violation';
    END IF;

    -- impede que o status do animal mude até o fim da transação
    SELECT Status INTO v_status
    FROM ANIMAL
    WHERE Id = NEW.Id_animal
    FOR SHARE;

    -- Animal inexistente: a FK é quem reclama
    IF FOUND AND v_status <> 'disponivel' THEN
        RAISE EXCEPTION 'O animal % não está disponível para adoção (status: %)',
            NEW.Id_animal, v_status
            USING ERRCODE = 'check_violation';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_pedido_exige_animal_disponivel
BEFORE INSERT ON PEDIDO_ADOCAO
FOR EACH ROW EXECUTE FUNCTION fn_pedido_exige_animal_disponivel();

-- =====================================================================
-- PEDIDO_ADOCAO: aprovação adota o animal e reprova os outros pedidos
-- =====================================================================

CREATE FUNCTION fn_pedido_aprovado_adota_animal() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    v_status ANIMAL.Status%TYPE;
BEGIN
    -- FOR UPDATE: duas aprovações simultâneas do mesmo animal esperam uma pela outra
    SELECT Status INTO v_status
      FROM ANIMAL
     WHERE Id = NEW.Id_animal
       FOR UPDATE;

    IF v_status NOT IN ('disponivel', 'reservado') THEN
        RAISE EXCEPTION 'O animal % não pode ser adotado (status: %).',
            NEW.Id_animal, v_status
            USING ERRCODE = 'check_violation';
    END IF;

    UPDATE ANIMAL
       SET Status = 'adotado'
     WHERE Id = NEW.Id_animal;

    UPDATE PEDIDO_ADOCAO
       SET Status = 'reprovado',
           Data_decisao = NEW.Data_decisao
     WHERE Id_animal = NEW.Id_animal
       AND Status = 'pendente'
       AND Id <> NEW.Id;

    RETURN NULL; -- trigger AFTER: o valor de retorno é ignorado
END;
$$;

CREATE TRIGGER trg_pedido_aprovado_adota_animal
AFTER UPDATE OF Status ON PEDIDO_ADOCAO
FOR EACH ROW
WHEN (OLD.Status = 'pendente' AND NEW.Status = 'aprovado')
EXECUTE FUNCTION fn_pedido_aprovado_adota_animal();
    
-- =====================================================================
-- ATENDIMENTO: o peso aferido vira o peso atual do prontuário
-- Só vale para o atendimento mais recente com peso; um registro
-- retroativo não sobrescreve um peso mais novo.
-- =====================================================================

CREATE FUNCTION fn_atendimento_atualiza_peso() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE PRONTUARIO
       SET Peso = NEW.Peso
     WHERE Id = NEW.Id_prontuario
       AND NOT EXISTS (
           SELECT 1
             FROM ATENDIMENTO
            WHERE Id_prontuario = NEW.Id_prontuario
              AND Peso IS NOT NULL
              AND Id <> NEW.Id
              AND Data > NEW.Data
       );

    RETURN NULL; -- trigger AFTER: o valor de retorno é ignorado
END;
$$;

CREATE TRIGGER trg_atendimento_atualiza_peso
AFTER INSERT OR UPDATE OF Peso, Data ON ATENDIMENTO
FOR EACH ROW
WHEN (NEW.Peso IS NOT NULL)
EXECUTE FUNCTION fn_atendimento_atualiza_peso();