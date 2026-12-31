-- Grão: uma semana do programa por pessoa. Responde: estou cumprindo e o joelho aguenta?
select user_id, semana,
       count(*)                                as treinos_previstos,
       sum(feito)                              as treinos_feitos,
       round(100.0 * sum(feito) / count(*), 1) as adesao_pct,
       sum(minutos_feitos)                     as minutos,
       round(avg(dor_joelho), 1)               as dor_media,
       round(avg(atraso_dias), 1)              as atraso_medio_dias
from {{ ref('fct_treinos') }}
group by user_id, semana
