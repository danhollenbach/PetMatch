Atualizado em 30/11/2026.

Revisão após o merge do PR #4 (`a244a20`), sincronizado com `origin/main` em 30/11/2026. Nesta revisão foram conferidos histórico, código e os 78 arquivos SQL; builds, testes e operações no banco não foram reexecutados.

Situação atual: **as funcionalidades previstas estão implementadas; falta concluir a validação final e a entrega.** Banco com 16 tabelas do modelo + `FOTO_ANIMAL` (dado binário), 8 triggers, 3 views, 2 procedures e carga de demonstração com fotos. Todas as 78 consultas do backend estão implementadas em arquivos `.sql`, e a interface cobre o CRUD das tabelas, a adoção (várias tabelas), as views e as fotos. Faltam a validação manual pela interface, algumas demonstrações e a documentação final (PDF).

Guia técnico: [AGENTS.md](AGENTS.md). Execução: [README](README.md).

## Execução da finalização (30/11/2026)

Resultados detalhados: [relatório](docs/validacao/RESULTADOS.md). Apresentação confirmada pelo grupo: **01/12/2026 às 14h, aproximadamente 10 minutos**. Roteiro e correspondência com a especificação: [APRESENTACAO.md](docs/APRESENTACAO.md).

- [x] Banco local atualizado sem apagar dados: FOTO_ANIMAL, oito imagens e view de pedidos com 19 colunas; backup preservado fora do Git.
- [x] Instalação limpa em projeto Compose separado; migração reaplicável.
- [x] Corrigir trigger de peso e divergência UTC/Brasília que bloqueava decisões à noite.
- [x] Backend: 149 testes, build e lint; frontend: build e lint sem erros (avisos registrados).
- [x] 14 e2e com PostgreSQL real, incluindo rollback após gravações e decisões concorrentes pela API.
- [x] Ensaio automatizado de CRUDs pela interface, equipe, feira, atendimentos, aplicações, doações e fotos; evidências em docs/validacao/interface.
- [x] PDF final gerado e inspecionado, com diagramas editáveis, tipos alinhados ao SQL, GitHub e uso de IA.
- [x] Roteiro de 10 minutos com todos os integrantes e matriz de exigências da especificação.
- [ ] Ensaio humano cronometrado e confirmação da aprovação do tema.
- [ ] Submissão do PDF no Aprender3 e conferência do comprovante (link da atividade ainda não informado).

As seções abaixo preservam o checklist e os registros anteriores. Para resultados desta execução, prevalece o relatório vinculado acima; itens manuais não são considerados concluídos apenas por testes automatizados.

## Pendências

- [ ] Conferir o banco local após a sincronização: `FOTO_ANIMAL`, carga de fotos e definição atual de `vw_pedidos_detalhados`; o merge não reaplica scripts em volumes existentes.
- [ ] Testar manualmente todos os fluxos pela interface (seção 9).
- [ ] Demonstrar pela aplicação que uma falha na operação sobre várias tabelas não deixa gravação parcial (seção 5).
- [ ] Demonstrar decisões concorrentes de adoção pela aplicação (hoje testadas no `psql`).
- [ ] Ensaiar a instalação completa em um ambiente limpo, seguindo o README.
- [ ] Preparar exemplos de antes e depois para a apresentação (seção 6).
- [ ] Documentação final em PDF (seção 10).
- [ ] Confirmar a aprovação do tema, organizar a apresentação e submeter o PDF no Aprender3.

## Validações registradas no merge (30/11/2026)

Resultados trazidos pela documentação de `fe9e716`, preservados como registro anterior; não constituem uma nova execução nesta atualização.

- Backend: `npm run build` e `npm run lint` sem erros; 85 testes unitários/HTTP e 4 e2e com PostgreSQL real aprovados.
- Frontend: `npm run build` e `npm run lint` sem erros.
- Banco recriado do zero pelo Compose (seis scripts) e verificado pela API: CRUD de abrigos, animais, adotantes, doadores, vacinas, doações, atendimentos e aplicações; envio, substituição, leitura byte a byte e exclusão de fotos; exclusão de animal com foto; fotos preservadas após reiniciar o banco.

## Entregas do merge #4

- [x] `9abceb1`: tabela `FOTO_ANIMAL`, restrições de binário e carga com 8 imagens em `fotos.sql` (sexto script do Compose).
- [x] `f6be7db`: consultas de foto implementadas e novos `list-foto.sql` e `health-check.sql`. Total conferido: **78/78 arquivos com SQL**, sem pendências de implementação.
- [x] `5217788` e `f6d209f`: remoção dos resources antigos e do AppController de exemplo; foto e associações integradas ao fluxo de negócio.
- [x] `a8bbce5`: CRUD ampliado na interface, aba Cadastros e miniaturas das fotos armazenadas no banco.
- [x] `be7e386`: remoção do seletor de cor de destaque e simplificação do layout.
- [x] Remover a pendência anterior de HTTP 501 na exclusão de animal por falta de `delete-foto.sql`; a consulta agora está implementada. As restrições de histórico continuam válidas.

