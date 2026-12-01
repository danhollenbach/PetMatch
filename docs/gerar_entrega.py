#!/usr/bin/env python3
"""Gera a entrega final no padrão acadêmico da primeira entrega.
Dependências: reportlab e pypdf. Executar: python3 docs/gerar_entrega.py.
"""
from pathlib import Path
import re
from xml.etree.ElementTree import Element, SubElement, ElementTree
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.colors import HexColor, white, black
from reportlab.graphics.shapes import Drawing, Rect, Line, String, Polygon
from reportlab.graphics import renderPDF, renderSVG
from reportlab.platypus import Paragraph
from reportlab.lib.styles import ParagraphStyle
from pypdf import PdfReader
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont

# Usa a mesma família da primeira entrega quando disponível no sistema.
for regular,bold in [
 ('/System/Library/Fonts/Supplemental/Times New Roman.ttf', '/System/Library/Fonts/Supplemental/Times New Roman Bold.ttf'),
 ('/usr/share/fonts/truetype/liberation2/LiberationSerif-Regular.ttf', '/usr/share/fonts/truetype/liberation2/LiberationSerif-Bold.ttf'),
]:
 if Path(regular).exists() and Path(bold).exists():
  pdfmetrics.registerFont(TTFont('Times-Roman',regular))
  pdfmetrics.registerFont(TTFont('Times-Bold',bold))
  pdfmetrics.registerFontFamily('Times-Roman',normal='Times-Roman',bold='Times-Bold',italic='Times-Roman',boldItalic='Times-Bold')
  break

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'output/pdf'; OUT.mkdir(parents=True,exist_ok=True)
DIAG=ROOT/'docs/diagramas'; DIAG.mkdir(exist_ok=True)
SQL=(ROOT/'backend/database/schema.sql').read_text()
blocks=re.findall(r'CREATE TABLE (\w+) \(([\s\S]*?)\n\);',SQL)
W,H=595.276,841.89
WIDTH=W-144
pdf=Canvas(str(OUT/'PetMatch-entrega-final.pdf'),pagesize=(W,H))
pdf.setTitle('Projeto Final de Banco de Dados - Entrega final')
pdf.setAuthor('Caio Cordeiro de Sousa; Daniel Florencio Hollenbach; Rafael Dias Ghiorzi')
page_no=0
mxfile=Element('mxfile',host='app.diagrams.net')
body=ParagraphStyle('body',fontName='Times-Roman',fontSize=11,leading=14,textColor=black)
small=ParagraphStyle('small',parent=body,fontSize=10,leading=13)
def page(title=None):
 global page_no
 if page_no: pdf.showPage()
 page_no+=1
 pdf.setFillColor(black);pdf.setFont('Times-Roman',11);pdf.drawCentredString(W/2,38,str(page_no))
 if title: heading(title,752)
def heading(title,y):
 pdf.setFillColor(black);pdf.setFont('Times-Bold',12);pdf.drawString(72,y,title)
def text(txt,y,size='body',x=72,width=WIDTH):
 p=Paragraph(txt,body if size=='body' else small);_,h=p.wrap(width,700);p.drawOn(pdf,x,y-h);return y-h-12
def export(d,name,x=72,y=70):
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

def box(d,x,y,w,h,label,fill=HexColor('#a5d6f5'),font=9):
 d.add(Rect(x,y,w,h,fillColor=fill,strokeColor=black,strokeWidth=.6))
 d.add(String(x+w/2,y+h/2-font*.35,label,fontName='Helvetica',fontSize=font,textAnchor='middle',fillColor=black))

