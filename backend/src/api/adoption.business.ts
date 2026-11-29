import { check, unique, assertKeys } from './rules.js';
import { object, validate, today } from './schema.js';
import type { UnitOfWork } from './repository.js';
import { procedureQueries } from './procedure.queries.js';

// Gravações feitas no banco: sp_solicitar_adocao e sp_decidir_pedido (com seus triggers).
export const adoptionWrites = [procedureQueries.solicitarAdocao, procedureQueries.decidirPedido];

// As verificações abaixo antecipam mensagens claras; a garantia é do banco
// (trg_pedido_exige_animal_disponivel e índices únicos).
export async function requestAdoption(u: UnitOfWork, input: unknown) {
  const body = object(input); assertKeys(body, ['adotante','id_animal']);
  const adopter = validate('adotante', body.adotante);
  const request = validate('pedido_adocao', { id_animal: body.id_animal, cpf_adotante: adopter.cpf,
    status: 'pendente', data_pedido: today(), data_decisao: null }, ['id']);
  const animal = u.require('animal', { id: request.id_animal });
  check(animal.status === 'disponivel', 'Animal indisponível para adoção.');
  check(!u.db.pedido_adocao.some(p => p.id_animal === animal.id && p.cpf_adotante === adopter.cpf && p.status === 'pendente'), 'Já existe pedido pendente deste adotante para o animal.');
  unique(u.db, 'adotante', 'email', adopter.email, a => a.cpf === adopter.cpf);
  const result = await u.execute(procedureQueries.solicitarAdocao,
    [adopter.cpf, adopter.email, adopter.nome, adopter.telefone, animal.id]);
  const id = Number(result.rows[0]?.p_id_pedido);
  check(Number.isSafeInteger(id) && id > 0, 'A procedure não devolveu o pedido criado.');
  await u.refresh('adotante', 'pedido_adocao');
  return u.require('pedido_adocao', { id });
}

// A procedure trava animal e pedido, valida e decide; o trigger da aprovação
// adota o animal e reprova os outros pendentes. O serviço não repete essas gravações.
export async function decideAdoption(u: UnitOfWork, id: number, input: unknown) {
  const body = object(input); assertKeys(body, ['decisao']);
  const value = validate('pedido_adocao', { status: body.decisao }, ['id','id_animal','cpf_adotante','data_pedido','data_decisao']);
  check(value.status !== 'pendente', 'Informe aprovado ou reprovado.');
  const request = u.require('pedido_adocao', { id });
  check(request.status === 'pendente', 'Decisões finais são imutáveis.');
  check(request.data_pedido <= today(), 'Data do pedido está no futuro.');
  const animal = u.require('animal', { id: request.id_animal });
  if (value.status === 'aprovado') {
    check(['disponivel','reservado'].includes(animal.status), 'Animal indisponível para adoção.');
  }
  await u.execute(procedureQueries.decidirPedido, [id, value.status]);
  await u.refresh('animal', 'pedido_adocao');
  return u.require('pedido_adocao', { id });
}
