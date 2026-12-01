# Diretrizes do Projeto de Banco de Dados

## Datas Importantes 📝
- ~~**15/10:** Apresentar o tema do projeto e os membros dos grupos.~~
- ~~**17/11:** Entrega da primeira parte do projeto.~~
- **01/12 e 03/12:** Entrega e Apresentação final do projeto.

## Regras Gerais
- [ ] O modelo deve ter no mínimo **10 entidades**.
- [ ] Cada tabela deve conter uma quantidade de dados suficiente para demonstrar o funcionamento dos relacionamentos, das restrições de integridade, das consultas e das funcionalidades implementadas. As principais tabelas do sistema deverão possuir **pelo menos 10 registros**, salvo quando a natureza dos dados justificar quantidade inferior.
- [ ] O **CRUD** deve estar funcionando plenamente.
### obs.
- É permitido utilizar qualquer SGBD relacional.
- É permitido utilizar qualquer linguagem de programação para o CRUD, porém é obrigatório o desenvolvimento de uma **interface gráfica** para o usuário leigo ter acesso ao sistema.

## Entregas do Projeto

### Entrega da Primeira Parte
- [ ] Introdução.
- [ ] Modelo de Entidade Relacionamento (usando alguma ferramenta de modelagem).
- [ ] Modelo Relacional (usando alguma ferramenta de modelagem).
- [ ] O script SQL que gerou o banco de dados.
- [ ] A indicação do uso de IA.

### Entrega Final
- [ ] Introdução.
- [ ] Modelo de Entidade Relacionamento (usando alguma ferramenta de modelagem).
- [ ] Modelo Relacional (usando alguma ferramenta de modelagem).
- [ ] O script SQL que gerou o banco de dados.
  - [ ] *Requisito:* Na implementação de pelo menos uma tabela, usar um gerador de chave primária automático do SGBD selecionado.
- [ ] A construção da camada de persistência. Enviar o link do GitHub com os códigos-fontes e um diagrama apresentando como a interface gráfica do programa acessa a camada de persistência.
- [ ] Um programa com as funções de CRUD (Create, Read, Update, Delete) para o sistema.
  - [ ] *Requisito:* Pelo menos uma funcionalidade do sistema deverá envolver operações sobre duas ou mais tabelas relacionadas, demonstrando o uso adequado de chaves estrangeiras e a manutenção da integridade referencial.
- [ ] Utilização de pelo menos uma **View**.
- [ ] Utilização de pelo menos uma **Procedure**.
- [ ] Utilização de pelo menos um **Trigger**.
- [ ] Inserção de um dado binário no banco (pode ser foto, arquivo PDF ou outro tipo de arquivo).
- [ ] A indicação do uso de IA.

---

## Formato de Submissão (Aprender3)

### Para a Primeira Entrega (Apenas UM arquivo PDF)
- Introdução.
- Diagrama de Entidade Relacionamento.
- Modelo Relacional.
- A indicação do uso de IA.

### Para a Entrega Final (Apenas UM arquivo PDF)
- No início do PDF, informar o endereço do repositório no GitHub.
- Introdução.
- Diagrama de Entidade Relacionamento.
- Modelo Relacional.
- O diagrama da camada de mapeamento para uma tabela do banco de dados.
- A indicação do uso de IA.

---

## Repositório (GitHub)
Os seguintes itens devem ser versionados e disponibilizados no repositório do projeto:
- O script SQL que gerou o banco de dados.
- Todos os códigos-fontes do projeto (interface, CRUD, conexões, etc).

---
# Como rodar o projeto? 🚀

## Banco local com PostgreSQL e Docker Compose

O SGBD escolhido é **PostgreSQL**, com a imagem oficial `postgres:17-bookworm`.
O Compose inicia apenas o banco; frontend e backend continuam sendo executados
localmente. O NestJS acessa o banco pelo módulo `backend/src/database`, usando
o driver `pg` e consultas SQL parametrizadas.

### 1. Preparar o Docker e as variáveis

