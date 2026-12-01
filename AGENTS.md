# PetMatch: contexto para agentes

Trabalho de Banco de Dados (UnB). Sistema de adoção de animais: abrigos, animais, prontuários, vacinação, pedidos de adoção, doações, voluntários, veterinários e feiras. Entrega final em 01–03/12/2026. Requisitos do enunciado e andamento: `README.md` (topo) e `TODO.md`.

## Stack e execução

- PostgreSQL 17 no Docker Compose (`compose.yaml`, porta local 5433, credenciais no `.env` da raiz).
- Backend NestJS 12, ESM, Vitest, driver `pg` sem ORM (`backend/`). Notas sobre o Nest em `backend/AGENTS.md`.
- Frontend React + Vite (`frontend/`). Ele encaminha `/api` e `/health` para a API na porta `PORT` do `.env` da raiz (padrão 3000).
- Os scripts de `backend/database/` rodam só na criação de um volume vazio, nesta ordem: `schema.sql` → `triggers.sql` → `views.sql` → `procedures.sql` → `seed.sql` → `fotos.sql`. Para reaplicar: `docker compose down -v` (apaga os dados) e `docker compose up -d --wait`.
- Verificação: em `backend/`, `npm test`, `npm run build`, `npm run lint` e `npm run test:e2e` (este exige o banco).

## Banco (`backend/database/`)

- **schema.sql:** 16 tabelas do modelo (12 entidades e 4 associativas: ATUA, VINCULO, APLICACAO, PARTICIPA) e `FOTO_ANIMAL`, o dado binário.
  - CHECKs nomeados `ck_*`. Os valores permitidos são os mesmos de `frontend/src/types/db.ts`.
  - `ON DELETE`:
    - CASCADE: animal → prontuário, atendimentos, aplicações e pedidos; vínculos; feiras.
    - SET NULL: doador → doação, que fica anônima.
    - RESTRICT: abrigo com animais ou doações; veterinário com atendimentos; adotante com pedidos; vacina já aplicada.
  - Índices `ix_*` em todas as FKs.
  - Índices únicos: `ux_pedido_aprovado_por_animal`, `ux_pedido_pendente_por_adotante` e `ux_adotante_email` (este sobre `lower(email)`).
  - `FOTO_ANIMAL`: uma foto por animal (PK = FK `Id_animal`, `ON DELETE CASCADE`), `Dados BYTEA`, `Mime` (`ck_foto_mime`: JPEG/PNG), `Nome`, `Atualizada_em`; `ck_foto_tamanho` limita a 5 MiB. Fica fora do snapshot `/api/dados` e tem rotas próprias.
- **triggers.sql:**
  - Prontuário: criado automaticamente ao inserir um animal; não pode ser excluído sozinho.
  - Pedidos:
    - Todo pedido nasce `pendente` e só para animal `disponivel`.
    - Ao aprovar, o animal vira `adotado` e os outros pedidos pendentes dele são reprovados.
    - A data de decisão é preenchida automaticamente.
  - Peso: o prontuário recebe o peso do atendimento mais recente.
  - Capacidade: o abrigo não aceita mais animais do que comporta; a capacidade não pode ficar abaixo da ocupação.
  - Erros de regra usam `RAISE` com `check_violation` (23514) e mensagem em português.
- **procedures.sql:**
  - `sp_solicitar_adocao(cpf, email, nome, telefone, id_animal, INOUT p_id_pedido)`: cadastra ou atualiza o adotante e abre o pedido.
  - `sp_decidir_pedido(id, decisao)`: trava animal e pedido nessa ordem e decide. Se o pedido não existe, o erro é `no_data_found` (P0002).
