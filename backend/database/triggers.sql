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
        RAISE EXCEPTION 'Todo pedido de adoção começa como pendente.'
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
    -- Recalcula inclusive exclusão, peso nulo, retroativos e datas empatadas.
    -- O maior Id desempata medições na mesma data, como no serviço.
    UPDATE PRONTUARIO
       SET Peso = (
           SELECT Peso
             FROM ATENDIMENTO
            WHERE Id_prontuario = PRONTUARIO.Id
              AND Peso IS NOT NULL
            ORDER BY Data DESC, Id DESC
            LIMIT 1
       )
     WHERE Id = CASE WHEN TG_OP = 'DELETE' THEN OLD.Id_prontuario ELSE NEW.Id_prontuario END
        OR (TG_OP = 'UPDATE' AND Id = OLD.Id_prontuario);

    RETURN NULL; -- trigger AFTER: o valor de retorno é ignorado
END;
$$;

CREATE TRIGGER trg_atendimento_atualiza_peso
AFTER INSERT OR UPDATE OR DELETE ON ATENDIMENTO
FOR EACH ROW
EXECUTE FUNCTION fn_atendimento_atualiza_peso();

-- =====================================================================
-- ANIMAL: respeitar a capacidade do abrigo
-- Ocupa vaga todo animal que não está adotado. Bloqueia o cadastro, a
-- transferência ou a volta de um animal adotado quando o abrigo está lotado.
-- No CRUD: POST /api/animais e PUT /api/animais/:id (status ou abrigo)
-- =====================================================================

CREATE FUNCTION fn_animal_respeita_capacidade() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    v_capacidade ABRIGO.Capacidade%TYPE;
    v_ocupacao   INT;
BEGIN
    IF NEW.Status = 'adotado' THEN
        RETURN NEW; -- não ocupa vaga
    END IF;

    -- No UPDATE, só verifica se o animal passa a ocupar vaga neste abrigo
    IF TG_OP = 'UPDATE'
       AND OLD.Status <> 'adotado'
       AND OLD.CNPJ_abrigo = NEW.CNPJ_abrigo THEN
        RETURN NEW;
    END IF;

    -- FOR UPDATE: cadastros simultâneos no mesmo abrigo entram em fila
    SELECT Capacidade INTO v_capacidade
      FROM ABRIGO
     WHERE CNPJ = NEW.CNPJ_abrigo
       FOR UPDATE;

    IF NOT FOUND THEN
        RETURN NEW; -- abrigo inexistente: a FK é quem reclama
    END IF;

    SELECT COUNT(*) INTO v_ocupacao
      FROM ANIMAL
     WHERE CNPJ_abrigo = NEW.CNPJ_abrigo
       AND Status <> 'adotado'
       AND Id <> NEW.Id;

    IF v_ocupacao >= v_capacidade THEN
        RAISE EXCEPTION 'O abrigo está lotado (%/%).', v_ocupacao, v_capacidade
            USING ERRCODE = 'check_violation';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_animal_respeita_capacidade
BEFORE INSERT OR UPDATE OF Status, CNPJ_abrigo ON ANIMAL
FOR EACH ROW EXECUTE FUNCTION fn_animal_respeita_capacidade();

-- =====================================================================
-- ABRIGO: a capacidade não pode ficar menor que a ocupação atual
-- No CRUD: PUT /api/abrigos/:cnpj
-- =====================================================================

CREATE FUNCTION fn_abrigo_capacidade_minima() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    v_ocupacao INT;
BEGIN
    SELECT COUNT(*) INTO v_ocupacao
      FROM ANIMAL
     WHERE CNPJ_abrigo = NEW.CNPJ
       AND Status <> 'adotado';

    IF NEW.Capacidade < v_ocupacao THEN
        RAISE EXCEPTION 'A capacidade não pode ser menor que a ocupação atual (%).', v_ocupacao
            USING ERRCODE = 'check_violation';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_abrigo_capacidade_minima
BEFORE UPDATE OF Capacidade ON ABRIGO
FOR EACH ROW EXECUTE FUNCTION fn_abrigo_capacidade_minima();
