Atualizado em 26/11/2026.

Revisão baseada no histórico até `2d6a39d` — checklist de queries pendentes.

Situação atual: frontend remoto sincronizado; backend de negócio e integração HTTP implementados. **Todo SQL novo permanece vazio por decisão do projeto.** Cadastro, consultas e foto ainda não persistem até você preencher as queries. A API retorna 501 `SQL_NOT_IMPLEMENTED` com a lista exata das pendências.

Implementação concluída nesta etapa (código, sem SQL):

- [x] Contratos das 16 tabelas, validação de campos, documentos, enums, datas e valores.
- [x] Repositório comum e transação no mesmo cliente, com preflight antes de conectar e rollback/liberação em falhas.
- [x] CRUD dos 12 recursos e rotas de associações, com restrições explícitas de histórico e adoção.
- [x] Abrigo com coordenador; animal com prontuário; capacidade e transferência; pedidos e decisão de adoção.
- [x] Clínica, peso pela última medição, vacinação, doações, equipe e feiras com participantes válidos.
- [x] API de foto JPEG/PNG até 5 MiB com validação de MIME/assinatura, leitura, substituição e exclusão.
- [x] Frontend conectado à API, sem fallback para mock; formulários assíncronos, bloqueio de reenvio e mensagens de erro.
- [x] Cancelar a carga inicial quando o componente é desmontado e ignorar respostas canceladas; manter estáveis as ações do contexto.
- [x] Limpar a imagem anterior e o erro da foto após envio ou exclusão confirmados, antes de buscar a versão atualizada.
- [x] Sessão de demonstração preservada e identificada como sem autenticação.
- [x] Builds de backend/frontend; 93 testes automatizados e 4 e2e existentes com PostgreSQL real passaram em 26/11/2026.
- [x] Navegador verificado: carga inicial mostra SQL pendente e seus identificadores, sem fingir banco vazio ou sucesso.
- [x] Commits separados com até 200 linhas somadas (adições + remoções), padrão semântico e sufixo ` (🤖)`.
- [x] Criar [pendent_queries.md](pendent_queries.md) com uma caixa de seleção para cada uma das 71 queries, descrições e ordem de implementação.

Próximas ações de implementação manual:

- [ ] Preencher as 4 consultas de começo, commit, rollback e lock em `transactionQueries`.
- [ ] Preencher as 16 consultas `list`; junto das 4 transacionais, elas liberam `GET /api/dados` e a carga inicial do frontend.
- [ ] Preencher as 48 entradas de escrita do catálogo (16 `insert`, 16 `update`, 16 `delete`), respeitando as operações permitidas pelos serviços; começar por abrigo/coordenador e animal/prontuário.
- [ ] Alterar o esquema para foto binária e preencher `foto.get`, `foto.save`, `foto.delete`.
- [ ] Implementar e integrar View, Procedure e Triggers, compatibilizando responsabilidades com o serviço.
- [ ] Criar carga e validar persistência, rollback e concorrência reais; depois revisar modelos e PDF final.

Controle das queries: **0/71 implementadas**, sendo 4 transacionais, 64 de domínio e 3 de foto. O acompanhamento individual está em [pendent_queries.md](pendent_queries.md); este TODO mantém os marcos gerais. View, Procedure, Triggers, alteração de esquema e carga são pendências adicionais, fora dessa contagem.

Guias: [checklist de queries](pendent_queries.md), [contratos SQL e ordem de trabalho](docs/SQL_BACKEND.md), [64 consultas com parâmetros e retornos](docs/CATALOGO_QUERIES.md), [rotas e regras da API](docs/API.md). Os itens abaixo marcados como código concluído não significam que os critérios de persistência já foram demonstrados.

Entregas já registradas no Git:

- [x] `3fa6bde` — `🔧 chore(docker): configurar PostgreSQL (🤖)`: Compose, volume persistente, inicialização do esquema, exemplo de ambiente e documentação do banco.
- [x] `45d511c` — `✨ feat(nest): conectar PostgreSQL (🤖)`: configuração de ambiente, pool compartilhado, consultas parametrizadas, diagnóstico HTTP e testes.
- [x] Acrescentar o sufixo ` (🤖)` aos dois commits feitos pelo assistente, preservando conteúdo e ordem.

Entregas recentes de implementação e documentação:

