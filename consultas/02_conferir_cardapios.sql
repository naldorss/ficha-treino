-- Pratos de restaurante, com a quantidade de ingredientes e a proteína calculada.
select r.nome, count(*) as ingredientes, round(sum(i.gramas * a.proteina_100g / 100), 1) as proteina_g
from public.receitas r
join public.receita_ingredientes i on i.receita_id = r.id
join public.alimentos a on a.id = i.alimento_id
where r.onde = 'restaurante'
group by r.nome
order by proteina_g desc;
