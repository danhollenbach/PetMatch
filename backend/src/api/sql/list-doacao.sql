-- TODO: implementar doacao.list.
-- Objetivo: Ler TODAS as linhas de doacao, ordenadas pela chave id; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (id, cnpj_abrigo, documento_doador, valor, descricao, data, tipo).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * FROM Doacao ORDER BY id;