| Commits | Entrega |
| --- | --- |
| `e187c1e`, `ca0aeb2`, `d7a08ed` | Contratos SQL vazios, executor transacional, repositório e rotas do domínio/snapshot. |
| `52abc4a`, `3f0f0d1`, `82297ad`, `5019c88`, `674ec8c` | Regras de negócio, associações e validação de entrada antes do banco. |
| `d4b0860`, `13e36db` | API de fotos e integração da interface, incluindo exclusão protegida de animais. |
| `643d6fa`, `b11f1cb`, `d54ea7f`, `4c1095d` | Formulários assíncronos, mutações HTTP e remoção da persistência simulada. |
| `4ae5584`, `ec23238`, `c70d7dc`, `c68d922`, `5c39f91` | Testes de transação, domínio, contratos HTTP e cliente frontend. |
| `e3abc57`, `61db393`, `3280ad9`, `a75f1a7` | Guia SQL, catálogo das consultas, contrato da API e READMEs atualizados. |
| `ba3dc21` | Cancelamento da carga inicial e limpeza do estado da foto após alteração confirmada. |
| `3dafd11`, `cfbdb21` | Separação no TODO entre código implementado e SQL/validação real pendentes. |
| `2d6a39d` | Checklist individual das 71 queries em `pendent_queries.md`. |

Base documental já disponível:

- [x] Introdução com problema, objetivo e escopo do sistema (página 1).
- [x] Modelo Entidade Relacionamento com 12 entidades de domínio (página 1).
- [x] Modelo relacional com 16 tabelas, incluindo as associações (página 2).
- [x] Script SQL de criação no documento (páginas 3 a 5) e em `backend/database/schema.sql`.
- [x] Definição de chaves automáticas com `SERIAL` no script; geração de ID validada em VACINA no PostgreSQL local em 24/11/2026.
- [x] Declaração inicial do uso de IA para correções dos modelos e recriação/correção do SQL (página 5).
- [x] Estrutura inicial dos 12 resources NestJS gerada; os módulos de exemplo foram posteriormente substituídos pelo `DomainModule` no `AppModule`.

Ainda precisam de revisão os diagramas e sua correspondência com o SQL. Os resources têm DTOs/classes de entidade vazios e services com respostas de exemplo; o CRUD com persistência permanece pendente. O banco local foi iniciado em 24/11/2026 e a conexão do NestJS foi validada em 25/11/2026, incluindo a rota HTTP de diagnóstico. Os fluxos de negócio ainda precisam ser implementados e testados. Em 26/11/2026 o `schema.sql` recebeu as regras de integridade (seção 2), testadas em um PostgreSQL 17 limpo.

1. Preparar um banco reproduzível

- [x] Definir e documentar o SGBD: PostgreSQL, decisão confirmada em 24/11/2026. Ambiente local com Docker Compose e imagem `postgres:17-bookworm`, com suporte às Procedures exigidas no trabalho.
- [x] Preparar `compose.yaml` com volume persistente, healthcheck, acesso em localhost e execução inicial de `backend/database/schema.sql`.
- [x] Configurar uma instância local para desenvolvimento e apresentação; serviço `postgres` saudável em `127.0.0.1:5433` no OrbStack. Porta publicada ajustada em 25/11/2026 para evitar conflito com o PostgreSQL nativo na porta 5432, preservando o volume de dados.
- [x] Executar o schema.sql em um banco vazio; inicialização automática concluída no PostgreSQL 17.12.
- [x] Confirmar a criação das 16 tabelas, 16 PKs, 17 FKs e 4 restrições UNIQUE consultando os catálogos do banco. Desde 26/11/2026 são 3 UNIQUE de coluna; o e-mail do adotante passou para o índice único `ux_adotante_email`.
- [x] Inserir registro em VACINA sem informar o ID e verificar a geração automática; inserção revertida por rollback, sem deixar registros de teste.
- [x] Recriar o container preservando o volume e confirmar a permanência das 16 tabelas e do estado da sequência de IDs.
- [x] Documentar no README como configurar, iniciar, acessar e parar o banco, incluindo persistência e limitações da inicialização automática.
- [x] Disponibilizar `.env.example` compartilhado pelo Compose e pelo NestJS e ignorar `.env` no Git.
- [x] Versionar a base de reconstrução do banco: `compose.yaml`, `.env.example` e `backend/database/schema.sql`, com instruções no README.
- [ ] Acrescentar e versionar os futuros scripts de população, alterações de esquema, View, Procedure e Triggers conforme forem implementados.