# Cabeçalho original fornecido pelo grupo, sem redesenhar a identidade da UnB.
logo=DIAG/'cabecalho-unb.png'
reference=PdfReader(ROOT/'docs/Projeto Final - Banco de Dados.pdf')
reference.pages[0].images[0].image.save(logo)
page()
pdf.drawImage(str(logo),72,770,width=340,height=340*159/1566,mask='auto')
heading('Alunos:',739)
text('Caio Cordeiro de Sousa, matrícula 232001362<br/>Daniel Florencio Hollenbach, matrícula 241020859<br/>Rafael Dias Ghiorzi, matrícula 232006144',727,x=108,width=WIDTH-36)
pdf.setFont('Times-Bold',13);pdf.drawCentredString(W/2,660,'Projeto Final de Banco de Dados')
pdf.setFont('Times-Roman',11);pdf.drawCentredString(W/2,643,'Entrega final do projeto.')
text('<b>GitHub:</b> <link href="https://github.com/danhollenbach/PetMatch" color="blue">https://github.com/danhollenbach/PetMatch</link>',621)
heading('Introdução:',587)
text('Abrigos de animais geralmente funcionam de forma isolada, cada um responsável por seus próprios registros de animais, atendimentos veterinários, funcionários e adotantes. Isso dificulta a busca de quem quer adotar e a visibilidade dos animais acolhidos. Este projeto propõe um banco de dados que integra vários abrigos e seus dados em uma base única. Ele reúne um catálogo comum de animais, cadastro único de adotantes e histórico clínico de cada animal, com atendimentos e vacinas. O sistema controla o fluxo dos pedidos de adoção e registra os veterinários e voluntários de cada abrigo, as feiras de adoção organizadas e as doações recebidas. Assim, tanto a gestão dos abrigos quanto o encontro entre animais e adotantes ficam mais simples!',568)
heading('Modelo Entidade Relacionamento:',415)
relations=[('ABRIGO', 'acolhe', 'ANIMAL', '1', '0..N'), ('ANIMAL', 'possui', 'PRONTUARIO', '1', '1'), ('ANIMAL', 'ilustra', 'FOTO_ANIMAL', '1', '0..1'), ('ANIMAL', 'recebe', 'PEDIDO_ADOCAO', '1', '0..N'), ('ADOTANTE', 'solicita', 'PEDIDO_ADOCAO', '1', '0..N'), ('PRONTUARIO', 'registra', 'ATENDIMENTO', '1', '0..N'), ('VETERINARIO', 'realiza', 'ATENDIMENTO', '1', '0..N'), ('PRONTUARIO', 'registra', 'APLICACAO', '1', '0..N'), ('VACINA', 'identifica', 'APLICACAO', '1', '0..N'), ('ABRIGO', 'recebe', 'DOACAO', '1', '0..N'), ('DOADOR', 'oferece', 'DOACAO', '0..1', '0..N'), ('ABRIGO', 'organiza', 'FEIRA_ADOCAO', '1', '0..N'), ('ABRIGO', 'compõe', 'ATUA', '1', '0..N'), ('VOLUNTARIO', 'integra', 'ATUA', '1', '0..N'), ('ABRIGO', 'mantém', 'VINCULO', '1', '0..N'), ('VETERINARIO', 'integra', 'VINCULO', '1', '0..N'), ('VOLUNTARIO', 'integra', 'PARTICIPA', '1', '0..N'), ('FEIRA_ADOCAO', 'reúne', 'PARTICIPA', '1', '0..N')]
d=Drawing(WIDTH,330)
for row,(parent,verb,child,left,right) in enumerate(relations):
 y=312-row*18
 box(d,0,y,132,15,parent,font=8)
 box(d,WIDTH-132,y,132,15,child,font=8)
 mid=WIDTH/2
 d.add(Line(132,y+7.5,mid-36,y+7.5,strokeColor=black,strokeWidth=.5))
 d.add(Line(mid+36,y+7.5,WIDTH-132,y+7.5,strokeColor=black,strokeWidth=.5))
 d.add(Polygon([mid-36,y+7.5,mid,y+15,mid+36,y+7.5,mid,y],fillColor=HexColor('#ffff99'),strokeColor=black,strokeWidth=.5))
 d.add(String(mid,y+5,verb,fontName='Times-Roman',fontSize=7.5,textAnchor='middle'))
 d.add(String(153,y+9,left,fontName='Times-Roman',fontSize=7))
 d.add(String(WIDTH-167,y+9,right,fontName='Times-Roman',fontSize=7))
export(d,'mer-academico',y=66)

# Colunas, tipos, nulabilidade, PK e FK obtidos do schema executável.
tables=[]
for name,raw in blocks:
 lines=[];composite=re.search(r'PRIMARY KEY \(([^)]+)\)',raw)
 pks=[x.strip() for x in composite.group(1).split(',')] if composite else []
 for line in raw.splitlines():
  line=line.split('--')[0].strip().rstrip(',')
  m=re.match(r'(\w+)\s+(VARCHAR\(\d+\)|CHAR\(\d+\)|NUMERIC\(\d+,\d+\)|SERIAL|INT|DATE|BOOLEAN|TEXT|BYTEA|TIMESTAMPTZ)(.*)',line)
  if not m: continue
  col,typ,rest=m.groups();pk='PRIMARY KEY' in rest or col in pks
  flags=('PK ' if pk else '')+('UQ ' if 'UNIQUE' in rest else '')+('NN' if pk or 'NOT NULL' in rest else 'NULL')
  lines.append(f'{col}: {typ} [{flags}]')
  ref=re.search(r'REFERENCES (\w+) \((\w+)\) ON DELETE (RESTRICT|CASCADE|SET NULL)',rest)
  if ref: lines.append(f'FK > {ref[1]}.{ref[2]} / {ref[3]}')
 tables.append((name,lines))
