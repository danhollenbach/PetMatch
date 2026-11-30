import { loadSql } from './sql-loader.js';
import type { Query } from './domain.queries.js';

/** Leituras das views de backend/database/views.sql, usadas pelas telas de consulta. */
export const viewQueries: Record<'animaisDisponiveis' | 'resumoAbrigos' | 'pedidosAbrigo', Query> = {
  animaisDisponiveis: { id: 'view.animais_disponiveis', sql: loadSql('view-animais-disponiveis.sql'), params: [],
    purpose: 'Catálogo de adoção a partir de vw_animais_disponiveis.', returns: '0..N linhas da view.' },
  resumoAbrigos: { id: 'view.resumo_abrigos', sql: loadSql('view-resumo-abrigos.sql'), params: [],
    purpose: 'Números de cada abrigo a partir de vw_resumo_abrigo.', returns: '1 linha por abrigo.' },
  pedidosAbrigo: { id: 'view.pedidos_abrigo', sql: loadSql('view-pedidos-abrigo.sql'), params: ['$1: cnpj_abrigo (text)'],
    purpose: 'Pedidos de um abrigo a partir de vw_pedidos_detalhados.', returns: '0..N linhas da view.' },
};