Validação local: `docker compose config --quiet`, inicialização com `docker compose up -d --wait`, conexão TCP autenticada dentro do container, consultas aos catálogos, inserção com rollback e recriação do container com volume preservado. O `.env` local foi criado com senha gerada e está ignorado pelo Git. A carga de demonstração continua pendente. As regras de integridade adicionadas em 26/11/2026 foram testadas em um container descartável; quem já tinha o volume criado precisa recriá-lo (`docker compose down -v`, apagando os dados locais) ou aplicar as mudanças com `ALTER TABLE`.

Critério de conclusão: outra pessoa consegue criar o banco a partir do repositório seguindo instruções explícitas.

2. Completar as regras de integridade

- [x] Definir os valores permitidos para status de animal e pedido de adoção: CHECKs `ck_animal_status` e `ck_pedido_status`, iguais a `frontend/src/types/db.ts`.
- [x] Definir os valores permitidos para espécie, sexo, tipo de doação e tipo de atendimento: CHECKs em ANIMAL, VACINA, DOACAO e ATENDIMENTO. CPF, CNPJ, CEP e UF também têm formato validado.
- [x] Definir regras para capacidade, peso, valor de doação e número da dose: capacidade ≥ 1, peso > 0, dose ≥ 1; doação em dinheiro exige valor > 0 e doação de insumo exige descrição e valor nulo.
- [x] Definir coerência entre data do pedido e data da decisão: pendente sem decisão, aprovado/reprovado com decisão, decisão ≥ pedido. O trigger `trg_pedido_data_decisao` preenche a data atual quando ela não é informada.
- [x] Definir como tratar exclusão de registros referenciados: `ON DELETE` nas 17 FKs. Animal apaga prontuário, atendimentos, aplicações e pedidos; abrigo com animais ou doações é bloqueado; doador excluído torna a doação anônima; associações somem com a pessoa; veterinário com atendimentos, adotante com pedidos e vacina aplicada são bloqueados.
- [ ] Definir quando um animal pode ser adotado e como impedir aprovações incompatíveis. Parcial: os índices únicos parciais garantem no máximo um pedido aprovado por animal (inclusive com aprovações simultâneas) e um pedido pendente por adotante e animal. Falta a regra de disponibilidade, ligada à seção 6.
- [ ] Implementar as regras já anotadas no MER: aprovação de pedido marca o animal como adotado; pedido para animal indisponível é bloqueado; peso informado no atendimento atualiza o prontuário.
- [x] Implementar a relação ANIMAL–PRONTUARIO 1:1 obrigatória: `trg_animal_cria_prontuario` cria o prontuário ao inserir o animal e `trg_prontuario_bloqueia_exclusao` impede excluir o prontuário sem o animal. Seed e backend não devem inserir prontuário, apenas atualizá-lo. Ainda falta alinhar o MER e o modelo relacional (seção 10).
- [ ] Aplicar as validações pertinentes no banco e no backend. Banco concluído; falta o backend (DTOs, erros `23505`/`23503`/`23514` traduzidos para HTTP, buscas por e-mail com `lower()`).
- [x] Indexar as FKs não cobertas por PK ou UNIQUE: 12 índices `ix_*`.
- [x] Definir valores padrão: animal começa `disponivel`, pedido começa `pendente` com a data atual, prontuário abre na data atual.
As regras anotadas no MER fazem parte do modelo apresentado pelo grupo. As demais são recomendações para tornar o domínio consistente; o enunciado exige demonstrar integridade, mas não prescreve cada regra de negócio.

Critério de conclusão: dados inválidos e operações incompatíveis são rejeitados de forma previsível, sem deixar registros inconsistentes.

3. Implementar a camada de persistência e a API

