"use strict";
// Aba Refeições: meta de proteína, registro do dia e ideias de refeição. Usa as funções de app.js.
const REFEICOES=[["cafe","Café"],["almoco","Almoço"],["lanche","Lanche"],["janta","Janta"]];
const FONTES=[
  ["Guia Alimentar para a População Brasileira","https://bvsms.saude.gov.br/bvs/publicacoes/guia_alimentar_populacao_brasileira_2ed.pdf"],
  ["Posição da Sociedade Internacional de Nutrição Esportiva sobre proteína","https://jissn.biomedcentral.com/articles/10.1186/s12970-017-0177-8"],
  ["TACO, tabela de alimentos da Unicamp","https://www.nepa.unicamp.br/publicacoes/tabela-taco-pdf/"]
];
let A=null,comidaDia="",comidaQual="",pedido=0,gravando=false;
// Onde a pessoa almoça: fica lembrado no aparelho.
let onde="casa";try{onde=localStorage.getItem("almoco-onde")==="restaurante"?"restaurante":"casa"}catch{}
const g=n=>Math.round(n)+" g";
const decimal=t=>{const s=t.trim().replace(",",".");return /^\d+(\.\d+)?$/.test(s)?Number(s):NaN};
const horaDe=()=>{const h=new Date().getHours();return h<11?"cafe":h<16?"almoco":"janta"};

async function lerComida(){
  const n=++pedido,dia=comidaDia,[r,m,p,c,l]=(await Promise.all([
    A?{data:A.receitas}:banco.from("receitas").select("id,nome,refeicao,onde,minutos,preparo,receita_ingredientes(ordem,gramas,medida,alimentos(nome,proteina_100g))").order("id"),
    banco.from("metas_alimentares").select("g_por_kg"),
    // O peso mais recente até o dia; antes da primeira pesagem, vale a primeira.
    banco.from("pesagens").select("data,peso_kg").lte("data",dia).order("data",{ascending:false}).limit(1).then(x=>x.error||x.data.length?x:banco.from("pesagens").select("data,peso_kg").order("data").limit(1)),
    banco.from("refeicoes").select("id,refeicao,descricao,porcoes,proteina_g").eq("data",dia).order("id"),
    A?{data:A.alimentos}:banco.from("alimentos").select("id,nome,proteina_100g,medida,medida_g").not("medida","is",null)
  ])).map(exige);
  if(n!==pedido)return;
  const receitas=A?r:r.map(x=>{const itens=x.receita_ingredientes.sort((a,b)=>a.ordem-b.ordem);return{...x,itens,proteina:itens.reduce((s,i)=>s+i.gramas*i.alimentos.proteina_100g/100,0)}});
  A={receitas,alimentos:A?l:l.sort((a,b)=>a.nome.localeCompare(b.nome,"pt-BR")),dia,porKg:m.length?Number(m[0].g_por_kg):1.6,peso:p.length?Number(p[0].peso_kg):null,comidas:c};
}
async function atualizaComida(){
  try{await lerComida();if(tela==="alimentacao")pintaComida()}
  catch(e){if(tela==="alimentacao")$("tela").replaceChildren(el("div","topo lado",el("h1","","Alimentação")),el("p","lado","Não consegui carregar as refeições. Confira a internet."),el("div","fecho",botao("cheio",()=>mostra("alimentacao"),"Tentar de novo")))}
}
const pintaComida=()=>$("tela").replaceChildren(...telaComida());
function alimentacao(){
  comidaDia=hoje();comidaQual=horaDe();const pronta=A&&A.dia===comidaDia;atualizaComida();
  return pronta?telaComida():[el("div","topo lado",el("h1","","Alimentação")),el("p","lado vazio","Carregando...")];
}
// Grava, relê o dia e avisa. Um toque duplo não registra duas vezes.
async function grava(acao,aviso){
  if(gravando)return;gravando=true;
  try{exige(await acao());await atualizaComida();avisa(aviso);return""}
  catch(e){return"Não consegui salvar. Confira a internet e tente de novo."}
  finally{gravando=false}
}
const gravaOuAvisa=async(acao,aviso)=>{const erro=await grava(acao,aviso);if(erro)avisa(erro)};

