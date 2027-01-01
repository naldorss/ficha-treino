-- Alimentos comuns que não estão nas receitas (TACO, 4ª edição, conferidos nas páginas do PDF) e uma medida caseira para cada alimento.
-- As medidas são aproximadas: servem para estimar, não para pesar.
begin;
insert into public.alimentos (codigo_taco, nome, proteina_100g, kcal_100g, fonte) values
(53, 'Pão francês', 8.0, 300, 'TACO'),
(317, 'Salmão grelhado', 26.1, 243, 'TACO'),
(319, 'Sardinha em lata', 15.9, 285, 'TACO'),
(331, 'Almôndega frita', 18.2, 272, 'TACO'),
(346, 'Contrafilé grelhado', 35.9, 194, 'TACO'),
(370, 'Alcatra grelhada', 31.9, 241, 'TACO'),
(413, 'Sobrecoxa de frango assada', 29.2, 233, 'TACO'),
(417, 'Hambúrguer grelhado', 13.2, 210, 'TACO'),
(420, 'Linguiça de frango grelhada', 18.2, 244, 'TACO'),
(423, 'Linguiça de porco grelhada', 23.2, 296, 'TACO'),
(429, 'Bisteca de porco grelhada', 28.9, 280, 'TACO'),
(432, 'Lombo de porco assado', 35.7, 210, 'TACO'),
(439, 'Presunto', 14.3, 94, 'TACO'),
(461, 'Queijo minas frescal', 17.4, 264, 'TACO'),
(463, 'Queijo mussarela', 22.6, 330, 'TACO'),
(551, 'Tapioca com manteiga', 0.1, 348, 'TACO'),
(558, 'Amendoim torrado', 22.5, 606, 'TACO'),
(567, 'Feijão-preto cozido', 4.5, 77, 'TACO'),
(null, 'Leite integral', 3.2, 61, 'rótulo');

update public.alimentos a set medida = m.medida, medida_g = m.gramas
from (values
('Arroz branco cozido', '1 colher de sopa cheia', 25), ('Aveia em flocos', '1 colher de sopa', 10), ('Macarrão cru', '1 prato, pesado cru', 100),
('Pão de forma integral', '1 fatia', 25), ('Pão francês', '1 unidade', 50), ('Tapioca com manteiga', '1 unidade média', 80), ('Cuscuz de milho', '1 fatia grande', 150),
('Alface', '1 folha', 10), ('Tomate', '1 rodela', 15), ('Molho de tomate', '1 concha', 50), ('Brócolis cozido', '1 ramo', 20),
('Cenoura cozida', '1 colher de sopa cheia', 25), ('Couve refogada', '1 colher de sopa cheia', 20),
('Batata-doce cozida', '1 pedaço médio', 100), ('Batata cozida', '1 unidade média', 140), ('Mandioca cozida', '1 pedaço médio', 100),
('Banana-prata', '1 unidade', 80), ('Maçã', '1 unidade', 130), ('Mamão', '1 fatia grande', 150),
('Feijão-carioca cozido', '1 concha cheia', 140), ('Feijão-preto cozido', '1 concha cheia', 140), ('Lentilha cozida', '1 concha cheia', 140), ('Amendoim torrado', '1 punhado', 30),
('Ovo', '1 unidade, mexido ou em omelete', 50), ('Ovo cozido', '1 unidade', 50), ('Ovo frito', '1 unidade', 50),
('Peito de frango cozido', '1 filé médio ou 1 xícara em cubos', 120), ('Peito de frango grelhado', '1 filé médio', 120), ('Sobrecoxa de frango assada', '1 unidade, sem osso e sem pele', 70),
('Carne moída cozida', '1 colher de sopa cheia', 25), ('Patinho grelhado', '1 bife médio', 100), ('Contrafilé grelhado', '1 bife médio', 100), ('Alcatra grelhada', '1 bife médio', 100),
('Almôndega frita', '1 unidade', 30), ('Hambúrguer grelhado', '1 unidade', 80),
('Bisteca de porco grelhada', '1 unidade, sem osso', 80), ('Lombo de porco assado', '1 fatia média', 80), ('Linguiça de frango grelhada', '1 gomo', 60), ('Linguiça de porco grelhada', '1 gomo', 60), ('Presunto', '1 fatia', 15),
('Peixe grelhado (pintado)', '1 filé médio', 120), ('Salmão grelhado', '1 filé médio', 120), ('Atum em conserva', '1 lata, escorrida', 120), ('Sardinha em lata', '1 lata, escorrida', 85),
('Queijo minas', '1 fatia', 30), ('Queijo minas frescal', '1 fatia', 30), ('Queijo mussarela', '1 fatia', 15),
('Iogurte natural', '1 pote', 170), ('Leite desnatado', '1 copo', 200), ('Leite integral', '1 copo', 200)
) as m (nome, medida, gramas)
where a.nome = m.nome;
commit;
