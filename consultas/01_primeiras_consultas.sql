-- Rode uma por vez no SQL Editor do Supabase.

-- 1. SELECT e WHERE: exercícios que não devem ser feitos
select nome, cuidado_joelhos from public.exercicios where series = 0;

-- 2. JOIN e GROUP BY: quantas séries tem cada treino
select t.nome, count(*) as exercicios, sum(e.series) as series
from public.treinos t join public.exercicios e on e.treino_id = t.id
group by t.nome order by series desc;

-- 3. LEFT JOIN: próximo treino ainda não feito
select p.dia, p.data_prevista, t.nome
from public.programacao p
join public.treinos t on t.id = p.treino_id
left join public.sessoes s on s.programacao_id = p.id
where s.id is null order by p.dia limit 1;

-- 4. Camada analítica (depois do dbt build): adesão por semana
select semana, treinos_feitos, treinos_previstos, adesao_pct, minutos
from analytics.agg_semana order by semana;
