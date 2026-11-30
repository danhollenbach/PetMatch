-- Carga de demonstração do PetMatch. Executado depois de procedures.sql
-- (05-seed.sql no Compose), só na criação de um volume vazio.
--
-- Baseada nos dados de exemplo do protótipo do frontend, ampliada
-- para ter pelo menos 10 registros nas tabelas principais. Os dados respeitam
-- os CHECKs, os triggers e as regras do backend:
--   * IDs SERIAL não são informados: os animais 1..30 e os pedidos 1..15 seguem
--     a ordem dos INSERT, por isso o script exige um banco vazio.
--   * O prontuário nasce pelo trigger trg_animal_cria_prontuario; aqui ele só
--     é completado com UPDATE.
--   * Todo pedido nasce pendente (trg_pedido_exige_animal_disponivel); os
--     históricos aprovados/reprovados são decididos depois com UPDATE, e a
--     aprovação adota o animal pelo trigger trg_pedido_aprovado_adota_animal.
--   * O peso dos prontuários com atendimento vem do trigger
--     trg_atendimento_atualiza_peso.
--   * Datas clínicas e de doação não estão no futuro; atendimentos e aplicações
--     são posteriores à abertura do prontuário; veterinários atendem só em
--     abrigos com VINCULO; participantes de feira atuam no abrigo da feira.
-- As fotos (dado binário) ficam em fotos.sql, executado logo depois (06-fotos.sql).

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM ANIMAL) OR EXISTS (SELECT 1 FROM ABRIGO) THEN
        RAISE EXCEPTION 'seed.sql deve ser executado em um banco vazio.';
    END IF;
END;
$$;

-- =====================================================================
-- ABRIGO (10)
-- =====================================================================

INSERT INTO ABRIGO (CNPJ, Nome, Telefone, Capacidade, Logradouro, CEP, UF, Cidade) VALUES
('12345678000190', 'Abrigo Patas do Cerrado',     '61933445566', 10, 'SHIN QI 5, Conjunto 3, Lote 12 - Lago Norte', '71505030', 'DF', 'Brasília'),
('23456789000101', 'Lar dos Bigodes',             '11987654321', 15, 'Rua Harmonia, 412 - Vila Madalena',           '05435000', 'SP', 'São Paulo'),
('34567890000112', 'Instituto Focinho Feliz',     '31932107654', 20, 'Av. do Contorno, 2150 - Floresta',            '30110017', 'MG', 'Belo Horizonte'),
('45678901000123', 'Recanto Animal Floripa',      '48991234567',  6, 'Rod. SC-401, km 8 - Saco Grande',             '88032005', 'SC', 'Florianópolis'),
('56789012000134', 'Abrigo Quatro Patas Goiânia', '62991230000',  8, 'Rua 115, 230 - Setor Sul',                    '74085300', 'GO', 'Goiânia'),
('67890123000145', 'ONG Miau Carioca',            '21987650000', 12, 'Rua Pinheiro Machado, 90 - Laranjeiras',      '22231090', 'RJ', 'Rio de Janeiro'),
('78901234000156', 'Lar Animal Salvador',         '71991110000', 10, 'Av. Oceânica, 1200 - Ondina',                 '40170010', 'BA', 'Salvador'),
('89012345000167', 'Protetores de Curitiba',      '41992220000',  9, 'Rua Mateus Leme, 4500 - São Lourenço',        '82200000', 'PR', 'Curitiba'),
('90123456000178', 'Casa dos Bichos POA',         '51993330000',  7, 'Av. Ipiranga, 6681 - Partenon',               '90619900', 'RS', 'Porto Alegre'),
('01234567000189', 'Recife Amigo Bicho',          '81994440000', 10, 'Rua da Aurora, 325 - Boa Vista',              '50050000', 'PE', 'Recife');

-- =====================================================================
-- VOLUNTARIO (14) e ATUA (15): todo abrigo tem uma Coordenação
-- =====================================================================