Mantenha o OrbStack ou o Docker Desktop aberto. No terminal, entre na raiz do
repositório (a pasta que contém `compose.yaml`) e confira:

```bash
docker compose version
docker info
```

Na primeira configuração, copie o exemplo sem sobrescrever um `.env` existente:

```bash
cp -n .env.example .env
```

Edite o `.env` e escolha `POSTGRES_PASSWORD` antes de iniciar o banco pela primeira
vez. O arquivo é ignorado pelo Git. Cada integrante deve criar seu próprio `.env`.
O Compose e o NestJS leem esse mesmo arquivo. `POSTGRES_HOST` e `PORT` são usados
pelo backend; `POSTGRES_PORT` define a porta publicada pelo Docker e acessada pelo
backend no computador. Não é necessário copiar a senha para outro arquivo.

### 2. Iniciar o banco

Execute na raiz do projeto:

```bash
docker compose config --quiet
docker compose up -d --wait
docker compose ps
```

O primeiro comando valida a configuração sem imprimir a senha. O segundo baixa a
imagem se necessário, cria o volume de dados e aguarda o banco ficar saudável.
O serviço `postgres` deve aparecer como `healthy`.

Na primeira inicialização de um volume vazio, os scripts de `backend/database/`
são executados automaticamente, nesta ordem:

| Ordem | Arquivo | Conteúdo |
| --- | --- | --- |
| 01 | `schema.sql` | 16 tabelas, CHECKs, FKs com `ON DELETE` e índices |
| 02 | `triggers.sql` | Regras de integridade e de negócio (prontuário, adoção, peso, capacidade) |
| 03 | `views.sql` | `vw_animais_disponiveis`, `vw_resumo_abrigo`, `vw_pedidos_detalhados` |
| 04 | `procedures.sql` | `sp_decidir_pedido`, `sp_solicitar_adocao` |
| 05 | `seed.sql` | Carga de demonstração: 10 abrigos, 30 animais, 15 pedidos e as associações |
| 06 | `fotos.sql` | Fotos de 8 animais em `FOTO_ANIMAL` (BYTEA), geradas de `backend/database/fotos/` |

O `schema.sql` cria as 16 tabelas do modelo e a tabela `FOTO_ANIMAL`, que guarda o
dado binário exigido no trabalho (uma foto JPEG/PNG por animal, até 5 MiB).
Para trocar as fotos da carga, coloque arquivos `<id_animal>-<nome>.jpg|png` em
`backend/database/fotos/` e rode `python3 backend/database/fotos/gerar.py --somente-sql`.

Cada objeto traz no cabeçalho a rota do CRUD que deve usá-lo. Os arquivos são
montados somente para leitura; os dados ficam no volume `petmatch_postgres_data`,
separado do código.

### 3. Conferir as tabelas e executar SQL

Abra o terminal SQL dentro do container (não precisa instalar `psql` no computador):

```bash
docker compose exec postgres sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
```

Dentro do `psql`:

```sql
\dt
\d animal
SELECT COUNT(*) FROM animal;
\q
```

`\dt` lista as 17 tabelas (16 do modelo + `foto_animal`), `\d animal` mostra sua estrutura e `\q` sai do terminal.
A carga de demonstração (`seed.sql`) cria 30 animais, então a contagem começa em 30.
Para um banco vazio, comente o bloco de `05-seed.sql` no `compose.yaml` antes de criar o volume.
Os nomes SQL sem aspas são apresentados em minúsculas pelo PostgreSQL.

Para conectar uma ferramenta gráfica ou o backend executado no computador:

| Campo | Valor |
| --- | --- |
| Host | `127.0.0.1` |
| Porta | `5433` ou o valor de `POSTGRES_PORT` no `.env` |
| Banco | `petmatch` ou o valor de `POSTGRES_DB` |
| Usuário | `petmatch` ou o valor de `POSTGRES_USER` |
| Senha | Valor de `POSTGRES_PASSWORD` no `.env` |
| SSL | Desabilitado para esta instância local |

