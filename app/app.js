"use strict";
const $=function(i){return document.getElementById(i)};
const el=function(t,c,x){const e=document.createElement(t);if(c)e.className=c;if(x!=null)e.textContent=x;return e};
const CARGAS=["Sem carga","Tubo amarelo","Tubo verde","Tubo vermelho","Tubo azul","Tubo preto","Dois tubos","Caneleira"];
const banco=supabase.createClient(CONFIG.url,CONFIG.chave);
let D=null,dia=null,st=null,fim=0,rel=null,ocupado=false;
const hoje=function(){const d=new Date();return d.getFullYear()+"-"+String(d.getMonth()+1).padStart(2,"0")+"-"+String(d.getDate()).padStart(2,"0")};
const br=function(s){return s?s.split("-").reverse().slice(0,2).join("/"):""};
const ler=function(k){try{return JSON.parse(localStorage.getItem(k))}catch(e){return null}};
const grava=function(){try{localStorage.setItem("ficha-"+dia.dia,JSON.stringify(st))}catch(e){}};
const limpa=function(n){try{localStorage.removeItem("ficha-"+n)}catch(e){}};
const um=function(x){return Array.isArray(x)?x[0]:x};
const exige=function(r){if(r.error)throw r.error;return r.data};

// Lê o catálogo e o programa. O RLS garante que só voltam os dados de quem entrou.
async function lerDados(){
  const [p,e]=(await Promise.all([
    banco.from("programacao").select("id,dia,semana,data_prevista,duracao_min,treinos(nome,aula,video_url),sessoes(data,dificuldade,dor_joelho,observacoes,sessao_exercicios(exercicio_id,series_feitas,carga))").order("dia"),
    banco.from("exercicios").select("id,nome,series,repeticoes,como_fazer,cuidado_joelhos,video_url,ordem,treinos(nome)").order("ordem")
  ])).map(exige);
  return {
    dias:p.map(function(d){
      const s=um(d.sessoes),x={dia:d.dia,id:d.id,semana:d.semana,prevista:d.data_prevista,min:d.duracao_min,
        foco:d.treinos.nome,aula:d.treinos.aula,video:d.treinos.video_url,feito:!!s,data:s?s.data:"",
        dif:s?s.dificuldade:"",dor:s?s.dor_joelho:null,obs:s?s.observacoes||"":"",series:{},cargas:{}};
      (s?s.sessao_exercicios:[]).forEach(function(l){x.series[l.exercicio_id]=l.series_feitas;x.cargas[l.exercicio_id]=l.carga||""});
      return x}),
    exercicios:e.map(function(x){return {id:x.id,treino:x.treinos.nome,nome:x.nome,series:x.series,reps:x.repeticoes,como:x.como_fazer,cuidado:x.cuidado_joelhos,video:x.video_url}})
  };
}
const doDia=function(d){return D.exercicios.filter(function(e){return e.treino==="Aquecimento"}).concat(D.exercicios.filter(function(e){return e.treino===d.foco}))};
const erro=function(t){if(!D)$("sub").textContent=t;$("msg").className="err";$("msg").textContent=t};
const link=function(u,t){const a=el("a","vid",t);a.href=u;a.target="_blank";a.rel="noopener";return a};
const video=function(u){return /^https:\/\//.test(u||"")};

function topo(){
  const f=D.dias.filter(function(d){return d.feito}),m=f.reduce(function(s,d){return s+d.min},0);
  $("pct").style.width=(100*f.length/D.dias.length)+"%";
  $("res").textContent=f.length+" de "+D.dias.length+" treinos feitos, "+m+" minutos";
  const n=$("dias"),x=n.scrollLeft;n.replaceChildren();
  D.dias.forEach(function(d){
    const b=el("button",d.feito?"ok":"");b.append(el("b","",d.dia),d.feito?"Feito":br(d.prevista));
    b.setAttribute("aria-label","Dia "+d.dia+", "+d.foco+(d.feito?", feito":""));
    if(d===dia)b.setAttribute("aria-current","true");
    b.onclick=function(){abre(d)};n.append(b)});
  n.scrollLeft=x;
}
function abre(d){
  dia=d;
  st=ler("ficha-"+d.dia)||{s:d.series||{},c:d.cargas||{},dif:d.dif,dor:d.dor,obs:d.obs,data:d.data};
  $("tit").textContent=d.foco;
  $("sub").textContent="Dia "+d.dia+", semana "+d.semana+", previsto para "+br(d.prevista)+", "+d.min+" min";
  $("msg").textContent="";topo();
  const a=$("dias").querySelector("[aria-current]");if(a)$("dias").scrollLeft=a.offsetLeft-$("dias").offsetLeft-80;
  const L=$("lista");L.replaceChildren();
  if(video(d.video)){const r=el("div","row");r.append(link(d.video,/^Parque/.test(d.aula)?"Aula reserva, para fazer em casa":"Ver a aula completa"));L.append(r)}
  if(/^Parque/.test(d.aula))L.append(el("p","","Local: "+d.aula));
  doDia(d).forEach(function(e){L.append(cartao(e))});
  $("dor").value=st.dor==null?"":String(st.dor);$("obs").value=st.obs||"";$("data").value=st.data||hoje();
  difs();dorAviso();
  $("salvar").textContent=d.feito?"Salvar alterações":"Concluir treino";$("desfazer").hidden=!d.feito;
  window.scrollTo(0,0);
}
function cartao(e){
  const k=e.id,c=el("article","ex"+(e.series?"":" no")),t=el("div","top");
  t.append(el("h3","",e.nome),el("span","num",e.series?(e.series>1?e.series+" x ":"")+e.reps:e.reps));
  c.append(t,el("p","",e.como),el("p","care","Cuidado: "+e.cuidado));
  const r=el("div","row");
  for(let i=1;i<=e.series;i++){
    const b=el("button","set",i);b.setAttribute("aria-label",e.nome+", série "+i);
    b.onclick=function(){const n=(st.s[k]||0)>=i?i-1:i,sobe=n>(st.s[k]||0);st.s[k]=n;grava();pinta();if(sobe&&i<e.series)descanso(60)};
    r.append(b)}
  const pinta=function(){r.querySelectorAll(".set").forEach(function(b,i){b.setAttribute("aria-pressed",String((st.s[k]||0)>i))})};pinta();
  if(video(e.video))r.append(link(e.video,"Vídeo"));
  c.append(r);
  if(/tubo|Elevação/.test(e.nome)){
    const s=el("select");s.setAttribute("aria-label","Carga usada em "+e.nome);s.append(new Option("Carga usada",""));
    CARGAS.forEach(function(x){s.append(new Option(x,x))});s.value=st.c[k]||"";
    s.onchange=function(){st.c[k]=s.value;grava()};
    const q=el("div","row");q.append(s);c.append(q)}
  return c;
}
function difs(){const g=$("dif");g.replaceChildren();["Fácil","Na medida","Difícil"].forEach(function(x){const b=el("button","",x);b.setAttribute("aria-pressed",String(st.dif===x));b.onclick=function(){st.dif=x;grava();difs()};g.append(b)})}
function dorAviso(){$("aviso").hidden=!(Number($("dor").value)>3)}
function descanso(s){fim=Date.now()+s*1000;$("rest").hidden=false;clearInterval(rel);rel=setInterval(tique,250);tique()}
function tique(){const s=Math.ceil((fim-Date.now())/1000);if(s<=0){clearInterval(rel);$("rest").hidden=true;try{navigator.vibrate(300)}catch(e){}return}$("tempo").textContent="Descanso "+s+" s"}
async function envia(feito){
  if(ocupado)return;
  if(feito&&!st.dif){erro("Escolha a dificuldade antes de concluir.");return}
  const d=dia,x=st;
  ocupado=true;$("salvar").disabled=true;$("msg").className="";$("msg").textContent="Salvando...";
  try{
    if(feito)exige(await banco.rpc("salvar_sessao",{p_programacao_id:d.id,p_data:x.data||hoje(),p_dificuldade:x.dif,p_dor_joelho:x.dor==null?null:x.dor,p_observacoes:x.obs||"",
      p_exercicios:doDia(d).filter(function(e){return e.series}).map(function(e){return {exercicio_id:e.id,series_feitas:x.s[e.id]||0,carga:x.c[e.id]||""}})}));
    else exige(await banco.from("sessoes").delete().eq("programacao_id",d.id));
    limpa(d.dia);D=await lerDados();
    if(dia.dia===d.dia){abre(D.dias.find(function(y){return y.dia===d.dia}));$("msg").textContent=feito?"Treino salvo.":"Treino marcado como não feito.";$("msg").scrollIntoView({block:"center"})}else topo();
  }catch(e){erro("Não consegui salvar. O que você marcou continua neste aparelho. Confira a internet e tente de novo. ("+e.message+")")}
  ocupado=false;$("salvar").disabled=false;
}
$("dor").append(new Option("Não informar",""));for(let i=0;i<=10;i++)$("dor").append(new Option(i===0?"0, sem dor":i,i));
$("dor").onchange=function(){st.dor=this.value===""?null:Number(this.value);grava();dorAviso()};
$("obs").oninput=function(){st.obs=this.value;grava()};
$("data").onchange=function(){st.data=this.value;grava()};
$("mais").onclick=function(){fim+=15000;tique()};
$("pular").onclick=function(){fim=0;tique()};
$("salvar").onclick=function(){envia(true)};
$("desfazer").onclick=function(){envia(false)};
$("sair").onclick=async function(){await banco.auth.signOut();location.reload()};
$("form").onsubmit=async function(ev){
  ev.preventDefault();$("entrar").disabled=true;$("msglogin").textContent="";
  const r=await banco.auth.signInWithPassword({email:$("email").value.trim(),password:$("senha").value});
  $("entrar").disabled=false;
  if(r.error){$("msglogin").textContent=r.error.code==="invalid_credentials"?"E-mail ou senha incorretos.":"Não consegui entrar. ("+r.error.message+")";return}
  $("senha").value="";inicia();
};
async function inicia(){
  const r=await banco.auth.getSession();
  if(!r.data.session){$("sub").textContent="Entre para ver seus treinos.";$("login").hidden=false;return}
  $("login").hidden=true;
  try{
    D=await lerDados();
    if(!D.dias.length){$("sub").textContent="Nenhum treino programado para esta conta.";return}
    $("app").hidden=false;abre(D.dias.find(function(d){return !d.feito})||D.dias[D.dias.length-1]);
  }catch(e){D=null;$("sub").textContent="Não consegui carregar os treinos. Confira a internet e abra de novo. ("+e.message+")"}
}
inicia();
