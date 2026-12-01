import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { AppModule } from './../src/app.module.js';

// Exige o PostgreSQL do Compose com schema e carga (veja o README). Todo acesso
// passa pela API, que só executa os arquivos .sql de src/api/sql/.
describe('API com PostgreSQL real (e2e)', () => {
  let app: INestApplication<App>;

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();
    await app.init();
  });

  it('/health/database consulta o PostgreSQL real', () => {
    return request(app.getHttpServer())
      .get('/health/database')
      .expect(200)
      .expect({ status: 'ok', database: 'up' });
  });

  it('lê o snapshot com as 16 tabelas do esquema', async () => {
    const response = await request(app.getHttpServer()).get('/api/dados').expect(200);
    expect(Object.keys(response.body).sort()).toEqual([
      'abrigo', 'adotante', 'animal', 'aplicacao', 'atendimento', 'atua', 'doacao', 'doador',
      'feira_adocao', 'participa', 'pedido_adocao', 'prontuario', 'vacina', 'veterinario', 'vinculo', 'voluntario',
    ]);
  });

  it('preserva parâmetros como dados, inclusive texto parecido com SQL', async () => {
    const server = app.getHttpServer();
    const nome = "'; DROP TABLE animal; --";
    const documento = '00000000000';
    await request(server).delete(`/api/doadores/${documento}`); // limpa execução anterior interrompida
    try {
      const created = await request(server).post('/api/doadores')
        .send({ documento, nome, email: null, telefone: null }).expect(201);
      expect(created.body.nome).toBe(nome);
      const read = await request(server).get(`/api/doadores/${documento}`).expect(200);
      expect(read.body.nome).toBe(nome);
      await request(server).get('/api/animais').expect(200);
    } finally {
      await request(server).delete(`/api/doadores/${documento}`);
    }
  });

  it('lê os bytes de uma foto da carga (BYTEA) e lista as fotos', async () => {
    const server = app.getHttpServer();
    const list = await request(server).get('/api/fotos').expect(200);
    expect(list.body.length).toBeGreaterThan(0);
    const photo = await request(server).get(`/api/animais/${list.body[0].id_animal}/foto`).expect(200);
    expect(['image/jpeg', 'image/png']).toContain(photo.headers['content-type']);
    expect(Number(photo.headers['content-length'])).toBeGreaterThan(0);
  });

  afterAll(async () => {
    await app?.close();
  });
});
