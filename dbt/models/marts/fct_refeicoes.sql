-- Grão: uma refeição registrada.
select f.refeicao_id, f.user_id, f.data_refeicao, f.refeicao, f.receita_id, r.receita, f.porcoes, f.proteina_g
from {{ ref('stg_refeicoes') }} f
left join {{ ref('stg_receitas') }} r using (receita_id)