INSERT INTO VOLUNTARIO (CPF, Email, Nome, Telefone) VALUES
('10120230344', 'ana.lima@email.com',         'Ana Beatriz Lima',      '61981234567'),
('20230340455', 'pedro.alves@email.com',      'Pedro Henrique Alves',  '61982345678'),
('30340450566', 'larissa.nogueira@email.com', 'Larissa Nogueira',      NULL),
('40450560677', 'marcos.souza@email.com',     'Marcos Vinícius Souza', '11983456789'),
('50560670788', NULL,                         'Fernanda Rocha',        '11984567890'),
('60670780899', 'gabriel.costa@email.com',    'Gabriel Costa',         '31985678901'),
('70780890900', 'beatriz.santos@email.com',   'Beatriz Santos',        '48986789012'),
('80890900011', 'lucas.ferreira@email.com',   'Lucas Ferreira',        '48987890123'),
('90900011122', 'juliana.martins@email.com',  'Juliana Martins',       '62981112233'),
('11223344556', 'thiago.ramos@email.com',     'Thiago Ramos',          '21982223344'),
('22334455667', 'camila.araujo@email.com',    'Camila Araújo',         '71983334455'),
('33445566778', NULL,                         'Felipe Moreira',        '41984445566'),
('44556677889', 'renata.lopes@email.com',     'Renata Lopes',          '51985556677'),
('55667788990', 'igor.cavalcanti@email.com',  'Igor Cavalcanti',       NULL);

INSERT INTO ATUA (CNPJ_abrigo, CPF_voluntario, Funcao) VALUES
('12345678000190', '10120230344', 'Coordenação'),
('12345678000190', '20230340455', 'Cuidados diários'),
('12345678000190', '30340450566', 'Eventos'),
('23456789000101', '40450560677', 'Coordenação'),
('23456789000101', '50560670788', 'Lar temporário'),
('34567890000112', '60670780899', 'Coordenação'),
('34567890000112', '30340450566', 'Comunicação'),
('45678901000123', '70780890900', 'Coordenação'),
('45678901000123', '80890900011', 'Transporte'),
('56789012000134', '90900011122', 'Coordenação'),
('67890123000145', '11223344556', 'Coordenação'),
('78901234000156', '22334455667', 'Coordenação'),
('89012345000167', '33445566778', 'Coordenação'),
('90123456000178', '44556677889', 'Coordenação'),
('01234567000189', '55667788990', 'Coordenação');

-- =====================================================================
-- VETERINARIO (10) e VINCULO (12)
-- =====================================================================

INSERT INTO VETERINARIO (CPF, Email, Nome, Telefone, CRMV) VALUES
('11122233344', 'helena.duarte@vet.com.br',  'Dra. Helena Duarte',  '61991112222', 'DF-4521'),
('22233344455', 'rafael.moura@vet.com.br',   'Dr. Rafael Moura',    '11992223333', 'SP-18733'),
('33344455566', 'camila.rezende@vet.com.br', 'Dra. Camila Rezende', '31993334444', 'MG-9921'),
('44455566677', NULL,                        'Dr. Bruno Teixeira',  '48994445555', 'SC-3310'),
('55566677788', 'juliana.prado@vet.com.br',  'Dra. Juliana Prado',  NULL,          'DF-5102'),
('66677788899', 'paula.siqueira@vet.com.br', 'Dra. Paula Siqueira', '62995556666', 'GO-2210'),
('77788899900', 'andre.lacerda@vet.com.br',  'Dr. André Lacerda',   '21996667777', 'RJ-15402'),
('88899900011', NULL,                        'Dra. Tatiane Rocha',  '71997778888', 'BA-3307'),
('99900011122', 'henrique.bastos@vet.com.br','Dr. Henrique Bastos', '41998889999', 'PR-6120'),
('10111213141', 'livia.barreto@vet.com.br',  'Dra. Lívia Barreto',  '81999990000', 'PE-2789');

