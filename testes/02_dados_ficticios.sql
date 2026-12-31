-- Dados inventados, só para o banco de teste.
insert into public.programacao (user_id, dia, data_prevista, treino_id, duracao_min)
select '00000000-0000-0000-0000-000000000001', d, date '2027-02-01' + ((d - 1) / 5) * 7 + (d - 1) % 5, t.id, t.duracao_min
from generate_series(1, 20) d join public.treinos t on t.ordem_ciclo = (d - 1) % 5 + 1;
insert into public.sessoes (user_id, programacao_id, data, dificuldade, dor_joelho)
select user_id, id, data_prevista + dia % 2, 'Na medida', case when dia = 3 then null else dia % 4 end
from public.programacao where dia <= 7;
insert into public.sessao_exercicios (sessao_id, exercicio_id, user_id, series_feitas, series_previstas, carga)
select s.id, e.id, s.user_id, e.series, e.series, case when e.nome like '%tubo' then 'Tubo verde' end
from public.sessoes s join public.programacao p on p.id = s.programacao_id
join public.exercicios e on e.treino_id = p.treino_id where e.series > 0;
