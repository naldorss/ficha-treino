"use strict";
const $=id=>document.getElementById(id);
const NS="http://www.w3.org/2000/svg";
// Cria um elemento. Textos entram sempre como texto, nunca como HTML.
const el=(tag,classe,...filhos)=>{const e=document.createElement(tag);if(classe)e.className=classe;e.append(...filhos.filter(f=>f!=null));return e};
const icone=nome=>{const s=document.createElementNS(NS,"svg"),u=document.createElementNS(NS,"use");s.setAttribute("class","ic");s.setAttribute("aria-hidden","true");u.setAttribute("href","#i-"+nome);s.append(u);return s};
const botao=(classe,acao,...filhos)=>{const b=el("button",classe,...filhos);b.type="button";b.onclick=acao;return b};

const CARGAS=["Sem carga","Tubo amarelo","Tubo verde","Tubo vermelho","Tubo azul","Tubo preto","Dois tubos","Caneleira"];
const DIFICULDADES=["Fácil","Na medida","Difícil"];
const TELAS=[["inicio","Início"],["treino","Treino"],["programa","Programa"],["alimentacao","Refeições"],["evolucao","Evolução"]];
const FASES={1:"Base",2:"Massa",3:"Força e resistência"};

const banco=supabase.createClient(CONFIG.url,CONFIG.chave);
let D=null,dia=null,st=null,tela="inicio",ocupado=false,fimDescanso=0,totalDescanso=60,relogio=null;

/* datas: sempre no fuso do aparelho */
const iso=d=>d.getFullYear()+"-"+String(d.getMonth()+1).padStart(2,"0")+"-"+String(d.getDate()).padStart(2,"0");
const hoje=()=>iso(new Date());
const data=s=>{const[a,m,d]=s.split("-").map(Number);return new Date(a,m-1,d)};
const curta=s=>data(s).toLocaleDateString("pt-BR",{day:"2-digit",month:"2-digit"});
const semanaDia=(s,t)=>data(s).toLocaleDateString("pt-BR",{weekday:t}).replace(".","");
const quando=s=>s===hoje()?"Hoje":(t=>t[0].toUpperCase()+t.slice(1))(semanaDia(s,"long"))+", "+curta(s);

/* dados */
const um=x=>Array.isArray(x)?x[0]:x;
const exige=r=>{if(r.error)throw r.error;return r.data};
// O RLS do banco garante que só voltam os dados de quem entrou.
async function lerDados(){
  const[p,e]=(await Promise.all([
    banco.from("programacao").select("id,dia,semana,data_prevista,duracao_min,leve,treino_id,treinos(nome,aula,video_url,programa,fase),sessoes(data,dificuldade,dor_joelho,observacoes,sessao_exercicios(exercicio_id,series_feitas,carga,repeticoes))").order("dia"),
    banco.from("exercicios").select("id,nome,series,repeticoes,como_fazer,cuidado_joelhos,video_url,ordem,treino_id,rep_min,rep_max,descanso_seg,treinos(nome)").order("ordem")
  ])).map(exige);
  return{
    dias:p.map(d=>{
      const s=um(d.sessoes),x={dia:d.dia,id:d.id,semana:d.semana,prevista:d.data_prevista,min:d.duracao_min,
        foco:d.treinos.nome,treino:d.treino_id,leve:d.leve,programa:d.treinos.programa,fase:d.treinos.fase,aula:d.treinos.aula,video:d.treinos.video_url,feito:!!s,data:s?s.data:"",
        dif:s?s.dificuldade:"",dor:s?s.dor_joelho:null,obs:s&&s.observacoes||"",series:{},cargas:{},reps:{}};
      (s?s.sessao_exercicios:[]).forEach(l=>{x.series[l.exercicio_id]=l.series_feitas;x.cargas[l.exercicio_id]=l.carga||"";x.reps[l.exercicio_id]=l.repeticoes||[]});
      return x}),
    exercicios:e.map(x=>({id:x.id,treino:x.treino_id,aquece:x.treinos.nome==="Aquecimento",min:x.rep_min,max:x.rep_max,descanso:x.descanso_seg,nome:x.nome,series:x.series,reps:x.repeticoes,como:x.como_fazer,cuidado:x.cuidado_joelhos,video:x.video_url}))
  };
}
// Na semana leve, cada exercício tem metade das séries (a mesma conta do banco).
const doDia=d=>[...D.exercicios.filter(e=>e.aquece),...D.exercicios.filter(e=>e.treino===d.treino)].map(e=>d.leve?{...e,series:Math.ceil(e.series/2)}:e);
const contagem=(d,series)=>doDia(d).reduce((s,e)=>[s[0]+Math.min(series[e.id]||0,e.series),s[1]+e.series],[0,0]);
const proximo=()=>D.dias.find(d=>!d.feito);
const feitos=()=>D.dias.filter(d=>d.feito);