function mudaDia(x){const d=data(comidaDia);d.setDate(d.getDate()+x);comidaDia=iso(d);atualizaComida()}
function telaComida(){
  const total=A.comidas.reduce((s,c)=>s+Number(c.proteina_g),0),meta=A.peso?Math.round(A.peso*A.porKg):0,pct=meta?Math.min(100,Math.round(100*total/meta)):0;
  const antes=botao("",()=>mudaDia(-1),"‹"),depois=botao("",()=>mudaDia(1),"›");antes.setAttribute("aria-label","Dia anterior");depois.setAttribute("aria-label","Próximo dia");depois.disabled=A.dia>=hoje();
  const svg=document.createElementNS(NS,"svg");svg.setAttribute("viewBox","0 0 100 100");svg.setAttribute("aria-hidden","true");
  [100,pct].forEach((x,i)=>{const c=document.createElementNS(NS,"circle");for(const[k,v]of Object.entries({cx:50,cy:50,r:44,pathLength:100,"stroke-dasharray":x+" 100"}))c.setAttribute(k,v);if(x||!i)svg.append(c)});
  const falta=meta-total,resumo=meta
    ?el("div","",el("h2","",falta>0?"Faltam "+g(Math.max(1,falta)):"Meta batida"),el("p","","de proteína. Meta do dia: "+meta+" g"),botao("leve",abrePeso,"Mudar peso ou meta"))
    :el("div","",el("h2","","Qual é o seu peso?"),el("p","","Com ele, calculo sua meta de proteína."),botao("leve",abrePeso,"Informar peso"));
  const ideias=A.receitas.filter(r=>r.refeicao===comidaQual&&(comidaQual!=="almoco"||r.onde===onde));
  const lugar=comidaQual==="almoco"?el("div","quais dois",...[["casa","Em casa"],["restaurante","Restaurante"]].map(([id,t])=>{const b=botao("",()=>{onde=id;try{localStorage.setItem("almoco-onde",id)}catch{}pintaComida()},t);b.setAttribute("aria-pressed",String(id===onde));return b})):"";
  const comidas=REFEICOES.flatMap(([id,rotulo])=>A.comidas.filter(c=>c.refeicao===id).map(c=>{
    const x=botao("",()=>{if(confirm("Apagar "+c.descricao+"?"))gravaOuAvisa(()=>banco.from("refeicoes").delete().eq("id",c.id),"Refeição apagada")},"×");x.setAttribute("aria-label","Apagar "+c.descricao);
    return el("div","comido",el("span","",el("b","",c.descricao),el("small","",rotulo+(Number(c.porcoes)!==1?", "+String(c.porcoes).replace(".",",")+" porção":""))),el("span","",g(c.proteina_g)),x)}));
  const abas=el("div","quais",...REFEICOES.map(([id,rotulo])=>{const b=botao("",()=>{comidaQual=id;pintaComida()},rotulo);b.setAttribute("aria-pressed",String(id===comidaQual));return b}));
  return[el("div","topo lado",el("h1","","Alimentação")),
    el("div","dias lado",antes,el("span","",quando(A.dia)),depois),
    el("section","lado anel",el("div","",svg,el("span","num",g(total))),resumo),
    secao("O que você comeu",...(comidas.length?comidas:[el("p","vazio","Nada registrado neste dia. Escolha uma ideia abaixo e toque em Comi.")])),
    secao("Ideias de refeição",abas,lugar,...ideias.map(cartaoReceita),botao("outra",abreOutra,"Comi outra coisa")),
    guia()];
}
function cartaoReceita(r){
  const n=el("span","num"),s=el("select","",...[[.5,"Meia porção"],[1,"1 porção"],[1.5,"1 porção e meia"],[2,"2 porções"]].map(([v,t])=>new Option(t,v)));s.value="1";s.setAttribute("aria-label","Porções de "+r.nome);
  const pinta=()=>{n.textContent=g(r.proteina*s.value)+" de proteína"};s.onchange=pinta;pinta();
  const b=botao("cheio",async()=>{b.disabled=true;await gravaOuAvisa(()=>banco.rpc("registrar_receita",{p_data:A.dia,p_refeicao:comidaQual,p_receita_id:r.id,p_porcoes:Number(s.value)}),"Refeição registrada");b.disabled=false},icone("ok"),"Comi");b.setAttribute("aria-label","Comi "+r.nome);
  return el("article","receita",el("div","linha",el("h3","",r.nome),n),el("p","sub",r.minutos?r.minutos+" min":"Medidas a olho"),
    el("details","",el("summary","",r.minutos?"Ingredientes e preparo":"Como montar o prato"),el("ul","",...r.itens.map(i=>el("li","",el("span","",i.alimentos.nome),el("span","",i.medida+" ("+i.gramas+(/^Leite/.test(i.alimentos.nome)?"\u00a0ml)":"\u00a0g)"))))),el("p","",r.preparo)),
    el("div","comer",s,b));
}
function guia(){
  const links=el("p","sub","Fontes: ");FONTES.forEach(([t,u],i)=>{const a=el("a","",t);a.href=u;a.target="_blank";a.rel="noopener";links.append(i?"; ":"",a)});links.append(". O valor do leite é uma referência de rótulo.");
  const s=secao("Para ganhar massa",
    el("p","","Divida a proteína ao longo do dia, de 3 em 3 ou 4 em 4 horas, com 20 a 40 g em cada refeição. Quem faz só três refeições precisa de um pouco mais em cada uma; um lanche simples ajuda a completar."),
    el("p","","Faça de arroz, feijão, ovos, carnes, verduras e frutas a base do prato. Deixe embutidos, biscoitos recheados e refrigerantes para exceções."),
    el("p","","Proteína sozinha não basta: sem comida suficiente no dia e sem treino, o músculo não cresce."),
    el("p","sub","Estas são ideias gerais para adultos saudáveis, não uma dieta. Quem tem doença nos rins ou no fígado, diabetes ou alergia, está grávida ou amamentando, ou tem menos de 18 anos deve seguir a orientação de um nutricionista ou médico."),links);
  s.classList.add("guia");return s;
}

