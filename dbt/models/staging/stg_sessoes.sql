-- observacoes é texto livre e pessoal: fica fora da camada analítica.
select id as sessao_id, programacao_id, user_id, data as data_treino, dificuldade, dor_joelho
from {{ source('app', 'sessoes') }}
