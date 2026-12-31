select id as exercicio_id, treino_id, ordem, nome as exercicio, grupo as grupo_muscular,
       series as series_previstas, repeticoes, rep_min, rep_max, series > 0 as deve_fazer
from {{ source('app', 'exercicios') }}