O acesso publicado fica restrito ao próprio computador. Se futuramente o backend
também entrar no mesmo Compose, o host dentro dele será `postgres` e a porta será
`5432`, independentemente da porta publicada no computador.

### 4. Uso diário e persistência

```bash
# Parar o banco preservando os dados
docker compose stop

# Iniciar novamente e aguardar ficar pronto
docker compose up -d --wait

# Consultar os logs recentes
docker compose logs --tail=100 postgres

# Remover o container e a rede, preservando o volume de dados
docker compose down
```

**Não use `docker compose down -v` para parar o ambiente:** a opção `-v` remove o
volume e apaga os dados locais. Ela só deve ser usada quando você deliberadamente
quiser descartar o banco e reconstruí-lo do zero.

### 5. Alterações e problemas comuns

- **Docker indisponível:** abra o OrbStack ou Docker Desktop e aguarde `docker info`
  funcionar.
- **Porta ocupada ou erro `role "petmatch" does not exist`:** confira se a conexão
  está chegando ao banco Docker. Neste computador há um PostgreSQL nativo na porta
  `5432`, por isso o PetMatch publica `5433`. Se necessário, escolha outra porta
  livre em `POSTGRES_PORT`, execute `docker compose up -d --wait` e reinicie o NestJS.
  Use a mesma porta na ferramenta gráfica. Dentro do container, o banco continua
  usando `5432`.
- **Alterou algum script de `backend/database/`:** reiniciar o container não reaplica o arquivo. Use
  scripts incrementais de alteração no banco existente; a inicialização automática
  só ocorre com o volume vazio. Não execute novamente todo o script de criação
  sobre as tabelas existentes.
- **Alterou usuário, banco ou senha no `.env`:** essas variáveis inicializam um
  banco novo; não renomeiam banco/usuário nem trocam a senha do banco já criado.
  Altere o banco existente por SQL ou mantenha os valores originais do `.env`.
- **Recriar o banco do zero (scripts novos ou carga original):** `docker compose down -v`
  e depois `docker compose up -d --wait`. O `-v` apaga o volume e todos os dados locais;
  os seis scripts rodam de novo na criação.
- **Falha na criação inicial:** consulte os logs e corrija o SQL. Um volume
  parcialmente inicializado não volta a executar automaticamente o script; avalie
  uma correção SQL ou a recriação apenas se não houver dados a preservar.

