import { Test } from '@nestjs/testing';
import type { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { AppModule } from '../src/app.module.js';
import { readFileSync } from 'node:fs';
import type { Database } from '../src/api/model.js';
import { today } from '../src/api/schema.js';

// Suite destrutiva: somente projeto Compose petmatch-validacao, porta 55433.
// Mantém seus próprios registros para inspeção; recomeçar com volume isolado vazio.
const enabled = process.env.PETMATCH_VALIDACAO === '1' && process.env.POSTGRES_PORT === '55433';
describe.skipIf(!enabled)('Finalização no banco isolado', () => {
  let app: INestApplication;
  let animalId: number;
  let recordId: number;
  const cnpj = '00000000990001';
  const person = { cpf: '00000990001', nome: 'Validação', email: 'validacao@example.com', telefone: '61999999999' };
  const shelter = { cnpj, nome: 'Abrigo Validação', capacidade: 10, telefone: person.telefone, logradouro: 'Rua Teste', cidade: 'Brasília', uf: 'DF', cep: null };
  const animal = { cnpj_abrigo: cnpj, nome: 'Animal Validação', especie: 'gato', sexo: 'F', raca: 'SRD', status: 'disponivel', castrado: true, data_nascimento: null };
  const prontuario = { data_abertura: '2026-01-01', alergias: null, observacoes: null, peso: null };
  const call = (method: 'get' | 'post' | 'put' | 'delete', path: string) => request(app.getHttpServer())[method](`/api/${path}`);
  const snapshot = async (): Promise<Database> => (await call('get', 'dados').expect(200)).body;
  beforeAll(async () => {
    app = (await Test.createTestingModule({ imports: [AppModule] }).compile()).createNestApplication();
    await app.init();
  });
  afterAll(async () => { await app?.close(); });

  it('cadastra abrigo/coordenador, atualiza e preserva zeros', async () => {
    await call('post','abrigos').send({ abrigo: shelter, gestor: person }).expect(201);
    await call('put',`abrigos/${cnpj}`).send({ ...shelter, capacidade: 12 }).expect(200);
    expect((await call('get',`abrigos/${cnpj}`).expect(200)).body.cnpj).toBe(cnpj);
    expect((await call('get',`abrigos/${cnpj}/equipe/voluntarios`).expect(200)).body).toHaveLength(1);
    await call('post','abrigos').send({ abrigo: shelter, gestor: person }).expect(409);
  });
  it('CRUD de animal/prontuário; rollback real após duas inserções', async () => {
    const before = await snapshot();
    await call('post','animais').send({ animal, prontuario: { ...prontuario, observacoes: 'VALIDACAO_ROLLBACK' } }).expect(409);
    const after = await snapshot();
    expect(after.animal).toEqual(before.animal);
    expect(after.prontuario).toEqual(before.prontuario);
    animalId = (await call('post','animais').send({ animal, prontuario }).expect(201)).body.id;
    recordId = (await snapshot()).prontuario.find(p => p.id_animal === animalId)!.id;
    await call('put',`animais/${animalId}`).send({ animal: { ...animal, nome: 'Validação editada' }, prontuario }).expect(200);
    await call('put',`prontuarios/${recordId}`).send({ ...prontuario, id: recordId, id_animal: animalId, alergias: 'Nenhuma' }).expect(200);
    await call('delete',`prontuarios/${recordId}`).expect(400);
    await call('get','animais/99999999').expect(404);
    await call('post','animais').send({}).expect(400);
  });
  it('CRUD de cadastros simples e e-mail sem distinção de caixa', async () => {
    for (const [resource, data, key] of [
      ['adotantes', person, person.cpf],
      ['voluntarios', { ...person, cpf:'00000990002' }, '00000990002'],
      ['veterinarios', { ...person, cpf:'00000990003', crmv:'TESTE99003' }, '00000990003'],
      ['doadores', { documento:'00000990004', nome:'Doador', email:null, telefone:null }, '00000990004'],
    ] as const) {
      await call('post',resource).send(data).expect(201);
      await call('put',`${resource}/${key}`).send({ ...data, nome:'Cadastro editado' }).expect(200);
      expect((await call('get',`${resource}/${key}`).expect(200)).body.nome).toBe('Cadastro editado');
    }
    await call('post','adotantes').send({ ...person, cpf:'00000990005', email:person.email.toUpperCase() }).expect(409);
  });
  it('equipe, feira e chave composta de participantes', async () => {
    const cpf = '00000990002';
    await call('put',`abrigos/${cnpj}/equipe/voluntarios`).send({ pessoa:{ ...person, cpf }, funcao:'Apoio' }).expect(200);
    const feira = { cnpj_abrigo:cnpj, nome:'Feira teste', logradouro:'Praça', data:'2026-12-01' };
    const id = (await call('post','feiras').send({ feira, participantes:[cpf] }).expect(201)).body.id;
    await call('put',`feiras/${id}`).send({ feira:{ ...feira,nome:'Feira editada' }, participantes:[cpf] }).expect(200);
    await call('put',`feiras/${id}/participantes`).send({ participantes:['00000990999'] }).expect(409);
    expect((await call('get',`feiras/${id}/participantes`).expect(200)).body).toHaveLength(1);
    await call('delete',`abrigos/${cnpj}/equipe/voluntarios/${cpf}`).expect(200);
    expect((await call('get',`feiras/${id}/participantes`).expect(200)).body).toHaveLength(0);
    await call('delete',`feiras/${id}`).expect(200);
    await call('delete',`voluntarios/${cpf}`).expect(200);
  });
  it('atendimentos, retroativos, empate, peso nulo e exclusão', async () => {
    const cpf='00000990003';
    const visita={ cpf_veterinario:cpf,id_prontuario:recordId,data:'2026-11-01',diagnostico:'Saudável',tratamento:null,tipo:'consulta',peso:4 };
    await call('post','atendimentos').send(visita).expect(409);
    await call('put',`abrigos/${cnpj}/equipe/veterinarios`).send({ pessoa:{ ...person,cpf,crmv:'TESTE99003' } }).expect(200);
    const a=(await call('post','atendimentos').send(visita).expect(201)).body.id;
    const b=(await call('post','atendimentos').send({ ...visita,peso:5 }).expect(201)).body.id;
    const peso=async()=> (await call('get',`prontuarios/${recordId}`).expect(200)).body.peso;
    await call('put',`atendimentos/${a}`).send({ ...visita,peso:3 }).expect(200);
    expect(await peso()).toBe(5);
    await call('put',`atendimentos/${b}`).send({ ...visita,data:'2026-10-01',peso:5 }).expect(200);
    expect(await peso()).toBe(3);
    await call('put',`atendimentos/${a}`).send({ ...visita,peso:null }).expect(200);
    expect(await peso()).toBe(5);
    await call('delete',`veterinarios/${cpf}`).expect(409);
    await call('delete',`animais/${animalId}`).expect(409);
    await call('delete',`atendimentos/${b}`).expect(200);
    expect(await peso()).toBeNull();
    await call('delete',`atendimentos/${a}`).expect(200);
    await call('delete',`abrigos/${cnpj}/equipe/veterinarios/${cpf}`).expect(200);
    await call('delete',`veterinarios/${cpf}`).expect(200);
  });
  it('vacina, aplicação, dose repetida, espécie e histórico', async () => {
    const id=(await call('post','vacinas').send({ nome:'Vacina validação',especie_alvo:'cachorro' }).expect(201)).body.id;
    const aplicacao={ id_vacina:id,dose:1,data_aplicacao:'2026-11-01',lote:'L1' };
    const path=`prontuarios/${recordId}/aplicacoes`;
    await call('post',path).send({ aplicacao }).expect(409);
    await call('put',`vacinas/${id}`).send({ id,nome:'Vacina validação',especie_alvo:'ambos' }).expect(200);
    await call('post',path).send({ aplicacao }).expect(201);
    await call('post',path).send({ aplicacao }).expect(409);
    await call('put',`${path}/${id}/1`).send({ aplicacao:{ ...aplicacao,lote:'L2' } }).expect(200);
    expect((await call('get',path).expect(200)).body[0].lote).toBe('L2');
    await call('delete',`vacinas/${id}`).expect(409);
    await call('delete',`${path}/${id}/1`).expect(200);
    await call('delete',`vacinas/${id}`).expect(200);
  });
  it('doação anônima, atualização e anonimização ao excluir doador', async () => {
    const doacao={ cnpj_abrigo:cnpj,valor:10,descricao:null,data:'2026-11-01',tipo:'dinheiro' };
    const id=(await call('post','doacoes').send({ doacao,doador:null }).expect(201)).body.id;
    const doador={ documento:'00000990004',nome:'Doador',email:null,telefone:null };
    await call('put',`doacoes/${id}`).send({ doacao:{ ...doacao,valor:20 },doador }).expect(200);
    await call('delete',`doadores/${doador.documento}`).expect(200);
    expect((await call('get',`doacoes/${id}`).expect(200)).body.documento_doador).toBeNull();
    await call('delete',`doacoes/${id}`).expect(200);
  });
  it('foto: bytes, substituição, limites, remoção e cascata', async () => {
    const file=readFileSync('database/fotos/1-pacoca.jpg');
    const path=`animais/${animalId}/foto`;
    await call('put',path).attach('foto',file,'foto.jpg').expect(200);
    expect((await call('get',path).expect(200)).body).toEqual(file);
    await call('put',path).attach('foto',file,'substituta.jpg').expect(200);
    await call('put',path).attach('foto',Buffer.from('invalido'),'erro.jpg').expect(400);
    await call('put',path).attach('foto',Buffer.alloc(5*1024*1024+1),'grande.jpg').expect(413);
    await call('delete',path).expect(200);
    await call('get',path).expect(404);
    await call('put',path).attach('foto',file,'foto.jpg').expect(200);
    await call('delete',`animais/${animalId}`).expect(200);
    expect((await snapshot()).prontuario.some(p=>p.id===recordId)).toBe(false);
    expect((await call('get','fotos').expect(200)).body.some((p:{id_animal:number})=>p.id_animal===animalId)).toBe(false);
  });
  it('capacidade, transferência e exclusão sem foto', async () => {
    const a=(await call('post','animais').send({ animal,prontuario }).expect(201)).body.id;
    const b=(await call('post','animais').send({ animal,prontuario }).expect(201)).body.id;
    await call('put',`abrigos/${cnpj}`).send({ ...shelter,capacidade:1 }).expect(409);
    await call('put',`abrigos/${cnpj}`).send({ ...shelter,capacidade:2 }).expect(200);
    await call('post','animais').send({ animal,prontuario }).expect(409);
    const full=(await call('get','resumo-abrigos').expect(200)).body.find((r:{nome:string})=>r.nome==='Recanto Animal Floripa');
    expect(full.vagas_livres).toBe(0);
    await call('put',`animais/${a}`).send({ animal:{ ...animal,cnpj_abrigo:full.cnpj },prontuario }).expect(409);
    await call('delete',`animais/${a}`).expect(200);
    await call('delete',`animais/${b}`).expect(200);
    await call('delete',`abrigos/${cnpj}`).expect(200);
    await call('delete',`voluntarios/${person.cpf}`).expect(200);
    await call('delete',`adotantes/${person.cpf}`).expect(200);
  });
  it('procedure, reprovação e decisões concorrentes pela API; views atualizadas', async () => {
    const db=await snapshot();
    const pacoca=db.animal.find(a=>a.nome==='Paçoca')!;
    const neve=db.animal.find(a=>a.nome==='Neve')!;
    expect(neve.status).toBe('reservado');
    await call('post','pedidos-adocao').send({ adotante:person,id_animal:neve.id }).expect(409);
    const created=(await call('post','pedidos-adocao').send({ adotante:person,id_animal:pacoca.id }).expect(201)).body;
    expect(created.id).toBeGreaterThan(0);
    expect(created.data_pedido).toBe(today());
    await call('post','pedidos-adocao').send({ adotante:person,id_animal:pacoca.id }).expect(409);
    await call('post',`pedidos-adocao/${created.id}/decisao`).send({ decisao:'reprovado' }).expect(201);
    expect((await call('get',`animais/${pacoca.id}`).expect(200)).body.status).toBe('disponivel');
    await call('post','pedidos-adocao').send({ adotante:{ ...person,nome:'Atualizado' },id_animal:pacoca.id }).expect(201);
    expect((await call('get',`adotantes/${person.cpf}`).expect(200)).body.nome).toBe('Atualizado');
    const pending=(await snapshot()).pedido_adocao.filter(p=>p.id_animal===pacoca.id&&p.status==='pendente');
    const responses=await Promise.all(pending.map(p=>call('post',`pedidos-adocao/${p.id}/decisao`).send({ decisao:'aprovado' }).timeout(5000)));
    expect(responses.filter(r=>r.status===201)).toHaveLength(1);
    expect(responses.filter(r=>r.status===409)).toHaveLength(pending.length-1);
    const rows=(await call('get',`abrigos/${pacoca.cnpj_abrigo}/pedidos`).expect(200)).body.filter((p:{id_animal:number})=>p.id_animal===pacoca.id);
    expect(rows.filter((p:{status:string})=>p.status==='aprovado')).toHaveLength(1);
    expect(rows.every((p:{data_decisao:string})=>p.data_decisao)).toBe(true);
    expect(rows[0]).toHaveProperty('castrado');
    expect((await call('get','catalogo').expect(200)).body.some((a:{id:number})=>a.id===pacoca.id)).toBe(false);
    await call('delete',`animais/${pacoca.id}`).expect(409);
    await call('get','resumo-abrigos').expect(200);
  });
});