- [x] Instalar `@nestjs/config`, `pg` e os tipos do driver; carregar as credenciais do mesmo `.env` da raiz usado pelo Compose.
- [x] Validar credenciais obrigatórias, host e portas; configuração local aponta para `127.0.0.1:5433`.
- [x] Criar `DatabaseModule` e `DatabaseService` com pool compartilhado, timeout de conexão, verificação na inicialização e encerramento das conexões ao fechar a aplicação.
- [x] Disponibilizar `DatabaseService.query(sql, values)` para consultas parametrizadas e validar que textos semelhantes a SQL são tratados como dados.
- [x] Implementar `GET /health/database` com consulta real ao PostgreSQL; resposta HTTP 200 quando acessível e erro 503 sem detalhes internos quando indisponível.
- [x] Validar a API compilada em uma porta temporária: inicialização com conexão real, diagnóstico HTTP 200 e encerramento por SIGTERM sem manter o processo ativo.
- [x] Documentar no README a inicialização do NestJS, verificação da conexão e uso do `DatabaseService` nos futuros repositories.
- [x] Implementar DomainRepository/UnitOfWork usando DatabaseService, com contratos de consulta. As strings SQL continuam pendentes.
- [ ] Usar parâmetros em todas as consultas dos CRUDs quando forem implementadas.
- [x] Gerar a estrutura inicial dos 12 resources; manter somente a implementação ativa de domínio registrada no `AppModule`, sem expor endpoints de exemplo.
- [x] Criar tipos e validação em `api/model.ts` e `api/schema.ts`, endpoints de negócio e associações; desativar rotas de exemplo. SQL ainda vazio.
- [x] Preservar CPF, CNPJ e Documento como strings nas novas rotas de domínio, sem conversão numérica.
- [x] Validar campos obrigatórios, identificadores e dados recebidos.
- [x] Tratar registro inexistente, duplicidade, violação de FK e falhas de conexão.
- [x] Implementar executor de transações; preencher as consultas transacionais e validar rollback real continua pendente.
- [x] Configurar a comunicação entre frontend e backend.
- [ ] Garantir que alterações persistam após reiniciar a aplicação.
Critério de conclusão: as operações da API gravam e consultam dados reais, com respostas compreensíveis para sucesso e erro.

4. Implementar o CRUD do domínio

O enunciado pede CRUD para o sistema, mas não determina uma tela independente para cada tabela. O código das operações abaixo está implementado no novo módulo; as consultas e a demonstração com persistência continuam pendentes:

| Área | Resource original (inativo) | Tabelas envolvidas | Funcionalidades implementadas em código, aguardando SQL |
| --- | --- | --- | --- |
| Abrigos | `shelter` | ABRIGO | Cadastrar, listar, detalhar, editar e excluir conforme dependências |
| Animais | `animals` | ANIMAL | CRUD com seleção do abrigo e manutenção dos dados do animal |
| Adotantes | `adoptant` | ADOTANTE | CRUD dos interessados em adoção |
| Pedidos de adoção | `adoption` | PEDIDO_ADOCAO | Criar, consultar e decidir; decisões finais imutáveis, sem edição ou exclusão genérica |
| Doadores e doações | `donor`, `donation` | DOADOR, DOACAO | CRUD de doadores e registro de doações vinculadas ao abrigo, inclusive anônimas conforme o modelo |
| Voluntários | `volunteer` | VOLUNTARIO, ATUA | CRUD de voluntários e gestão dos vínculos com abrigos |
| Veterinários | `veterinarian` | VETERINARIO, VINCULO | CRUD de veterinários e gestão dos vínculos com abrigos |
| Prontuários | `medical_record` | PRONTUARIO | Consultar e manter prontuário associado ao animal |
| Atendimentos | `service` | ATENDIMENTO | Registrar e consultar atendimento ligado ao prontuário e veterinário |
| Vacinação | `vaccine` | VACINA, APLICACAO | CRUD de vacinas e gestão de aplicações, doses, datas e lotes |
| Feiras | `adoption_fair` | FEIRA_ADOCAO, PARTICIPA | CRUD de feiras e gestão dos voluntários participantes |


- [x] Implementar inclusão, leitura, atualização e exclusão onde forem aplicáveis.
- [x] Permitir adicionar e remover vínculos nas tabelas associativas.
- [x] Tratar corretamente as chaves compostas dessas associações.
- [x] Exibir nomes de animais, pessoas e abrigos ao selecionar relacionamentos.
- [x] Definir como corrigir registros de histórico sem quebrar a integridade.
Critério de conclusão: o usuário consegue executar as operações pela interface, e o resultado aparece no banco.

5. Implementar uma funcionalidade envolvendo várias tabelas

