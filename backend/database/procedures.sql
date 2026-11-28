-- =====================================================================
-- sp_decidir_pedido: aprova ou reprova um pedido pendente
-- No CRUD: usar no PATCH /adoption/:id/decisao para alterar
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