/* rascunho no aparelho, até salvar */
const chave=d=>"ficha-"+d.id;
const ler=d=>{try{return JSON.parse(localStorage.getItem(chave(d)))}catch{return null}};
const guarda=()=>{try{localStorage.setItem(chave(dia),JSON.stringify(st))}catch{}};
const limpa=d=>{try{localStorage.removeItem(chave(d))}catch{}};
const escolhe=d=>{dia=d;st=ler(d)||{s:{...d.series},c:{...d.cargas},r:Object.fromEntries(Object.entries(d.reps).map(([k,v])=>[k,[...v]])),dif:d.dif,dor:d.dor,obs:d.obs,data:d.data};st.r=st.r||{}};

/* progressão: compara com as últimas vezes do mesmo exercício, em qualquer fase */
function anteriores(e){
  const ids=new Set(D.exercicios.filter(x=>x.nome===e.nome).map(x=>x.id));
  return feitos().filter(d=>d!==dia&&(!dia.feito||d.data<dia.data)).sort((a,b)=>a.data<b.data?1:-1).flatMap(d=>{
    const id=Object.keys(d.reps).map(Number).find(k=>ids.has(k)&&d.reps[k].length);
    return id?[{reps:d.reps[id],carga:d.cargas[id],dor:d.dor,series:d.series[id],leve:d.leve}]:[]});
}
const TUBOS=CARGAS.slice(1,6);
function conselho(e,v){
  if(!v.length)return"Primeira vez: escolha uma carga em que ainda sobrariam 2 ou 3 repetições.";
  if(v[0].dor>3)return"Dor acima de 3 na última vez: use uma carga menor.";
  const u=v.filter(x=>!x.leve).slice(0,2),cheio=x=>x.series>=Math.min(e.series,3)&&x.reps.every(r=>r>=e.max);
  if(dia.leve||u.length<2||!u.every(cheio)||u[0].carga!==u[1].carga)return"";
  const i=TUBOS.indexOf(u[0].carga);
  return i<0?"Hora de evoluir: aumente a dificuldade.":i<TUBOS.length-1?"Hora de subir a carga: use o "+TUBOS[i+1].toLowerCase()+".":"Hora de subir a carga: use dois tubos.";
}

/* vídeos */
function yt(url){
  const m=/^https:\/\/(?:www\.)?(?:youtube\.com\/watch\?v=|youtu\.be\/)([\w-]{11})/.exec(url||"");
  return m&&{id:m[1],t:Number((/[?&]t=(\d+)/.exec(url)||[])[1]||0),url};
}
function player(v,nome){
  const f=el("iframe");f.title="Vídeo: "+nome;f.allow="autoplay; encrypted-media; picture-in-picture; fullscreen";f.referrerPolicy="strict-origin-when-cross-origin";
  f.src="https://www.youtube-nocookie.com/embed/"+v.id+"?autoplay=1&playsinline=1&rel=0&start="+v.t;
  return el("div","quadro",f);
}
const minuto=t=>Math.floor(t/60)+":"+String(t%60).padStart(2,"0");
const capaDe=d=>ilustra((doDia(d).find(e=>!e.aquece&&e.series&&Object.hasOwn(IMAGENS,e.nome))||{nome:""}).nome);

/* telas */
function mostra(nome){
  tela=nome;if(nome==="treino"&&!dia)escolhe(proximo()||D.dias[D.dias.length-1]);
  const t=$("tela");t.className=nome;t.replaceChildren(...{inicio,treino,programa,alimentacao,evolucao}[nome]());
  $("menu").replaceChildren(...TELAS.map(([id,rotulo])=>{const b=botao("",()=>mostra(id),icone(id),rotulo);if(id===nome)b.setAttribute("aria-current","page");return b}));
  scrollTo(0,0);t.focus({preventScroll:true});
}
const abre=d=>{escolhe(d);mostra("treino")};
const secao=(titulo,...x)=>el("section","sec lado",el("h2","",titulo),...x);
const numero=(n,t)=>el("div","",el("span","num",n),el("span","",t));
const plural=(n,a,b)=>n===1?a:b;

