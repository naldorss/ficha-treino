select e.exercicio_id, e.exercicio, t.treino, e.ordem, e.series_previstas, e.repeticoes, e.deve_fazer
from {{ ref('stg_exercicios') }} e
join {{ ref('stg_treinos') }} t using (treino_id)
