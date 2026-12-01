# Apresentação do PetMatch - 01/12/2026, 14h

Duração informada pelo grupo: aproximadamente **10 minutos**. Todos devem apresentar, conforme a especificação. A distribuição abaixo é uma proposta operacional; ensaiar uma vez com cronômetro. Aprovação do tema ainda precisa ser confirmada.

## Roteiro de 10 minutos

| Tempo | Pessoa | Ação na tela e fala principal | Exigência atendida |
|---|---|---|---|
| 0:00-0:45 | Caio | Abrir catálogo. “Integramos abrigos, adoções e histórico clínico em uma base relacional.” Apresentar os três integrantes. | Introdução e sistema funcionando |
| 0:45-2:00 | Caio | Mostrar MER e modelo relacional no PDF. Destacar 12 entidades principais, quatro associações e FOTO_ANIMAL; ANIMAL–PRONTUARIO 1:1; chaves compostas e documentos textuais. | Pelo menos 10 entidades; modelos |
| 2:00-3:30 | Daniel | No painel, cadastrar um animal de ensaio com prontuário, consultar o perfil, editar o nome e excluir esse animal sem histórico. Mostrar o Id recebido sem digitá-lo. | Interface gráfica, CRUD e chave automática |
| 3:30-4:30 | Daniel | Mostrar o diagrama de persistência. Abrir `insert-animal.sql`: parâmetros, `RETURNING *`, BEGIN/COMMIT/ROLLBACK e trigger que cria prontuário. | Persistência, SQL e operação em várias tabelas |
| 4:30-6:30 | Rafael | Na carga limpa, mostrar os pedidos de Paçoca e aprovar um. Conferir animal adotado, data e demais pedidos reprovados; atualizar catálogo. | Procedure, Trigger, integridade e múltiplas tabelas |
| 6:30-7:15 | Rafael | Mostrar resumo do abrigo e sua ocupação; explicar catálogo, resumo e pedidos como as três views. Mostrar Recanto Animal Floripa 6/6. | View e regra de capacidade |
| 7:15-8:15 | Daniel | Enviar uma foto em animal de ensaio, recarregar e mostrar miniatura. Mostrar FOTO_ANIMAL: BYTEA, MIME, limite e PK/FK. | Dado binário dentro do PostgreSQL |
| 8:15-9:15 | Caio | Mostrar evidência do rollback e do teste concorrente. Explicar: “A transação inteira volta; só uma aprovação vence.” Neve reservada não aceita nova solicitação. | Consistência da implementação; demonstração adicional |
| 9:15-10:00 | Rafael | Abrir GitHub, README e declaração de IA no PDF. Encerrar com funcionalidades e limites: sessão de demonstração sem autenticação. | Fontes, reprodução e indicação de IA |

**Para não ultrapassar o tempo:** não percorrer todos os CRUDs ao vivo. Eles devem estar disponíveis e validados; apresentar um fluxo completo e oferecer os demais se a professora pedir. Rollback e concorrência complementam a demonstração, mas não devem tomar o tempo dos requisitos explícitos.

## O que a especificação significa no projeto

