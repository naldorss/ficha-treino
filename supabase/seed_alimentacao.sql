-- Alimentos: TACO, 4ª edição (NEPA/UNICAMP, 2011), por 100 g de parte comestível, conferidos nas páginas do PDF.
-- O leite líquido não tem valor na TACO: usa uma referência comum de rótulo.
-- Receitas: combinações próprias, inspiradas nos exemplos do Guia Alimentar para a População Brasileira.
begin;

insert into public.alimentos (codigo_taco, nome, proteina_100g, kcal_100g, fonte) values
(3, 'Arroz branco cozido', 2.5, 128, 'TACO'),
(7, 'Aveia em flocos', 13.9, 394, 'TACO'),
(40, 'Macarrão cru', 10.0, 371, 'TACO'),
(52, 'Pão de forma integral', 9.4, 253, 'TACO'),
(78, 'Alface', 1.3, 11, 'TACO'),
(88, 'Batata-doce cozida', 0.6, 77, 'TACO'),
(91, 'Batata cozida', 1.2, 52, 'TACO'),
(100, 'Brócolis cozido', 2.1, 25, 'TACO'),
(109, 'Cenoura cozida', 0.8, 30, 'TACO'),
(116, 'Couve refogada', 1.7, 90, 'TACO'),
(129, 'Mandioca cozida', 0.6, 125, 'TACO'),
(157, 'Tomate', 1.1, 15, 'TACO'),
(159, 'Molho de tomate', 1.4, 38, 'TACO'),
(182, 'Banana-prata', 1.3, 98, 'TACO'),
(222, 'Maçã', 0.3, 56, 'TACO'),
(226, 'Mamão', 0.5, 40, 'TACO'),
(277, 'Atum em conserva', 26.2, 166, 'TACO'),
(326, 'Carne moída cozida', 26.7, 212, 'TACO'),
(377, 'Patinho grelhado', 35.9, 219, 'TACO'),
(408, 'Peito de frango cozido', 31.5, 163, 'TACO'),
(410, 'Peito de frango grelhado', 32.0, 159, 'TACO'),
(448, 'Iogurte natural', 4.1, 51, 'TACO'),
(462, 'Queijo minas', 21.2, 321, 'TACO'),
(488, 'Ovo cozido', 13.3, 146, 'TACO'),
(489, 'Ovo', 13.0, 143, 'TACO'),
(533, 'Cuscuz de milho', 2.2, 113, 'TACO'),
(561, 'Feijão-carioca cozido', 4.8, 76, 'TACO'),
(577, 'Lentilha cozida', 6.3, 93, 'TACO'),
(null, 'Leite desnatado', 3.1, 35, 'rótulo');

create temporary table r (receita text, refeicao text, minutos int, preparo text, itens text[]) on commit drop;
-- itens: alimento|gramas|medida
insert into r values
('Ovos mexidos com pão e queijo', 'cafe', 10, 'Mexa os ovos em fogo baixo, com um fio de óleo. Sirva com o pão, o queijo, café com leite e a fruta.',
  array['Ovo|150|3 ovos', 'Pão de forma integral|50|2 fatias', 'Queijo minas|30|1 fatia', 'Leite desnatado|200|1 copo', 'Mamão|150|1 fatia grande']),
('Cuscuz com ovo e banana', 'cafe', 15, 'Hidrate o flocão com água e sal por 10 minutos e cozinhe no vapor. Sirva com os ovos, o leite e a banana.',
  array['Cuscuz de milho|150|1 fatia grande', 'Ovo|100|2 ovos', 'Leite desnatado|200|1 copo', 'Banana-prata|80|1 unidade']),
('Mingau de aveia com banana e ovos', 'cafe', 10, 'Cozinhe a aveia no leite, mexendo, até engrossar. Junte a banana picada e canela. Coma os ovos à parte.',
  array['Aveia em flocos|40|4 colheres de sopa', 'Leite desnatado|300|1 copo e meio', 'Banana-prata|80|1 unidade', 'Ovo cozido|100|2 ovos']),
('Arroz, feijão, frango e salada', 'almoco', 30, 'Tempere o frango com alho, limão e pouco sal e grelhe dos dois lados, até não ficar rosado por dentro. Sirva com arroz, feijão e a salada.',
  array['Peito de frango grelhado|120|1 filé médio', 'Arroz branco cozido|150|6 colheres de sopa', 'Feijão-carioca cozido|140|1 concha cheia', 'Alface|30|3 folhas', 'Tomate|80|1 pequeno']),
