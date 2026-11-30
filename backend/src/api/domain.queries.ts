import { loadSql } from './sql-loader.js';
import { keys, schemas, tables, type Table } from './schema.js';

/** Catálogo das consultas: o SQL fica nos arquivos de api/sql/ (contrato resumido em AGENTS.md, na raiz). */
export interface Query {
  id: string;
  sql: string;
  purpose: string;
  params: string[];
  returns: string;
}
export type Operation = 'list' | 'insert' | 'update' | 'delete';
// Cada arquivo corresponde a uma consulta independente, nunca SQL gerado.
function tableSql(table: Table): Record<Operation, string> {
  const name = table.replaceAll('_', '-');
  return {
    list: loadSql(`list-${name}.sql`), insert: loadSql(`insert-${name}.sql`),
    update: loadSql(`update-${name}.sql`), delete: loadSql(`delete-${name}.sql`),
  };
}
export const sql: Record<Table, Record<Operation, string>> = {
  doador: tableSql('doador'),
  abrigo: tableSql('abrigo'),
  voluntario: tableSql('voluntario'),
  veterinario: tableSql('veterinario'),
  adotante: tableSql('adotante'),
  vacina: tableSql('vacina'),
  doacao: tableSql('doacao'),
  animal: tableSql('animal'),
  prontuario: tableSql('prontuario'),
  atendimento: tableSql('atendimento'),
  pedido_adocao: tableSql('pedido_adocao'),
  feira_adocao: tableSql('feira_adocao'),
  atua: tableSql('atua'),
  vinculo: tableSql('vinculo'),
  aplicacao: tableSql('aplicacao'),
  participa: tableSql('participa'),
};
export function fields(table: Table, operation: Operation): string[] {
  if (operation === 'list') return [];
  if (operation === 'delete') return keys[table];
  const mutable = Object.keys(schemas[table]).filter(key => !keys[table].includes(key));
  if (operation === 'update') return [...mutable, ...keys[table]];
  return Object.keys(schemas[table]).filter(key => key !== 'id');
}
export function query(table: Table, operation: Operation): Query {
  const columns = Object.keys(schemas[table]);
  return {
    id: `${table}.${operation}`, sql: sql[table][operation],
    purpose: operation === 'list' ? `Ler TODAS as linhas de ${table}, ordenadas pela chave ${keys[table].join(', ')}; sem joins/filtros/limite.`
      : operation === 'delete' ? `Remover exatamente a linha de ${table} identificada por TODOS os componentes da chave; respeitando as regras ON DELETE do schema.`
      : `${operation === 'insert' ? 'Criar uma linha, gerando id quando SERIAL' : 'Atualizar todos os campos mutáveis de uma linha pela chave completa'} em ${table}.`,
    params: fields(table, operation).map((name, index) => `$${index + 1}: ${name} (${schemas[table][name].kind}${schemas[table][name].nullable ? ', nullable' : ''})`),
    returns: `${operation === 'list' ? '0..N' : 'exatamente 1'} linhas completas (${columns.join(', ')}). ${operation === 'list' ? '' : 'rowCount = 1, inclusive delete; devolver linha removida.'}`,
  };
}
export const snapshotQueries = () => tables.map(table => query(table, 'list'));
export const transactionQueries: Record<'begin' | 'commit' | 'rollback' | 'lock', Query> = {
  begin: { id: 'transaction.begin', sql: loadSql('begin-transaction.sql'), params: [], returns: 'Nenhuma linha.',
    purpose: 'Iniciar transação READ COMMITTED no cliente dedicado; snapshots seguintes devem enxergar o commit de quem liberou o lock.' },
  commit: { id: 'transaction.commit', sql: loadSql('commit-transaction.sql'), params: [], returns: 'Nenhuma linha.', purpose: 'Confirmar todas as alterações e liberar lock transacional.' },
  rollback: { id: 'transaction.rollback', sql: loadSql('rollback-transaction.sql'), params: [], returns: 'Nenhuma linha.', purpose: 'Desfazer todas as alterações e liberar lock transacional.' },
  lock: { id: 'transaction.lock', sql: loadSql('lock-transaction.sql'), params: [], returns: 'Resultado ignorado.',
    purpose: 'Adquirir advisory lock transacional exclusivo com chave constante da aplicação. TODAS as escritas e snapshots usam este mesmo lock até commit/rollback; serializa decisões/capacidade/doses/vínculos, inclusive linhas ainda inexistentes.' },
};
