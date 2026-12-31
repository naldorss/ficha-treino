select treino_id, treino, programa, fase, ordem_ciclo, aula, duracao_min
from {{ ref('stg_treinos') }}
