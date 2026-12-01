#!/usr/bin/env python3
"""Gera PDF e diagramas SVG editáveis a partir do schema canônico.
Dependência: reportlab. Executar da raiz: python3 docs/gerar_entrega.py.
"""
from pathlib import Path
import re
from xml.etree.ElementTree import Element, SubElement, ElementTree
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.colors import HexColor, white
from reportlab.graphics.shapes import Drawing, Rect, Line, String, Polygon
from reportlab.graphics import renderPDF, renderSVG
from reportlab.platypus import Paragraph
from reportlab.lib.styles import ParagraphStyle

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'output/pdf'; OUT.mkdir(parents=True,exist_ok=True)
DIAG=ROOT/'docs/diagramas'; DIAG.mkdir(exist_ok=True)
SQL=(ROOT/'backend/database/schema.sql').read_text()
blocks=re.findall(r'CREATE TABLE (\w+) \(([\s\S]*?)\n\);',SQL)
blue=HexColor('#143d50'); teal=HexColor('#167d8d'); grey=HexColor('#e8eff1'); ink=HexColor('#233746')
W,H=842,595
pdf=Canvas(str(OUT/'PetMatch-entrega-final.pdf'),pagesize=(W,H))
pdf.setTitle('PetMatch - Projeto Final de Banco de Dados')
pdf.setAuthor('Caio Cordeiro de Sousa; Daniel Florencio Hollenbach; Rafael Dias Ghiorzi')
page_no=0
mxfile=Element('mxfile',host='app.diagrams.net')
body=ParagraphStyle('body',fontName='Helvetica',fontSize=12,leading=18,textColor=ink)
small=ParagraphStyle('small',parent=body,fontSize=10,leading=14)
def page(title,sub=''):
 global page_no
 if page_no: pdf.showPage()
 page_no+=1
 pdf.setFillColor(blue);pdf.rect(0,H-83,W,83,fill=1,stroke=0)
 pdf.setFillColor(white);pdf.setFont('Helvetica-Bold',22);pdf.drawString(38,H-40,title)
 pdf.setFont('Helvetica',10);pdf.drawString(38,H-61,sub)
 pdf.setFillColor(ink);pdf.setFont('Helvetica',9);pdf.drawString(38,24,'PetMatch | Banco de Dados - UnB | Entrega final | 30/11/2026')
 pdf.drawRightString(W-38,24,str(page_no))
def text(txt,y,size='body',x=38,width=766):
 p=Paragraph(txt,body if size=='body' else small);_,h=p.wrap(width,600);p.drawOn(pdf,x,y-h);return y-h-12
def export(d,name,x=38,y=65):
 renderSVG.drawToFile(d,str(DIAG/f'{name}.svg'))
 renderPDF.drawToFile(d,str(DIAG/f'{name}.pdf'))
 renderPDF.draw(d,pdf,x,y)
 diagram=SubElement(mxfile,'diagram',name=name,id=name)
 model=SubElement(diagram,'mxGraphModel',page='1',pageWidth='842',pageHeight='595')
 root=SubElement(model,'root');SubElement(root,'mxCell',id='0');SubElement(root,'mxCell',id='1',parent='0')
 for i,shape in enumerate(d.contents,2):
  style='strokeColor=#167d8d;fillColor=#e8eff1;'
  if isinstance(shape,Rect):
   props=(shape.x,d.height-shape.y-shape.height,shape.width,shape.height);value='';style+='rounded=1;'
  elif isinstance(shape,String):
   width=max(50,len(shape.text)*shape.fontSize*.6)
   left=shape.x-width/2 if shape.textAnchor=='middle' else shape.x
   props=(left,d.height-shape.y-shape.fontSize,width,shape.fontSize*1.5);value=shape.text
   style=f'text;html=0;strokeColor=none;fillColor=none;align=left;fontSize={shape.fontSize};fontColor=#143d50;'
  elif isinstance(shape,Line):
   cell=SubElement(root,'mxCell',id=str(i),parent='1',edge='1',style='endArrow=none;strokeColor=#167d8d;')
   geo=SubElement(cell,'mxGeometry',relative='1',**{'as':'geometry'})
   SubElement(geo,'mxPoint',x=str(shape.x1),y=str(d.height-shape.y1),**{'as':'sourcePoint'})
   SubElement(geo,'mxPoint',x=str(shape.x2),y=str(d.height-shape.y2),**{'as':'targetPoint'})
   continue
  elif isinstance(shape,Polygon):
   xs=shape.points[::2];ys=shape.points[1::2]
   props=(min(xs),d.height-max(ys),max(xs)-min(xs),max(ys)-min(ys));value='';style+='shape=rhombus;fillColor=#ffffff;'
  else:continue
  cell=SubElement(root,'mxCell',id=str(i),parent='1',vertex='1',value=value,style=style)
  SubElement(cell,'mxGeometry',x=str(props[0]),y=str(props[1]),width=str(props[2]),height=str(props[3]),**{'as':'geometry'})