A aprovação de adoção é feita pela procedure `sp_decidir_pedido` com o trigger `trg_pedido_aprovado_adota_animal`, chamados pelo backend dentro da transação com lock comum:
- [x] Localizar o pedido e o animal associado (`sp_decidir_pedido`).
- [x] Validar que o pedido está pendente (`sp_decidir_pedido`) e o animal está disponível ou reservado (`trg_pedido_aprovado_adota_animal`).
- [x] Atualizar o status e a data de decisão do pedido (procedure + `trg_pedido_data_decisao`).
- [x] Atualizar o status do animal para adotado (`trg_pedido_aprovado_adota_animal`).
- [x] Definir o destino dos outros pedidos pendentes para o mesmo animal: são reprovados na mesma data.
- [x] Executar as alterações de forma atômica: `CALL` e triggers rodam na mesma transação. Testado no `psql`.
- [x] Impedir que duas aprovações concorrentes produzam adoções conflitantes: a procedure trava animal e pedido nessa ordem; a segunda aprovação espera e recebe "já foi decidido". Testado com duas sessões simultâneas.
- [x] Disponibilizar a ação na interface.
- [ ] Implementar o SQL transacional do backend (`transactionQueries`) e demonstrar pela aplicação que uma falha não deixa apenas parte das alterações gravada.
Critério de conclusão: uma ação do usuário modifica corretamente PEDIDO_ADOCAO e ANIMAL, mantendo as relações válidas.

6. Criar e utilizar View, Procedure e Trigger

Implementado em 28/11/2026 (branch `feat/objetos-sql`) em `backend/database/triggers.sql`, `views.sql` e `procedures.sql`. Cada objeto indica no cabeçalho onde é usado no CRUD. Os fluxos de animal e de adoção do backend foram ajustados para usar esses objetos sem repetir as gravações.

| Recurso | Objeto | Uso no CRUD |
| --- | --- | --- |
| Trigger | `trg_animal_cria_prontuario` / `trg_prontuario_bloqueia_exclusao`: prontuário 1:1 obrigatório | `POST /api/animais` (o serviço completa o prontuário criado); `DELETE /api/animais/:id` (cascata) |
| Trigger (MER) | `trg_pedido_exige_animal_disponivel`: todo pedido nasce pendente e só para animal disponível | via `sp_solicitar_adocao` |
| Trigger (MER) | `trg_pedido_aprovado_adota_animal`: aprovação marca o animal como adotado e reprova os outros pendentes | via `sp_decidir_pedido` |
| Trigger (MER) | `trg_atendimento_atualiza_peso`: peso do atendimento mais recente vira o peso do prontuário | `POST/PUT /api/atendimentos` |
| Trigger | `trg_animal_respeita_capacidade` e `trg_abrigo_capacidade_minima`: lotação do abrigo | `POST/PUT /api/animais`, `PUT /api/abrigos/:cnpj` |
| Procedure | `sp_solicitar_adocao(cpf, email, nome, telefone, id_animal)` | `POST /api/pedidos-adocao` (`procedureQueries.solicitarAdocao`) |
| Procedure | `sp_decidir_pedido(id, decisao)` | `POST /api/pedidos-adocao/:id/decisao` (`procedureQueries.decidirPedido`) |
| View | `vw_animais_disponiveis` | catálogo; rota de leitura ainda a criar |
| View | `vw_resumo_abrigo` | página do abrigo e visão geral do painel; rota a criar |
| View | `vw_pedidos_detalhados` | aba Pedidos do painel; rota a criar |

Divisão de responsabilidades: triggers guardam regras que valem para qualquer caminho; procedures coordenam operações com várias etapas e travas; o backend antecipa mensagens, chama as procedures, relê as tabelas alteradas e traduz os erros (`23514`, `23505`, `23503`, `P0002`). O peso do prontuário ainda é recalculado também pelo serviço, porque ele cobre a exclusão de atendimentos, que o trigger não trata; os dois chegam ao mesmo valor.

- [x] Versionar a criação dos três objetos SQL.
- [ ] Integrar as Views a consultas da aplicação: criar as rotas de leitura e as queries dedicadas (sem substituir `animal.list`).
- [ ] Demonstrar a chamada das Procedures pela aplicação. O serviço já as chama; falta preencher as strings `CALL` em `procedure.queries.ts`.
- [x] Criar o Trigger e definir precisamente quando ele deve agir.
- [x] Definir a divisão de responsabilidades entre Procedure e triggers de adoção, incluindo rejeição de aprovações incompatíveis e tratamento de concorrência.
- [x] Evitar regras duplicadas e contraditórias entre backend, Procedure e Trigger. Verificado com o serviço real contra o PostgreSQL (criação, exclusão de animal, pedido, aprovação e doador excluído).
- [ ] Preparar exemplos de antes e depois para apresentação. A carga já traz casos prontos: Paçoca com 3 pedidos pendentes, Neve reservada, Recanto Animal Floripa lotado.
Critério de conclusão: os três recursos existem no banco e seu uso pode ser demonstrado. A exigência é de utilização, portanto vale mostrar mais que os comandos de criação.

