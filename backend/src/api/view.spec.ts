import { describe, expect, it, vi } from 'vitest';
import { DomainRepository, normalizeViewRow } from './repository.js';
import { DomainService } from './domain.service.js';
import { viewQueries } from './view.queries.js';

describe('leituras pelas views', () => {
  it('converte NUMERIC em número e DATE em YYYY-MM-DD', () => {
    expect(normalizeViewRow({ id: 1, peso: '12.50', total_arrecadado: '0', proxima_feira: new Date(2026, 11, 5), data_decisao: null }))
      .toEqual({ id: 1, peso: 12.5, total_arrecadado: 0, proxima_feira: '2026-12-05', data_decisao: null });
  });
  it('consulta a view de pedidos com o CNPJ como parâmetro', async () => {
    const view = vi.fn().mockResolvedValue([]);
    const service = new DomainService({ view } as unknown as DomainRepository);
    await service.pedidosAbrigo('12345678000190');
    expect(view).toHaveBeenCalledWith(viewQueries.pedidosAbrigo, ['12345678000190']);
    expect(() => service.pedidosAbrigo('123')).toThrow();
  });
});
