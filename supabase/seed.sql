-- Catálogo de treinos e exercícios, vindo da planilha original.
insert into public.treinos (nome, ordem_ciclo, aula, video_url, duracao_min) values
('Aquecimento', null, 'TSFit', 'https://www.youtube.com/watch?v=uFaDEe3mMRk', 5),
('Peito, ombros e tríceps', 1, 'LH Calistenia, iniciantes', 'https://www.youtube.com/watch?v=ylgTJluMlTE', 20),
('Pernas', 2, 'Exercícios com joelho protegido', null, 30),
('Mobilidade', 3, 'Rafael Andrade, corpo todo', 'https://www.youtube.com/watch?v=_XRVND1rrmE', 20),
('Costas e bíceps', 4, 'Parque da Cohab (reserva: LH Calistenia)', 'https://www.youtube.com/watch?v=Qko9ez6pUDw', 35),
('Corpo todo', 5, 'LH Calistenia, iniciantes', 'https://www.youtube.com/watch?v=v9kK9qzBa_0', 23);

insert into public.exercicios
  (treino_id, ordem, nome, series, repeticoes, como_fazer, cuidado_joelhos, video_url)
select t.id, v.ordem, v.nome, v.series, v.repeticoes, v.como_fazer, v.cuidado, v.video
from (values
('Aquecimento',1,'Aula TSFit',1,'5 min','Seguir o vídeo, com as adaptações indicadas','Pular o afundo com giro (0:45 a 1:30) e o afundo cruzado (3:20 a 3:35). Usar almofada ao ajoelhar','https://youtu.be/uFaDEe3mMRk'),
('Pernas',1,'Panturrilha em pé',3,'20','Mãos na parede, subir e descer devagar','Joelhos esticados, sem travar','https://youtu.be/cklp_Xh5V8M'),
('Pernas',2,'Sentar e levantar da cadeira',3,'10','Cadeira alta, descer em 3 segundos','Não descer além da altura da cadeira','https://youtu.be/6x1_TierDvA'),
('Pernas',3,'Elevação da perna esticada',3,'10 cada perna','Deitado de costas, outra perna dobrada, contrair a coxa','Começar sem caneleira','https://youtu.be/XfT_5ZzYouk'),
('Pernas',4,'Ponte de glúteos',3,'12','Deitado, subir o quadril e segurar 1 segundo','Afastar um pouco os pés se incomodar','https://youtu.be/6jS6aH-78w4'),
('Pernas',5,'Elevação lateral da perna',3,'12 cada perna','Deitado de lado, perna esticada','Começar sem caneleira','https://youtu.be/Jc8cD-wU3NY'),
('Pernas',6,'Prancha',3,'20 s','Antebraços no chão, corpo reto','Pernas esticadas','https://youtu.be/qNRqGqESAWU'),
('Costas e bíceps',1,'Remada em pé com tubo',4,'12','Tubo na altura do peito, cotovelos para trás, segurar 1 segundo','Joelhos levemente soltos','https://youtu.be/TFabrFcv0U4'),
('Costas e bíceps',2,'Puxada alta com tubo',3,'12','Tubo preso acima da cabeça, puxar até o peito','Fazer sentado, não ajoelhado','https://youtu.be/fprA5prKcXA'),
('Costas e bíceps',3,'Puxada para o rosto com tubo',3,'15','Tubo leve, pouca tensão, cotovelos abertos','Sem restrição','https://youtu.be/C8A8c-3j9cc'),
('Costas e bíceps',4,'Rosca bíceps com tubo',3,'12','Pisar no tubo, cotovelos colados no corpo','Joelhos levemente soltos','https://youtu.be/qtn4XNcQCOk'),
('Costas e bíceps',5,'Rosca martelo com tubo',2,'12','Igual à rosca bíceps, palmas viradas uma para a outra','Joelhos levemente soltos','https://youtu.be/H0gG37-0ta0'),
('Costas e bíceps',6,'Simulador de caminhada ou caminhada',1,'3 a 5 min','Ritmo moderado','Parar se incomodar e trocar por caminhada no plano',null),
('Corpo todo',1,'Aula LH Calistenia',2,'Ciclos do vídeo','Flexões, anjos reversos, puxadas no solo, barco e prancha','Seguir as trocas das linhas abaixo','https://youtu.be/v9kK9qzBa_0'),
('Corpo todo',2,'No lugar dos agachamentos: sentar e levantar da cadeira',2,'10','Trechos 5:15 a 7:15 e 18:15 a 20:00','Não descer além da altura da cadeira','https://youtu.be/6x1_TierDvA'),
('Corpo todo',3,'No lugar da prancha corrida: prancha parada',2,'30 s','Trechos 7:45 e 20:30','Pernas esticadas','https://youtu.be/qNRqGqESAWU'),
('Corpo todo',4,'Flexão diamante',2,'6','Trecho 1:45','Apoiar os joelhos em algo macio ou fazer na parede','https://youtu.be/v9kK9qzBa_0?t=100'),
('Mobilidade',1,'Aula Rafael Andrade',1,'20 min','Seguir o vídeo, com os cuidados abaixo','Usar almofada ao ajoelhar (2:45 a 6:35)','https://youtu.be/_XRVND1rrmE'),
('Mobilidade',2,'Postura da criança',1,'Tempo do vídeo','Trecho 8:00 a 9:50','Não descer até o calcanhar','https://youtu.be/_XRVND1rrmE?t=480'),
('Mobilidade',3,'Pular: sentar sobre os calcanhares',0,'Não fazer','Trecho 15:15 a 16:20','Dobra demais o joelho',null),
('Mobilidade',4,'Alongamento final deitado',1,'Tempo do vídeo','Trecho 16:45 a 19:00','Segurar atrás da coxa, sem forçar o joelho','https://youtu.be/_XRVND1rrmE?t=1000'),
('Peito, ombros e tríceps',1,'Flexão normal',3,'3','Peito perto do chão, corpo reto','Pernas esticadas','https://youtu.be/ylgTJluMlTE'),
('Peito, ombros e tríceps',2,'Flexão diamante de joelhos',3,'6','Mãos juntas embaixo do peito','Almofada embaixo dos joelhos','https://youtu.be/ylgTJluMlTE?t=120'),
('Peito, ombros e tríceps',3,'Tiger bend de joelhos',3,'8','Descer os antebraços até o chão e voltar','Almofada embaixo dos joelhos','https://youtu.be/ylgTJluMlTE?t=242'),
('Peito, ombros e tríceps',4,'Posição de flexão parada, pés elevados',3,'30 s','Pés em um apoio firme, braços esticados','Subir no apoio devagar, sem pular','https://youtu.be/ylgTJluMlTE?t=385'),
('Peito, ombros e tríceps',5,'Avanço para a frente em posição de flexão',3,'12','Levar os ombros à frente das mãos e voltar','Pernas esticadas','https://youtu.be/ylgTJluMlTE?t=565'),
('Peito, ombros e tríceps',6,'Flexão em X de joelhos',3,'8','Antebraços cruzados embaixo do peito, descer e voltar','Almofada embaixo dos joelhos','https://youtu.be/ylgTJluMlTE?t=758'),
('Peito, ombros e tríceps',7,'Flexão crucifixo de joelhos',3,'8','Mãos bem abertas para os lados, descer o peito e voltar','Almofada embaixo dos joelhos','https://youtu.be/ylgTJluMlTE?t=902'),
('Peito, ombros e tríceps',8,'Flexão inclinada',3,'6','Mãos em um apoio firme, corpo reto','Pernas esticadas','https://youtu.be/ylgTJluMlTE?t=1045')
) as v (treino, ordem, nome, series, repeticoes, como_fazer, cuidado, video)
join public.treinos t on t.nome = v.treino;
