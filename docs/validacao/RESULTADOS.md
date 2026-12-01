# Validação final - 30/11/2026

Base: `a244a20` (merge #4). Código validado e scripts: `d8bde70`. Documentação e evidências acompanham este relatório em commit posterior. Ambiente: macOS, PostgreSQL 17.12, Node 26.10.0, Chrome automatizado por Playwright. O TODO preexistente foi preservado e complementado.

Screenshots, saídas brutas e PDFs recebidos ficam apenas no computador, ignorados pelo Git. O repositório publica este resumo e os scripts que permitem reproduzir a validação.

## Ambiente e correções

- Banco local `petmatch_apresentacao`: faltavam FOTO_ANIMAL e quatro colunas da view de pedidos. Migração transacional aplicada, sem apagar o volume e sem alterar os registros das 16 tabelas. Backup em `backups/antes-finalizacao.dump.local`, ignorado pelo Git.
- Resultado: 17 tabelas, oito fotos (106148 bytes), view com 19 colunas. Evidência: `banco-local.txt`.
- Trigger de peso corrigido para exclusão, medição nula, correção retroativa e desempate por data/Id. `validacao-peso.sql` verifica os casos diretamente no PostgreSQL e termina com ROLLBACK.
- Corrigida a divergência de fuso: PostgreSQL UTC criava pedidos do dia seguinte após 21h de Brasília e a API impedia decidir. Compose, padrão do banco e pool usam `America/Sao_Paulo`; e2e compara a data retornada com `today()`.
- Os 78 SQLs protegidos de `backend/src/api/sql/` não foram modificados.

## Checks executados

| Verificação | Resultado |
|---|---|
| Backend `npm test` | 149 aprovados, 10 arquivos; inclui 64 contratos de SQL |
| Backend `npm run build` | Aprovado |
| Backend `npm run lint` | Aprovado |
| E2e com banco isolado | 14 aprovados; 4 existentes + 10 cenários ampliados |
| Frontend `npm run build` | Aprovado; aviso de bundle de aproximadamente 588 kB |
| Frontend `npm run lint` | Sem erros; nove avisos de Fast Refresh |
| Instalação limpa | Seis scripts inicializados em volume próprio, porta 55433 |
| Migração reaplicada | Aprovada, sem sobrescrever fotos existentes |
| Roteiro `scripts/validar-isolado.sh` | Executado integralmente; log em `e2e-final.txt` |
| API local após atualização | `/health/database`, `/api/fotos` e `/api/catalogo`: HTTP 200 |

A primeira tentativa dos testes HTTP no sandbox falhou por `listen EPERM`; repetida com permissão de abertura de porta local, passou. Dois erros iniciais da nova suite foram resolvidos: expectativa de status para exclusão de prontuário (400 por operação proibida) e o defeito real de fuso. Falhas de seletores no ensaio do navegador foram corrigidas e não representam falhas da aplicação.

## Cobertura pela API e banco real

- CRUDs de abrigos, animais, prontuários (atualização), adotantes, doadores, voluntários, veterinários, vacinas, doações, atendimentos e feiras; leitura das 16 listas do snapshot.
- Equipe, participantes e aplicações com chaves compostas; exclusões proibidas por histórico; documentos com zeros à esquerda; e-mail único sem distinguir caixa; capacidade e transferência para Floripa lotado.
- Doação anônima e anonimização ao excluir doador; vacina incompatível, dose repetida, veterinário sem vínculo e participante fora da equipe.
- Peso retroativo, correção de data/peso, empate, peso nulo e exclusão da última medição; regressão adicional diretamente no SQL.
- Falha controlada de trigger durante atualização de prontuário, **depois** de inserir animal e criar prontuário: snapshots antes/depois idênticos, demonstrando rollback real.
- Solicitação cria/atualiza adotante; reprovação não adota; duplicidade e Neve reservada são recusadas. Aprovações simultâneas de Paçoca pela API: uma HTTP 201, demais HTTP 409, sem timeout; leitura subsequente funciona.
- Fotos: envio/substituição, comparação byte a byte, exclusão, remoção em cascata, inválido HTTP 400, excesso de tamanho HTTP 413. O limite de multipart é tratado antes da validação de domínio.
- HTTP 501 e 503 e contratos inválidos têm testes controlados/unitários; não foram simulados apagando SQL nem derrubando o banco local.

## Interface

`interface/resultado.json` registra uma execução completa do navegador, sem exceções JavaScript. Screenshots numerados acompanham as evidências.

- Abrigo: cadastro, edição, leitura e exclusão; coordenador associado.
- Animal/prontuário: cadastro, leitura, edição e exclusão com foto; rollback com observação de teste preserva formulário e não grava linhas parciais.
- Cadastros de adotantes, doadores e vacinas: criação, edição e exclusão.
- Equipe: inclusão/edição/remoção de voluntário, vínculo/edição/desvínculo de veterinário. A exclusão do cadastro global dessas pessoas é coberta pela API.
- Feira: cadastro com participante, edição e exclusão.
- Atendimento e aplicação: cadastro, edição e exclusão; peso exibido após correção.
- Doação: cadastro anônimo, edição e exclusão.
- Foto: envio/substituição, recarga, remoção, imagem alternativa e formato/tamanho inválidos.
- Views: catálogo, resumo público e pedidos vazios registrados em screenshots. Adoção de Amora solicitada/aprovada pela interface; erro simulado de catálogo/pedidos, catálogo vazio, carregamento e filtro de gatos verificados em `interface/adocao-resultado.json`.
- Snapshot completo e bytes da foto id=1 idênticos após reiniciar PostgreSQL isolado e API (`persistencia.txt`).

Os registros do ensaio pertencem apenas ao projeto `petmatch-validacao`. A sessão de abrigo é volátil: recarregar volta para Visitante; isso não perde os dados.

## Documentação e entrega

- PDF único com GitHub no início, integrantes, introdução, MER, modelo relacional, persistência e declaração de IA. A versão reformulada tem seis páginas A4 em retrato, no padrão da primeira entrega, renderizadas e inspecionadas; diagramas são vetoriais.
- Fonte editável `.drawio`, MER em Mermaid, exports SVG/PDF e gerador do documento estão versionados. Divergências dos modelos enviados foram registradas em `docs/diagramas/REVISAO.md`.
- Roteiro de dez minutos para **01/12/2026 às 14h**, com falas para os três integrantes e uma matriz requisito → implementação → evidência.
- Tempo do roteiro é estimado: o ensaio humano, a confirmação da aprovação do tema e a submissão no Aprender3 não foram realizados. Não há link da atividade nem comprovante disponível nesta sessão.