INSERT INTO VINCULO (CPF_veterinario, CNPJ_abrigo) VALUES
('11122233344', '12345678000190'),
('55566677788', '12345678000190'),
('22233344455', '23456789000101'),
('33344455566', '34567890000112'),
('22233344455', '34567890000112'),
('44455566677', '45678901000123'),
('66677788899', '56789012000134'),
('77788899900', '67890123000145'),
('88899900011', '78901234000156'),
('99900011122', '89012345000167'),
('99900011122', '90123456000178'),
('10111213141', '01234567000189');

-- =====================================================================
-- ANIMAL (30). Status inicial disponível, exceto os em tratamento;
-- adotados e reservados mudam depois, pelo fluxo de pedidos.
-- =====================================================================

INSERT INTO ANIMAL (CNPJ_abrigo, Sexo, Nome, Data_nascimento, Raca, Status, Castrado, Especie) VALUES
-- Patas do Cerrado (DF): ids 1..7
('12345678000190', 'M', 'Paçoca',     '2022-03-10', 'SRD',              'disponivel',    TRUE,  'cachorro'),
('12345678000190', 'F', 'Amora',      '2023-07-02', 'SRD',              'disponivel',    TRUE,  'gato'),
('12345678000190', 'M', 'Thor',       '2020-11-20', 'Labrador',         'disponivel',    TRUE,  'cachorro'),
('12345678000190', 'F', 'Jabuticaba', '2024-05-15', 'SRD',              'em_tratamento', FALSE, 'gato'),
('12345678000190', 'M', 'Bidu',       '2019-01-08', 'Beagle',           'disponivel',    TRUE,  'cachorro'),
('12345678000190', 'F', 'Mel',        '2021-09-30', 'SRD (Caramelo)',   'disponivel',    TRUE,  'cachorro'),
('12345678000190', 'M', 'Fumaça',     '2024-02-11', 'Siamês',           'disponivel',    FALSE, 'gato'),
-- Lar dos Bigodes (SP): ids 8..12
('23456789000101', 'F', 'Nina',       '2022-06-12', 'Persa',            'disponivel',    TRUE,  'gato'),
('23456789000101', 'M', 'Frajola',    '2021-04-01', 'SRD',              'disponivel',    TRUE,  'gato'),
('23456789000101', 'F', 'Luna',       '2025-01-20', 'SRD',              'disponivel',    FALSE, 'gato'),
('23456789000101', 'M', 'Café',       '2023-10-05', 'Maine Coon',       'disponivel',    TRUE,  'gato'),
('23456789000101', 'F', 'Pipoca',     '2020-08-08', 'SRD',              'disponivel',    TRUE,  'gato'),
-- Instituto Focinho Feliz (MG): ids 13..16
('34567890000112', 'M', 'Bolt',       '2021-12-01', 'Border Collie',    'disponivel',    TRUE,  'cachorro'),
('34567890000112', 'F', 'Pandora',    '2018-05-22', 'Pastor Alemão',    'disponivel',    TRUE,  'cachorro'),
('34567890000112', 'M', 'Tobias',     '2024-08-14', 'Shih Tzu',         'disponivel',    FALSE, 'cachorro'),
('34567890000112', 'F', 'Mimi',       '2023-03-03', 'Angorá',           'disponivel',    TRUE,  'gato'),
-- Recanto Animal Floripa (SC), lotado (6/6) para demonstrar a capacidade: ids 17..22
('45678901000123', 'M', 'Marley',     '2022-02-02', 'Golden Retriever', 'disponivel',    TRUE,  'cachorro'),
('45678901000123', 'F', 'Kiara',      '2023-12-24', 'SRD',              'disponivel',    TRUE,  'cachorro'),
('45678901000123', 'M', 'Sushi',      '2022-07-07', 'SRD',              'disponivel',    TRUE,  'gato'),
('45678901000123', 'M', 'Bento',      '2024-04-04', 'Dachshund',        'em_tratamento', FALSE, 'cachorro'),
('45678901000123', 'F', 'Lola',       '2020-10-10', 'Poodle',           'disponivel',    TRUE,  'cachorro'),
('45678901000123', 'M', 'Tigrinho',   '2025-03-15', 'SRD',              'disponivel',    FALSE, 'gato'),
-- Demais abrigos: ids 23..30
('56789012000134', 'M', 'Pingo',      '2023-05-10', 'SRD',              'disponivel',    TRUE,  'cachorro'),
('56789012000134', 'F', 'Belinha',    '2021-02-14', 'SRD',              'disponivel',    TRUE,  'cachorro'),
('67890123000145', 'M', 'Mingau',     '2024-06-01', 'SRD',              'disponivel',    FALSE, 'gato'),
('67890123000145', 'F', 'Cacau',      '2022-09-09', 'Siamês',           'disponivel',    TRUE,  'gato'),
('78901234000156', 'M', 'Dendê',      '2020-12-12', 'SRD',              'disponivel',    TRUE,  'cachorro'),
('89012345000167', 'F', 'Neve',       '2022-01-30', 'Husky Siberiano',  'disponivel',    TRUE,  'cachorro'),
('90123456000178', 'M', 'Chimarrão',  '2023-08-20', 'SRD',              'disponivel',    TRUE,  'gato'),
('01234567000189', 'M', 'Frevo',      '2024-03-03', 'SRD',              'em_tratamento', FALSE, 'cachorro');

