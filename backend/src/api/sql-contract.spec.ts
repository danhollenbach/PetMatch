import { fields, sql, type Operation } from './domain.queries.js';
import { keys, tables } from './schema.js';

// Audita os SQLs escritos pelo grupo contra o contrato usado pelo executor.
// Não reescreve consultas nem substitui os testes com PostgreSQL.
describe('contratos dos 64 SQLs de tabela', () => {
  for (const table of tables) {
    for (const operation of ['list','insert','update','delete'] as Operation[]) {
      it(`${table}.${operation}: parâmetros ordenados, chave completa e retorno`, () => {
        const text=sql[table][operation].replace(/--[^\n]*/g,'').toLowerCase();
        const expected=fields(table,operation);
        const placeholders=[...text.matchAll(/\$(\d+)/g)].map(m=>Number(m[1]));
        expect([...new Set(placeholders)].sort((a,b)=>a-b)).toEqual(expected.map((_,i)=>i+1));
        if(operation==='list') {
          expect(text).not.toMatch(/\b(where|join|limit)\b/);
          expect(text.match(/order by\s+([^;]+)/)?.[1].split(',').map(s=>s.trim())).toEqual(keys[table]);
        } else {
          expect(text).toMatch(/returning\s+\*/);
          if(operation==='insert') {
            expect(text.match(/insert into\s+\w+\s*\(([^)]+)\)/)?.[1].split(',').map(s=>s.trim())).toEqual(expected);
          } else {
            for(const [index,column] of expected.entries()) {
              expect(text).toMatch(new RegExp(`\\b${column}\\s*=\\s*\\$${index+1}(?!\\d)`));
            }
            const where=text.split(/\bwhere\b/)[1];
            for(const key of keys[table]) expect(where).toMatch(new RegExp(`\\b${key}\\s*=`));
          }
        }
      });
    }
  }
});