def box(d,x,y,w,h,label):
 d.add(Rect(x,y,w,h,rx=6,fillColor=grey,strokeColor=teal))
 d.add(String(x+w/2,y+h/2-4,label,fontName='Helvetica-Bold',fontSize=11,textAnchor='middle',fillColor=blue))

page('PetMatch','Projeto final de Banco de Dados | Universidade de Brasília')
y=text('<b>Repositório:</b> <link href="https://github.com/danhollenbach/PetMatch" color="#167d8d">https://github.com/danhollenbach/PetMatch</link>',480)
y=text('Caio Cordeiro de Sousa - matrícula 232001362<br/>Daniel Florencio Hollenbach - matrícula 241020859<br/>Rafael Dias Ghiorzi - matrícula 232006144',y)
y=text('<b>Introdução</b>',y-8)
y=text('Abrigos de animais geralmente funcionam de forma isolada, cada um responsável por seus registros de animais, atendimentos veterinários e adotantes. Isso dificulta a busca de quem quer adotar e a visibilidade dos animais acolhidos. O PetMatch integra diferentes abrigos em uma base única, com catálogo de animais, cadastro de adotantes, histórico clínico, vacinação, pedidos de adoção, doações, equipes e feiras.',y)
y=text('O sistema usa PostgreSQL 17, API NestJS com o driver pg e interface React. O modelo contém 12 entidades principais, quatro tabelas associativas e FOTO_ANIMAL, que armazena a imagem em BYTEA. A camada de persistência usa SQL parametrizado, sem ORM, com transações para operações que envolvem várias tabelas.',y)
text('O repositório reúne os scripts de criação, triggers, views, procedures e carga, além do código e das instruções de reprodução. Os diagramas seguintes foram reconstruídos a partir do schema implementado; os arquivos editáveis e o gerador acompanham a entrega.',y,'small')

# MER em painéis de relacionamentos, sem sobreposição de linhas. Os números
# junto das entidades representam quantas delas se relacionam com uma da outra.
relations=[
('ABRIGO','acolhe','ANIMAL','1','0..N'),
('ANIMAL','possui','PRONTUARIO','1','1'),
('ANIMAL','ilustra','FOTO_ANIMAL','1','0..1'),
('ANIMAL','recebe','PEDIDO_ADOCAO','1','0..N'),
('ADOTANTE','solicita','PEDIDO_ADOCAO','1','0..N'),
('PRONTUARIO','registra','ATENDIMENTO','1','0..N'),
('VETERINARIO','realiza','ATENDIMENTO','1','0..N'),
('PRONTUARIO','registra','APLICACAO','1','0..N'),
('VACINA','identifica','APLICACAO','1','0..N'),
('ABRIGO','recebe','DOACAO','1','0..N'),
('DOADOR','oferece','DOACAO','0..1','0..N'),
('ABRIGO','organiza','FEIRA_ADOCAO','1','0..N'),
('ABRIGO','compõe','ATUA','1','0..N'),
('VOLUNTARIO','integra','ATUA','1','0..N'),
('ABRIGO','mantém','VINCULO','1','0..N'),
('VETERINARIO','integra','VINCULO','1','0..N'),
('VOLUNTARIO','integra','PARTICIPA','1','0..N'),
('FEIRA_ADOCAO','reúne','PARTICIPA','1','0..N'),
]
mer=['erDiagram']
for idx,start in enumerate(range(0,len(relations),9),1):
 page(f'Modelo Entidade Relacionamento - {idx}/2','Notação de cardinalidades; entidades repetidas representam o mesmo conjunto.')
 d=Drawing(766,425)
 for row,(parent,verb,child,left,right) in enumerate(relations[start:start+9]):
  y=385-row*44
  box(d,0,y,210,32,parent);box(d,556,y,210,32,child)
  d.add(Line(210,y+16,310,y+16,strokeColor=teal));d.add(Line(456,y+16,556,y+16,strokeColor=teal))
  d.add(Polygon([310,y+16,383,y+34,456,y+16,383,y-2],fillColor=white,strokeColor=teal))
  d.add(String(383,y+12,verb,fontName='Helvetica',fontSize=10,textAnchor='middle'))
  d.add(String(240,y+23,left,fontSize=10));d.add(String(510,y+23,right,fontSize=10))
  l='|o' if left=='0..1' else '||';r='||' if right=='1' else ('o|' if right=='0..1' else 'o{')
  mer.append(f'    {parent} {l}--{r} {child} : "{verb}"')
 export(d,f'mer-{idx}',y=65)
