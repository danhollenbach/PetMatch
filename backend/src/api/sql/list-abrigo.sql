-- TODO: implementar abrigo.list.
-- Objetivo: Ler TODAS as linhas de abrigo, ordenadas pela chave cnpj; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (cnpj, nome, telefone, capacidade, logradouro, cep, uf, cidade).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * FROM Abrigo ORDER BY cnpj; 
