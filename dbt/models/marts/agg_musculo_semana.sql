-- Grão: um grupo muscular por semana do programa e por pessoa.
-- Responde: estou chegando perto de 10 séries por músculo na semana?
select f.user_id, p.semana, e.grupo_muscular,
       sum(f.series_feitas)              as series_feitas,
       sum(f.series_previstas)           as series_previstas,
       count(distinct f.sessao_id)       as treinos,
       sum(f.series_feitas) >= 10        as atingiu_meta
from {{ ref('fct_series') }} f
join {{ ref('dim_exercicio') }} e using (exercicio_id)
join {{ ref('stg_sessoes') }} using (sessao_id)
join {{ ref('stg_programacao') }} p using (programacao_id)
where e.grupo_muscular is not null
group by f.user_id, p.semana, e.grupo_muscular