(DIAG/'mer.mmd').write_text('\n'.join(mer)+'\n')

# Modelo relacional: colunas, tipos, nulabilidade, PK, UNIQUE e FKs reais.
tables=[]
for name,raw in blocks:
 lines=[];composite=re.search(r'PRIMARY KEY \(([^)]+)\)',raw)
 pks=[x.strip() for x in composite.group(1).split(',')] if composite else []
 for line in raw.splitlines():
  line=line.split('--')[0].strip().rstrip(',')
  m=re.match(r'(\w+)\s+(VARCHAR\(\d+\)|CHAR\(\d+\)|NUMERIC\(\d+,\d+\)|SERIAL|INT|DATE|BOOLEAN|TEXT|BYTEA|TIMESTAMPTZ)(.*)',line)
  if not m:continue
  col,typ,rest=m.groups();pk='PRIMARY KEY' in rest or col in pks
  flags=('PK ' if pk else '')+('UQ ' if 'UNIQUE' in rest else '')+('NN' if pk or 'NOT NULL' in rest else 'NULL')
  lines.append(f'{col} : {typ} [{flags}]')
  ref=re.search(r'REFERENCES (\w+) \((\w+)\) ON DELETE (RESTRICT|CASCADE|SET NULL)',rest)
  if ref:lines.append(f'  FK > {ref[1]}.{ref[2]} / {ref[3]}')
 tables.append((name,lines))
# Quatro páginas: as últimas tabelas associativas são menores.
groups=[tables[:4],tables[4:8],tables[8:12],tables[12:]]
for i,group in enumerate(groups,1):
 page(f'Modelo relacional - {i}/4','PK: chave primária | UQ: única | NN: obrigatória | NULL: opcional | SERIAL: geração automática')
 d=Drawing(766,425)
 for j,(name,lines) in enumerate(group):
  col=j%2;row=j//2;x=col*390
  h=34+len(lines)*12
  top=415-row*(140 if len(group)==5 else 215)
  y=top-h
  d.add(Rect(x,y,376,h,rx=5,fillColor=white,strokeColor=teal))
  d.add(Rect(x,top-27,376,27,fillColor=grey,strokeColor=teal))
  d.add(String(x+10,top-18,name,fontName='Helvetica-Bold',fontSize=12,fillColor=blue))
  for k,line in enumerate(lines):d.add(String(x+10,top-42-k*12,line,fontName='Helvetica',fontSize=9,fillColor=ink))
 export(d,f'modelo-relacional-{i}',y=65)

page('Integridade e decisões do modelo','As restrições completas estão em backend/database/schema.sql; regras automáticas em triggers.sql.')
y=480
for title,txt in [
('Identificadores e tipos','CPF/CNPJ/CEP são texto, preservando zeros à esquerda. Peso usa NUMERIC(5,2); valor monetário, NUMERIC(10,2). Datas clínicas usam DATE; atualização da foto usa TIMESTAMPTZ. Sexo, espécie, status e tipos têm CHECKs nomeados ck_*.'),
('Relacionamentos e exclusões','Animal tem prontuário obrigatório 1:1, criado por trigger. Sua foto é opcional 1:1. CASCADE remove dependências de animais, vínculos e feiras; SET NULL anonimiza doações quando o doador é excluído; RESTRICT preserva referências a abrigos, veterinários, adotantes e vacinas. A API também impede excluir animais com histórico.'),
('Unicidade e índices','Todas as FKs têm suporte de índice, próprio ou por prefixo de PK/UNIQUE. ux_adotante_email usa lower(email). ux_pedido_aprovado_por_animal permite só uma aprovação por animal; ux_pedido_pendente_por_adotante impede repetir pedido pendente do mesmo adotante para o mesmo animal.'),
('Regras automáticas','A aprovação adota o animal, preenche a decisão e reprova os outros pedidos pendentes. A capacidade considera animais não adotados. O peso é a última medição não nula, ordenada por data e Id, inclusive após correção ou exclusão. Fotos aceitam JPEG/PNG, de 1 byte a 5 MiB.'),
('Associações e regras do serviço','ATUA e VINCULO ligam pessoas aos abrigos. PARTICIPA liga voluntários às feiras; a API exige vínculo com o abrigo organizador. APLICACAO tem chave (prontuário, vacina, dose); a API exige espécie compatível. Regras do serviço complementam as restrições do banco.'),
]:y=text(f'<b>{title}.</b> {txt}',y,'small')

