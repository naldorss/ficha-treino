-- Pratos comuns nos cardápios do dia de restaurantes. Porções estimadas a olho; proteína pela TACO.

begin; -- a partir daqui, ou tudo é gravado, ou nada é

-- Passo 1: um alimento que ainda não estava no catálogo.
insert into public.alimentos (codigo_taco, nome, proteina_100g, kcal_100g, fonte, medida, medida_g)
values (351, 'Carne de panela (coxão mole)', 32.4, 219, 'TACO', '1 pedaço médio', 50);

-- Passo 2: os pratos. "minutos" fica vazio, porque no restaurante não há tempo de preparo.
insert into public.receitas (nome, refeicao, onde, preparo) values
('Salada com frango grelhado e ovo', 'almoco', 'restaurante', 'Peça arroz e feijão junto: só a salada tem pouca energia para quem quer ganhar massa. Se puder escolher o grelhado, prefira frango ou bife à linguiça.'),
('Prato com frango grelhado', 'almoco', 'restaurante', 'Peça o feijão, se ele não vier no prato, e a salada no lugar da batata palha.'),
('Carne de panela com arroz e feijão', 'almoco', 'restaurante', 'Se houver escolha, troque a batata frita por purê, mandioca ou salada.'),
('Carne moída com arroz e feijão', 'almoco', 'restaurante', 'Peça mais salada e deixe a farofa para outro dia.'),
('Macarrão ao molho com frango grelhado', 'almoco', 'restaurante', 'Prefira molho de tomate aos molhos com creme ou queijo.'),
('Sobrecoxa assada com baião de dois', 'almoco', 'restaurante', 'Tire a pele do frango. Com o baião de dois, não precisa de farofa nem de fritas.'),
('Virado com bisteca, ovo e couve', 'almoco', 'restaurante', 'Deixe o torresmo e a banana à milanesa. É um prato mais pesado: bom para variar, não para todo dia.'),
('Omelete com arroz e feijão', 'almoco', 'restaurante', 'Pergunte quantos ovos vão na omelete. Com menos de três, a proteína fica baixa.');

-- Passo 3: o que vai em cada prato. Os nomes são trocados pelos números (id) de cada tabela.
insert into public.receita_ingredientes (receita_id, ordem, alimento_id, gramas, medida)
select r.id, i.ordem, a.id, i.gramas, i.medida
from (values
('Salada com frango grelhado e ovo', 1, 'Peito de frango grelhado', 120, '1 filé médio'),
('Salada com frango grelhado e ovo', 2, 'Ovo frito', 50, '1 ovo'),
('Salada com frango grelhado e ovo', 3, 'Arroz branco cozido', 100, '4 colheres de sopa'),
('Salada com frango grelhado e ovo', 4, 'Feijão-carioca cozido', 140, '1 concha cheia'),
('Salada com frango grelhado e ovo', 5, 'Alface', 60, '6 folhas'),
('Salada com frango grelhado e ovo', 6, 'Tomate', 50, '3 rodelas'),

('Prato com frango grelhado', 1, 'Peito de frango grelhado', 120, '1 filé médio'),
('Prato com frango grelhado', 2, 'Arroz branco cozido', 150, '6 colheres de sopa'),
('Prato com frango grelhado', 3, 'Feijão-carioca cozido', 140, '1 concha cheia'),
('Prato com frango grelhado', 4, 'Alface', 30, '3 folhas'),
('Prato com frango grelhado', 5, 'Tomate', 50, '3 rodelas'),

('Carne de panela com arroz e feijão', 1, 'Carne de panela (coxão mole)', 100, '2 pedaços médios'),
('Carne de panela com arroz e feijão', 2, 'Arroz branco cozido', 150, '6 colheres de sopa'),
('Carne de panela com arroz e feijão', 3, 'Feijão-carioca cozido', 140, '1 concha cheia'),
('Carne de panela com arroz e feijão', 4, 'Mandioca cozida', 80, '1 pedaço pequeno'),
('Carne de panela com arroz e feijão', 5, 'Alface', 30, '3 folhas'),

('Carne moída com arroz e feijão', 1, 'Carne moída cozida', 120, '5 colheres de sopa'),
('Carne moída com arroz e feijão', 2, 'Arroz branco cozido', 150, '6 colheres de sopa'),
('Carne moída com arroz e feijão', 3, 'Feijão-carioca cozido', 140, '1 concha cheia'),
('Carne moída com arroz e feijão', 4, 'Alface', 30, '3 folhas'),
('Carne moída com arroz e feijão', 5, 'Tomate', 50, '3 rodelas'),

('Macarrão ao molho com frango grelhado', 1, 'Macarrão cru', 80, '1 prato médio, pesado cru'),
('Macarrão ao molho com frango grelhado', 2, 'Peito de frango grelhado', 120, '1 filé médio'),
('Macarrão ao molho com frango grelhado', 3, 'Molho de tomate', 100, '2 conchas'),

('Sobrecoxa assada com baião de dois', 1, 'Sobrecoxa de frango assada', 140, '2 unidades, sem osso e sem pele'),
('Sobrecoxa assada com baião de dois', 2, 'Arroz branco cozido', 100, '4 colheres de sopa'),
('Sobrecoxa assada com baião de dois', 3, 'Feijão-carioca cozido', 70, 'meia concha'),

('Virado com bisteca, ovo e couve', 1, 'Bisteca de porco grelhada', 80, '1 unidade, sem osso'),
('Virado com bisteca, ovo e couve', 2, 'Ovo frito', 50, '1 ovo'),
('Virado com bisteca, ovo e couve', 3, 'Arroz branco cozido', 150, '6 colheres de sopa'),
('Virado com bisteca, ovo e couve', 4, 'Feijão-carioca cozido', 140, '1 concha cheia, no lugar do tutu'),
('Virado com bisteca, ovo e couve', 5, 'Couve refogada', 40, '2 colheres de sopa'),

('Omelete com arroz e feijão', 1, 'Ovo', 150, '3 ovos'),
('Omelete com arroz e feijão', 2, 'Queijo mussarela', 30, '2 fatias'),
('Omelete com arroz e feijão', 3, 'Presunto', 30, '2 fatias'),
('Omelete com arroz e feijão', 4, 'Arroz branco cozido', 100, '4 colheres de sopa'),
('Omelete com arroz e feijão', 5, 'Feijão-carioca cozido', 140, '1 concha cheia'),
('Omelete com arroz e feijão', 6, 'Alface', 30, '3 folhas')
) as i (prato, ordem, alimento, gramas, medida)
join public.receitas r on r.nome = i.prato
join public.alimentos a on a.nome = i.alimento;

commit; -- grava tudo de uma vez
