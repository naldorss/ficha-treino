-- Programas de 12 semanas: 'joelho' (protege o joelho) e 'padrao'.
-- Fases: 1 = base (semanas 1 a 4), 2 = massa (5 a 8), 3 = força e resistência (9 a 12).
begin;

insert into public.treinos (programa, fase, nome, ordem_ciclo, aula, video_url, duracao_min)
select p.programa, f.fase, d.nome, d.ordem, d.aula, d.video, d.minutos + (f.fase - 1) * d.aumento
from (values ('joelho'), ('padrao')) p (programa)
cross join generate_series(1, 3) f (fase)
cross join (values
  (1, 'Peito, ombros e tríceps', 'Flexões e tubo, em casa ou no parque', null, 35, 5),
  (2, 'Pernas', 'Cadeira, degrau, tubo e mini band', null, 40, 5),
  (3, 'Mobilidade e caminhada', 'Rafael Andrade, corpo todo', 'https://www.youtube.com/watch?v=_XRVND1rrmE', 30, 5),
  (4, 'Costas e bíceps', 'Parque ou casa, com tubo', null, 35, 5),
  (5, 'Corpo todo', 'Tubo, cadeira e degrau', null, 45, 5)
) d (ordem, nome, aula, video, minutos, aumento);

-- Uma linha por exercício. Séries e repetições têm um valor para cada fase.
-- Só no programa 'joelho' ou 'padrao' quando a coluna prog está preenchida; nula vale para os dois.
insert into public.exercicios
  (treino_id, ordem, nome, grupo, series, rep_min, rep_max, repeticoes, descanso_seg, como_fazer, cuidado_joelhos, video_url)
select t.id, row_number() over (partition by t.id order by v.ordem), v.nome, v.grupo,
       v.series[t.fase], v.rmin[t.fase], v.rmax[t.fase],
       coalesce(v.rmin[t.fase] || ' a ' || v.rmax[t.fase], v.tempo[t.fase]) || v.lado,
       v.descanso, v.como, v.cuidado, v.video