const tituloSemana=d=>"Semana "+d.semana+(FASES[d.fase]?", "+FASES[d.fase].toLowerCase():"")+(d.leve?" (leve)":"");
function inicio(){
  const p=proximo(),f=feitos(),sair=botao("",async()=>{await banco.auth.signOut();location.reload()},icone("sair"));sair.setAttribute("aria-label","Sair da conta");
  const topo=el("div","topo lado",el("p","",(t=>t[0].toUpperCase()+t.slice(1))(new Date().toLocaleDateString("pt-BR",{weekday:"long",day:"numeric",month:"long"}))),sair);
  const ref=p||D.dias[D.dias.length-1];let capa;
  if(p){
    const r=ler(p),[a]=r?contagem(p,r.s):[0],n=doDia(p).filter(e=>e.series).length;
    capa=el("section","capa",capaDe(p),el("p","quando",p.prevista<hoje()?"Próximo treino, era para "+curta(p.prevista):quando(p.prevista)),el("h1","",p.foco),
      el("p","meta",p.min+" min, "+n+" exercícios"+(/^Parque/.test(p.aula)?", no parque":"")),
      botao("cheio",()=>abre(p),icone("play"),a?"Continuar treino":"Começar treino"));
  }else capa=el("section","capa",capaDe(ref),el("h1","","Programa completo"),el("p","meta","Você fez os "+D.dias.length+" treinos."),botao("cheio",()=>mostra("evolucao"),"Ver evolução"));
  const semana=el("div","semana",...D.dias.filter(d=>d.semana===ref.semana).map(d=>{
    const b=botao((d.feito?"ok":"")+(d===p?" prox":""),()=>abre(d),semanaDia(d.prevista,"short"),el("b","",String(data(d.prevista).getDate())),el("i","",d.feito?icone("ok"):""));
    b.setAttribute("aria-label",quando(d.prevista)+": "+d.foco+(d.feito?", feito":""));return b}));
  const min=f.reduce((s,d)=>s+d.min,0);
  return[topo,capa,secao(tituloSemana(ref),semana),
    secao("Seu programa",el("div","placar",numero(f.length+"/"+D.dias.length,plural(f.length,"treino feito","treinos feitos")),numero(String(min),"minutos treinados"),numero(String(D.dias.length-f.length),plural(D.dias.length-f.length,"treino restante","treinos restantes"))))];
}

