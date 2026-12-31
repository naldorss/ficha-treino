-- A soma por dia precisa bater com o que o aplicativo gravou, e cada pessoa tem uma linha por dia.
select o.user_id, o.data_refeicao
from (
  select user_id, data_refeicao, sum(proteina_g) as total
  from {{ ref('stg_refeicoes') }}
  group by user_id, data_refeicao
) o
left join {{ ref('agg_proteina_dia') }} a using (user_id, data_refeicao)
group by o.user_id, o.data_refeicao, o.total
having count(a.user_id) <> 1 or max(a.proteina_g) <> o.total
