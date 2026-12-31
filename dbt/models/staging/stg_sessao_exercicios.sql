select sessao_id, exercicio_id, user_id, series_feitas, series_previstas,
       nullif(trim(carga), '') as carga, repeticoes
from {{ source('app', 'sessao_exercicios') }}
