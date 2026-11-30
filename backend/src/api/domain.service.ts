import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { validateCommand } from './input.js';
import { DomainRepository, writes } from './repository.js';
import { animalDeleteWrites, animalWrites, saveAnimal, deleteAnimal, registerShelter, shelterWrites } from './animals.business.js';
import { adoptionWrites, requestAdoption, decideAdoption } from './adoption.business.js';
import { clinicalWrites, saveVisit, deleteVisit, applicationWrites, listApplications, saveRecordApplication, deleteApplication } from './clinical.business.js';
import { teamWrites, saveTeam, unlinkTeam, listTeam, fairWrites, saveFair, deleteFair, listParticipants, replaceParticipants } from './team.business.js';
import { donationWrites, saveDonation, saveSimple, deleteSimple, listRows, getRow } from './crud.business.js';
import { id } from './rules.js';
import { viewQueries } from './view.queries.js';
import { photoQueries } from './photo.queries.js';
import { deletePhoto, getPhoto, savePhoto, validatePhoto, type PhotoFile } from './photo.business.js';
import { keys, schemas, object, validate, type Table } from './schema.js';

export const resources: Record<string, Table> = {
  abrigos: 'abrigo', animais: 'animal', adotantes: 'adotante', 'pedidos-adocao': 'pedido_adocao',
  doadores: 'doador', doacoes: 'doacao', voluntarios: 'voluntario', veterinarios: 'veterinario',
  prontuarios: 'prontuario', atendimentos: 'atendimento', vacinas: 'vacina', feiras: 'feira_adocao',
};
function tableFor(resource: string) {
  const table = Object.hasOwn(resources, resource) ? resources[resource] : undefined;
  if (!table) throw new NotFoundException('Recurso inexistente.');
  return table;
}
function keyFor(table: Table, value: string) {
  const field = keys[table][0];
  const key = { [field]: field === 'id' ? id(value) : value };
  return validate(table, key, Object.keys(schemas[table]).filter(k => k !== field));
}
@Injectable()
export class DomainService {
  constructor(private readonly repository: DomainRepository) {}
  snapshot() { return this.repository.snapshot(); }
  catalogo() { return this.repository.view(viewQueries.animaisDisponiveis); }
  resumoAbrigos() { return this.repository.view(viewQueries.resumoAbrigos); }
  pedidosAbrigo(cnpj: string) {
    keyFor('abrigo', cnpj);
    return this.repository.view(viewQueries.pedidosAbrigo, [cnpj]);
  }
  /** Animais com foto no banco (id e versão), para as miniaturas sem baixar os bytes. */
  async fotos() {
    const rows = await this.repository.view(photoQueries.list);
    return rows.map(row => ({ id_animal: Number(row.id_animal), versao: Number(row.versao) }));
  }
  photo(value: string) {
    const animalId = id(value);
    return this.repository.transaction([photoQueries.get], u => getPhoto(u, animalId));
  }
  savePhoto(value: string, input?: PhotoFile) {
    const animalId = id(value), file = validatePhoto(input);
    return this.repository.transaction([photoQueries.save], u => savePhoto(u, animalId, file));
  }
  deletePhoto(value: string) {
    const animalId = id(value);
    return this.repository.transaction([photoQueries.delete], u => deletePhoto(u, animalId));
  }
  list(resource: string) { const table = tableFor(resource); return this.repository.transaction([], u => listRows(u, table)); }
  get(resource: string, value: string) {
    const table = tableFor(resource), key = keyFor(table, value);
    return this.repository.transaction([], u => getRow(u, table, key));
  }
  create(resource: string, body: unknown) {
    const table = tableFor(resource);
    validateCommand(table, body);
    if (table === 'abrigo') return this.repository.transaction(shelterWrites, u => registerShelter(u, body));
    if (table === 'animal') return this.repository.transaction(animalWrites, u => saveAnimal(u, body));
    if (table === 'pedido_adocao') return this.repository.transaction(adoptionWrites, u => requestAdoption(u, body));
    if (table === 'atendimento') return this.repository.transaction(clinicalWrites, u => saveVisit(u, body));
    if (table === 'doacao') return this.repository.transaction(donationWrites, u => saveDonation(u, body));
    if (table === 'feira_adocao') return this.repository.transaction(fairWrites, u => saveFair(u, body));
    return this.repository.transaction(writes([table,'insert']), u => saveSimple(u, table, body));
  }
  update(resource: string, value: string, body: unknown) {
    const table = tableFor(resource), key = keyFor(table, value);
    if (table === 'pedido_adocao') throw new BadRequestException('Use a rota de decisão. Pedidos finalizados são imutáveis.');
    if (['animal','atendimento','doacao','feira_adocao'].includes(table)) validateCommand(table, body, true);
    if (table === 'animal') return this.repository.transaction(animalWrites, u => saveAnimal(u, body, id(value)));
    if (table === 'atendimento') return this.repository.transaction(clinicalWrites, u => saveVisit(u, body, id(value)));
    if (table === 'doacao') return this.repository.transaction(donationWrites, u => saveDonation(u, body, id(value)));
    if (table === 'feira_adocao') return this.repository.transaction(fairWrites, u => saveFair(u, body, id(value)));
    const input = object(body);
    for (const [name, v] of Object.entries(key)) if (input[name] !== undefined && input[name] !== v) throw new BadRequestException('Chave primária é imutável.');
    validateCommand(table, { ...input, ...key }, true);
    return this.repository.transaction(writes([table,'update'], ['prontuario','update'], ['animal','update']), u => saveSimple(u, table, { ...input, ...key }, key));
  }
  remove(resource: string, value: string) {
    const table = tableFor(resource), key = keyFor(table, value);
    if (table === 'prontuario' || table === 'pedido_adocao') throw new BadRequestException('Este registro não pode ser excluído isoladamente.');
    if (table === 'animal') return this.repository.transaction(animalDeleteWrites, u => deleteAnimal(u, id(value)));
    if (table === 'atendimento') return this.repository.transaction(clinicalWrites, u => deleteVisit(u, id(value)));
    if (table === 'feira_adocao') return this.repository.transaction(fairWrites, u => deleteFair(u, id(value)));
    return this.repository.transaction(writes([table,'delete']), u => deleteSimple(u, table, key));
  }
  decide(value: string, body: unknown) {
    const number = id(value);
    const input = object(body);
    if (Object.keys(input).some(key => key !== 'decisao') || !['aprovado','reprovado'].includes(String(input.decisao))) throw new BadRequestException('Informe apenas decisão aprovado ou reprovado.');
    return this.repository.transaction(adoptionWrites, u => decideAdoption(u, number, body));
  }
  team(cnpj: string, kind: string, body: unknown, cpf?: string) {
    const type = teamKind(cnpj, kind);
    if (cpf) keyFor(type, cpf);
    return this.repository.transaction(teamWrites, u => cpf ? unlinkTeam(u, cnpj, cpf, type) : saveTeam(u, cnpj, type, body));
  }
  members(cnpj: string, kind: string) {
    const type = teamKind(cnpj, kind);
    return this.repository.transaction([], u => listTeam(u, cnpj, type));
  }
  participants(value: string) {
    const fairId = id(value);
    return this.repository.transaction([], u => listParticipants(u, fairId));
  }
  replaceParticipants(value: string, body: unknown) {
    const fairId = id(value);
    return this.repository.transaction(fairWrites, u => replaceParticipants(u, fairId, body));
  }
  listApplications(value: string) {
    const recordId = id(value);
    return this.repository.transaction([], u => listApplications(u, recordId));
  }
  saveApplication(record: string, body: unknown, vaccine?: string, dose?: string) {
    const recordId = id(record);
    const key = vaccine !== undefined && dose !== undefined ? applicationKey(recordId, vaccine, dose) : undefined;
    return this.repository.transaction(applicationWrites, u => saveRecordApplication(u, recordId, body, key));
  }
  removeApplication(record: string, vaccine: string, dose: string) {
    const key = applicationKey(id(record), vaccine, dose);
    return this.repository.transaction(applicationWrites, u => deleteApplication(u, key));
  }
}
function teamKind(cnpj: string, kind: string): 'voluntario' | 'veterinario' {
  keyFor('abrigo', cnpj);
  if (!['voluntarios','veterinarios'].includes(kind)) throw new NotFoundException('Equipe inexistente.');
  return kind === 'voluntarios' ? 'voluntario' : 'veterinario';
}
function applicationKey(recordId: number, vaccine: string, dose: string) {
  return { id_prontuario: recordId, id_vacina: id(vaccine), dose: id(dose) };
}
