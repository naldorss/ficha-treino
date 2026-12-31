select id as programacao_id, user_id, dia, semana, data_prevista, treino_id, duracao_min, leve
from {{ source('app', 'programacao') }}
