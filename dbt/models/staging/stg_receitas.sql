select id as receita_id, nome as receita, refeicao, onde, minutos
from {{ source('app', 'receitas') }}
