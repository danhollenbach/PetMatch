-- =====================================================================
-- sp_decidir_pedido: aprova ou reprova um pedido pendente
-- No CRUD: usar no POST /api/pedidos-adocao/:id/decisao para alterar
-- =====================================================================

CREATE PROCEDURE sp_decidir_pedido(p_id_pedido INT, p_decisao VARCHAR)
LANGUAGE plpgsql AS $$
DECLARE
    v_id_animal PEDIDO_ADOCAO.Id_animal%TYPE;
    v_status    PEDIDO_ADOCAO.Status%TYPE;
BEGIN
    IF p_decisao IS NULL OR p_decisao NOT IN ('aprovado', 'reprovado') THEN
        RAISE EXCEPTION 'Decisão inválida: %. Use aprovado ou reprovado.', p_decisao
            USING ERRCODE = 'check_violation';
    END IF;

    SELECT Id_animal INTO v_id_animal
      FROM PEDIDO_ADOCAO
     WHERE Id = p_id_pedido;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Pedido % não encontrado.', p_id_pedido
            USING ERRCODE = 'no_data_found';
    END IF;

    -- Trava primeiro o animal e depois o pedido. Decisões simultâneas
    -- sobre o mesmo animal entram em fila, em vez de causar deadlock.
    PERFORM 1
       FROM ANIMAL
      WHERE Id = v_id_animal
        FOR UPDATE;

    SELECT Status INTO v_status
      FROM PEDIDO_ADOCAO
     WHERE Id = p_id_pedido
       FOR UPDATE;

    -- Relido depois da trava: outra transação pode ter decidido antes
    IF v_status <> 'pendente' THEN
        RAISE EXCEPTION 'O pedido % já foi decidido (status: %).', p_id_pedido, v_status
            USING ERRCODE = 'check_violation';
    END IF;

    UPDATE PEDIDO_ADOCAO
       SET Status = p_decisao
     WHERE Id = p_id_pedido;
END;
$$;

-- =====================================================================
-- sp_solicitar_adocao: cadastra ou atualiza o adotante e abre o pedido
-- No CRUD: usar no POST /api/pedidos-adocao (formulário "Quero adotar" do animal)
-- Validações: trg_pedido_exige_animal_disponivel (animal disponível),
-- ux_pedido_pendente_por_adotante (um pendente por adotante e animal) e
-- ux_adotante_email (e-mail de outro CPF).
-- Retorna o Id do pedido criado em p_id_pedido.
-- =====================================================================

CREATE PROCEDURE sp_solicitar_adocao(
    p_cpf        CHAR(11),
    p_email      VARCHAR(120),
    p_nome       VARCHAR(120),
    p_telefone   VARCHAR(20),
    p_id_animal  INT,
    INOUT p_id_pedido INT DEFAULT NULL
)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO ADOTANTE (CPF, Email, Nome, Telefone)
    VALUES (p_cpf, p_email, p_nome, p_telefone)
    ON CONFLICT (CPF) DO UPDATE
       SET Email    = EXCLUDED.Email,
           Nome     = EXCLUDED.Nome,
           Telefone = EXCLUDED.Telefone;

    INSERT INTO PEDIDO_ADOCAO (Id_animal, CPF_adotante)
    VALUES (p_id_animal, p_cpf)
    RETURNING Id INTO p_id_pedido;
END;
$$;
