-- descricao fica de fora: pode ser texto livre e pessoal.
select id as refeicao_id, user_id, data as data_refeicao, refeicao, receita_id, porcoes, proteina_g
from {{ source('app', 'refeicoes') }}
