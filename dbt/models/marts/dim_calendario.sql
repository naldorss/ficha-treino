with limites as (
    select min(d) as inicio, max(d) as fim
    from (
        select data_prevista as d from {{ ref('stg_programacao') }}
        union all
        select data_treino from {{ ref('stg_sessoes') }}
    ) datas
)

select dia::date as data,
       extract(year from dia)::int   as ano,
       extract(month from dia)::int  as mes,
       extract(week from dia)::int   as semana_iso,
       extract(isodow from dia)::int as dia_semana,
       (array['seg','ter','qua','qui','sex','sáb','dom'])[extract(isodow from dia)::int] as nome_dia
from limites, generate_series(inicio, fim, interval '1 day') as dia