for i,group in enumerate([tables[:6],tables[6:12],tables[12:]],1):
 page('Modelo Relacional:' if i==1 else 'Modelo Relacional (continuação):')
 text('PK: chave primária; FK: chave estrangeira; UQ: único; NN: obrigatório; NULL: opcional. SERIAL indica geração automática pelo PostgreSQL.',735,'small')
 d=Drawing(WIDTH,600)
 for j,(name,lines) in enumerate(group):
  x=(j%2)*234;top=592-(j//2)*198;h=28+len(lines)*11.5
  d.add(Rect(x,top-h,217,h,fillColor=white,strokeColor=black,strokeWidth=.6))
  box(d,x,top-24,217,24,name,fill=HexColor('#ffff99'),font=10)
  for k,line in enumerate(lines):
   d.add(String(x+6,top-38-k*11.5,line,fontName='Helvetica',fontSize=8,fillColor=black))
 export(d,f'relacional-academico-{i}',y=80)

page('Camada de persistência:')
y=text('O cadastro de ANIMAL ilustra o caminho entre a interface gráfica e o PostgreSQL. A operação também cria o prontuário médico, garantindo o relacionamento obrigatório 1:1 dentro da mesma transação.',731)
d=Drawing(WIDTH,410)
steps=[('Interface gráfica - React','AnimalDialog / ações do frontend'),('Controller - NestJS','POST /api/animais'),('Serviço de domínio','Validação da entrada e seleção da operação'),('Regra de negócio','saveAnimal'),('Camada de persistência','DomainRepository / UnitOfWork / QueryRunner'),('Conexão com o banco','DatabaseService / driver pg / SQL parametrizado'),('PostgreSQL','INSERT ANIMAL / trigger cria PRONTUARIO'),('Resposta e atualização da interface','COMMIT e Id retornado / recarga dos dados')]
for i,(label,detail) in enumerate(steps):
 y=365-i*50;x=55;w=WIDTH-110
 box(d,x,y,w,35,label,fill=HexColor('#f1f1f1'),font=9)
 d.add(String(WIDTH/2,y+5,detail,fontName='Times-Roman',fontSize=8,textAnchor='middle'))
 if i<7:
  d.add(Line(WIDTH/2,y,WIDTH/2,y-15,strokeColor=black,strokeWidth=.6))
  d.add(Polygon([WIDTH/2,y-15,WIDTH/2-3,y-10,WIDTH/2+3,y-10],fillColor=black))
export(d,'persistencia-academica',y=232)
y=text('O serviço abre uma transação com advisory lock e lê o snapshot das 16 tabelas. A função de negócio insere o animal, relê o prontuário criado pelo trigger e o atualiza. O sucesso confirma todas as gravações com COMMIT; uma falha executa ROLLBACK, sem deixar registros parciais.',218)
text('As 78 consultas ficam em arquivos SQL separados, com parâmetros. Não há ORM. As fotos usam rotas próprias e são armazenadas em FOTO_ANIMAL.Dados, do tipo BYTEA, com limite de 5 MiB para JPEG ou PNG.',y)

page('Script SQL e funcionalidades implementadas:')
y=text('O script de criação e todos os códigos-fonte estão no repositório informado no início deste documento. Em um volume vazio, o Docker Compose executa, nesta ordem: schema.sql, triggers.sql, views.sql, procedures.sql, seed.sql e fotos.sql. A reprodução completa está descrita no README.',731)
y=text('O modelo contém 12 entidades principais, quatro tabelas associativas e FOTO_ANIMAL. Todas as entidades principais possuem pelo menos 10 registros na carga. As tabelas com Id SERIAL usam geração automática de chave primária. CPF, CNPJ e documentos são textuais; valores monetários e pesos usam NUMERIC.',y)
for title,txt in [
 ('CRUD e operações em várias tabelas','A interface permite cadastrar, consultar, editar e excluir registros quando as regras de histórico permitem. O cadastro de animal grava animal e prontuário; o cadastro de abrigo grava abrigo, coordenador e vínculo; a solicitação de adoção grava adotante e pedido.'),
 ('Views','vw_animais_disponiveis alimenta o catálogo; vw_resumo_abrigo apresenta ocupação, vagas, arrecadação e próxima feira; vw_pedidos_detalhados reúne os dados exibidos na aba de pedidos.'),
 ('Procedures','sp_solicitar_adocao cadastra ou atualiza o adotante e abre o pedido. sp_decidir_pedido bloqueia animal e pedido, valida a decisão e atualiza seu estado.'),
 ('Triggers e integridade','Triggers criam o prontuário, preenchem a data de decisão, efetivam a adoção, reprovam pedidos concorrentes, controlam a capacidade e recalculam o peso. PKs, FKs, CHECKs e índices únicos mantêm a integridade. A foto é opcional 1:1; o prontuário é obrigatório 1:1.'),
 ('Dado binário','A imagem é armazenada como BYTEA no PostgreSQL. A interface permite enviá-la, substituí-la e removê-la, e a API recupera os bytes após reinício. A carga inclui oito fotos ilustrativas.'),
]: y=text(f'<b>{title}:</b> {txt}',y)
heading('Indicação do uso de IA:',y-12)
y-=32
for item in [
 'Correção pontual dos modelos relacional e lógico, para alinhá-los às entidades, aos tipos e às restrições implementadas.',
 'Apoio à criação e à correção do script SQL, incluindo regras de integridade e objetos do banco.',
 'Uso do Codex na revisão do código e do ambiente, no diagnóstico e na correção das regras de peso e fuso horário e na elaboração e execução de testes.',
 'Apoio à produção dos diagramas, à revisão e formatação deste documento e à preparação do roteiro de apresentação.',
]: y=text('• '+item,y,'small')
pdf.save()
ElementTree(mxfile).write(DIAG/'petmatch-academico.drawio',encoding='utf-8',xml_declaration=True)
print(f'PDF gerado: {page_no} páginas A4 em retrato; {len(tables)} tabelas.')