-- =====================================================================
-- PRONTUARIO: os 30 já foram criados pelo trigger; completa os dados.
-- A abertura fica antes de qualquer atendimento ou aplicação.
-- =====================================================================

UPDATE PRONTUARIO p
   SET Data_abertura = d.Abertura::DATE,
       Peso          = d.Peso,
       Alergias      = d.Alergias,
       Observacoes   = d.Observacoes
  FROM (VALUES
    ( 1, '2026-01-15', 12.4, NULL,                    'Muito brincalhão, se dá bem com outros cães e crianças.'),
    ( 2, '2025-08-20',  3.6, NULL,                    'Tímida no início, adora colo depois que pega confiança.'),
    ( 3, '2026-01-15', 31.5, 'Frango',                'Ração hipoalergênica. Calmo e obediente, ideal para casa com quintal.'),
    ( 4, '2026-01-15',  3.0, NULL,                    'Em tratamento para rinotraqueíte. Isolada dos demais gatos.'),
    ( 5, '2026-01-15', 14.2, NULL,                    'Adotado em setembro/2026.'),
    ( 6, '2026-01-15', 15.8, 'Picada de pulga (DAPP)', 'Manter antipulgas em dia.'),
    ( 7, '2026-01-15',  4.1, NULL,                    'Curioso e falante. Castração agendada.'),
    ( 8, '2026-01-15',  4.4, NULL,                    'Precisa de escovação frequente.'),
    ( 9, '2026-01-15',  5.2, NULL,                    NULL),
    (10, '2026-01-15',  2.1, NULL,                    'Filhote resgatada com os irmãos.'),
    (11, '2026-01-15',  7.8, NULL,                    'Gigante gentil, convive bem com cães.'),
    (12, '2026-01-15',  NULL, NULL,                   'Adotada em agosto/2026.'),
    (13, '2026-01-15', 18.3, NULL,                    'Muita energia, precisa de passeios longos.'),
    (14, '2026-01-15', 29.0, 'Dipirona',              'Idosa e tranquila. Leve displasia controlada.'),
    (15, '2026-01-15',  5.6, NULL,                    NULL),
    (16, '2026-01-15',  3.9, NULL,                    NULL),
    (17, '2026-01-15', 32.1, NULL,                    'Ama água e bolinhas.'),
    (18, '2026-01-15', 11.0, NULL,                    NULL),
    (19, '2026-01-15',  4.8, NULL,                    NULL),
    (20, '2026-01-15',  6.2, NULL,                    'Recuperando-se de fratura na pata traseira esquerda.'),
    (21, '2026-01-15',  7.4, 'Ração com corantes',    NULL),
    (22, '2026-01-15',  1.6, NULL,                    NULL),
    (23, '2026-10-10',  9.5, NULL,                    'Resgatado na rodovia; muito dócil.'),
    (24, '2026-06-01', 13.2, NULL,                    'Convive bem com gatos.'),
    (25, '2026-10-28',  2.7, NULL,                    'Filhote encontrado em caixa de papelão.'),
    (26, '2026-07-15',  3.8, NULL,                    'Adotada em outubro/2026.'),
    (27, '2026-09-01', 20.4, 'Carne bovina',          'Guardião, precisa de adaptação gradual.'),
    (28, '2026-08-10', 21.0, NULL,                    'Reservada para adoção, aguardando decisão do pedido.'),
    (29, '2026-08-20',  4.6, NULL,                    'Adora caixas e janelas.'),
    (30, '2026-11-15',  7.0, NULL,                    'Internado com parvovirose.')
  ) AS d(Id_animal, Abertura, Peso, Alergias, Observacoes)
 WHERE p.Id_animal = d.Id_animal;

