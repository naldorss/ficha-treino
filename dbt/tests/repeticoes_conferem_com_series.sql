-- Quando há repetições registradas, precisa haver uma linha por série feita.
select s.sessao_id, s.exercicio_id
from {{ ref('stg_sessao_exercicios') }} s
left join {{ ref('fct_repeticoes') }} r using (sessao_id, exercicio_id)
where s.repeticoes is not null
group by s.sessao_id, s.exercicio_id, s.series_feitas
having count(r.serie) <> s.series_feitas
