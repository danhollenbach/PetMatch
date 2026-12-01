-- Auditoria somente leitura para apresentação e registro de evidências.
SELECT version();
SELECT current_database(), current_setting('TimeZone') AS fuso, CURRENT_DATE;
SELECT relname AS tabela, n_live_tup AS estimativa_linhas FROM pg_stat_user_tables ORDER BY relname;
SELECT 'abrigo' AS tabela,count(*) FROM abrigo UNION ALL
SELECT 'animal',count(*) FROM animal UNION ALL SELECT 'adotante',count(*) FROM adotante UNION ALL
SELECT 'doador',count(*) FROM doador UNION ALL SELECT 'doacao',count(*) FROM doacao UNION ALL
SELECT 'voluntario',count(*) FROM voluntario UNION ALL SELECT 'veterinario',count(*) FROM veterinario UNION ALL
SELECT 'vacina',count(*) FROM vacina UNION ALL SELECT 'prontuario',count(*) FROM prontuario UNION ALL
SELECT 'atendimento',count(*) FROM atendimento UNION ALL SELECT 'pedido_adocao',count(*) FROM pedido_adocao UNION ALL
SELECT 'feira_adocao',count(*) FROM feira_adocao UNION ALL SELECT 'foto_animal',count(*) FROM foto_animal;
SELECT count(*) AS fotos, sum(octet_length(dados)) AS bytes FROM foto_animal;
SELECT column_name FROM information_schema.columns WHERE table_name='vw_pedidos_detalhados' ORDER BY ordinal_position;
SELECT a.nome,a.status,count(p.id) FILTER(WHERE p.status='pendente') AS pedidos_pendentes
FROM animal a LEFT JOIN pedido_adocao p ON p.id_animal=a.id WHERE a.nome IN ('Paçoca','Neve') GROUP BY a.id;
SELECT nome,ocupacao,capacidade,vagas_livres FROM vw_resumo_abrigo WHERE nome='Recanto Animal Floripa';
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' ORDER BY tablename,indexname;