-- =====================================================================
-- VACINA (10) e APLICACAO (28): vacina compatível com a espécie do animal
-- =====================================================================

INSERT INTO VACINA (Nome, Especie_alvo) VALUES
('V10',             'cachorro'),   -- 1
('Antirrábica',     'ambos'),      -- 2
('V4 Felina',       'gato'),       -- 3
('V5 Felina',       'gato'),       -- 4
('Giárdia',         'cachorro'),   -- 5
('Gripe Canina',    'cachorro'),   -- 6
('Leishmaniose',    'cachorro'),   -- 7
('Leptospirose',    'cachorro'),   -- 8
('FeLV',            'gato'),       -- 9
('Tosse dos Canis', 'cachorro');   -- 10

INSERT INTO APLICACAO (Id_prontuario, Id_vacina, Dose, Data_aplicacao, Lote)
SELECT p.Id, a.Id_vacina, a.Dose, a.Data_aplicacao::DATE, a.Lote
  FROM (VALUES
    ( 1, 1, 1, '2026-03-15', 'V10-2611A'),
    ( 1, 1, 2, '2026-04-12', 'V10-2611B'),
    ( 1, 2, 1, '2026-04-12', 'RAB-0921'),
    ( 2, 3, 1, '2025-09-01', 'V4F-1180'),
    ( 2, 2, 1, '2025-10-01', 'RAB-0877'),
    ( 3, 1, 1, '2026-02-10', 'V10-1902'),
    ( 3, 2, 1, '2026-03-10', 'RAB-0310'),
    ( 3, 7, 1, '2026-03-10', 'LEI-5540'),
    ( 6, 1, 1, '2026-02-20', 'V10-1999'),
    ( 6, 5, 1, '2026-02-20', 'GIA-0042'),
    ( 7, 3, 1, '2026-05-02', 'V4F-2231'),
    ( 8, 4, 1, '2026-03-01', 'V5F-0101'),
    ( 8, 2, 1, '2026-03-01', 'RAB-1120'),
    ( 9, 3, 1, '2026-04-18', 'V4F-3012'),
    (13, 1, 1, '2026-01-20', 'V10-0120'),
    (13, 1, 2, '2026-02-17', 'V10-0217'),
    (13, 2, 1, '2026-02-17', 'RAB-0217'),
    (14, 1, 1, '2026-01-25', 'V10-0125'),
    (14, 2, 1, '2026-01-25', 'RAB-0125'),
    (17, 1, 1, '2026-02-05', 'V10-SC22'),
    (17, 2, 1, '2026-02-05', 'RAB-SC22'),
    (17, 6, 1, '2026-03-05', 'GRC-0305'),
    (19, 4, 1, '2026-04-01', 'V5F-SC01'),
    (21, 1, 1, '2026-05-10', 'V10-SC51'),
    (23, 1, 1, '2026-10-15', 'V10-GO15'),
    (25, 3, 1, '2026-11-02', 'V4F-RJ02'),
    (27, 8, 1, '2026-09-12', 'LEP-BA12'),
    (29, 9, 1, '2026-08-25', 'FLV-RS25')
  ) AS a(Id_animal, Id_vacina, Dose, Data_aplicacao, Lote)
  JOIN PRONTUARIO p ON p.Id_animal = a.Id_animal;

