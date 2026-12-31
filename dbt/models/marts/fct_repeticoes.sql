-- Grão: uma série feita. Só existe quando a pessoa registrou as repetições.
select x.sessao_id, x.exercicio_id, x.user_id, s.data_treino, r.serie::int as serie, r.repeticoes, x.carga
from {{ ref('stg_sessao_exercicios') }} x
join {{ ref('stg_sessoes') }} s using (sessao_id)
cross join lateral unnest(x.repeticoes) with ordinality as r (repeticoes, serie)