from (values
-- 1. Peito, ombros e tríceps
(1, null, 1, 'Supino em pé com tubo', 'Peito', array[4,4,5], array[8,10,6], array[12,15,10], null::text[], '', 90,
 'Tubo passando pelas costas, empurrar para a frente e voltar devagar', 'Joelhos levemente soltos', 'https://youtu.be/X7erKfwV5fs'),
(1, null, 2, 'Flexão de braço', 'Peito', array[3,4,4], array[6,8,8], array[12,15,15], null, '', 90,
 'Corpo reto. Se não fizer 6 no chão, use as mãos em um apoio firme e vá baixando o apoio', 'Pernas esticadas, abdômen firme', 'https://youtu.be/dHgoYiCraCw'),
(1, null, 3, 'Desenvolvimento de ombros com tubo', 'Ombros', array[3,4,4], array[8,10,6], array[12,15,10], null, '', 75,
 'Pisar no tubo e empurrar para cima sem arquear as costas', 'Joelhos levemente soltos', 'https://youtu.be/LWGkzGQZzto'),
(1, null, 4, 'Elevação lateral com tubo', 'Ombros', array[2,3,3], array[12,12,12], array[15,15,20], null, '', 60,
 'Subir os braços só até a altura dos ombros', 'Joelhos levemente soltos', 'https://youtu.be/g4iS4eBKya8'),
(1, null, 5, 'Tríceps com tubo', 'Tríceps', array[3,3,4], array[10,10,8], array[15,15,12], null, '', 60,
 'Tubo preso no alto, cotovelos colados no corpo. Confira se o ponto de apoio está firme', 'Joelhos levemente soltos', 'https://youtu.be/Xua6bDZCIF8'),
-- 2. Pernas
(2, 'joelho', 1, 'Sentar e levantar com tubo', 'Quadríceps', array[4,5,5], array[8,10,6], array[12,15,10], null, '', 90,
 'Cadeira firme atrás, pisar no tubo e segurar as pontas. Descer em 3 segundos, tocar a cadeira e subir', 'Não descer além da altura da cadeira. O vídeo mostra como segurar o tubo', 'https://youtu.be/5Nnn5rksoAc'),
(2, 'padrao', 1, 'Agachamento com tubo', 'Quadríceps', array[4,5,5], array[8,10,6], array[12,15,10], null, '', 90,
 'Pisar no tubo, descer em 3 segundos com as costas retas e subir', 'Joelhos na direção dos pés', 'https://youtu.be/GxQrL0sWC-w'),
(2, 'joelho', 2, 'Extensão de joelho sentado', 'Quadríceps', array[3,4,4], array[10,10,8], array[15,15,12], null, ' cada perna', 75,
 'Sentado, esticar a perna contra o elástico ou a mochila, segurar 1 segundo e descer devagar', 'Parar antes do ponto que incomoda e usar pouca carga no começo', 'https://youtu.be/gK8BnK7bwXo'),
(2, 'padrao', 2, 'Afundo para trás', 'Quadríceps', array[3,4,4], array[8,10,8], array[12,15,12], null, ' cada perna', 90,
 'Passo para trás, descer reto e voltar. Quando ficar fácil, segure peso', 'Joelho da frente na direção do pé', 'https://youtu.be/SW_R1y9K_Ns'),
(2, null, 3, 'Ponte com uma perna', 'Posterior e glúteos', array[3,4,4], array[8,10,10], array[12,15,20], null, ' cada perna', 75,
 'Deitado, uma perna esticada, subir o quadril e segurar 1 segundo', 'Afastar um pouco o pé do corpo se o joelho incomodar', 'https://youtu.be/4AeXJJRhkMw'),
(2, null, 4, 'Panturrilha no degrau', 'Panturrilha', array[4,4,5], array[10,12,8], array[15,20,12], null, '', 60,
 'Descer o calcanhar devagar e subir até o alto. Quando ficar fácil, faça com uma perna', 'Joelhos esticados, sem travar, com a mão em um apoio', 'https://youtu.be/QDM1QyLPkIk'),
(2, null, 5, 'Abdução de quadril com mini band', 'Quadril', array[2,3,3], array[12,12,15], array[15,20,20], null, ' cada perna', 45,
 'Mini band acima dos joelhos, abrir a perna para o lado sem balançar o tronco', 'Segurar em um apoio', 'https://youtu.be/Zuw2n3IyMu0'),
(2, null, 6, 'Agachamento parado na parede', 'Quadríceps', array[2,3,3], null, null, array['30 s','40 s','45 s'], '', 60,
 'Costas na parede, pés à frente, parado', 'Quadril acima da linha dos joelhos. Subir se incomodar', 'https://youtu.be/sHxPFpaB6W4'),
-- 3. Mobilidade e caminhada
(3, null, 1, 'Aula Rafael Andrade', null, array[1,1,1], null, null, array['20 min','20 min','20 min'], '', 60,
 'Seguir o vídeo', 'Usar almofada ao ajoelhar (2:45 a 6:35)', 'https://youtu.be/_XRVND1rrmE'),
(3, 'joelho', 2, 'Postura da criança', null, array[1,1,1], null, null, array['Tempo do vídeo','Tempo do vídeo','Tempo do vídeo'], '', 60,
 'Trecho 8:00 a 9:50', 'Não descer até o calcanhar', 'https://youtu.be/_XRVND1rrmE?t=480'),
(3, 'joelho', 3, 'Pular: sentar sobre os calcanhares', null, array[0,0,0], null, null, array['Não fazer','Não fazer','Não fazer'], '', 60,
 'Trecho 15:15 a 16:20', 'Dobra demais o joelho', null),
(3, null, 4, 'Caminhada', null, array[1,1,1], null, null, array['10 min','15 min','20 min'], '', 60,
 'Ritmo que ainda permita conversar', 'No plano, sem correr', null),
-- 4. Costas e bíceps
(4, null, 1, 'Remada em pé com tubo', 'Costas', array[4,5,5], array[8,10,6], array[12,15,10], null, '', 90,
 'Tubo na altura do peito, cotovelos para trás, segurar 1 segundo', 'Joelhos levemente soltos', 'https://youtu.be/TFabrFcv0U4'),
(4, null, 2, 'Puxada alta com tubo', 'Costas', array[3,4,4], array[8,10,8], array[12,15,12], null, '', 90,
 'Tubo preso acima da cabeça, puxar até o peito. Confira se o ponto de apoio está firme', 'Fazer sentado, não ajoelhado', 'https://youtu.be/fprA5prKcXA'),
(4, null, 3, 'Puxada para o rosto com tubo', 'Ombros', array[3,3,3], array[12,12,15], array[15,20,20], null, '', 60,
 'Tubo leve, cotovelos abertos', 'Joelhos levemente soltos', 'https://youtu.be/C8A8c-3j9cc'),
(4, null, 4, 'Rosca bíceps com tubo', 'Bíceps', array[3,4,4], array[8,10,6], array[12,15,10], null, '', 60,
 'Pisar no tubo, cotovelos colados no corpo', 'Joelhos levemente soltos', 'https://youtu.be/qtn4XNcQCOk'),
(4, null, 5, 'Rosca martelo com tubo', 'Bíceps', array[2,2,3], array[10,10,10], array[12,15,12], null, '', 60,
 'Igual à rosca bíceps, palmas viradas uma para a outra', 'Joelhos levemente soltos', 'https://youtu.be/H0gG37-0ta0'),
(4, null, 6, 'Prancha lateral', 'Abdômen', array[2,3,3], null, null, array['20 s','30 s','40 s'], ' cada lado', 45,
 'Cotovelo embaixo do ombro, corpo reto', 'Se o joelho incomodar, apoie o quadril mais cedo e descanse', 'https://youtu.be/2NjO5KrlVEM'),
-- 5. Corpo todo
(5, null, 1, 'Stiff com tubo', 'Posterior e glúteos', array[4,4,5], array[8,10,6], array[12,15,10], null, '', 90,
 'Pisar no tubo, levar o quadril para trás com as costas retas e subir', 'Joelhos levemente dobrados e parados', 'https://youtu.be/Omvalr-6y2E'),
(5, 'joelho', 2, 'Sentar e levantar com uma perna mais forte', 'Quadríceps', array[3,4,4], array[6,8,8], array[10,12,12], null, ' cada perna', 90,
 'O outro pé fica à frente, no chão, e só ajuda (no vídeo ele fica no ar). Descer em 3 segundos', 'Cadeira alta. Se incomodar, volte a dividir o peso nas duas pernas', 'https://youtu.be/VUfI9YEOXkM'),
(5, 'padrao', 2, 'Afundo com tubo', 'Quadríceps', array[3,4,4], array[6,8,8], array[10,12,12], null, ' cada perna', 90,
 'Pé da frente no tubo e pontas nos ombros. Descer reto e subir, sem trocar os pés', 'Joelho da frente na direção do pé', 'https://youtu.be/E-5WOXLIEGg'),
(5, null, 3, 'Remada sentada com tubo', 'Costas', array[3,4,4], array[10,10,12], array[15,15,20], null, ' cada lado', 60,
 'Tubo preso na sola dos pés, puxar o cotovelo para trás', 'Joelhos levemente dobrados', 'https://youtu.be/_f-9qrONXqc'),
(5, null, 4, 'Flexão de braço', 'Peito', array[3,3,4], array[6,8,8], array[12,15,20], null, '', 75,
 'Corpo reto. Use um apoio mais alto se precisar', 'Pernas esticadas, abdômen firme', 'https://youtu.be/dHgoYiCraCw'),
(5, null, 5, 'Panturrilha no degrau', 'Panturrilha', array[4,4,4], array[12,15,15], array[20,20,25], null, '', 45,
 'Descer o calcanhar devagar e subir até o alto', 'Joelhos esticados, sem travar, com a mão em um apoio', 'https://youtu.be/QDM1QyLPkIk'),
(5, null, 6, 'Prancha', 'Abdômen', array[3,3,3], null, null, array['30 s','40 s','60 s'], '', 45,
 'Antebraços no chão, corpo reto', 'Pernas esticadas', 'https://youtu.be/qNRqGqESAWU')
) v (ciclo, prog, ordem, nome, grupo, series, rmin, rmax, tempo, lado, descanso, como, cuidado, video)
join public.treinos t on t.ordem_ciclo = v.ciclo and t.fase > 0 and (v.prog is null or v.prog = t.programa);

commit;
