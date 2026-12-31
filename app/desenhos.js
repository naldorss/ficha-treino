"use strict";
// Imagem de cada exercício, pelo nome exato do catálogo. Sem imagem própria, o cartão mostra só o botão do vídeo.
const IMAGENS={
  "Flexão de braço":"flexao","Supino em pé com tubo":"supino","Desenvolvimento de ombros com tubo":"ombro","Elevação lateral com tubo":"lateral","Tríceps com tubo":"triceps",
  "Sentar e levantar com tubo":"sentar-tubo","Extensão de joelho sentado":"extensao","Ponte com uma perna":"ponte-uma","Panturrilha no degrau":"panturrilha",
  "Abdução de quadril com mini band":"abducao","Agachamento parado na parede":"parede","Agachamento com tubo":"agachamento","Afundo para trás":"afundo","Afundo com tubo":"afundo-tubo",
  "Aula Rafael Andrade":"mobilidade","Caminhada":"caminhada","Aula TSFit":"aquecimento",
  "Remada em pé com tubo":"remada","Puxada alta com tubo":"puxada","Puxada para o rosto com tubo":"rosto","Rosca bíceps com tubo":"rosca","Rosca martelo com tubo":"martelo","Prancha lateral":"prancha-lateral",
  "Stiff com tubo":"stiff","Sentar e levantar com uma perna mais forte":"sentar-uma","Remada sentada com tubo":"remada-chao","Prancha":"prancha",
  "Barra fixa":"barra-fixa","Mergulho nas paralelas":"paralelas","Remada na barra baixa":"remada-barra-baixa","Flexão diamante":"flexao-diamante","Flexão com pés elevados":"flexao-pes-elevados",
  // primeira semana (programa inicial)
  "Flexão normal":"flexao","Flexão diamante de joelhos":"flexao-diamante-joelhos","Flexão em X de joelhos":"flexao-x","Flexão crucifixo de joelhos":"flexao-crucifixo","Tiger bend de joelhos":"tiger-bend",
  "Flexão inclinada":"flexao-inclinada","Posição de flexão parada, pés elevados":"flexao-pes-elevados",
  "Panturrilha em pé":"panturrilha",
  "Aula LH Calistenia":"flexao","No lugar da prancha corrida: prancha parada":"prancha","Simulador de caminhada ou caminhada":"caminhada"
};
function ilustra(nome){
  if(!Object.hasOwn(IMAGENS,nome))return null;
  const i=document.createElement("img");i.className="desenho";i.alt="";i.width=960;i.height=540;i.loading="lazy";
  i.src="img/"+IMAGENS[nome]+".jpg";return i;
}