Referências: [imagem oficial do PostgreSQL](https://hub.docker.com/_/postgres) e
[Docker Compose](https://docs.docker.com/compose/gettingstarted/).

## Para rodar o backend

### 1. Iniciar banco e API

Na raiz do projeto, com o `.env` já configurado:

```bash
docker compose up -d --wait
cd backend
npm ci
npm run start:dev
```

O `@nestjs/config` carrega o `.env` da raiz quando o comando é executado dentro
de `backend/`. Se houver `backend/.env`, seus valores têm precedência sobre os da
raiz; variáveis exportadas no terminal têm precedência sobre ambos. Prefira manter
somente o `.env` da raiz para este ambiente local.

A configuração valida credenciais obrigatórias e portas antes de iniciar a API.
`POSTGRES_HOST` tem padrão `127.0.0.1`, `POSTGRES_PORT` tem padrão `5433` e `PORT`
(porta HTTP da API) tem padrão `3000`. Se a porta 3000 já estiver ocupada por
outro projeto, defina outra em `PORT` (por exemplo `3100`): o proxy do frontend
lê o mesmo valor.

Na inicialização, o `DatabaseService` executa `health-check.sql`. O log esperado é:

```text
Conexão com PostgreSQL estabelecida.
```

Se a conexão inicial falhar, a API não começa a atender; confira Docker, porta e
credenciais. Ao encerrar com Ctrl+C, as conexões do pool são fechadas.

### 2. Verificar a conexão pela API

Em outro terminal:

```bash
curl -i http://localhost:3000/health/database   # ou a porta definida em PORT
```

Resposta esperada: HTTP 200 com o corpo abaixo. Ajuste `3000` se mudar `PORT`.

```json
{"status":"ok","database":"up"}
```

Essa rota executa uma consulta real a cada chamada. Se o banco ficar indisponível
após a inicialização, retorna HTTP 503 com `{"status":"error","database":"down"}`,
sem expor credenciais ou detalhes internos do driver.

### 3. Backend de negócio e frontend

A API de domínio está em `backend/src/api` e segue um único fluxo para todas as
operações (inclusive a foto):

```text
controller (/api/...) → DomainService → *.business.ts → UnitOfWork / DomainRepository → QueryRunner → arquivo .sql
```

- **Todo o SQL da aplicação fica em arquivos `.sql`**, em
  [backend/src/api/sql](backend/src/api/sql): 78 consultas, uma por arquivo
  (`operação-entidade.sql`, por exemplo `list-animal.sql`, `call-sp-solicitar-adocao.sql`,
  `save-foto.sql`). Não há ORM, query builder nem SQL montado em TypeScript; os
  catálogos (`*.queries.ts`) só carregam os arquivos, e os valores vão sempre como
  parâmetros `$1, $2, ...`.
- Cada operação roda em uma transação (`begin/lock/commit/rollback-transaction.sql`)
  com advisory lock, lê o snapshot das tabelas e aplica as regras antes de gravar.
- Os fluxos de animal e de adoção usam os triggers e as procedures do banco: o
  prontuário é aberto por trigger, o animal leva prontuário e foto em cascata, e os
  pedidos são abertos e decididos por `sp_solicitar_adocao` e `sp_decidir_pedido`.
- As três views alimentam `GET /api/catalogo`, `/api/resumo-abrigos` e
  `/api/abrigos/:cnpj/pedidos`.

Ao editar um `.sql`, **reinicie a API**: os arquivos são carregados uma vez na
inicialização. O build copia a pasta para `backend/dist/api/sql/`. Arquivo vazio
ou só com comentários responde HTTP 501 `SQL_NOT_IMPLEMENTED`; arquivo ausente
impede a inicialização.

Detalhes do contrato das consultas e das rotas: [AGENTS.md](AGENTS.md). Andamento: [TODO.md](TODO.md).

Esses arquivos são consultas da API. Os scripts de criação e carga continuam em
`backend/database/` e são executados pelo Compose somente em volume vazio.

### 4. Rodar o frontend

Com PostgreSQL e Nest iniciados, em outro terminal:

```bash
cd frontend
npm ci
npm run dev
```

Abra `http://localhost:5173`. O Vite encaminha `/api` e `/health` à API na porta
definida em `PORT` no `.env` da raiz (padrão 3000). Não há fallback para dados
fictícios nem gravações em memória.

A seleção de abrigo (barra superior) é uma sessão de demonstração sem
autenticação: escolha um abrigo para abrir o painel. Após cada gravação
confirmada, o frontend recarrega o snapshot da API; erro mantém o formulário e
não exibe sucesso.

### 5. Verificar o backend

Execute dentro de `backend/`:

```bash
npm run build
npm test
npm run lint
npm run test:e2e
```

Os testes de lógica, contratos HTTP e cliente frontend não precisam de PostgreSQL; os de HTTP abrem uma porta local temporária. Os testes e2e exigem o banco Docker
iniciado com a carga e o `.env` configurado: passam pela API real para verificar o
diagnóstico, o snapshot das 16 tabelas, a leitura de uma foto (BYTEA) e que texto
parecido com SQL é tratado como dado (criam e removem um doador de teste).
Não é necessário deixar outra instância da API aberta para executar esses testes.

Referências: [configuração do NestJS](https://docs.nestjs.com/application/configuration),
[pool de conexões](https://node-postgres.com/features/pooling) e
[consultas parametrizadas](https://node-postgres.com/features/queries).

## Entrega e apresentação final (01/12/2026, 14h)

- [Roteiro de 10 minutos e correspondência com a especificação](docs/APRESENTACAO.md).
- [PDF final](output/pdf/PetMatch-entrega-final.pdf), [diagramas editáveis](docs/diagramas/petmatch-academico.drawio) e [revisão dos modelos do grupo](docs/diagramas/REVISAO.md).
- [Resultados e limites da validação](docs/validacao/RESULTADOS.md).

### Atualizar o banco existente sem apagar dados

O merge não reaplica scripts. A atualização abaixo adiciona a foto se ausente,
recria somente a view de pedidos, corrige o trigger de peso e usa o fuso de Brasília.
Não altera os registros existentes nem sobrescreve fotos; carrega apenas fotos
faltantes cujos Id e nome ainda correspondam aos animais da carga.

```bash
mkdir -p backups
docker compose exec -T postgres sh -c 'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc' > backups/antes-finalizacao.dump.local
python3 scripts/atualizar-banco.py > /tmp/petmatch-atualizacao.sql
docker compose exec -T postgres sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < /tmp/petmatch-atualizacao.sql
```

Reinicie a API após recompilar (`cd backend && npm run build && npm run start:prod`).
A migração é transacional e usa o lock da aplicação; dependências externas da view
fazem a atualização falhar sem `CASCADE`, em vez de remover objetos de terceiros.
`backups/*.local` é ignorado pelo Git. Não use `down -v` no banco que deseja preservar.

### Validação em ambiente descartável

Instale as dependências com `npm ci` em `backend/` e `frontend/`. Com o Docker ativo:

```bash
./scripts/validar-isolado.sh
```

O script recria **somente** o projeto `petmatch-validacao`, porta **55433**, com volume
próprio. Executa regressões de peso, 14 testes e2e, uma migração idempotente e auditoria.
A suite ampliada só roda com `PETMATCH_VALIDACAO=1` e `POSTGRES_PORT=55433`; nunca
aponte essa porta para um banco com dados que devam ser preservados. Os demais testes
continuam disponíveis por `npm test`, `npm run build` e `npm run lint` no backend,
e build/lint no frontend. Os 64 contratos de SQL são verificados sem alterar os arquivos do grupo.

Para ensaiar a interface, inicie em terminais separados:

```bash
# Terminal 1 (na raiz)
cd backend
PORT=3300 POSTGRES_PORT=55433 npm run start:prod

# Terminal 2 (na raiz)
cd frontend
PORT=3300 npm run dev -- --host 127.0.0.1 --port 5174 --strictPort
```

Acesse `http://127.0.0.1:5174`. O seletor de abrigo é uma sessão em memória e volta a
Visitante após recarregar; os dados persistem no PostgreSQL. Se usar o ensaio automatizado,
instale Playwright fora do projeto ou forneça `PLAYWRIGHT_MODULE` com o caminho do módulo;
o script usa Chrome instalado e grava evidências locais em `docs/validacao/interface`, ignoradas pelo Git.

```bash
# Apenas no ambiente isolado, para a demonstração de falha após inserções:
docker compose -p petmatch-validacao exec -T postgres sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < backend/database/validacao-falha-instalar.sql
node scripts/validar-interface.cjs
node scripts/validar-adocao-interface.cjs
# Sempre remover o ponto de falha após o ensaio:
docker compose -p petmatch-validacao exec -T postgres sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < backend/database/validacao-falha-remover.sql
```

O ensaio automatizado espera seu abrigo `00000000880001` ausente; se for interrompido,
recrie apenas o ambiente descartável antes de repetir. O teste de rollback envia a
observação `VALIDACAO_ROLLBACK`: a falha de teste ocorre após inserir animal e prontuário,
e compara o snapshot anterior/posterior. Essa função não pertence ao banco da apresentação.

### Reprodução do PDF

```bash
python3 -m venv /tmp/petmatch-pdf-venv
/tmp/petmatch-pdf-venv/bin/pip install reportlab pypdf
/tmp/petmatch-pdf-venv/bin/python docs/gerar_entrega.py
```

A saída é um único PDF em `output/pdf/`, com diagramas vetoriais e fonte editável
para diagrams.net. Tipos, chaves e FKs vêm do schema. Após alterar o banco, regenere e
revise visualmente as páginas. O envio no Aprender3 e o comprovante não são automáticos.
