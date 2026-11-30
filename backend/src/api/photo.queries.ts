import { loadSql } from './sql-loader.js';
import type { Query } from './domain.queries.js';
export const photoQueries: Record<'list' | 'get' | 'save' | 'delete', Query> = {
  list: { id: 'foto.list', sql: loadSql('list-foto.sql'), params: [],
    purpose: 'Informar quais animais têm foto, sem trafegar os bytes.',
    returns: '0..N linhas: id_animal integer, versao bigint (ms de atualizada_em).' },
  get: { id: 'foto.get', sql: loadSql('get-foto.sql'), params: ['$1: id_animal (integer)'],
    purpose: 'Buscar a única foto do animal na tabela FOTO_ANIMAL; sem codificar em base64.',
    returns: '0..1 linha: id_animal integer, dados Buffer BYTEA, mime image/jpeg ou image/png, nome string.' },
  save: { id: 'foto.save', sql: loadSql('save-foto.sql'), params: ['$1: id_animal (integer)', '$2: dados (Buffer)', '$3: mime (string)', '$4: nome (string)'],
    purpose: 'Inserir ou substituir atomicamente a única foto do animal, preservando os bytes no PostgreSQL.',
    returns: 'rowCount = 1; exatamente 1 linha: id_animal integer. Não devolver os bytes.' },
  delete: { id: 'foto.delete', sql: loadSql('delete-foto.sql'), params: ['$1: id_animal (integer)'],
    purpose: 'Remover a foto do animal; operação idempotente, também chamada antes da exclusão do animal.',
    returns: 'rowCount 0 ou 1; não exige linhas retornadas.' },
};
