# Conferência dos modelos enviados pelo grupo

Referências recebidas em 30/11/2026: PDFs exportados do brModelo Web por Rafael Dias.

Os links dos modelos e os renders recebidos são referências locais; não são publicados no repositório.

Os PDFs foram lidos e renderizados. Os caminhos em Downloads deixaram de existir durante a sessão, antes da cópia; os renders de referência foram preservados. Não foi feita alteração na conta brModelo do grupo.

## Divergências observadas e resolvidas no modelo da entrega

| No PDF do grupo | No SQL implementado / versão da entrega |
|---|---|
| CPF e CNPJ com tipo INT | CHAR(11) e CHAR(14), inclusive FKs |
| Documento doador INT | VARCHAR(14), com CHECK de 11 ou 14 dígitos |
| Peso e valor FLOAT | NUMERIC(5,2) e NUMERIC(10,2) |
| FOTO_ANIMAL.Dados JSON | BYTEA, 1 byte a 5 MiB |
| FOTO_ANIMAL.Id como PK sem FK | Id_animal INT, simultaneamente PK e FK para ANIMAL.Id |
| ANIMAL contém Id_animal como FK para foto | Campo inexistente no schema; relação opcional parte da foto |
| Foto e prontuário desenhados como 1:N em pontos do relacional | Foto 0..1 por animal; prontuário obrigatório 1:1, com UNIQUE(Id_animal) |
| Atualizada_em DATETIME | TIMESTAMPTZ |
| Diagnóstico, tratamento e observações como VARCHAR | TEXT (alergias permanece VARCHAR(200)) |
| Participação no conceitual exige pelo menos um voluntário por feira | Implementação aceita feira sem participantes; 0..N |
| Cardinalidades conflitantes em doação/doador | Doação tem 0..1 doador; doador pode ter 0..N doações |

O schema também explicita UNIQUE(CRMV), UNIQUE(nome da vacina), índice único em lower(email), chaves compostas, índices de FKs, CHECKs e regras de exclusão. A página de integridade do PDF explica essas restrições; o SQL permanece a fonte executável.

## Fontes editáveis e reprodução

- `petmatch-academico.drawio`: abrir no diagrams.net; páginas com MER, modelo relacional e persistência, com textos e formas editáveis.
- `mer.mmd`: representação textual de entidades e cardinalidades, editável em Mermaid.
- `*.svg`: exports vetoriais; `*.pdf`: exports individuais.
- `../gerar_entrega.py`: reconstrói todos os artefatos lendo `backend/database/schema.sql`.

O modelo relacional foi dividido em três painéis para manter as letras legíveis. As referências de FK em cada tabela e o MER identificam as conexões. O PDF de entrega contém somente a versão alinhada ao SQL, evitando apresentar diagramas contraditórios como equivalentes.

Reformatação: PDF A4 em retrato, com cabeçalho da UnB extraído da primeira entrega, fonte Times, títulos em negrito e páginas numeradas ao centro. Os arquivos com sufixo `academico` correspondem à versão atual; os demais exports são da composição anterior.