page('Persistência: cadastro de ANIMAL','POST /api/animais | Uma transação para animal e prontuário; nenhum SQL embutido em TypeScript.')
d=Drawing(766,290)
steps=[('Tela React','AnimalDialog + actions'),('Controller','DomainController.create'),('Serviço','DomainService + validação'),('Negócio','saveAnimal'),('Transação','DomainRepository / UnitOfWork'),('Execução','QueryRunner / DatabaseService'),('PostgreSQL','INSERT ANIMAL + trigger'),('Retorno','Prontuário + COMMIT + snapshot')]
for i,(label,detail) in enumerate(steps):
 row=i//4;col=i%4 if row==0 else 3-i%4;x=col*194;y=195-row*145
 box(d,x,y,180,65,label);d.add(String(x+90,y+13,detail,fontSize=8,textAnchor='middle',fillColor=ink))
 if i<3:d.add(Line(x+180,y+32,x+194,y+32,strokeColor=teal));d.add(Polygon([x+193,y+32,x+187,y+35,x+187,y+29],fillColor=teal))
 if i==3:d.add(Line(x+90,y,x+90,y-80,strokeColor=teal));d.add(Polygon([x+90,y-80,x+87,y-74,x+93,y-74],fillColor=teal))
 if 4<=i<7:d.add(Line(x,y+32,x-14,y+32,strokeColor=teal));d.add(Polygon([x-14,y+32,x-8,y+35,x-8,y+29],fillColor=teal))
export(d,'persistencia-animal',y=180)
y=text('O serviço valida a entrada antes de abrir a transação. QueryRunner executa BEGIN, advisory lock e o snapshot das 16 tabelas no mesmo cliente. saveAnimal insere o animal; o trigger cria o prontuário, que é relido e atualizado. As gravações exigem exatamente uma linha de retorno.',165,'small')
text('Sucesso confirma a transação e devolve o Id; o frontend recarrega os dados. Falha executa ROLLBACK e devolve erro HTTP sem persistência parcial. SQLs parametrizados ficam em backend/src/api/sql/. Fotos seguem o mesmo fluxo, em rotas próprias; seus bytes não entram no snapshot.',y,'small')

page('Objetos SQL, reprodução e uso de IA','Fontes executáveis e modelos editáveis acompanham o repositório.')
y=480
for txt in [
'<b>Views:</b> vw_animais_disponiveis alimenta o catálogo; vw_resumo_abrigo reúne ocupação, vagas, arrecadação e próxima feira; vw_pedidos_detalhados apresenta os pedidos com animal, adotante e abrigo.',
'<b>Carga de demonstração:</b> 10 abrigos, 30 animais, 30 prontuários, 15 pedidos, 12 atendimentos, 14 doações, 14 voluntários e 10 registros em cada uma das demais entidades principais. Todas as 12 entidades principais têm pelo menos 10 registros. Há oito fotos, dependências opcionais dos animais.',
'<b>Procedures:</b> sp_solicitar_adocao cadastra/atualiza adotante e cria pedido; sp_decidir_pedido trava animal e pedido nessa ordem e decide. Triggers mantêm prontuário, decisão, adoção, capacidade e peso.',
'<b>Reprodução:</b> seguir README.md. Em volume vazio, o Compose aplica schema.sql, triggers.sql, views.sql, procedures.sql, seed.sql e fotos.sql. As 78 consultas da API são versionadas. O SQL não é duplicado neste PDF para evitar divergência com a fonte executável.',
'<b>Indicação de uso de IA:</b> o documento anterior registra correção pontual dos modelos e recriação/correção do script SQL. Nesta finalização, o Codex foi usado para revisar código e ambiente, diagnosticar e corrigir regras de peso e fuso horário, elaborar e executar verificações, reconstruir diagramas e gerar documentação e roteiro de apresentação. As imagens da carga são ilustrativas; este registro não atribui sua autoria a uma ferramenta sem evidência.',
'<b>Limites e responsabilidade:</b> as evidências e pendências de validação são registradas em docs/validacao/RESULTADOS.md. O grupo deve conferir autoria, conteúdo e adequação acadêmica antes da submissão; a apresentação foi confirmada pelo grupo para 01/12/2026, às 14h (cerca de 10 minutos); aprovação do tema e comprovante de envio ainda dependem de confirmação.',
]:y=text(txt,y,'small')
pdf.save()
ElementTree(mxfile).write(DIAG/'petmatch.drawio',encoding='utf-8',xml_declaration=True)
print(f'PDF gerado: {page_no} páginas; {len(tables)} tabelas; {len(relations)} relações.')
