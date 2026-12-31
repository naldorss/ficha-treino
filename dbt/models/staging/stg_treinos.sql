select id as treino_id, nome as treino, programa, fase, ordem_ciclo, aula, video_url, duracao_min
from {{ source('app', 'treinos') }}
