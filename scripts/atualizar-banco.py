#!/usr/bin/env python3
"""Emite atualização transacional pós-merge; aplicar com psql -v ON_ERROR_STOP=1.
Não executa SQL nem lê credenciais. Definições vêm dos scripts canônicos.
"""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
db = root / 'backend/database'
schema = (db / 'schema.sql').read_text()
views = (db / 'views.sql').read_text()
triggers = (db / 'triggers.sql').read_text()
photo = re.search(r'CREATE TABLE FOTO_ANIMAL \([\s\S]*?\n\);', schema).group()
weight = re.search(r'CREATE FUNCTION fn_atendimento_atualiza_peso\(\)[\s\S]*?EXECUTE FUNCTION fn_atendimento_atualiza_peso\(\);', triggers).group()
print("BEGIN; SET LOCAL lock_timeout = '10s'; SELECT pg_advisory_xact_lock(hashtext('petmatch'));")
print("DO $$ BEGIN EXECUTE format('ALTER DATABASE %I SET timezone TO %L', current_database(), 'America/Sao_Paulo'); END $$;")
print(photo.replace('CREATE TABLE', 'CREATE TABLE IF NOT EXISTS', 1))
# A view anterior tem outra ordem de colunas: CREATE OR REPLACE não é compatível.
# Sem CASCADE: dependências externas interrompem e revertem a atualização.
print('DROP VIEW IF EXISTS vw_pedidos_detalhados;')
print(views[views.index('CREATE VIEW vw_pedidos_detalhados'):])
print('DROP TRIGGER IF EXISTS trg_atendimento_atualiza_peso ON ATENDIMENTO;')
print(weight.replace('CREATE FUNCTION', 'CREATE OR REPLACE FUNCTION', 1))
# Carrega fotos em tabela temporária; não troca fotos existentes nem associa a
# imagem ilustrativa a outro animal que tenha reutilizado um Id da carga.
print('CREATE TEMP TABLE fotos_carga (LIKE FOTO_ANIMAL INCLUDING DEFAULTS) ON COMMIT DROP;')
print((db / 'fotos.sql').read_text().replace('INSERT INTO FOTO_ANIMAL', 'INSERT INTO fotos_carga'))
print("""INSERT INTO FOTO_ANIMAL (Id_animal, Dados, Mime, Nome)
SELECT f.Id_animal, f.Dados, f.Mime, f.Nome FROM fotos_carga f
JOIN ANIMAL a ON a.Id = f.Id_animal
JOIN (VALUES (1,'Paçoca'),(2,'Amora'),(3,'Thor'),(5,'Bidu'),
             (6,'Mel'),(7,'Fumaça'),(8,'Nina'),(9,'Frajola')) esperado(id,nome)
  ON esperado.id = a.Id AND esperado.nome = a.Nome
ON CONFLICT (Id_animal) DO NOTHING;
COMMIT;""")
