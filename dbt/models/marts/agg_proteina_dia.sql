-- Grão: um dia com refeição registrada, por pessoa. Dia sem registro não aparece: não é o mesmo que zero.
-- A meta usa o último peso informado até aquele dia; antes da primeira pesagem, usa a primeira. Sem peso, fica nula.
with dia as (
  select user_id, data_refeicao, count(*) as refeicoes, sum(proteina_g) as proteina_g
  from {{ ref('fct_refeicoes') }}
  group by user_id, data_refeicao
),

com_meta as (
  select d.user_id, d.data_refeicao, d.refeicoes, d.proteina_g, p.peso_kg,
         round(p.peso_kg * coalesce(m.g_por_kg, 1.6)) as meta_g
  from dia d
  left join {{ ref('stg_metas_alimentares') }} m on m.user_id = d.user_id
  left join lateral (
    select w.peso_kg
    from {{ ref('stg_pesagens') }} w
    where w.user_id = d.user_id
    order by w.data_pesagem > d.data_refeicao, abs(w.data_pesagem - d.data_refeicao)
    limit 1
  ) p on true
)

select user_id, data_refeicao, refeicoes, proteina_g, peso_kg, meta_g,
       round(100 * proteina_g / meta_g, 1) as meta_pct, proteina_g >= meta_g as bateu_meta
from com_meta
