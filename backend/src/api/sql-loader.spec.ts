import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, sep } from 'node:path';
import { pathToFileURL } from 'node:url';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { hasSqlStatement, loadSql } from './sql-loader.js';
import { preflight } from './query-runner.js';

describe('arquivos SQL', () => {
  let folder: string;
  let directory: URL;
  beforeEach(() => {
    folder = mkdtempSync(join(tmpdir(), 'petmatch-sql-'));
    directory = pathToFileURL(folder + sep);
  });
  afterEach(() => { rmSync(folder, { recursive: true, force: true }); });

  it.each(['', '\uFEFF \n;', '-- TODO sem quebra final', '/* TODO */\n-- parâmetros',
    '/* externo /* interno */ fim */ ;'])('considera somente comentários como pendência: %j', content => {
    writeFileSync(join(folder, 'list-animal.sql'), content);
    const sql = loadSql('list-animal.sql', directory);
    expect(sql).toBe('');
    expect(() => preflight([{ id: 'animal.list', sql, params: [], purpose: '', returns: '' }]))
      .toThrow(expect.objectContaining({ status: 501 }));
  });

  it.each([
    "-- comentário\nSELECT '-- texto /* literal */' AS valor;",
    '/* comentário */ SELECT $1::text, $$-- literal$$;',
    "SELECT E'aspas\\\' e -- texto';",
  ])('preserva literalmente SQL, parâmetros e conteúdo entre aspas', content => {
    writeFileSync(join(folder, 'list-animal.sql'), content);
    expect(loadSql('list-animal.sql', directory)).toBe(content);
  });

  it('arquivo ausente é erro de empacotamento, não uma query pendente', () => {
    expect(() => loadSql('list-animal.sql', directory)).toThrow('list-animal.sql');
  });
  it('nome não pode apontar fora do diretório de queries', () => {
    expect(() => loadSql('../schema', directory)).toThrow('Nome de arquivo SQL inválido');
  });
  it('não trata comentário de bloco incompleto como arquivo vazio', () => {
    expect(() => hasSqlStatement('/* TODO')).toThrow('não foi fechado');
  });
});
