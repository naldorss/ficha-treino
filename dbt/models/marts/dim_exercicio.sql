select e.exercicio_id, e.exercicio, e.grupo_muscular, t.treino, t.programa, t.fase, e.ordem,
       e.series_previstas, e.repeticoes, e.rep_min, e.rep_max, e.deve_fazer
from {{ ref('stg_exercicios') }} e
join {{ ref('stg_treinos') }} t using (treino_id)
