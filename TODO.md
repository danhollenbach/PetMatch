Atualizado em 30/11/2026.

Situação atual: **a aplicação está completa e funcionando com persistência real.** Banco com 16 tabelas do modelo + `FOTO_ANIMAL` (dado binário), 8 triggers, 3 views, 2 procedures e carga de demonstração com fotos. Todas as 78 consultas do backend estão implementadas em arquivos `.sql`, e a interface cobre o CRUD das tabelas, a adoção (várias tabelas), as views e as fotos. Faltam a validação manual pela interface, algumas demonstrações e a documentação final (PDF).

Guia técnico: [AGENTS.md](AGENTS.md). Execução: [README](README.md).

## Pendências

- [ ] Testar manualmente todos os fluxos pela interface (seção 9).
- [ ] Demonstrar pela aplicação que uma falha na operação sobre várias tabelas não deixa gravação parcial (seção 5).
- [ ] Demonstrar decisões concorrentes de adoção pela aplicação (hoje testadas no `psql`).
- [ ] Ensaiar a instalação completa em um ambiente limpo, seguindo o README.
- [ ] Preparar exemplos de antes e depois para a apresentação (seção 6).
- [ ] Documentação final em PDF (seção 10).
- [ ] Confirmar a aprovação do tema, organizar a apresentação e submeter o PDF no Aprender3.

## Verificação mais recente (30/11/2026)

- Backend: `npm run build` e `npm run lint` sem erros; 85 testes unitários/HTTP e 4 e2e com PostgreSQL real aprovados.
- Frontend: `npm run build` e `npm run lint` sem erros.
- Banco recriado do zero pelo Compose (seis scripts) e verificado pela API: CRUD de abrigos, animais, adotantes, doadores, vacinas, doações, atendimentos e aplicações; envio, substituição, leitura byte a byte e exclusão de fotos; exclusão de animal com foto; fotos preservadas após reiniciar o banco.

## 1. Banco reproduzível

- [x] PostgreSQL 17 no Docker Compose (`postgres:17-bookworm`), volume persistente, healthcheck, acesso em `127.0.0.1:5433`.
- [x] `.env.example` compartilhado pelo Compose e pelo NestJS; `.env` ignorado pelo Git.
- [x] Scripts versionados e executados em ordem em volume vazio: `schema.sql` → `triggers.sql` → `views.sql` → `procedures.sql` → `seed.sql` → `fotos.sql`.
- [x] Chave primária automática com `SERIAL` (requisito do trabalho).
- [x] README com configuração, inicialização, acesso, persistência e recriação do banco.

Critério de conclusão: outra pessoa consegue criar o banco a partir do repositório seguindo instruções explícitas.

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
- [ ] Verificar cadastro, consulta, edição e exclusão pela interface.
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