- **views.sql:** `vw_animais_disponiveis` (catálogo), `vw_resumo_abrigo` (ocupação, pendentes, arrecadação, próxima feira), `vw_pedidos_detalhados`. Consultadas pelas rotas `GET /api/catalogo`, `/api/resumo-abrigos` e `/api/abrigos/:cnpj/pedidos` (arquivos `sql/view-*.sql`, catálogo `view.queries.ts`, leitura via `DomainRepository.view`, que normaliza NUMERIC e DATE). No frontend, os hooks de `src/store/views.ts` recarregam essas rotas a cada novo snapshot e alimentam o catálogo, a página do abrigo, a visão geral, o contador e a aba de pedidos do painel.
- **seed.sql:** baseado nos dados do protótipo do frontend, com pelo menos 10 linhas por tabela principal. Por causa dos triggers, insere pedidos como pendentes e decide depois com `UPDATE`, e completa os prontuários com `UPDATE`. Exige banco vazio.
- **fotos.sql:** gerado por `fotos/gerar.py` a partir das imagens de `backend/database/fotos/` (`<id_animal>-<nome>.jpg|png`); grava os bytes com `decode(..., 'base64')`. Hoje são 8 fotos ilustradas; para usar fotos reais, troque os arquivos e rode `python3 backend/database/fotos/gerar.py --somente-sql`.

## Backend (`backend/src/api`)

Fluxo de toda operação, inclusive a foto: controller (`/api/...`) → `DomainService` → funções `*.business.ts` → `UnitOfWork` → `QueryRunner` → `DatabaseService`.

- Controllers só leem parâmetros e corpo. O `DomainService` valida a entrada (`validateCommand`, `validatePhoto`) antes de abrir a transação, escolhe a função de negócio e declara as consultas que ela usa. A lógica fica nos `*.business.ts` (`animals`, `adoption`, `clinical`, `team`, `crud`, `photo`).
- **Todo SQL está em `src/api/sql/*.sql`**, inclusive o diagnóstico (`health-check.sql`). Não há ORM, query builder nem SQL em strings TypeScript; os catálogos `*.queries.ts` só carregam os arquivos. Mantenha assim ao criar operações novas: novo arquivo `.sql` + entrada no catálogo + função de negócio.

- **Transações:** cada operação abre uma transação com advisory lock exclusivo e lê as 16 tabelas inteiras (o snapshot). As regras rodam sobre esse snapshot, e só então o serviço grava.
- **O serviço não repete o que o banco faz:**
  - Criar animal: insere o animal, relê o prontuário criado pelo trigger (`u.refresh`) e o atualiza.
  - Excluir animal: apaga a foto (`deletePhoto`) e o animal; o prontuário sai em cascata (`u.discard` tira a linha do snapshot).
  - Solicitar e decidir pedido: chamam as procedures e depois releem as tabelas alteradas.
  - O serviço valida antes só para dar mensagens melhores.
- **Erros:** `query-runner.ts` traduz os erros do PostgreSQL em HTTP. Exceções dos triggers viram 409 com a mensagem original; P0002 vira 404; os índices `ux_*` têm mensagens próprias.
- **Testes:** os unitários usam um executor simulado em `backend/test/business.fixture.ts`, que imita os triggers e procedures usados. Uma regra nova no banco que o serviço passe a usar precisa ser imitada lá também.

### SQL do backend (`backend/src/api/sql/`)

Escrito à mão pelo grupo (é o trabalho da disciplina); todos os 78 arquivos estão implementados. Cada arquivo começa com comentários de finalidade, parâmetros e retorno. Não altere esses arquivos sem pedido explícito. `sql-loader.ts` lê os arquivos na inicialização; arquivos vazios/somente comentados viram string vazia e geram 501 `SQL_NOT_IMPLEMENTED`; arquivo ausente falha na inicialização. Os testes de pendência usam mock do carregador. O Nest copia os assets para `dist/api/sql/`; reinicie a API após editar SQL, mesmo em watch.