-- =====================================================================
-- ATENDIMENTO (12): o trigger atualiza o peso do prontuário pela medição
-- mais recente (ex.: Paçoca termina com 12,6 kg, do retorno de outubro).
-- =====================================================================

INSERT INTO ATENDIMENTO (CPF_veterinario, Id_prontuario, Data, Diagnostico, Tratamento, Tipo, Peso)
SELECT t.CPF_veterinario, p.Id, t.Data::DATE, t.Diagnostico, t.Tratamento, t.Tipo, t.Peso
  FROM (VALUES
    ('11122233344',  1, '2026-03-15', 'Check-up de entrada. Animal saudável.',              'Vermifugação e antipulgas.',                         'consulta',   12.1),
    ('11122233344',  3, '2026-06-20', 'Castração eletiva.',                                 'Repouso por 7 dias e colar elizabetano.',            'cirurgia',   31.5),
    ('11122233344',  4, '2026-11-05', 'Rinotraqueíte felina.',                              'Antibiótico por 10 dias e nebulização 2x ao dia.',   'consulta',    2.8),
    ('55566677788',  4, '2026-11-12', 'Melhora significativa dos sintomas respiratórios.',  'Manter medicação até o fim do ciclo.',               'retorno',     3.0),
    ('55566677788',  6, '2026-08-02', 'Hemograma e bioquímico dentro da normalidade.',      NULL,                                                 'exame',       NULL),
    ('22233344455',  8, '2026-09-10', 'Nós no pelo e leve dermatite.',                      'Tosa higiênica e shampoo terapêutico.',              'consulta',    4.4),
    ('33344455566', 14, '2026-07-14', 'Raio-X: displasia coxofemoral leve.',                'Condroprotetor diário.',                             'exame',      29.0),
    ('44455566677', 20, '2026-11-08', 'Fratura na pata traseira esquerda.',                 'Imobilização e analgesia por 15 dias.',              'emergencia',  6.2),
    ('11122233344',  1, '2026-10-20', 'Retorno sem alterações.',                            NULL,                                                 'retorno',    12.6),
    ('66677788899', 23, '2026-10-15', 'Check-up de entrada. Animal saudável.',              'Vermifugação.',                                      'consulta',    9.8),
    ('77788899900', 25, '2026-11-02', 'Otite leve.',                                        'Limpeza e gotas otológicas por 7 dias.',             'consulta',    2.9),
    ('10111213141', 30, '2026-11-18', 'Parvovirose confirmada por teste rápido.',           'Internação, fluidoterapia e isolamento.',            'emergencia',  7.1)
  ) AS t(CPF_veterinario, Id_animal, Data, Diagnostico, Tratamento, Tipo, Peso)
  JOIN PRONTUARIO p ON p.Id_animal = t.Id_animal;

-- =====================================================================
-- ADOTANTE (10) e PEDIDO_ADOCAO (15)
-- =====================================================================

INSERT INTO ADOTANTE (CPF, Email, Nome, Telefone) VALUES
('12312312387', 'mariana.oliveira@email.com', 'Mariana Oliveira',   '61988887777'),
('23423423498', 'joao.martins@email.com',     'João Pedro Martins', '11977776666'),
('34534534509', 'carla.mendes@email.com',     'Carla Mendes',       '31966665555'),
('45645645610', 'rodrigo.silva@email.com',    'Rodrigo Silva',      '48955554444'),
('56756756721', 'patricia.gomes@email.com',   'Patrícia Gomes',     '61944443333'),
('67867867832', 'eduardo.pires@email.com',    'Eduardo Pires',      '21933332222'),
('78978978943', 'aline.castro@email.com',     'Aline Castro',       '71922221111'),
('89089089054', 'vinicius.prado@email.com',   'Vinícius Prado',     '41911110000'),
('90190190165', 'larissa.teles@email.com',    'Larissa Teles',      '51900001111'),
('01201201276', 'bruno.cardoso@email.com',    'Bruno Cardoso',      '81988880000');

