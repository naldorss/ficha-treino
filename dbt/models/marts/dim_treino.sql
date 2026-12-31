select treino_id, treino, ordem_ciclo, aula, duracao_min
from {{ ref('stg_treinos') }}
