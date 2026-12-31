select id as receita_id, nome as receita, refeicao, minutos
from {{ source('app', 'receitas') }}