function treino(){
  const d=dia,v=yt(d.video),capa=el("section","capa",capaDe(d),
    el("p","quando","Dia "+d.dia+(d.feito?", feito em "+curta(d.data):", "+quando(d.prevista).toLowerCase())),el("h1","",d.foco),el("p","meta",d.min+" min. "+d.aula));
  const conta=el("span"),i=el("i"),andamento=el("div","andamento",conta,el("div","barra",i));
  const atualiza=()=>{const[a,b]=contagem(d,st.s);conta.textContent=a+" de "+b+" séries";i.style.width=(b?100*a/b:0)+"%"};atualiza();
  const lista=doDia(d).map(e=>cartao(e,atualiza));
  const fecho=el("div","fecho",botao("cheio",abreFim,d.feito?"Editar registro":"Concluir treino"));
  if(v){const a=el("a","leve",/^Parque/.test(d.aula)?"Aula reserva, para fazer em casa":"Abrir a aula completa no YouTube");a.href=v.url;a.target="_blank";a.rel="noopener";a.style.cssText="display:block;text-align:center;padding:14px";fecho.append(a)}
  const desmarca=d.feito?el("div","desmarca lado",botao("",()=>desfaz(d),"Desmarcar este dia")):null;
  const aviso=d.leve?el("p","dica lado","Semana leve: metade das séries, para o corpo recuperar. Mantenha a carga."):null;
  return[capa,desmarca,andamento,aviso,...lista,fecho].filter(Boolean);
}
function cartao(e,atualiza){
  const v=yt(e.video),corpo=el("div","corpo"),c=el("article","ex"+(e.series?"":" pular")),extras=el("div","extras");
  corpo.append(el("div","linha",el("h3","",e.nome),el("span","num",e.series>1?e.series+" x "+e.reps:e.reps)),el("p","",e.como),el("p","cuidado",e.cuidado));
  const desenho=ilustra(e.nome);
  if(v){
    const q=botao("quadro"+(desenho?"":" sem"),()=>q.replaceWith(player(v,e.nome)),desenho,el("span","tocar",icone("play"),v.t?"Ver no vídeo, "+minuto(v.t):"Ver vídeo"));q.setAttribute("aria-label","Ver vídeo de "+e.nome);c.append(q);
  }else if(desenho)c.append(el("div","quadro",desenho));
  const v0=e.min?anteriores(e):[];
  if(e.min){
    const t=conselho(e,v0);
    if(v0.length)corpo.append(el("p","ultima","Última vez: "+v0[0].reps.join(", ")+(v0[0].carga?", "+v0[0].carga.toLowerCase():"")));
    if(t)corpo.append(el("p","dica",t));
  }
  if(e.series){
    const g=el("div","series"),bs=[],ajuste=el("div","ajuste"),reps=()=>st.r[e.id]=st.r[e.id]||[];
    // Com repetições, cada série marcada mostra quantas foram; a última pode ser corrigida.
    const sugere=i=>reps()[i-1]||v0[0]?.reps[i]||v0[0]?.reps[v0[0].reps.length-1]||e.min;
    const muda=x=>{const r=reps();r[r.length-1]=Math.min(100,Math.max(1,r[r.length-1]+x));guarda();pinta()};
    const pinta=()=>{const n=st.s[e.id]||0;
    if(e.min){ajuste.hidden=!n;if(n){$n.textContent="Série "+n+": "+reps()[n-1]+" repetições"}}
    bs.forEach((b,i)=>{const on=n>i;b.setAttribute("aria-pressed",String(on));b.replaceChildren(e.series===1?(on?"Feito":"Marcar como feito"):on?(e.min?String(reps()[i]):icone("ok")):e.min?"Série "+(i+1):String(i+1));b.classList.toggle("falta",!on&&!!e.min)})};
    const $n=el("b"),menos=botao("",()=>muda(-1),"−"),mais=botao("",()=>muda(1),"+");menos.setAttribute("aria-label","Uma repetição a menos em "+e.nome);mais.setAttribute("aria-label","Uma repetição a mais em "+e.nome);ajuste.append(menos,$n,mais);
    for(let i=1;i<=e.series;i++){
      const b=botao(e.series===1?"uma":"",()=>{const antes=st.s[e.id]||0,n=antes>=i?i-1:i;st.s[e.id]=n;if(e.min){const r=reps();while(r.length<n)r.push(sugere(r.length));r.length=n}guarda();pinta();atualiza();if(n>antes&&n<e.series)descansa(e.descanso)});
      b.setAttribute("aria-label",e.nome+", série "+i+" de "+e.series);bs.push(b);g.append(b)}
    pinta();corpo.append(g);if(e.min)corpo.append(ajuste);
    if(/tubo|mini band|Elevação|Extensão/.test(e.nome)){
      const s=el("select","",new Option("Carga usada",""),...CARGAS.map(x=>new Option(x,x)));s.setAttribute("aria-label","Carga usada em "+e.nome);if(st.c[e.id]===undefined&&v0.length&&v0[0].carga)st.c[e.id]=v0[0].carga;s.value=st.c[e.id]||"";
      s.onchange=()=>{st.c[e.id]=s.value;guarda()};extras.append(s)}
  }
  if(extras.children.length)corpo.append(extras);
  c.append(corpo);return c;
}

function programa(){
  const p=proximo(),semanas=[...new Set(D.dias.map(d=>d.semana))];
  return[el("div","topo lado",el("h1","","Programa")),...semanas.map(s=>{
    const ds=D.dias.filter(d=>d.semana===s);
    return secao(tituloSemana(ds[0]),...ds.map(d=>botao("item"+(d.feito?" ok":"")+(d===p?" prox":""),()=>abre(d),el("span","num",String(d.dia)),
      el("span","",el("b","",d.foco),el("small","",d.feito?"Feito em "+curta(d.data)+", "+d.dif.toLowerCase():quando(d.prevista)+", "+d.min+" min")),
      d.feito?el("span","selo",icone("ok")):el("small","",d===p?"Próximo":""))))})];
}