/* janelas */
document.querySelectorAll("[data-fecha]").forEach(b=>{b.onclick=()=>b.closest("dialog").close()});
function abrePeso(){$("kg").value=A.peso?String(A.peso).replace(".",","):"";$("gkg").value=String(A.porKg);$("msgpeso").textContent="";$("peso").showModal()}
$("pesoform").onsubmit=async ev=>{
  ev.preventDefault();const kg=decimal($("kg").value);
  if(!(kg>=30&&kg<=300)){$("msgpeso").textContent="Digite o peso em quilos, entre 30 e 300. Exemplo: 78,5.";return}
  const erro=await grava(async()=>{
    const r=await banco.from("pesagens").upsert({data:A.dia,peso_kg:Math.round(kg*10)/10},{onConflict:"user_id,data"});
    return r.error?r:banco.from("metas_alimentares").upsert({g_por_kg:Number($("gkg").value)},{onConflict:"user_id"})},"Meta atualizada");
  if(erro)$("msgpeso").textContent=erro;else if(erro==="")$("peso").close();
};
let itens=[];
const qtd=n=>String(n).replace(".",",");
function abreOutra(){
  itens=[];$("manualform").reset();$("manual").open=false;$("msgoutra").textContent=$("msgmanual").textContent="";
  $("outra-r").textContent="Vai entrar em "+REFEICOES.find(r=>r[0]===comidaQual)[1]+", "+quando(A.dia).toLowerCase()+".";
  $("alimento").replaceChildren(new Option("Escolha na lista",""),...A.alimentos.map(a=>new Option(a.nome,a.id)));pintaItens();$("outra").showModal();
}
function pintaItens(){
  const total=itens.reduce((s,i)=>s+i.q*i.a.medida_g*i.a.proteina_100g/100,0);
  $("itens").replaceChildren(...itens.map(i=>{
    const s=el("select","",...[.5,1,1.5,2,2.5,3,4,5,6,7,8,9,10].map(n=>new Option(n===.5?"Meia":qtd(n)+"x",n)));s.value=String(i.q);s.setAttribute("aria-label","Quantidade de "+i.a.nome);
    s.onchange=()=>{i.q=Number(s.value);pintaItens()};
    const x=botao("",()=>{itens=itens.filter(y=>y!==i);pintaItens()},"×");x.type="button";x.setAttribute("aria-label","Tirar "+i.a.nome);
    return el("div","item-comida",el("span","",el("b","",i.a.nome),el("small","",i.a.medida+" ("+i.a.medida_g+(/^Leite/.test(i.a.nome)?"\u00a0ml)":"\u00a0g)"))),s,x)}),
    itens.length?el("p","num",g(total)+" de proteína"):el("p","vazio","Escolha cada alimento e ajuste a quantidade. Eu faço a conta."));
  $("salvaoutra").disabled=!itens.length;
}
$("alimento").onchange=()=>{
  const a=A.alimentos.find(x=>String(x.id)===$("alimento").value);$("alimento").value="";$("msgoutra").textContent="";
  if(!a)return;
  if(itens.some(i=>i.a.id===a.id)){$("msgoutra").textContent=a.nome+" já está na lista. Mude a quantidade.";return}
  if(itens.length>=12){$("msgoutra").textContent="São no máximo 12 alimentos por vez.";return}
  itens.push({a,q:1});pintaItens();
};
$("outraform").onsubmit=async ev=>{
  ev.preventDefault();if(!itens.length)return;
  const erro=await grava(()=>banco.rpc("registrar_alimentos",{p_data:A.dia,p_refeicao:comidaQual,p_itens:itens.map(i=>({alimento_id:i.a.id,quantidade:i.q}))}),"Refeição registrada");
  if(erro)$("msgoutra").textContent=erro;else if(erro==="")$("outra").close();
};
$("manualform").onsubmit=async ev=>{
  ev.preventDefault();const p=decimal($("gprot").value),t=$("oque").value.trim();
  if(!t||!(p>=0&&p<=300)){$("msgmanual").textContent="Escreva o nome e a proteína em gramas, de 0 a 300.";return}
  if(p>60&&!confirm(qtd(p)+" g de proteína é mais do que um prato grande de carne costuma ter. É mesmo a proteína, e não o peso da comida?"))return;
  const erro=await grava(()=>banco.from("refeicoes").insert({data:A.dia,refeicao:comidaQual,descricao:t,proteina_g:Math.round(p*10)/10}),"Refeição registrada");
  if(erro)$("msgmanual").textContent=erro;else if(erro==="")$("outra").close();
};