Controle das queries: 4 transações + 64 consultas das 16 tabelas + 2 chamadas de procedure + 3 views + 4 consultas de foto + 1 diagnóstico = **78**. `/api/dados` continua retornando 16 listas; os binários e os metadados de foto usam rotas próprias.

## 1. Banco reproduzível

- [x] PostgreSQL 17 no Docker Compose (`postgres:17-bookworm`), volume persistente, healthcheck, acesso em `127.0.0.1:5433`.
- [x] `.env.example` compartilhado pelo Compose e pelo NestJS; `.env` ignorado pelo Git.
- [x] Scripts versionados e executados em ordem em volume vazio: `schema.sql` → `triggers.sql` → `views.sql` → `procedures.sql` → `seed.sql` → `fotos.sql`.
- [x] Chave primária automática com `SERIAL` (requisito do trabalho).
- [x] README com configuração, inicialização, acesso, persistência e recriação do banco.

Critério de conclusão: outra pessoa consegue criar o banco a partir do repositório seguindo instruções explícitas.

Verificação local anterior ao PR #4, em 30/11/2026: API e Vite iniciados; `/health/database`, `/api/dados`, `/api/catalogo` e `/api/resumo-abrigos` responderam HTTP 200 pelo proxy. Foram observadas 16 listas, 23 animais no catálogo e 10 abrigos; o catálogo abriu com os dados reais e o pgAdmin conectou a `petmatch_apresentacao`. Isso não valida as fotos nem os novos fluxos do merge. Conferir o banco local antes do ensaio, preservando os dados; reiniciar o Compose não reaplica scripts.

## 2. Regras de integridade

- [x] CHECKs de status, espécie, sexo, tipos de doação e atendimento, CPF/CNPJ/CEP/UF, capacidade, peso, valor e dose.
- [x] Coerência entre data do pedido e data da decisão (`trg_pedido_data_decisao` preenche a data).
- [x] `ON DELETE` definido nas FKs (CASCADE, SET NULL ou RESTRICT conforme o histórico).
- [x] Prontuário 1:1 obrigatório por trigger; disponibilidade e aprovação de pedidos por triggers e índices únicos parciais.
- [x] E-mail do adotante único sem diferenciar maiúsculas (`ux_adotante_email`).
- [x] Índices em todas as FKs não cobertas por PK/UNIQUE.
- [x] Backend valida a entrada e traduz os erros do PostgreSQL (`23505`, `23503`, `23514`, `P0002`) para HTTP.
- [x] Regras verificadas pela API contra o PostgreSQL (duplicidade, referência, capacidade, histórico).

## 3. Camada de persistência e API

- [x] `DatabaseModule`/`DatabaseService` com pool do `pg`, diagnóstico em `/health/database`.
- [x] Todo o SQL em arquivos `backend/src/api/sql/*.sql` (78), carregados pelos catálogos `*.queries.ts`; sem ORM, query builder ou SQL em TypeScript.
- [x] Parâmetros `$1, $2, ...` em todas as consultas.
- [x] Transações com advisory lock e rollback em qualquer falha.
- [x] Fluxo único para todas as operações: controller → `DomainService` → `*.business.ts` → `UnitOfWork` → `QueryRunner` → `.sql`.
- [x] Resources de exemplo gerados pelo Nest removidos; só o `DomainModule` está ativo.
- [x] Alterações persistem após reiniciar a aplicação e o banco.

## 4. CRUD do domínio

| Área | Tabelas | Na interface |
| --- | --- | --- |
| Abrigos | ABRIGO | Cadastrar (barra superior), editar e excluir (painel) |
| Animais | ANIMAL, PRONTUARIO | Cadastrar, editar e excluir (painel e perfil) |
| Fotos | FOTO_ANIMAL | Enviar, substituir e remover (perfil); miniaturas no catálogo e painel |
| Adotantes | ADOTANTE | Painel → Cadastros; também pelo pedido de adoção |
| Pedidos | PEDIDO_ADOCAO | Solicitar (perfil), aprovar/reprovar (painel → Pedidos) |
| Doadores e doações | DOADOR, DOACAO | Painel → Cadastros; doar, editar e excluir doações |
| Voluntários | VOLUNTARIO, ATUA | Painel → Equipe |
| Veterinários | VETERINARIO, VINCULO | Painel → Equipe |
| Atendimentos | ATENDIMENTO | Perfil do animal: registrar, editar e excluir |
| Vacinação | VACINA, APLICACAO | Painel → Cadastros (catálogo); perfil: registrar, editar e excluir aplicações |
| Feiras | FEIRA_ADOCAO, PARTICIPA | Painel → Feiras |

- [x] Inclusão, leitura, atualização e exclusão onde aplicáveis; pedidos decididos e prontuários são histórico.
- [x] Associações com chaves compostas mantidas pelas rotas próprias.
- [x] Seletores com nomes, sem exigir IDs digitados.
- [ ] Conferir manualmente cada operação pela interface.