function evolucao(){
  const f=feitos(),n=D.dias.length,pct=n?Math.round(100*f.length/n):0,semanas=[...new Set(D.dias.map(d=>d.semana))];
  const svg=document.createElementNS(NS,"svg");svg.setAttribute("viewBox","0 0 100 100");svg.setAttribute("aria-hidden","true");
  [100,pct].forEach(x=>{const c=document.createElementNS(NS,"circle");for(const[k,v]of Object.entries({cx:50,cy:50,r:44,pathLength:100,"stroke-dasharray":x+" 100"}))c.setAttribute(k,v);if(x)svg.append(c)});
  const col=el("div","colunas",...semanas.map(s=>{const ds=D.dias.filter(d=>d.semana===s),k=ds.filter(d=>d.feito).length,i=el("i");i.style.height=100*k/ds.length+"%";return el("div","",el("div","poste",i),el("b","",semanas.length>6?String(k):k+" de "+ds.length),el("small","",semanas.length>6?String(s):"Semana "+s))}));if(semanas.length>6)col.classList.add("muitas");col.style.setProperty("--n",semanas.length);
  const cargas=[];
  D.exercicios.forEach(e=>{const u=f.filter(d=>d.cargas[e.id]).map(d=>d.cargas[e.id]);if(u.length)cargas.push(el("div","reg",el("span","",e.nome),el("span","",u.length>1&&u[0]!==u[u.length-1]?u[0]+" → "+u[u.length-1]:u[u.length-1])))});
  const dor=f.filter(d=>d.dor!=null);
  const linhas=f.slice().reverse().map(d=>{const[a,b]=contagem(d,d.series);return el("div","reg",el("span","",d.foco),el("span","",curta(d.data)+", "+d.dif.toLowerCase()+(a?", "+a+" de "+b+" séries":"")))});
  return[el("div","topo lado",el("h1","","Evolução")),
    el("section","lado anel",el("div","",svg,el("span","num",pct+"%")),el("div","",el("h2","",f.length+" de "+n+" treinos"),el("p","",f.reduce((s,d)=>s+d.min,0)+" minutos treinados até agora"))),
    secao("Treinos por semana",col),
    ...(D.dias.some(d=>d.programa!=="padrao")?[secao("Dor no joelho",...(dor.length?dor.slice().reverse().map(d=>el("div","reg",el("span","",curta(d.data)+", "+d.foco),el("span","",d.dor+" de 10"))):[el("p","vazio","Informe a dor ao concluir um treino para acompanhar aqui.")]))]:[]),
    secao("Cargas",...(cargas.length?cargas:[el("p","vazio","Escolha a carga nos exercícios com tubo para ver a progressão.")])),
    secao("Histórico",...(linhas.length?linhas:[el("p","vazio","Seu primeiro treino concluído aparece aqui.")]))];
}

/* descanso */
function descansa(s){totalDescanso=s;fimDescanso=Date.now()+s*1000;$("descanso").hidden=false;clearInterval(relogio);relogio=setInterval(tique,250);tique()}
function tique(){
  const ms=fimDescanso-Date.now();
  if(ms<=0){clearInterval(relogio);$("descanso").hidden=true;try{navigator.vibrate(300)}catch{}return}
  $("tempo").textContent=minuto(Math.ceil(ms/1000));$("arco").setAttribute("stroke-dasharray",Math.min(100,100*ms/(totalDescanso*1000))+" 100");
}
$("mais").onclick=()=>{fimDescanso+=15000;totalDescanso+=15;tique()};
$("pular").onclick=()=>{fimDescanso=0;tique()};