| Exigência | Implementação concreta | Como comprovar |
|---|---|---|
| Grupo de 2 a 4; todos apresentam | Caio, Daniel e Rafael | Todos falam no roteiro acima |
| Tema aprovado | Adoção e gestão de abrigos | Confirmar aprovação anterior; não presumir |
| Pelo menos 10 entidades | ABRIGO, ANIMAL, ADOTANTE, PEDIDO_ADOCAO, DOADOR, DOACAO, VOLUNTARIO, VETERINARIO, PRONTUARIO, ATENDIMENTO, VACINA, FEIRA_ADOCAO | MER; 12 entidades sem contar as quatro associações nem a foto |
| Dados suficientes; principais com 10 registros | Carga `seed.sql`; fotos ilustrativas em `fotos.sql` | Executar `backend/database/validacao-ambiente.sql`; foto é dependência opcional, com 8 exemplos |
| CRUD e interface gráfica | Catálogo, perfil, painel, cadastros, equipe, feiras e prontuário | Criar, ler, alterar e excluir um registro sem histórico; explicar bloqueios legítimos |
| Chave automática do SGBD | SERIAL em ANIMAL, PRONTUARIO, ATENDIMENTO, VACINA, DOACAO, PEDIDO_ADOCAO e FEIRA_ADOCAO | Cadastro sem Id e `RETURNING *` |
| Operação envolvendo várias tabelas | Animal + prontuário; abrigo + coordenador + ATUA; solicitação + adotante + pedido | Mostrar estado anterior/posterior e transação |
| View | `vw_animais_disponiveis`, `vw_resumo_abrigo`, `vw_pedidos_detalhados` | Catálogo, indicadores do painel e aba Pedidos; abrir definição em `views.sql` |
| Procedure | `sp_solicitar_adocao`, `sp_decidir_pedido` | Formulário de adoção e decisão; abrir `procedures.sql` e arquivo `call-sp-*` |
| Trigger | Criação de prontuário; aprovação; data; capacidade; peso | Prontuário automático e efeitos da aprovação; abrir `triggers.sql` |
| Dado binário | FOTO_ANIMAL.Dados BYTEA | Upload, GET da foto, `octet_length(dados)` e recarga após reinício |
| Camada de persistência | React → controller → serviço → negócio → UnitOfWork/QueryRunner → DatabaseService/pg → PostgreSQL | Diagrama de ANIMAL no PDF e arquivos correspondentes |
| MER e modelo relacional em ferramenta de modelagem | Fontes editáveis e exports em `docs/diagramas` | Abrir `.drawio` no diagrams.net; conferir tipos, chaves e cardinalidades |
| GitHub no início do PDF; código e scripts no GitHub | URL na primeira página; fontes versionadas | Conferir acesso ao repositório e commit publicado |
| Um PDF no Aprender3 | `output/pdf/PetMatch-entrega-final.pdf` | Conferir PDF enviado e comprovante; ainda depende de acesso à atividade |
| Onde e por que IA foi usada | Declaração no final do PDF | Explicar usos reais: revisão, diagnóstico, testes, diagramas e documentação |

## Respostas curtas para perguntas prováveis

- **Por que PostgreSQL?** Oferece transações, integridade referencial, tipos exatos, triggers, procedures e armazenamento binário no mesmo SGBD.
- **Por que CPF/CNPJ não são números?** São identificadores; zeros à esquerda precisam ser preservados e não há operações aritméticas sobre eles.
- **Por que NUMERIC?** Evita erro de ponto flutuante para valores monetários e mantém precisão definida para peso.
- **View, procedure e trigger são diferentes?** View organiza uma consulta; procedure executa uma operação chamada explicitamente; trigger reage automaticamente a um evento de gravação.
- **O que acontece se a segunda gravação falhar?** O rollback desfaz também as gravações anteriores da mesma transação, inclusive as feitas por trigger.
- **Duas pessoas podem adotar o mesmo animal?** Podem solicitar. Na decisão, locks e índice único permitem só um pedido aprovado; os demais pendentes são reprovados.
- **Onde está a foto?** Nos bytes da coluna BYTEA do PostgreSQL. O navegador recebe os bytes pela API; não é apenas uma URL gravada.
- **Por que certas exclusões falham?** Preservam histórico e integridade. Há CASCADE para dependências, SET NULL para doação anônima e RESTRICT para referências protegidas; a API acrescenta regras do domínio.
- **Isso é um sistema de produção?** É um projeto acadêmico funcional. O seletor de abrigo simula sessão; não há autenticação. O snapshot integral e o lock global priorizam correção e simplicidade, com limite de escalabilidade.

## Preparação e recuperação

Até 13h30: conferir Docker, API, frontend, saúde do banco, PDF e GitHub. Deixar as abas preparadas. Usar carga de ensaio separada; não recriar o volume local para “limpar” a apresentação.

Paçoca começa com três pedidos pendentes; Neve, reservada; Floripa, lotado (6/6). A aprovação altera esses dados: se ensaiar antes, preparar novamente apenas o ambiente descartável. Guardar screenshots de rollback/foto e a saída dos testes para recuperação. O tempo acima é planejado, não um ensaio humano já realizado.
