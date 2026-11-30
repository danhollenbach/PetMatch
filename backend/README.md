# PetMatch — Backend (NestJS + PostgreSQL)

API do PetMatch em NestJS (ESM, Vitest), acessando o PostgreSQL pelo driver `pg`,
**sem ORM**: todo o SQL fica em arquivos `.sql`. Configuração do banco, `.env` e
execução completa: [README da raiz](../README.md). Contrato das consultas e
rotas: [AGENTS.md](../AGENTS.md).

```bash
npm ci
npm run start:dev    # API em http://localhost:$PORT (padrão 3000)
```

## Estrutura

```text
database/              scripts do banco, executados pelo Compose em volume vazio
  schema.sql             16 tabelas do modelo + FOTO_ANIMAL (BYTEA), CHECKs, FKs e índices
  triggers.sql           prontuário, pedidos de adoção, peso e capacidade
  views.sql              vw_animais_disponiveis, vw_resumo_abrigo, vw_pedidos_detalhados
  procedures.sql         sp_solicitar_adocao, sp_decidir_pedido
  seed.sql               carga de demonstração (≥ 10 linhas nas tabelas principais)
  fotos.sql              fotos da carga, gerado por fotos/gerar.py
src/
  main.ts, app.module.ts inicialização e configuração (.env da raiz)
  config/                validação das variáveis de ambiente
  database/              pool do pg, DatabaseService e GET /health/database
  api/
    domain.controller.ts rotas /api/... (CRUD, views, associações, decisão de pedidos)
    photo.controller.ts  rotas /api/animais/:id/foto
    domain.service.ts    valida a entrada e abre a transação com as funções de negócio
    *.business.ts        regras de negócio de cada área (abrigo/animal, adoção, clínica, equipe/feiras, doações, foto)
    repository.ts        DomainRepository (snapshot + views) e UnitOfWork (escritas)
    query-runner.ts      transação, preflight de SQL pendente e tradução de erros do PostgreSQL
    *.queries.ts         catálogos que carregam os arquivos .sql
    sql/                 78 consultas, uma por arquivo
    schema.ts, model.ts  colunas, tipos e validação de cada tabela
test/                  fixture do executor simulado e testes e2e
```

## Fluxo de uma operação

```text
controller → DomainService → função de *.business.ts → UnitOfWork → QueryRunner → sql/<arquivo>.sql
```

1. O controller só lê parâmetros e corpo da requisição.
2. O `DomainService` valida a entrada e escolhe a função de negócio e as consultas necessárias.
3. O `QueryRunner` confere se todas essas consultas existem (senão responde 501),
   abre a transação (`begin-transaction.sql` + `lock-transaction.sql`) e o
   `DomainRepository` lê o snapshot das 16 tabelas.
4. A função de negócio aplica as regras sobre o snapshot e grava pelo `UnitOfWork`,
   que executa os arquivos `insert-`/`update-`/`delete-*.sql` com parâmetros `$1, $2, ...`.
5. `commit-transaction.sql` confirma; qualquer erro executa `rollback-transaction.sql`
   e é traduzido para HTTP (400, 404, 409, 501, 503).

Ao editar um `.sql`, reinicie a API: os arquivos são lidos uma vez na inicialização.

## Verificação

```bash
npm run build
npm test            # unitários e contratos HTTP, sem banco
npm run lint
npm run test:e2e    # exige o PostgreSQL do Compose com a carga
```
