import { loadSql } from './sql-loader.js';
import type { Query } from './domain.queries.js';

/**
 * Chamadas das procedures de backend/database/procedures.sql.
 * O SQL fica nos arquivos call-sp-*.sql de api/sql/ (contrato resumido em AGENTS.md, na raiz).
 * As regras de negócio dessas operações ficam no banco (procedure + triggers);
 * o serviço só valida a entrada, chama a procedure e relê o resultado.
 */
export const procedureQueries: Record<'solicitarAdocao' | 'decidirPedido', Query> = {
  solicitarAdocao: {
    id: 'procedure.sp_solicitar_adocao', sql: loadSql('call-sp-solicitar-adocao.sql'),
    params: ['$1: cpf (string)', '$2: email (string)', '$3: nome (string)', '$4: telefone (string)', '$5: id_animal (integer)'],
    purpose: 'Chamar a procedure sp_solicitar_adocao: cadastra ou atualiza o ADOTANTE pelo CPF e abre o PEDIDO_ADOCAO pendente. '
      + 'Validações no banco: trg_pedido_exige_animal_disponivel, ux_pedido_pendente_por_adotante e ux_adotante_email.',
    returns: 'Exatamente 1 linha com a coluna p_id_pedido (integer): o Id do pedido criado.',
  },
  decidirPedido: {
    id: 'procedure.sp_decidir_pedido', sql: loadSql('call-sp-decidir-pedido.sql'),
    params: ['$1: id_pedido (integer)', '$2: decisao (aprovado | reprovado)'],
    purpose: 'Chamar a procedure sp_decidir_pedido. Na aprovação, trg_pedido_aprovado_adota_animal marca o animal como adotado '
      + 'e reprova os outros pedidos pendentes; trg_pedido_data_decisao grava a data da decisão.',
    returns: 'Nenhuma linha exigida.',
  },
};