('Macarrão com frango e brócolis', 'almoco', 30, 'Cozinhe o macarrão. Aqueça o frango em cubos no molho com alho e cebola, junte o brócolis e misture tudo.',
  array['Macarrão cru|100|1 prato, pesado cru', 'Peito de frango cozido|120|1 xícara em cubos', 'Molho de tomate|100|meia xícara', 'Brócolis cozido|80|4 ramos']),
('Arroz, feijão, bife e couve', 'almoco', 25, 'Grelhe o patinho em fogo alto. Refogue a couve com alho e um fio de óleo. Sirva com arroz e feijão.',
  array['Patinho grelhado|100|1 bife médio', 'Arroz branco cozido|150|6 colheres de sopa', 'Feijão-carioca cozido|140|1 concha cheia', 'Couve refogada|60|3 colheres de sopa']),
('Iogurte com banana e aveia', 'lanche', 3, 'Misture o iogurte natural com a banana picada e a aveia.',
  array['Iogurte natural|200|1 copo', 'Banana-prata|80|1 unidade', 'Aveia em flocos|30|3 colheres de sopa']),
('Vitamina de banana com aveia', 'lanche', 5, 'Bata tudo no liquidificador. Não precisa de açúcar.',
  array['Leite desnatado|300|1 copo e meio', 'Banana-prata|80|1 unidade', 'Aveia em flocos|30|3 colheres de sopa']),
('Sanduíche de atum', 'lanche', 5, 'Escorra o atum e misture com o tomate picado e limão. Recheie o pão com a alface.',
  array['Pão de forma integral|50|2 fatias', 'Atum em conserva|80|meia lata, escorrido', 'Tomate|50|3 rodelas', 'Alface|20|2 folhas']),
('Ovos cozidos e maçã', 'lanche', 12, 'Cozinhe os ovos por 10 minutos depois que a água ferver. Bom para levar ao trabalho, em bolsa térmica.',
  array['Ovo cozido|100|2 ovos', 'Maçã|130|1 unidade']),
('Omelete de queijo com arroz e feijão', 'janta', 15, 'Bata os ovos, junte o tomate e o queijo e doure dos dois lados. Sirva com arroz e feijão.',
  array['Ovo|150|3 ovos', 'Queijo minas|30|1 fatia', 'Tomate|80|1 pequeno', 'Arroz branco cozido|100|4 colheres de sopa', 'Feijão-carioca cozido|100|1 concha']),
('Frango desfiado com batata-doce', 'janta', 30, 'Cozinhe e desfie o frango. Aqueça com cebola e tomate e sirva com a batata-doce e o brócolis.',
  array['Peito de frango cozido|120|1 xícara desfiado', 'Batata-doce cozida|200|1 média', 'Brócolis cozido|100|5 ramos', 'Tomate|50|meio tomate']),
('Carne moída com mandioca e cenoura', 'janta', 30, 'Refogue a carne com alho e cebola até secar a água. Junte a cenoura cozida e sirva com a mandioca e o feijão.',
  array['Carne moída cozida|100|4 colheres de sopa', 'Mandioca cozida|150|2 pedaços', 'Cenoura cozida|80|meia xícara', 'Feijão-carioca cozido|100|1 concha']),
('Sopa de lentilha com frango', 'janta', 40, 'Cozinhe a lentilha com a batata e a cenoura em água com alho e louro. Junte o frango desfiado no fim.',
  array['Lentilha cozida|200|2 conchas', 'Peito de frango cozido|80|meia xícara desfiado', 'Batata cozida|100|1 pequena', 'Cenoura cozida|60|meia unidade']);

insert into public.receitas (nome, refeicao, minutos, preparo) select receita, refeicao, minutos, preparo from r;
insert into public.receita_ingredientes (receita_id, ordem, alimento_id, gramas, medida)
select c.id, i.ordem, (select a.id from public.alimentos a where a.nome = split_part(i.item, '|', 1)),
       split_part(i.item, '|', 2)::smallint, split_part(i.item, '|', 3)
from r
join public.receitas c on c.nome = r.receita
cross join unnest(r.itens) with ordinality i (item, ordem);

commit;
