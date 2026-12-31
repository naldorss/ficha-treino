"use strict";
// Bonecos dos exercícios, usados onde ainda não há imagem em app/img. Cada posição diz onde ficam quadril, mãos e pés;
// cotovelos e joelhos são calculados. O chão fica em y = 150.
const DESENHOS=(()=>{
  const BRACO=[22,21],PERNA=[31,31],TRONCO=42;
  // p: q=quadril, t=inclinação do tronco (graus, para a frente), m=mãos, p=pés, frente=visto de frente
  // mão ou pé: [x, y, lado para onde a articulação dobra (1 ou -1)]
  const pe=[[76,150],[86,150]],emPe=m=>({q:[80,88.5],t:0,m,p:pe}),dois=(x,y,s)=>[[x,y,s],[x+3,y,s]];
  const frente=(m,p=[[73,150,1],[87,150,-1]])=>({q:[80,88.5],t:0,m,p,frente:1});
  const cad=(x,y)=>({cadeira:[x,y]});
  const prancha=(g,m)=>{const r=g*Math.PI/180;return{q:[24+62*Math.cos(r),146-62*Math.sin(r)],t:90-g,m,p:[[24,146],[28,147]],pe:70}};
  const sentado=(m,p=[[91,150],[95,150]],t=0)=>({q:[60,119],t,m,p});
  const T=(...pontos)=>({tubo:pontos});
  const P={
    supino:[[emPe(dois(94,60)),T("m1","costas")],[emPe(dois(122,48)),T("m1","costas")]],
    flexao:[[prancha(22,dois(120,150))],[prancha(8,dois(112,150))]],
    ombro:[[frente([[54,46,1],[106,46,-1]]),T("m1",[70,150]),T("m2",[90,150])],[frente([[62,8,-1],[98,8,1]]),T("m1",[70,150]),T("m2",[90,150])]],
    lateral:[[frente([[60,86,1],[100,86,-1]]),T("m1",[80,151]),T("m2",[80,151])],[frente([[27,50,1],[133,50,-1]]),T("m1",[80,151]),T("m2",[80,151])]],
    triceps:[[emPe(dois(101,56)),T("m1",[132,-4])],[emPe(dois(90,87)),T("m1",[132,-4])]],
    cadeiraTubo:[[{q:[84,88.5],t:0,m:dois(98,52),p:[[82,150],[90,150]]},T("m1",[86,151]),cad(34,122)],[{q:[56,113],t:28,m:dois(92,82),p:[[82,150],[90,150]]},T("m1",[86,151]),cad(34,122)]],
    cadeiraUma:[[{q:[84,88.5],t:0,m:dois(116,52),p:[[84,150],[106,148]]},cad(34,122)],[{q:[56,113],t:30,m:dois(116,86),p:[[84,150],[108,150]]},cad(34,122)]],
    agachar:[[emPe(dois(94,52)),T("m1",[80,151])],[{q:[56,114],t:36,m:dois(96,84),p:[[78,150],[86,150]]},T("m1",[82,151])]],
    extensao:[[sentado(dois(66,118)),T("p1",[44,148]),cad(38,128)],[sentado(dois(66,118),[[120,112],[91,150]]),T("p1",[44,148]),cad(38,128)]],
    ponteUma:[[{q:[74,142],t:-92,m:dois(75,150),p:[[104,150],[130,116]]}],[{q:[72,122],t:-114,m:dois(72,150),p:[[104,150],[126,92]]}]],
    ponte:[[{q:[74,142],t:-92,m:dois(75,150),p:[[104,150],[108,150]]}],[{q:[72,122],t:-114,m:dois(72,150),p:[[104,150],[108,150]]}]],
    degrau:[[{q:[78,79],t:0,m:[[112,62],[82,86]],p:[[76,141],[80,141]],pe:-22},{degrau:[84,138]},{barra:[112,62]}],[{q:[80,63],t:0,m:[[112,54],[84,70]],p:[[78,125],[82,125]],pe:50},{degrau:[84,138]},{barra:[112,54]}]],
    abducao:[[frente([[62,84,1],[98,84,-1]]),T("j1","j2")],[frente([[62,84,1],[98,84,-1]],[[73,150,1],[122,137,-1]]),T("j1","j2")]],
    parede:[[{q:[57,113],t:0,m:dois(80,106),p:[[86,150],[90,150]]},{parede:44}]],
    alongar:[[{q:[50,142],t:0,m:dois(78,128),p:[[111,146],[112,146]],pe:-80}],[{q:[50,142],t:56,m:dois(114,134),p:[[111,146],[112,146]],pe:-80}]],
    crianca:[[{q:[54,126],t:102,m:dois(136,149),p:[[44,148],[46,148]],pe:180}]],
    calcanhar:[[{q:[56,132],t:0,m:dois(78,122),p:[[44,148],[46,148]],pe:180},{nao:1}]],
    andar:[[{q:[78,91],t:4,m:[[100,78],[60,82]],p:[[56,147],[100,149]]}],[{q:[82,91],t:4,m:[[62,82],[104,78]],p:[[104,149],[60,147]]}]],
    remada:[[emPe(dois(121,54)),T("m1",[156,54])],[emPe(dois(93,64)),T("m1",[156,54])]],
    puxada:[[sentado([[84,42,1],[87,42,1]]),T("m1",[104,-6]),cad(38,128)],[sentado([[80,80,1],[83,80,1]]),T("m1",[104,-6]),cad(38,128)]],
    rosto:[[emPe(dois(121,38,-1)),T("m1",[156,34])],[emPe(dois(96,34,-1)),T("m1",[156,34])]],
    rosca:[[emPe(dois(86,88)),T("m1",[82,151])],[emPe(dois(98,54)),T("m1",[82,151])]],
    lado:[[{...prancha(12,[[146,149,1],[126,82,1]])}]],
    pranchaBraco:[[{...prancha(12,[[146,149,1],[149,149,1]])}]],
    stiff:[[emPe(dois(88,87)),T("m1",[82,151])],[{q:[64,93],t:74,m:dois(98,122),p:pe},T("m1",[82,151])]],
    remadaChao:[[{q:[50,142],t:0,m:dois(90,114),p:[[111,146],[112,146]],pe:-80},T("m1",[113,142])],[{q:[50,142],t:-6,m:[[60,122],[88,116]],p:[[111,146],[112,146]],pe:-80},T("m1",[113,142])]],
    afundo:[[emPe(dois(84,87))],[{q:[78,112],t:4,m:dois(84,110),p:[[102,150],[42,146]]}]],
    afundoTubo:[[{q:[76,94],t:0,m:dois(88,54),p:[[101,150],[50,146]]},T("m1",[101,151])],[{q:[74,113],t:4,m:dois(88,78),p:[[101,150],[40,146]]},T("m1",[101,151])]],
    pernaReta:[[{q:[74,143],t:-90,m:dois(75,150),p:[[135,146],[100,150]],pe:-80}],[{q:[74,143],t:-90,m:dois(75,150),p:[[122,104],[100,150]],pe:-110}]],
    pernaLado:[[{q:[78,140],t:-90,m:[[14,148],[70,146]],p:[[139,140],[140,146]],pe:-60}],[{q:[78,140],t:-90,m:[[14,148],[70,146]],p:[[130,107],[140,146]],pe:-60}]],
    aquecer:[[frente([[62,86,1],[98,86,-1]])],[frente([[46,10,1],[114,10,-1]],[[62,150,1],[98,150,-1]])]]
  };
  // do nome do exercício para o desenho: vale a primeira regra que combinar
  const REGRAS=[[/TSFit/,"aquecer"],[/Supino/,"supino"],[/Desenvolvimento/,"ombro"],[/Elevação lateral com/,"lateral"],[/Tríceps/,"triceps"],
    [/uma perna mais forte/,"cadeiraUma"],[/entar e levantar/,"cadeiraTubo"],[/Agachamento com/,"agachar"],[/Extensão de joelho/,"extensao"],
    [/Ponte com uma/,"ponteUma"],[/Ponte/,"ponte"],[/Panturrilha/,"degrau"],[/Abdução/,"abducao"],[/parede/,"parede"],[/criança/,"crianca"],[/calcanhares/,"calcanhar"],
    [/aminhada/,"andar"],[/Remada sentada/,"remadaChao"],[/Remada/,"remada"],[/Puxada para o rosto/,"rosto"],[/Puxada/,"puxada"],[/Rosca/,"rosca"],
    [/Prancha lateral/,"lado"],[/prancha parada|^Prancha/,"pranchaBraco"],[/Stiff/,"stiff"],[/Afundo para/,"afundo"],[/Afundo/,"afundoTubo"],
    [/perna esticada|final deitado/,"pernaReta"],[/lateral da perna/,"pernaLado"],[/Flexão|flexão|Tiger|LH Calistenia/,"flexao"],[/Aula Rafael/,"alongar"]];

  const n=v=>Math.round(v*10)/10;
  const linha=(classe,...ps)=>`<polyline class="${classe}" points="${ps.map(p=>n(p[0])+","+n(p[1])).join(" ")}"/>`;
  // posição da articulação do meio de um braço ou perna; devolve também a ponta, sem esticar além do possível
  function dobra(a,b,[l1,l2],lado){
    let dx=b[0]-a[0],dy=b[1]-a[1],d=Math.hypot(dx,dy)||1;const max=l1+l2-.2;
    if(d>max){dx*=max/d;dy*=max/d;d=max}
    const x=(l1*l1-l2*l2+d*d)/(2*d),h=Math.sqrt(Math.max(0,l1*l1-x*x))*lado,ux=dx/d,uy=dy/d;
    return[[a[0]+ux*x-uy*h,a[1]+uy*x+ux*h],[a[0]+dx,a[1]+dy]];
  }
  function figura([p,...extras],x0){
    const r=p.t*Math.PI/180,sx=Math.sin(r),sy=-Math.cos(r),q=p.q,o=[q[0]+TRONCO*sx,q[1]+TRONCO*sy],c=[o[0]+18*sx,o[1]+18*sy];
    const ob=p.frente?[[o[0]-13,o[1]],[o[0]+13,o[1]]]:[o,o],qb=p.frente?[[q[0]-7,q[1]],[q[0]+7,q[1]]]:[q,q];
    const br=p.m.map((m,i)=>dobra(ob[i],m,BRACO,m[2]??1)),pr=p.p.map((m,i)=>dobra(qb[i],m,PERNA,m[2]??-1));
    const ref={m1:br[0][1],m2:br[1][1],p1:pr[0][1],j1:pr[0][0],j2:pr[1][0],costas:[o[0]-7,o[1]+10]};
    const ponto=a=>typeof a==="string"?ref[a]:a;
    const pePonta=(a,i)=>{const g=(p.frente?(i?25:155):p.pe??0)*Math.PI/180;return[a[0]+11*Math.cos(g),a[1]+11*Math.sin(g)*(p.frente?.3:1)]};
    const perna=(i,k)=>linha("d-canela"+k,pr[i][0],pr[i][1],pePonta(pr[i][1],i))+linha("d-coxa"+k,qb[i],pr[i][0]);
    const braco=(i,k)=>linha("d-braco"+k,ob[i],br[i][0],br[i][1]);
    let fundo="",cima="";
    for(const e of extras){
      if(e.tubo)cima+=linha("d-tubo",...e.tubo.map(ponto));
      if(e.cadeira){const[x,y]=e.cadeira;fundo+=linha("d-movel",[x,y-44],[x,y],[x+34,y],[x+34,150])+linha("d-movel",[x,y],[x,150])}
      if(e.degrau){const[x,y]=e.degrau;fundo+=`<rect class="d-bloco" x="${x}" y="${y}" width="44" height="${150-y}" rx="3"/>`}
      if(e.barra)fundo+=linha("d-movel",[e.barra[0]+4,30],[e.barra[0]+4,136]);
      if(e.parede)fundo+=`<rect class="d-bloco" x="${e.parede-14}" y="-2" width="12" height="152"/>`;
      if(e.nao)cima+=linha("d-nao",[112,20],[140,48])+linha("d-nao",[140,20],[112,48]);
    }
    const f=p.frente?"":" d-longe",tronco=p.frente?linha("d-tronco",ob[0],ob[1],[q[0]+5,q[1]-3],[q[0]-5,q[1]-3],ob[0]):linha("d-tronco",o,q);
    return`<g transform="translate(${x0} 0)">${fundo}${braco(1,f)}${perna(1,f)}${perna(0,"")}${tronco}<circle class="d-cabeca" cx="${n(c[0])}" cy="${n(c[1])}" r="10"/>${cima}${braco(0,"")}</g>`;
  }
  // só entram aqui textos e números deste arquivo, nada vindo do banco
  return nome=>{
    const r=REGRAS.find(([x])=>x.test(nome)),poses=P[r?r[1]:"andar"],s=document.createElementNS("http://www.w3.org/2000/svg","svg");
    s.setAttribute("viewBox","0 -14 320 180");s.setAttribute("class","desenho");s.setAttribute("aria-hidden","true");
    s.innerHTML=`<path class="d-chao" d="M14 156H306"/>`+(poses.length===1?figura(poses[0],80):figura(poses[0],0)+`<path class="d-seta" d="M155 6l9 9-9 9"/>`+figura(poses[1],160));
    return s;
  };
})();

