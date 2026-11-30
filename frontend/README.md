# PetMatch — Frontend integrado à API

Interface do Sistema Integrado de Abrigos e Adoção de Animais.
React 19 + TypeScript + Vite + Tailwind CSS v4 + shadcn/ui (preset Maia, base Radix, ícones Lucide).

> Conectado ao NestJS por HTTP, com persistência real no PostgreSQL. Não há dados simulados.

```bash
npm ci
npm run dev      # http://localhost:5173
npm run build    # type-check + build de produção
```

## Telas

| Rota | Tela | Acesso |
| --- | --- | --- |
| `/` | Catálogo de animais com filtros (espécie, raça, sexo, castrado, UF, cidade) + abrigos parceiros | Público |
| `/animais/:id` | Perfil do animal: dados, prontuário, vacinas, pedido de adoção. Para membros do abrigo: histórico de atendimentos e ações clínicas | Público + clínico |
| `/abrigos/:cnpj` | Página pública do abrigo: contato, ocupação, animais, próximas feiras, doação | Público |
| `/painel?aba=…` | Painel do abrigo em abas: **Visão geral**, **Pedidos**, **Equipe**, **Feiras**, **Cadastros** | Membro do abrigo |

As telas 4, 5 e 6 sugeridas (Hub, Fila de pedidos, Equipe/Feiras) foram unidas em um único painel com abas;
a aba ativa fica na URL (`?aba=pedidos`), então links diretos continuam funcionando.

Na barra superior:
- **Seletor de cor de destaque**: Esmeralda, Âmbar, Violeta, Azul-céu, Rosa. As superfícies escuras também
  ganham um leve tom da cor escolhida.
- **Seletor de sessão**: alterna entre visitante público e membro de qualquer abrigo.
- **Cadastrar abrigo**: cria ABRIGO + VOLUNTARIO responsável (ATUA com função "Coordenação") e entra no modo abrigo.

## Cobertura das tabelas

| Tabela | Onde |
| --- | --- |
| ABRIGO | Cadastrar abrigo (navbar), Editar dados e Excluir abrigo (painel), página pública |
| ANIMAL + PRONTUARIO | Cadastrar/editar/excluir animal (painel e perfil), criados juntos (1:1), respeitando a Capacidade |
| FOTO_ANIMAL | Perfil do animal → enviar/substituir/remover foto; miniaturas no catálogo e no painel |
| ATENDIMENTO + VETERINARIO | Perfil do animal → Novo atendimento, editar e excluir no histórico (só veterinários vinculados ao abrigo) |
| APLICACAO + VACINA | Perfil do animal → Registrar vacina, editar data/lote e excluir; Painel → Cadastros → Vacinas (catálogo) |
| ADOTANTE + PEDIDO_ADOCAO | Perfil do animal → Solicitar adoção; Painel → Pedidos → Aprovar/Reprovar; Painel → Cadastros → Adotantes |
| DOACAO + DOADOR | Página pública → Doar; Painel → Doação presencial, editar e excluir na lista; Painel → Cadastros → Doadores |
| VOLUNTARIO + ATUA | Painel → Equipe (adicionar, editar função, remover) |
| VETERINARIO + VINCULO | Painel → Equipe (vincular, editar, desvincular) |
| FEIRA_ADOCAO + PARTICIPA | Painel → Feiras (criar, editar, excluir, escalar voluntários) |

## Integração

Inicie PostgreSQL e NestJS conforme o [README da raiz](../README.md). O proxy do
Vite encaminha `/api` e `/health` para `http://127.0.0.1:<PORT>`, lendo `PORT` do
`.env` da raiz (padrão 3000) — a mesma porta usada pelo NestJS.

A carga inicial usa `GET /api/dados` (snapshot das 16 tabelas); catálogo, resumo
dos abrigos e pedidos vêm das views (`store/views.ts`) e a lista de fotos de
`GET /api/fotos` (`store/photos.tsx`). As ações de `store/actions.ts` chamam a API
e recarregam os dados após gravar. Formulários esperam a resposta, bloqueiam
envio duplicado e preservam campos em erros. A seleção de abrigo continua sendo
uma **sessão de demonstração, sem autenticação**.

As regras definitivas ficam no backend: capacidade, disponibilidade, decisões
imutáveis, unicidade, vínculos e coerência clínica. Os seletores locais apenas
montam a apresentação a partir do snapshot recebido.

O perfil do animal permite enviar/substituir/remover foto JPEG/PNG de até 5 MiB,
guardada no banco (`FOTO_ANIMAL`, BYTEA). Sem foto, usa a ilustração de espécie.

Consulte [AGENTS.md](../AGENTS.md) e [TODO.md](../TODO.md) para contratos e pendências. Build e lint:

```bash
npm run build
npm run lint
```

## Estrutura

```
src/
  types/db.ts          tipos espelhando as tabelas SQL
  store/db.tsx         snapshot remoto, carregamento e falhas
  store/actions.ts     mutações HTTP e recarga após sucesso
  lib/api.ts           transporte e erros da API
  store/views.ts       leituras das views do banco
  store/photos.tsx     quais animais têm foto (miniaturas)
  store/session.tsx    sessão (visitante / abrigo) e cor de destaque
  lib/queries.ts       seletores de apresentação sobre dados recebidos da API
  lib/format.ts        máscaras, datas, moeda e rótulos pt-BR
  components/          layout, cards, diálogos (modais) e componentes compartilhados
  pages/               Catálogo, Animal, Abrigo e Painel (+ abas em pages/panel)
```

### Convenções para a integração com o backend

- As chaves dos tipos usam `snake_case` minúsculo, que é o formato que o PostgreSQL devolve para
  identificadores não-citados. Assim, as linhas das consultas SQL puras do NestJS encaixam direto nos tipos.
- `DATE` é uma string `YYYY-MM-DD`. Documentos e telefones guardam **só dígitos** (as máscaras são só visuais).
- `NUMERIC` é tratado como `number`. O driver `pg` devolve string, então converta no backend.
- As mutações usam o contrato da API. Não adicionar fallback para dados fictícios ao tratar erro HTTP.

### Valores de domínio usados (colunas VARCHAR)

| Coluna | Valores |
| --- | --- |
| `animal.status` | `disponivel`, `em_tratamento`, `reservado`, `adotado` |
| `animal.especie` | `cachorro`, `gato` |
| `vacina.especie_alvo` | `cachorro`, `gato`, `ambos` |
| `pedido_adocao.status` | `pendente`, `aprovado`, `reprovado` |
| `doacao.tipo` | `dinheiro`, `insumo` |
| `atendimento.tipo` | `consulta`, `retorno`, `exame`, `cirurgia`, `emergencia` |
| `animal.sexo` | `M`, `F` |