-- Todos nascem pendentes, com a data original do pedido (ids 1..15)
INSERT INTO PEDIDO_ADOCAO (Id_animal, CPF_adotante, Data_pedido) VALUES
( 5, '12312312387', '2026-09-02'),  --  1 Bidu     -> aprovado
( 1, '56756756721', '2026-11-12'),  --  2 Paçoca   -> pendente
( 7, '12312312387', '2026-11-15'),  --  3 Fumaça   -> pendente
( 1, '34534534509', '2026-10-20'),  --  4 Paçoca   -> reprovado
(12, '23423423498', '2026-08-10'),  --  5 Pipoca   -> aprovado
( 8, '23423423498', '2026-11-16'),  --  6 Nina     -> pendente
(13, '34534534509', '2026-11-10'),  --  7 Bolt     -> pendente
(17, '45645645610', '2026-11-17'),  --  8 Marley   -> pendente
( 6, '34534534509', '2026-11-14'),  --  9 Mel      -> pendente
( 1, '45645645610', '2026-11-17'),  -- 10 Paçoca   -> pendente
(26, '67867867832', '2026-10-01'),  -- 11 Cacau    -> aprovado
(26, '78978978943', '2026-10-03'),  -- 12 Cacau    -> reprovado pelo trigger da aprovação do 11
(28, '89089089054', '2026-11-20'),  -- 13 Neve     -> pendente (animal reservado)
(23, '90190190165', '2026-11-21'),  -- 14 Pingo    -> pendente
(27, '01201201276', '2026-11-05');  -- 15 Dendê    -> reprovado

-- Decisões históricas. A aprovação dispara trg_pedido_aprovado_adota_animal.
UPDATE PEDIDO_ADOCAO SET Status = 'reprovado', Data_decisao = '2026-10-25' WHERE Id = 4;
UPDATE PEDIDO_ADOCAO SET Status = 'aprovado',  Data_decisao = '2026-09-06' WHERE Id = 1;
UPDATE PEDIDO_ADOCAO SET Status = 'aprovado',  Data_decisao = '2026-08-15' WHERE Id = 5;
UPDATE PEDIDO_ADOCAO SET Status = 'aprovado',  Data_decisao = '2026-10-08' WHERE Id = 11;
UPDATE PEDIDO_ADOCAO SET Status = 'reprovado', Data_decisao = '2026-11-09' WHERE Id = 15;

-- Neve fica reservada enquanto o pedido 13 é analisado
UPDATE ANIMAL SET Status = 'reservado' WHERE Id = 28;

-- =====================================================================
-- DOADOR (10) e DOACAO (14)
-- =====================================================================

INSERT INTO DOADOR (Documento, Nome, Email, Telefone) VALUES
('98765432100',    'Ricardo Almeida',                 'ricardo.almeida@email.com',   '61977771111'),
('11222333000181', 'Pet Shop Amigo Fiel Ltda.',       'contato@amigofiel.com.br',    '6133221100'),
('87654321099',    'Sofia Barros',                    'sofia.barros@email.com',      NULL),
('22333444000192', 'Clínica Veterinária Vida Ltda.',  'contato@vetvida.com.br',      '3132109876'),
('12345678909',    'Helena Viana',                    'helena.viana@email.com',      '62988776655'),
('33444555000103', 'Agropecuária Bom Pasto Ltda.',    'vendas@bompasto.com.br',      '6232104455'),
('45678912300',    'Otávio Nunes',                    NULL,                          '21977665544'),
('44555666000114', 'Supermercado Boa Compra Ltda.',   'social@boacompra.com.br',     '7134567788'),
('56789123411',    'Clara Monteiro',                  'clara.monteiro@email.com',    NULL),
('55666777000125', 'Transportadora Rota Sul Ltda.',   'contato@rotasul.com.br',      '5133445566');

