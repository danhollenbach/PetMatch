import { readFileSync } from 'node:fs';

/** Ignora apenas o prefixo vazio/comentado, sem alterar literais ou o SQL executado. */
export function hasSqlStatement(source: string): boolean {
  let index = 0;
  while (index < source.length) {
    if (/\s/.test(source[index]) || source[index] === ';') {
      index++;
    } else if (source.startsWith('--', index)) {
      const end = source.indexOf('\n', index + 2);
      index = end < 0 ? source.length : end + 1;
    } else if (source.startsWith('/*', index)) {
      let depth = 1;
      index += 2;
      while (index < source.length && depth > 0) {
        if (source.startsWith('/*', index)) { depth++; index += 2; }
        else if (source.startsWith('*/', index)) { depth--; index += 2; }
        else index++;
      }
      if (depth) throw new Error('Comentário SQL de bloco não foi fechado.');
    } else {
      return true;
    }
  }
  return false;
}

/** Carregado na inicialização dos catálogos; reinicie a API após editar um .sql. */
export function loadSql(filename: string, directory = new URL('./sql/', import.meta.url)): string {
  if (!/^[a-z]+(?:-[a-z]+)+\.sql$/.test(filename)) throw new Error(`Nome de arquivo SQL inválido: ${filename}`);
  const file = new URL(filename, directory);
  try {
    const source = readFileSync(file, 'utf8');
    return hasSqlStatement(source) ? source : '';
  } catch (cause) {
    throw new Error(`Não foi possível carregar ${file.pathname}. Confira o arquivo e os assets do build.`, { cause });
  }
}