| Arquivo | Entradas | Contrato |
| --- | --- | --- |
| `sql/*-transaction.sql` → `transactionQueries` | begin, lock, commit, rollback | `BEGIN` em READ COMMITTED; `pg_advisory_xact_lock` com uma chave constante |
| `sql/<operação>-<tabela>.sql` → `sql` | 16 tabelas × list/insert/update/delete | ver abaixo |
| `sql/call-sp-*.sql` | `CALL` das 2 procedures | solicitar devolve 1 linha com `p_id_pedido`; decidir não precisa devolver linhas |
| `sql/*-foto.sql` → `photoQueries` | list, get, save, delete | `list`: `id_animal` e `versao` (ms de `atualizada_em`), sem bytes; `get`: 0..1 linha com `dados`, `mime`, `nome`; `save`: upsert (`ON CONFLICT`) devolvendo 1 linha; `delete`: idempotente |
| `sql/view-*.sql` → `viewQueries` | 3 views | `SELECT` da view; `pedidos` filtra por `$1` = CNPJ |
| `sql/health-check.sql` | diagnóstico | 1 linha; usado na inicialização e em `/health/database` |

Contrato das consultas de tabela:
- A ordem dos parâmetros vem de `fields()` em `domain.queries.ts`, que segue a ordem das colunas em `schema.ts`.
- `list`: `SELECT` de todas as colunas, ordenado pela chave primária, sem filtros nem joins.
- `insert`: as colunas sem o `id` SERIAL, com `RETURNING *`.
- `update`: as colunas mutáveis seguidas da chave completa, com `RETURNING *`.
- `delete`: a chave completa, com `RETURNING *`.
- As três escritas precisam afetar e devolver exatamente uma linha.
- Não são usadas pelo serviço: `prontuario.insert`, `prontuario.delete` e `pedido_adocao.insert`/`update`/`delete`.

## API (base `/api`)

- **Leitura e CRUD genérico:**
  - `GET /dados` devolve o snapshot com as 16 listas.
  - Views: `GET /catalogo`, `GET /resumo-abrigos`, `GET /abrigos/:cnpj/pedidos`.
  - Fotos existentes: `GET /fotos` (`[{id_animal, versao}]`, usado nas miniaturas).
  - `GET`, `POST`, `PUT` e `DELETE /:recurso[/:chave]`, em que o recurso é um de: `abrigos`, `animais`, `adotantes`, `pedidos-adocao`, `doadores`, `doacoes`, `voluntarios`, `veterinarios`, `prontuarios`, `atendimentos`, `vacinas`, `feiras`.
- **Corpos compostos:**
  - `POST /abrigos`: `{abrigo, gestor}`.
  - `POST/PUT /animais`: `{animal, prontuario}`.
  - `POST /pedidos-adocao`: `{adotante, id_animal}`.
  - `POST /pedidos-adocao/:id/decisao`: `{decisao}`.
  - `/doacoes`: `{doacao, doador|null}`.
  - `/feiras`: `{feira, participantes[]}`.
- **Associações:**
  - `PUT` e `DELETE /abrigos/:cnpj/equipe/(voluntarios|veterinarios)[/:cpf]`.
  - `/prontuarios/:id/aplicacoes[/:vacina/:dose]`.
  - `/feiras/:id/participantes`.
- **Foto:** `PUT`, `GET` e `DELETE /animais/:id/foto` (multipart, campo `foto`, JPEG ou PNG de até 5 MiB; o `GET` devolve os bytes com o `Content-Type` gravado).
- **Códigos HTTP:** 400 entrada inválida, 404 não encontrado, 409 regra ou conflito, 501 SQL pendente, 503 banco indisponível ou retorno fora do contrato.

## Pendências principais

1. Documentação final no PDF: MER e modelo relacional atualizados (incluindo `FOTO_ANIMAL`), diagrama da camada de persistência, declaração de uso de IA e o link do GitHub.
2. Demonstrações pela interface: rollback de operação em várias tabelas e decisões concorrentes (hoje verificadas no `psql`).

## Convenções

- Commits: `tipo(escopo): Ação`, com tipo feat, refat, fix ou docs, verbo em português e inicial maiúscula. Sem emoji e sem coautoria ou atribuição a IA.
- Os PRs #1 (`feat/schema-integridade`) e #2 (`feat/objetos-sql`) já estão integrados à `main`.
- Objetos SQL: funções `fn_`, triggers `trg_`, views `vw_` e procedures `sp_`. O cabeçalho de cada objeto diz onde ele é usado no CRUD.
