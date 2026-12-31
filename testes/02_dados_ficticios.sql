-- Dados inventados, só para o banco de teste.
insert into public.programacao (user_id, dia, data_prevista, treino_id, duracao_min)
select '00000000-0000-0000-0000-000000000001', d, date '2027-02-01' + ((d - 1) / 5) * 7 + (d - 1) % 5, t.id, t.duracao_min
from generate_series(1, 20) d join public.treinos t on t.programa = 'inicial' and t.ordem_ciclo = (d - 1) % 5 + 1;
insert into public.sessoes (user_id, programacao_id, data, dificuldade, dor_joelho)
select user_id, id, data_prevista + dia % 2, 'Na medida', case when dia = 3 then null else dia % 4 end
from public.programacao where dia <= 7;
insert into public.sessao_exercicios (sessao_id, exercicio_id, user_id, series_feitas, series_previstas, carga)
select s.id, e.id, s.user_id, e.series, e.series, case when e.nome like '%tubo' then 'Tubo verde' end
from public.sessoes s join public.programacao p on p.id = s.programacao_id
join public.exercicios e on e.treino_id = p.treino_id where e.series > 0;

-- Segunda pessoa, no programa de 12 semanas, com repetições registradas.
insert into auth.users values ('00000000-0000-0000-0000-000000000002');
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000002', false);
select public.criar_programa('padrao', date '2027-02-01');
insert into public.sessoes (programacao_id, data, dificuldade)
select id, data_prevista, 'Na medida' from public.programacao where user_id = auth.uid() and dia <= 6;
insert into public.sessao_exercicios (sessao_id, exercicio_id, series_feitas, series_previstas, carga, repeticoes)
select s.id, e.id, e.series, e.series, 'Tubo verde',
       case when e.rep_min is not null then array_fill(e.rep_min, array[e.series::int]) end
from public.sessoes s join public.programacao p on p.id = s.programacao_id
join public.exercicios e on e.treino_id = p.treino_id
where s.user_id = auth.uid() and e.series > 0;

-- Alimentação da segunda pessoa: dois dias, um deles sem pesagem antes.
select public.registrar_receita(d, r.refeicao, r.id, 1)
from (values (date '2027-01-31'), (date '2027-02-01'), (date '2027-02-02')) x (d)
join public.receitas r on r.nome in ('Ovos mexidos com pão e queijo', 'Arroz, feijão, frango e salada', 'Sopa de lentilha com frango');
insert into public.refeicoes (data, refeicao, descricao, proteina_g) values (date '2027-02-02', 'lanche', 'Queijo', 10);
insert into public.pesagens (data, peso_kg) values (date '2027-02-01', 70);
