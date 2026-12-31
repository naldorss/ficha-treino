-- Grão: um exercício por sessão realizada.
select x.sessao_id, x.exercicio_id, x.user_id, s.data_treino,
       x.series_feitas, x.series_previstas, x.carga
from {{ ref('stg_sessao_exercicios') }} x
join {{ ref('stg_sessoes') }} s using (sessao_id)