INSERT INTO DOACAO (CNPJ_abrigo, Documento_doador, Valor, Descricao, Data, Tipo) VALUES
('12345678000190', '98765432100',    250.00, NULL,                                   '2026-10-05', 'dinheiro'),
('12345678000190', '11222333000181',   NULL, '50 kg de ração para cães adultos',     '2026-10-18', 'insumo'),
('12345678000190', NULL,              80.00, 'Doação recebida na feira',             '2026-10-11', 'dinheiro'),
('12345678000190', '87654321099',      NULL, '20 cobertores e 10 caminhas',          '2026-11-10', 'insumo'),
('23456789000101', '98765432100',    150.00, NULL,                                   '2026-09-20', 'dinheiro'),
('23456789000101', NULL,               NULL, 'Areia higiênica (12 pacotes)',         '2026-11-03', 'insumo'),
('34567890000112', '22333444000192',   NULL, 'Vermífugos e antipulgas',              '2026-10-28', 'insumo'),
('34567890000112', '87654321099',    500.00, NULL,                                   '2026-11-12', 'dinheiro'),
('45678901000123', NULL,              40.00, NULL,                                   '2026-11-15', 'dinheiro'),
('56789012000134', '12345678909',    120.00, 'Para a castração do Pingo',            '2026-10-20', 'dinheiro'),
('56789012000134', '33444555000103',   NULL, '30 kg de ração e 2 casinhas',          '2026-11-01', 'insumo'),
('67890123000145', '45678912300',     75.50, NULL,                                   '2026-11-08', 'dinheiro'),
('78901234000156', '44555666000114',   NULL, 'Produtos de limpeza para os canis',    '2026-10-30', 'insumo'),
('90123456000178', '55666777000125',   NULL, 'Transporte de 4 animais para a feira', '2026-11-11', 'insumo');

-- =====================================================================
-- FEIRA_ADOCAO (10) e PARTICIPA (17): participantes atuam no abrigo da feira
-- =====================================================================

INSERT INTO FEIRA_ADOCAO (CNPJ_abrigo, Nome, Logradouro, Data) VALUES
('12345678000190', 'Feira de Adoção no Parque da Cidade', 'Parque da Cidade Sarah Kubitschek, Estacionamento 10', '2026-11-29'),  --  1
('12345678000190', 'Adota Cerrado no Shopping',           'ParkShopping, Piso 1 - SAI/SO Área 6580',              '2026-12-13'),  --  2
('12345678000190', 'Feira na Praça do Cruzeiro',          'Praça do Cruzeiro - Eixo Monumental',                  '2026-10-11'),  --  3
('23456789000101', 'Bigodes na Paulista',                 'Av. Paulista, 1578 - Vão livre do MASP',               '2026-12-06'),  --  4
('34567890000112', 'Focinho na Praça da Liberdade',       'Praça da Liberdade, s/n - Funcionários',               '2026-11-22'),  --  5
('45678901000123', 'Adote na Beira-Mar',                  'Av. Beira-Mar Norte - Trapiche',                       '2026-12-20'),  --  6
('56789012000134', 'Quatro Patas no Parque Vaca Brava',   'Parque Vaca Brava - Setor Bueno',                      '2026-12-12'),  --  7
('67890123000145', 'Miau no Aterro',                      'Aterro do Flamengo - Posto 2',                         '2026-11-15'),  --  8
('78901234000156', 'Adoção no Farol da Barra',            'Largo do Farol da Barra',                              '2026-12-05'),  --  9
('01234567000189', 'Amigo Bicho no Marco Zero',           'Praça Rio Branco (Marco Zero) - Recife Antigo',        '2026-12-19');  -- 10

INSERT INTO PARTICIPA (CPF_voluntario, Id_feira_adocao) VALUES
('10120230344', 1), ('30340450566', 1),
('20230340455', 2), ('30340450566', 2),
('10120230344', 3), ('20230340455', 3), ('30340450566', 3),
('40450560677', 4), ('50560670788', 4),
('60670780899', 5), ('30340450566', 5),
('70780890900', 6), ('80890900011', 6),
('90900011122', 7),
('11223344556', 8),
('22334455667', 9),
('55667788990', 10);
