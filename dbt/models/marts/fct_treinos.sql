-- Grão: um dia programado por pessoa, feito ou não.
select p.programacao_id, p.user_id, p.treino_id, p.dia, p.semana,
       p.data_prevista, s.data_treino, s.dificuldade, s.dor_joelho,
       (s.sessao_id is not null)::int as feito,
       case when s.sessao_id is not null then p.duracao_min else 0 end as minutos_feitos,
       s.data_treino - p.data_prevista as atraso_dias
from {{ ref('stg_programacao') }} p
left join {{ ref('stg_sessoes') }} s using (programacao_id)