/* conclusão */
function opcoes(){
  const cria=(lista,campo)=>lista.map(x=>{const b=botao("",()=>{if(campo==="dif")$("msg").textContent="";st[campo]=campo==="dor"&&st.dor===x?null:x;guarda();opcoes()},String(x));b.setAttribute("aria-pressed",String(st[campo]===x));return b});
  $("dif").replaceChildren(...cria(DIFICULDADES,"dif"));$("dor").replaceChildren(...cria([0,1,2,3,4,5,6,7,8,9,10],"dor"));
  $("aviso").hidden=!(st.dor>3);
}
function abreFim(){
  const[a,b]=contagem(dia,st.s);$("fim-r").textContent=dia.foco+", "+a+" de "+b+" séries marcadas.";
  $("dorcampo").hidden=dia.programa==="padrao";$("data").value=st.data||hoje();$("obs").value=st.obs||"";$("msg").textContent="";opcoes();$("fim").showModal();
}
$("voltar").onclick=()=>$("fim").close();
$("data").onchange=()=>{st.data=$("data").value;guarda()};
$("obs").oninput=()=>{st.obs=$("obs").value;guarda()};
let sumir;const avisa=t=>{const x=$("toast");x.textContent=t;x.hidden=false;clearTimeout(sumir);sumir=setTimeout(()=>{x.hidden=true},3500)};
$("fimform").onsubmit=async ev=>{
  ev.preventDefault();if(ocupado)return;
  if(!st.dif){$("msg").textContent="Escolha a dificuldade para salvar.";return}
  const d=dia,x=st;ocupado=true;$("salvar").disabled=true;$("salvar").textContent="Salvando...";$("msg").textContent="";
  try{
    exige(await banco.rpc("salvar_sessao",{p_programacao_id:d.id,p_data:$("data").value,p_dificuldade:x.dif,p_dor_joelho:x.dor??null,p_observacoes:x.obs||"",
      p_exercicios:doDia(d).filter(e=>e.series).map(e=>({exercicio_id:e.id,series_feitas:x.s[e.id]||0,carga:x.s[e.id]?x.c[e.id]||"":"",...(e.min&&x.s[e.id]?{repeticoes:x.r[e.id]}:{})}))}));
    limpa(d);dia=null;fimDescanso=0;
    try{D=await lerDados()}catch{location.reload();return}
    $("fim").close();mostra("inicio");avisa("Treino salvo");
  }catch(e){$("msg").textContent="Não consegui salvar. O que você marcou continua neste aparelho. Confira a internet e tente de novo. ("+e.message+")"}
  finally{ocupado=false;$("salvar").disabled=false;$("salvar").textContent="Salvar treino"}
};
async function desfaz(d){
  if(ocupado||!confirm("Desmarcar o dia "+d.dia+", "+d.foco+"? O registro deste treino será apagado."))return;
  ocupado=true;
  try{exige(await banco.from("sessoes").delete().eq("programacao_id",d.id));limpa(d);D=await lerDados();abre(D.dias.find(y=>y.id===d.id));avisa("Dia "+d.dia+" desmarcado")}
  catch(e){avisa("Não consegui desmarcar. Confira a internet.")}
  ocupado=false;
}

/* primeiro acesso: escolher o programa */
function comeco(){
  const s=new Date();s.setDate(s.getDate()+(8-(s.getDay()||7))%7);
  $("inicio").replaceChildren(...[0,1,2,3].map(i=>{const d=new Date(s);d.setDate(d.getDate()+7*i);return new Option(quando(iso(d)),iso(d))}));
}
$("novoform").onsubmit=async ev=>{
  ev.preventDefault();const p=new FormData($("novoform")).get("programa");$("montar").disabled=true;$("msgnovo").textContent="";
  try{exige(await banco.rpc("criar_programa",{p_programa:p,p_inicio:$("inicio").value}));await inicia()}
  catch(e){$("msgnovo").textContent="Não consegui montar o programa. Confira a internet e tente de novo. ("+e.message+")"}
  $("montar").disabled=false;
};
$("sairnovo").onclick=async()=>{await banco.auth.signOut();location.reload()};

/* entrada */
$("form").onsubmit=async ev=>{
  ev.preventDefault();$("entrar").disabled=true;$("msglogin").textContent="";
  const r=await banco.auth.signInWithPassword({email:$("email").value.trim(),password:$("senha").value});
  $("entrar").disabled=false;
  if(r.error){$("msglogin").textContent=r.error.code==="invalid_credentials"?"E-mail ou senha incorretos.":"Não consegui entrar. ("+r.error.message+")";return}
  $("senha").value="";inicia();
};
async function inicia(){
  const so=id=>["login","espera","app","novo"].forEach(x=>{$(x).hidden=x!==id});
  so("espera");$("denovo").hidden=true;$("estado").textContent="Carregando seus treinos...";
  try{
    const r=await banco.auth.getSession();if(!r.data.session){so("login");return}
    D=await lerDados();
    if(!D.dias.length){comeco();so("novo");return}
    so("app");mostra("inicio");
  }catch(e){$("estado").textContent="Não consegui carregar os treinos. Confira a internet. ("+e.message+")";$("denovo").hidden=false}
}
$("denovo").onclick=inicia;
inicia();
