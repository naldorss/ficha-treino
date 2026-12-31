-- Conciliação: nenhuma sessão pode sumir entre o aplicativo e a camada analítica.
select o.total as origem, f.total as fato
from (select count(*) as total from {{ source('app', 'sessoes') }}) o,
     (select coalesce(sum(feito), 0) as total from {{ ref('fct_treinos') }}) f
where o.total <> f.total