7. Armazenar um dado binário no banco

A foto do animal foi escolhida; API e componente visual estão implementados. O esquema binário e as três queries de foto permanecem pendentes.

- [ ] Acrescentar armazenamento binário ao modelo, em campo ou tabela relacionada.
- [ ] Guardar os metadados necessários, como tipo do arquivo e nome.
- [x] Implementar envio do arquivo pelo backend.
- [x] Validar tipo e tamanho.
- [ ] Gravar os bytes no banco.
- [x] Implementar a rota de recuperação do arquivo, aguardando `foto.get`.
- [x] Implementar a exibição da foto na interface, com ilustração quando ausente e mensagem em caso de erro.
- [ ] Incluir pelo menos um arquivo real na demonstração (na carga, depois de criar a tabela de foto).
Critério de conclusão: a imagem continua recuperável a partir do banco após reiniciar a aplicação. Guardar somente uma URL ou caminho não atende ao requisito de dado binário no banco.

8. Construir a interface gráfica

- [x] Substituir a tela padrão do Vite pela aplicação PetMatch.
- [x] Criar navegação entre as áreas implementadas.
- [x] Criar listagens, formulários de cadastro, edição e visualização.
- [x] Implementar exclusão com confirmação e explicação quando houver dependências.
- [x] Usar seletores para relacionamentos, evitando exigir IDs digitados pelo usuário.
- [x] Mostrar mensagens de sucesso e erros compreensíveis.
- [x] Tratar carregamento e listas vazias.
- [x] Integrar as ações de aprovação de adoção e envio/substituição/exclusão da foto aos endpoints da API.
- [x] Tratar SQL pendente, falha de rede e falha de recarga após gravação confirmada, sem simular sucesso ou incentivar inclusão duplicada.
- [ ] Integrar a consulta à View após sua implementação.
- [ ] Demonstrar adoção e fotos com persistência real após preencher as queries.
Critério de conclusão: uma pessoa leiga consegue operar o CRUD sem terminal, comandos SQL ou chamadas manuais à API.

9. Popular o banco e verificar os fluxos
- [x] Criar um script de população com dados fictícios coerentes: `backend/database/seed.sql` (`05-seed.sql` no Compose), baseado nos dados de exemplo do frontend.
- [x] Garantir pelo menos 10 registros nas tabelas principais: 10 abrigos, 14 voluntários, 10 veterinários, 30 animais, 10 vacinas, 28 aplicações, 12 atendimentos, 10 adotantes, 15 pedidos, 10 doadores, 14 doações, 10 feiras.
- [x] Justificar quantidades menores quando a natureza dos dados exigir: nenhuma tabela ficou abaixo de 10.
- [x] Popular as associações com exemplos suficientes para demonstrar os relacionamentos: 15 ATUA, 12 VINCULO, 17 PARTICIPA.
- [x] Incluir animais e pedidos em situações diferentes: animais disponíveis, em tratamento, reservado e adotados; pedidos pendentes, aprovados e reprovados (um reprovado automaticamente pela aprovação de outro).
- [x] Incluir prontuários, atendimentos, vacinas, aplicações, doações e participações.
- [x] Validar a carga contra as regras do backend: o snapshot completo passa pela validação do serviço, e aprovação e edição com histórico funcionam sobre ela.
- [ ] Verificar cadastro, consulta, edição e exclusão pelo frontend.
- [x] Testar regras de duplicidade, capacidade, adoção, clínica, associações e foto com executores simulados.
- [ ] Verificar rejeição de duplicidades e referências inexistentes com as consultas implementadas no PostgreSQL real.
- [ ] Verificar rollback da operação sobre várias tabelas.
- [ ] Verificar View, Procedure, Trigger e recuperação do binário.
- [ ] Ensaiar a inicialização completa em um ambiente limpo.

