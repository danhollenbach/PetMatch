const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const assert=require('node:assert/strict');
const fs=require('node:fs');
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true});
 const page=await browser.newPage({viewport:{width:1440,height:1000}});page.setDefaultTimeout(10000);
 const root='http://127.0.0.1:5174';const out='docs/validacao/interface';
 try {
 await page.goto(root+'/animais/2');await page.getByRole('button',{name:'Solicitar adoção',exact:true}).click();
 const d=page.getByRole('dialog');
 for(const[label,value]of Object.entries({'CPF':'00000889999','Nome completo':'Adotante Ensaio UI','E-mail':'adocao-ui@example.com','Telefone':'61999998888'}))await d.getByLabel(new RegExp('^'+RegExp.escape(label))).fill(value);
 await d.getByRole('button',{name:'Enviar pedido',exact:true}).click();await d.waitFor({state:'hidden'});
 await page.getByRole('button',{name:'Visitante',exact:true}).click();await page.getByRole('menuitem',{name:/Abrigo Patas do Cerrado/}).click();
 await page.getByRole('link',{name:'Painel do abrigo',exact:true}).click();await page.getByRole('tab',{name:/Pedidos/}).click();
 await page.getByRole('button',{name:/Amora Adotante Ensaio UI/}).click();
 await page.screenshot({path:out+'/13-pedido-antes.png',fullPage:true});
 await d.getByRole('button',{name:'Aprovar adoção',exact:true}).click();await d.waitFor({state:'hidden'});
 const data=await(await page.request.get(root+'/api/dados')).json();assert.equal(data.animal.find(a=>a.id===2).status,'adotado');
 const pedidos=data.pedido_adocao.filter(p=>p.id_animal===2);assert.equal(pedidos.filter(p=>p.status==='aprovado').length,1);assert(pedidos.every(p=>p.data_decisao));
 await page.getByRole('button',{name:/^Aprovados/}).click();await page.screenshot({path:out+'/14-pedido-aprovado.png',fullPage:true});
 // Falhas de leitura simuladas no navegador; não são quedas reais do banco.
 await page.route('**/api/abrigos/*/pedidos',r=>r.fulfill({status:503,contentType:'application/json',body:JSON.stringify({message:'Falha simulada de leitura'})}));
 await page.reload();await page.getByRole('button',{name:'Abrigo Patas do Cerrado',exact:true}).click();
 await page.getByRole('alert').filter({hasText:'Falha simulada'}).waitFor();await page.screenshot({path:out+'/15-erro-view-pedidos.png',fullPage:true});await page.unroute('**/api/abrigos/*/pedidos');
 await page.route('**/api/catalogo',r=>r.fulfill({status:503,contentType:'application/json',body:JSON.stringify({message:'Falha simulada de catálogo'})}));
 await page.goto(root);await page.getByText(/Falha simulada de catálogo/).waitFor();await page.screenshot({path:out+'/16-erro-catalogo.png',fullPage:true});await page.unroute('**/api/catalogo');
 await page.route('**/api/catalogo',r=>r.fulfill({status:200,contentType:'application/json',body:'[]'}));await page.reload();await page.getByText(/Nenhum animal/).first().waitFor();await page.screenshot({path:out+'/17-catalogo-vazio.png',fullPage:true});await page.unroute('**/api/catalogo');
 await page.route('**/api/catalogo',async r=>{await new Promise(resolve=>setTimeout(resolve,1200));await r.continue();});await page.reload();await page.getByText(/Carregando/).first().waitFor();await page.screenshot({path:out+'/18-carregamento.png',fullPage:true});await page.unroute('**/api/catalogo');
 await page.goto(root);await page.getByRole('button',{name:'Gatos',exact:true}).click();
 assert(!(await page.locator('main').innerText()).includes('Thor'));
 fs.writeFileSync(out+'/adocao-resultado.json',JSON.stringify({adocao:'aprovada pela interface',decisao:pedidos.find(p=>p.status==='aprovado').data_decisao,errosSimulados:['pedidos','catalogo'],vazio:true,carregamento:true,filtroGatos:true},null,2));
 console.log('Adoção, erros de views, vazio, carregamento e filtro verificados.');
 }catch(e){console.error(await page.locator('body').innerText());throw e;}finally{await browser.close();}
})();
