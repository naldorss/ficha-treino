select id as exercicio_id, treino_id, ordem, nome as exercicio,
       series as series_previstas, repeticoes, series > 0 as deve_fazer
from {{ source('app', 'exercicios') }}