As verificações cobrem infraestrutura, lógica com executores simulados, contratos HTTP, cliente frontend e tela de SQL pendente. Não demonstram CRUD persistido, concorrência nem rollback de negócio no PostgreSQL; esses testes continuam pendentes.

10. Preparar documentação e entrega

Reaproveitar o documento existente como base da entrega final. Introdução, modelos, SQL e indicação inicial de IA já estão presentes; faltam revisões e os itens específicos da entrega final.

- [x] Escrever a introdução com problema, objetivo e escopo do PetMatch (página 1).
- [x] Incluir o MER no documento (página 1).
- [x] Incluir o modelo relacional no documento (página 2).
- [x] Incluir o script SQL de criação no documento (páginas 3 a 5).
- [x] Incluir a declaração inicial de uso de IA (página 5).
- [ ] Disponibilizar ou identificar os arquivos editáveis dos diagramas e a ferramenta de modelagem usada, para permitir atualização.
- [ ] Revisar os tipos no modelo relacional: CPF, CNPJ e Documento aparecem como INT, enquanto o SQL usa CHAR/VARCHAR; Valor e Peso aparecem como FLOAT, enquanto o SQL usa NUMERIC; campos como Observacoes, Diagnostico e Tratamento também precisam ser alinhados aos tipos SQL.
- [ ] Corrigir as cardinalidades e a anotação de revisão da relação ANIMAL–PRONTUARIO, de acordo com a regra efetivamente implementada.
- [ ] Conferir PKs, FKs, unicidade, nulabilidade e correspondência entre MER, modelo relacional e script final.
- [ ] Atualizar os diagramas após alterações feitas para o binário ou outros requisitos, incluindo as regras de 26/11/2026: prontuário 1:1 obrigatório, regras de exclusão e e-mail único sem diferenciar maiúsculas.
- [ ] Criar o diagrama da persistência usando uma tabela concreta, como ANIMAL.
- [ ] Mostrar nesse diagrama o caminho: tela → API/controller → serviço → acesso a dados → tabela.
- [ ] Complementar a declaração de IA com usos posteriores efetivamente realizados, incluindo apoio ao planejamento e à implementação, quando aplicável, indicando onde e com qual objetivo.
- [ ] Substituir a identificação “Entrega da primeira parte do projeto” pela identificação da entrega final.
- [ ] Inserir o endereço do GitHub no início do PDF; ele ainda não aparece no documento atual.
- [ ] Atualizar o SQL reproduzido no PDF para que não divirja dos scripts finais do repositório, caso essa seção seja mantida.
- [ ] Exportar um único PDF final com introdução, MER, modelo relacional, diagrama de mapeamento/persistência e declaração de IA atualizada.
- [ ] Verificar a legibilidade dos diagramas no PDF final, especialmente o MER atualmente comprimido junto à introdução na página 1.
- [x] Documentar no README a instalação das dependências, configuração do ambiente, criação do banco, execução do NestJS, diagnóstico da conexão e comandos de teste.
- [x] Atualizar os READMEs com execução integrada, sessão de demonstração, erros de SQL pendente e links para os contratos da API.
- [x] Documentar finalidade, parâmetros e retornos das queries e criar o checklist individual em `pendent_queries.md`.
- [ ] Complementar o README com os scripts de população e um roteiro de demonstração dos CRUDs com persistência real.
- [ ] Confirmar SQL e código final disponíveis no GitHub.
- [x] Versionar o documento em `docs/` e o TODO; ambos constam no commit `6065f6e`. As atualizações de Docker e conexão foram incluídas nos dois commits registrados acima.
- [ ] Confirmar a aprovação do tema e organizar a apresentação com todos os integrantes.
- [ ] Confirmar a submissão do PDF final no Aprender3 na data correspondente ao grupo.

O documento da primeira parte foi localizado em `docs/Projeto Final - Banco de Dados.pdf`. A existência do arquivo não confirma a submissão anterior nem a aprovação do tema.

Próximas prioridades: preencher queries transacionais e de leitura → escritas de abrigo e animal → validar primeiro fluxo persistido pela interface → demais queries → esquema binário → View/Procedure/Triggers → carga, concorrência e documentação final.

A especificação marca a apresentação final para 1º e 3 de dezembro de 2026 e condiciona a avaliação ao projeto estar funcionando. O primeiro marco deve ser conseguir cadastrar, listar, editar e excluir um animal pela interface, com persistência real e vínculo válido com um abrigo.

