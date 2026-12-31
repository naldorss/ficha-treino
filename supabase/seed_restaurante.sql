-- Pratos para montar em restaurante por quilo ou prato feito. Medidas a olho; proteína pela TACO, como nas outras receitas.
begin;
insert into public.alimentos (codigo_taco, nome, proteina_100g, kcal_100g, fonte) values
(313, 'Peixe grelhado (pintado)', 30.8, 152, 'TACO'),
(490, 'Ovo frito', 15.6, 240, 'TACO');

create temporary table r (receita text, preparo text, itens text[]) on commit drop;
insert into r values
('Por quilo: frango grelhado', 'Comece pela salada e pelos legumes, depois a carne, e por último arroz e feijão. Prefira frango grelhado ou assado ao empanado, e molho à parte.',
  array['Peito de frango grelhado|120|1 filé do tamanho da mão', 'Arroz branco cozido|100|4 colheres de sopa', 'Feijão-carioca cozido|140|1 concha cheia', 'Alface|30|3 folhas', 'Tomate|50|3 rodelas', 'Brócolis cozido|50|2 ramos']),
('Por quilo: bife grelhado', 'Escolha um corte magro, sem a gordura aparente. Complete com verdura refogada e feijão.',
  array['Patinho grelhado|100|1 bife do tamanho da palma', 'Arroz branco cozido|100|4 colheres de sopa', 'Feijão-carioca cozido|140|1 concha cheia', 'Couve refogada|40|2 colheres de sopa', 'Tomate|50|3 rodelas']),
('Por quilo: peixe grelhado', 'Prefira grelhado ou assado ao frito. A proteína muda um pouco conforme o peixe.',
  array['Peixe grelhado (pintado)|120|1 filé do tamanho da mão', 'Arroz branco cozido|100|4 colheres de sopa', 'Feijão-carioca cozido|140|1 concha cheia', 'Cenoura cozida|50|3 colheres de sopa', 'Alface|30|3 folhas']),
('Prato feito com bife e ovo', 'Peça salada no lugar da batata frita e deixe parte do arroz se vier muito.',
  array['Patinho grelhado|100|1 bife médio', 'Ovo frito|50|1 ovo', 'Arroz branco cozido|150|6 colheres de sopa', 'Feijão-carioca cozido|140|1 concha cheia', 'Alface|30|3 folhas', 'Tomate|50|3 rodelas']);

insert into public.receitas (nome, refeicao, onde, preparo) select receita, 'almoco', 'restaurante', preparo from r;
insert into public.receita_ingredientes (receita_id, ordem, alimento_id, gramas, medida)
select c.id, i.ordem, (select a.id from public.alimentos a where a.nome = split_part(i.item, '|', 1)),
       split_part(i.item, '|', 2)::smallint, split_part(i.item, '|', 3)
from r
join public.receitas c on c.nome = r.receita
cross join unnest(r.itens) with ordinality i (item, ordem);
commit;
