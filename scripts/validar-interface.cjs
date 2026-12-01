// Requer Playwright instalado (PLAYWRIGHT_MODULE permite usar runtime externo).
// Executar apenas contra o ambiente isolado documentado no README.
const { chromium } = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const base = 'http://127.0.0.1:5174';
const out = 'docs/validacao/interface';
fs.mkdirSync(out,{recursive:true});
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true});
 const page=await browser.newPage({viewport:{width:1440,height:1000}});
 page.setDefaultTimeout(10000);
 const errors=[]; page.on('pageerror',e=>errors.push(e.message));
 const results=[];
 const snap=async name=>{await page.screenshot({path:`${out}/${name}.png`,fullPage:true});results.push(name);};
 const dialog=()=>page.getByRole('dialog');
 const fill=async(label,value)=>dialog().getByLabel(new RegExp('^'+RegExp.escape(label))).fill(value);
 const button=async(name)=>dialog().getByRole('button',{name,exact:true}).click();
 const confirm=async name=>{await page.getByRole('alertdialog').getByRole('button',{name,exact:true}).click();await page.getByRole('alertdialog').waitFor({state:'hidden'});};
 const save=async(name)=>{await button(name);await dialog().waitFor({state:'hidden'});};
 const selectSession=async()=>{await page.getByRole('button',{name:'Visitante',exact:true}).click();await page.getByRole('menuitem',{name:/Abrigo Ensaio UI/}).click();};
 const go=async path=>{await page.goto(`${base}${path}`);await selectSession();};
 const get=async path=>{const r=await page.request.get(`${base}/api/${path}`);assert.equal(r.status(),200);return r.json();};
 try {
 await page.goto(base);await page.getByRole('button',{name:'Visitante',exact:true}).waitFor();
 await page.getByRole('heading',{name:'Amora',exact:true}).waitFor();await snap('01-catalogo');
 await page.getByRole('button',{name:'Cadastrar abrigo',exact:true}).click();
 await fill('Nome do abrigo','Abrigo Ensaio UI');await fill('CNPJ','00000000880001');
 await dialog().getByLabel('Telefone',{exact:true}).nth(0).fill('61999998888');
 await fill('Capacidade','10');await fill('Logradouro','Rua do Ensaio');await fill('Cidade','Brasília');
 await dialog().getByLabel('UF',{exact:true}).click();await page.getByRole('option',{name:'DF',exact:true}).click();
 await fill('Nome completo','Coordenador UI');await fill('CPF','00000880001');
 await save('Cadastrar abrigo');await page.goto(`${base}/painel`);await page.getByRole('button',{name:'Abrigo Ensaio UI',exact:true}).click();
 await page.getByRole('heading',{name:'Abrigo Ensaio UI',exact:true}).waitFor();
 await page.getByRole('button',{name:'Editar dados',exact:true}).click();await fill('Capacidade','11');await save('Salvar alterações');
 await page.getByRole('button',{name:'Cadastrar animal',exact:true}).click();
 await fill('Nome','Animal UI');await fill('Raça','SRD');await fill('Observações','VALIDACAO_ROLLBACK');
 const before=await get('dados');let sends=0;page.on('request',r=>{if(r.method()==='POST'&&r.url().endsWith('/api/animais'))sends++;});
 await button('Cadastrar animal');await page.getByText('Falha controlada de validação: operação revertida.',{exact:true}).waitFor();
 assert.equal(await dialog().getByLabel('Nome',{exact:true}).inputValue(),'Animal UI');
 const after=await get('dados');assert.deepEqual(after.animal,before.animal);assert.deepEqual(after.prontuario,before.prontuario);
 assert.equal(sends,1);await snap('02-rollback-formulario-preservado');
 await fill('Observações','Ensaio concluído');await save('Cadastrar animal');
 await page.waitForURL('**/animais/*');const animalUrl=page.url();const id=Number(animalUrl.split('/').pop());
 await page.getByRole('button',{name:'Editar animal / prontuário'}).click();await fill('Nome','Animal UI editado');await save('Salvar alterações');
 const photo=page.getByLabel('Foto do animal',{exact:true});
 await photo.setInputFiles('backend/database/fotos/1-pacoca.jpg');await page.getByRole('img',{name:'Foto de Animal UI editado',exact:true}).waitFor();
 await photo.setInputFiles('backend/database/fotos/2-amora.jpg');await page.getByText('Foto salva.',{exact:true}).first().waitFor();
 await page.reload();await selectSession();await page.getByRole('img',{name:'Foto de Animal UI editado',exact:true}).waitFor();await snap('03-foto-persistida');
 await photo.setInputFiles({name:'invalido.txt',mimeType:'text/plain',buffer:Buffer.from('invalido')});
 await page.getByText('Selecione JPEG ou PNG de até 5 MB.',{exact:true}).first().waitFor();
 await photo.setInputFiles({name:'grande.jpg',mimeType:'image/jpeg',buffer:Buffer.alloc(5242881)});
 await page.getByRole('button',{name:'Remover foto',exact:true}).click();await page.getByRole('img',{name:'Foto de Animal UI editado',exact:true}).waitFor({state:'hidden'});
 await snap('04-sem-foto');await photo.setInputFiles('backend/database/fotos/1-pacoca.jpg');await page.getByRole('img',{name:'Foto de Animal UI editado',exact:true}).waitFor();
 await go('/painel?aba=cadastros');
 for(const [section,create,fields] of [
 ['Adotantes','Novo',{'CPF':'00000880002','Telefone':'61988887777','Nome':'Adotante UI','E-mail':'ui@example.com'}],
 ['Doadores','Novo',{'CPF ou CNPJ':'00000880003','Nome ou razão social':'Doador UI'}],
 ['Vacinas','Nova',{'Nome':'Vacina UI'}]]){
  await page.locator('section').filter({has:page.getByRole('heading',{name:new RegExp(section)})}).getByRole('button',{name:create,exact:true}).click();
  for(const [k,v]of Object.entries(fields))await fill(k,v);await save('Cadastrar');
  const name=fields.Nome||fields['Nome ou razão social'];
  await page.getByRole('button',{name:`Editar ${name}`,exact:true}).click();
  await fill(fields['Nome ou razão social']?'Nome ou razão social':'Nome',`${name} editado`);await save('Salvar');
  await page.getByRole('button',{name:`Excluir ${name} editado`,exact:true}).click();await page.getByRole('alertdialog').getByRole('button',{name:'Excluir',exact:true}).click();
  await page.getByRole('alertdialog').waitFor({state:'hidden'});
 }
 await snap('05-cadastros');
 await go('/painel?aba=pedidos');await page.getByText('Nenhum pedido',{exact:false}).first().waitFor();await snap('06-pedidos-vazios');
 await go('/abrigos/00000000880001');await snap('07-resumo-abrigo');
 await go('/painel?aba=equipe');
 await page.getByRole('button',{name:'Adicionar',exact:true}).click();await fill('CPF','00000880004');await fill('Nome','Voluntário UI');
 await fill('Função no abrigo','Apoio');await save('Adicionar');
 await page.locator('li').filter({hasText:'Voluntário UI'}).getByRole('button',{name:'Editar',exact:true}).click();await fill('Nome','Voluntário UI editado');await save('Salvar');
 await page.getByRole('button',{name:'Vincular',exact:true}).click();await fill('CPF','00000880005');await fill('CRMV','UI88005');await fill('Nome','Veterinário UI');await save('Vincular');
 await page.locator('li').filter({hasText:'Veterinário UI'}).getByRole('button',{name:'Editar',exact:true}).click();await fill('Nome','Veterinário UI editado');await save('Salvar');await snap('08-equipe');
 await go('/painel?aba=feiras');await page.getByRole('button',{name:'Nova feira',exact:true}).click();await fill('Nome do evento','Feira UI');await fill('Local (logradouro)','Praça UI');await fill('Data','2026-12-01');
 await dialog().getByRole('checkbox',{name:/Voluntário UI editado/}).check();await save('Criar feira');
 await page.getByRole('button',{name:'Editar feira',exact:true}).click();await fill('Nome do evento','Feira UI editada');await save('Salvar');await snap('09-feira');
 await page.getByRole('button',{name:'Excluir feira',exact:true}).click();await confirm('Excluir');
 await go(new URL(animalUrl).pathname);await page.getByRole('button',{name:'Novo atendimento',exact:true}).click();
 await dialog().getByLabel('Veterinário(a)').click();await page.getByRole('option',{name:/Veterinário UI editado/}).click();await fill('Diagnóstico','Consulta de ensaio');await fill('Peso aferido (kg)','4');await save('Registrar');
 await page.getByRole('button',{name:'Editar atendimento',exact:true}).click();await fill('Peso aferido (kg)','5');await save('Salvar');await snap('10-atendimento');
 await page.getByRole('button',{name:'Excluir atendimento',exact:true}).click();await confirm('Excluir');
 await page.getByRole('button',{name:'Registrar vacina',exact:true}).click();await dialog().getByLabel('Vacina',{exact:true}).click();await page.getByRole('option').first().click();await fill('Lote','LOTE-UI');await save('Registrar aplicação');
 await page.getByRole('button',{name:/^Editar .* dose 1$/}).click();await fill('Lote','LOTE-UI-EDITADO');await save('Salvar');await snap('11-vacinacao');
 await page.getByRole('button',{name:/^Excluir .* dose 1$/}).click();await confirm('Excluir');
 await go('/painel');await page.getByRole('button',{name:'Doação presencial',exact:true}).click();await fill('Valor (R$)','15');await save('Registrar doação');
 await page.getByRole('button',{name:'Editar doação',exact:true}).click();await fill('Valor (R$)','20');await save('Salvar');await snap('12-doacao');
 await page.getByRole('button',{name:'Excluir doação',exact:true}).click();await confirm('Excluir');
 await go('/painel?aba=equipe');await page.locator('li').filter({hasText:'Voluntário UI editado'}).getByRole('button',{name:'Remover',exact:true}).click();await confirm('Remover');
 await page.locator('li').filter({hasText:'Veterinário UI editado'}).getByRole('button',{name:'Desvincular',exact:true}).click();await confirm('Desvincular');
 await go(new URL(animalUrl).pathname);await page.getByRole('button',{name:'Excluir animal',exact:true}).click();
 await confirm('Confirmar');
 assert(!(await get('dados')).animal.some(a=>a.id===id));assert(!(await get('fotos')).some(a=>a.id_animal===id));
 await go('/painel');await page.getByRole('button',{name:'Excluir abrigo',exact:true}).click();
 await page.getByRole('alertdialog').getByRole('button',{name:'Excluir abrigo',exact:true}).click();await page.getByRole('alertdialog').waitFor({state:'hidden'});
 assert(!(await get('dados')).abrigo.some(a=>a.cnpj==='00000000880001'));
 assert.deepEqual(errors,[]);console.log(JSON.stringify({results,errors},null,2));
 fs.writeFileSync(`${out}/resultado.json`,JSON.stringify({results,errors},null,2));
 }catch(e){await page.screenshot({path:'tmp/validacao/falha-ui.png',fullPage:true});console.error(await page.locator('body').innerText());throw e;}
 finally{await browser.close();}
})();
