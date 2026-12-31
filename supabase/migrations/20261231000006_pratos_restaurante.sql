-- 6. Ideias de refeição também para quem come fora.
alter table public.receitas
  add column onde text not null default 'casa' check (onde in ('casa', 'restaurante')),
  alter column minutos drop not null,
  add check ((minutos is null) = (onde = 'restaurante')); -- no restaurante não há tempo de preparo
