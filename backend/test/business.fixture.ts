import { vi } from 'vitest';
import { UnitOfWork } from '../src/api/repository.js';
import { fields } from '../src/api/domain.queries.js';
import type { Operation, Query } from '../src/api/domain.queries.js';
import { keys, tables, type Table } from '../src/api/schema.js';
import type { Database } from '../src/api/model.js';

export const shelter = { cnpj: '00000000000001', nome: 'Abrigo', telefone: '61999999999', capacidade: 3, logradouro: 'Rua A', cep: null, uf: 'DF', cidade: 'Brasília' };
export const person = { cpf: '00000000001', nome: 'Pessoa', email: 'pessoa@example.com', telefone: '61999999999' };
export const animal = { id: 1, cnpj_abrigo: shelter.cnpj, nome: 'Luna', sexo: 'F' as const, especie: 'gato' as const, raca: 'SRD', status: 'disponivel' as const, castrado: true, data_nascimento: null };
export const record = { id: 1, id_animal: 1, data_abertura: '2026-01-01', alergias: null, observacoes: null, peso: null };
export function fixture(extra: Partial<Database> = {}) {
  const db = Object.fromEntries(tables.map(table => [table, []])) as unknown as Database;
  Object.assign(db, structuredClone({ abrigo: [shelter], animal: [animal], prontuario: [record], ...extra }));
  const nextId = (rows: { id: number }[]) => Math.max(0, ...rows.map(r => r.id)) + 1;
  // Simula só o efeito das procedures e triggers que o serviço depende de reler.
  const run = vi.fn(async (query: Query, params: unknown[] = []) => {
    if (query.id === 'foto.delete') return { rows: [], rowCount: 0 };
    if (query.id === 'procedure.sp_solicitar_adocao') {
      const [cpf, email, nome, telefone, id_animal] = params as [string, string, string, string, number];
      db.adotante = [...db.adotante.filter(a => a.cpf !== cpf), { cpf, email, nome, telefone }];
      const id = nextId(db.pedido_adocao);
      db.pedido_adocao.push({ id, id_animal, cpf_adotante: cpf, status: 'pendente', data_pedido: '2026-01-02', data_decisao: null });
      return { rows: [{ p_id_pedido: id }], rowCount: 1 };
    }
    if (query.id === 'procedure.sp_decidir_pedido') {
      const [id, decisao] = params as [number, 'aprovado' | 'reprovado'];
      const pedido = db.pedido_adocao.find(p => p.id === id)!;
      Object.assign(pedido, { status: decisao, data_decisao: '2026-01-03' });
      if (decisao === 'aprovado') {
        db.animal.find(a => a.id === pedido.id_animal)!.status = 'adotado';
        for (const other of db.pedido_adocao.filter(p => p.id_animal === pedido.id_animal && p.status === 'pendente')) {
          Object.assign(other, { status: 'reprovado', data_decisao: '2026-01-03' });
        }
      }
      return { rows: [], rowCount: null };
    }
    const [table, operation] = query.id.split('.') as [Table, Operation];
    if (operation === 'list') {
      const rows = structuredClone(db[table]) as unknown as Record<string, unknown>[];
      return { rows, rowCount: rows.length };
    }
    const data = Object.fromEntries(fields(table, operation).map((field, i) => [field, params[i]]));
    if (operation === 'delete') {
      const old = (db[table] as unknown as Record<string, unknown>[]).find(row => keys[table].every(k => row[k] === data[k]));
      return { rows: old ? [old] : [], rowCount: old ? 1 : 0 };
    }
    if (operation === 'insert' && keys[table][0] === 'id') data.id = nextId(db[table] as { id: number }[]);
    if (table === 'animal' && operation === 'insert') {
      // trg_animal_cria_prontuario
      db.prontuario.push({ id: nextId(db.prontuario), id_animal: data.id as number, data_abertura: '2026-01-02', alergias: null, observacoes: null, peso: null });
    }
    return { rows: [data], rowCount: 1 };
  });
  return { u: new UnitOfWork(db, run), db, run };
}
