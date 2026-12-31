select sessao_id, exercicio_id from {{ ref('fct_series') }}
group by 1, 2 having count(*) > 1