// Imagens com o músculo em destaque (geradas com IA e conferidas uma a uma), pelo nome exato do exercício.
const IMAGENS={
  "Flexão de braço":"flexao","Supino em pé com tubo":"supino","Desenvolvimento de ombros com tubo":"ombro","Elevação lateral com tubo":"lateral","Tríceps com tubo":"triceps",
  "Sentar e levantar com tubo":"sentar-tubo","Extensão de joelho sentado":"extensao","Ponte com uma perna":"ponte-uma","Panturrilha no degrau":"panturrilha",
  "Abdução de quadril com mini band":"abducao","Agachamento parado na parede":"parede","Agachamento com tubo":"agachamento","Afundo para trás":"afundo","Afundo com tubo":"afundo-tubo",
  "Aula Rafael Andrade":"mobilidade","Caminhada":"caminhada","Aula TSFit":"aquecimento",
  "Remada em pé com tubo":"remada","Puxada alta com tubo":"puxada","Puxada para o rosto com tubo":"rosto","Rosca bíceps com tubo":"rosca","Rosca martelo com tubo":"martelo","Prancha lateral":"prancha-lateral",
  "Stiff com tubo":"stiff","Sentar e levantar com uma perna mais forte":"sentar-uma","Remada sentada com tubo":"remada-chao","Prancha":"prancha",
  "Barra fixa":"barra-fixa","Mergulho nas paralelas":"paralelas","Remada na barra baixa":"remada-barra-baixa","Flexão diamante":"flexao-diamante","Flexão com pés elevados":"flexao-pes-elevados"
};
function ilustra(nome){
  if(!Object.hasOwn(IMAGENS,nome))return DESENHOS(nome);
  const i=document.createElement("img");i.className="desenho";i.alt="";i.width=960;i.height=540;i.loading="lazy";
  i.onerror=()=>i.replaceWith(DESENHOS(nome));i.src="img/"+IMAGENS[nome]+".jpg";return i;
}