## 5. Funcionalidade envolvendo várias tabelas

Aprovação de adoção: `sp_decidir_pedido` trava animal e pedido; `trg_pedido_aprovado_adota_animal` marca o animal como adotado e reprova os outros pedidos pendentes, tudo na mesma transação.

- [x] Implementada no banco e chamada pela aplicação (`POST /api/pedidos-adocao/:id/decisao`), com ação na interface.
- [x] Concorrência testada no `psql` com duas sessões.
- [ ] Demonstrar pela aplicação que uma falha não deixa gravação parcial.

## 6. View, Procedure e Trigger

| Recurso | Objeto | Uso |
| --- | --- | --- |
| Triggers | prontuário obrigatório, pedidos, peso, capacidade | cadastro de animal, pedidos, atendimentos, capacidade do abrigo |
| Procedures | `sp_solicitar_adocao`, `sp_decidir_pedido` | `POST /api/pedidos-adocao` e `POST /api/pedidos-adocao/:id/decisao` |
| Views | `vw_animais_disponiveis`, `vw_resumo_abrigo`, `vw_pedidos_detalhados` | catálogo, página do abrigo, visão geral e aba Pedidos do painel |

- [x] Objetos versionados e usados pela aplicação.
- [ ] Preparar exemplos de antes e depois. A carga traz casos prontos: Paçoca com 3 pedidos pendentes, Neve reservada, Recanto Animal Floripa lotado.

## 7. Dado binário no banco

- [x] Tabela `FOTO_ANIMAL` com `BYTEA`, MIME, nome e limite de 5 MiB (CHECKs).
- [x] Envio validado (tipo, assinatura e tamanho), gravação, leitura e exclusão pela API e pela interface.
- [x] Carga com 8 fotos (`fotos.sql`, gerado de `backend/database/fotos/`).
- [x] Imagem recuperável do banco após reiniciar.

## 8. Interface gráfica

- [x] Navegação, listagens, formulários, exclusão com confirmação e explicação de dependências.
- [x] Mensagens de sucesso e erro compreensíveis; carregamento e listas vazias tratados.
- [x] Adoção, views e fotos integradas.
- [ ] Validação manual completa (seção 9).

## 9. Carga e verificação dos fluxos

- [x] Carga com pelo menos 10 registros nas tabelas principais e associações suficientes.
- [x] Animais e pedidos em situações diferentes (disponível, em tratamento, reservado, adotado; pendente, aprovado, reprovado).
- [x] Testes automatizados de regras, contratos HTTP, cliente do frontend e e2e com PostgreSQL real.
- [ ] Verificar cadastro, consulta, edição e exclusão de cada área da seção 4 pela interface, incluindo associações e chaves compostas.
- [ ] Conferir mensagens de duplicidade, referência inexistente, capacidade, histórico, e-mail sem distinção de maiúsculas e doações anônimas.
- [ ] Validar peso após atendimento retroativo, edição e exclusão; espécie/dose de vacina e participantes fora da equipe.
- [ ] Exercitar fotos no perfil, catálogo e painel: enviar, substituir, excluir, formato/tamanho inválidos e imagem alternativa; excluir animal permitido com e sem foto.
- [ ] Conferir as três views, seus filtros e a atualização após gravações; testar carregamento, erro e resultado vazio.
- [ ] Confirmar persistência após recarga/reinício e tratamento dos erros sem falso sucesso, perda do formulário ou envio duplicado.
- [ ] Registrar evidências do ensaio e reexecutar os checks após eventuais correções.
- [ ] Ensaiar a inicialização completa em um ambiente limpo.

## 10. Documentação e entrega

- [x] Introdução, MER, modelo relacional, script SQL e declaração inicial de IA no documento da primeira parte (`docs/`).
- [ ] Atualizar MER e modelo relacional: tipos (CPF/CNPJ/Documento como texto, Valor/Peso como NUMERIC), prontuário 1:1 obrigatório, regras de exclusão, e-mail único e a tabela `FOTO_ANIMAL`.
- [ ] Conferir PKs, FKs, unicidade e nulabilidade entre MER, modelo relacional e scripts.
- [ ] Criar o diagrama da camada de persistência para uma tabela (ex.: ANIMAL): tela → controller → serviço → negócio → acesso a dados → tabela.
- [ ] Complementar a declaração de uso de IA com os usos posteriores.
- [ ] Trocar a identificação para entrega final, inserir o link do GitHub no início e atualizar o SQL reproduzido.
- [ ] Disponibilizar os arquivos editáveis dos diagramas e conferir a legibilidade no PDF.
- [ ] Exportar o PDF final único e submeter no Aprender3.

A apresentação final está marcada para 1º e 3 de dezembro de 2026, e a avaliação exige o projeto funcionando.

Próximas prioridades: conferir o banco local após o merge → ensaiar CRUD, adoção, views e fotos pela interface → demonstrar rollback e concorrência pela aplicação → atualizar modelos/PDF → ensaiar e confirmar a entrega.
