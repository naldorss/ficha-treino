-- 5. Alimentação: alimentos e receitas (catálogo) e o que cada pessoa pesou e comeu.

create table public.alimentos (
  id            smallint primary key generated always as identity,
  codigo_taco   smallint unique, -- número do alimento na TACO; nulo = fora da tabela
  nome          text not null unique,
  proteina_100g numeric(4, 1) not null check (proteina_100g between 0 and 100),
  kcal_100g     smallint not null check (kcal_100g between 0 and 900),
  fonte         text not null check (fonte in ('TACO', 'rótulo')),
  check ((codigo_taco is not null) = (fonte = 'TACO'))
);

create table public.receitas (
  id       smallint primary key generated always as identity,
  nome     text not null unique,
  refeicao text not null check (refeicao in ('cafe', 'almoco', 'lanche', 'janta')),
  minutos  smallint not null check (minutos > 0),
  preparo  text not null
);

create table public.receita_ingredientes (
  receita_id  smallint not null references public.receitas (id) on delete cascade,
  ordem       smallint not null check (ordem > 0),
  alimento_id smallint not null references public.alimentos (id),
  gramas      smallint not null check (gramas > 0),
  medida      text not null, -- medida caseira, como aparece na tela
  primary key (receita_id, ordem),
  unique (receita_id, alimento_id)
);

create table public.metas_alimentares (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  g_por_kg numeric(2, 1) not null default 1.6 check (g_por_kg between 1.4 and 2.0) -- faixa da ISSN para quem treina
);

create table public.pesagens (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  data    date not null,
  peso_kg numeric(4, 1) not null check (peso_kg between 30 and 300),
  primary key (user_id, data)
);

create table public.refeicoes (
  id         bigint primary key generated always as identity,
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  data       date not null,
  refeicao   text not null check (refeicao in ('cafe', 'almoco', 'lanche', 'janta')),
  receita_id smallint references public.receitas (id), -- nulo = refeição digitada pela pessoa
  descricao  text not null check (length(trim(descricao)) between 1 and 80),
  porcoes    numeric(2, 1) not null default 1 check (porcoes between 0.5 and 3),
  proteina_g numeric(4, 1) not null check (proteina_g between 0 and 300), -- valor do dia do registro: não muda se a receita mudar
  criado_em  timestamptz not null default now()
);
create index on public.refeicoes (user_id, data);

alter table public.alimentos            enable row level security;
alter table public.receitas             enable row level security;
alter table public.receita_ingredientes enable row level security;
alter table public.metas_alimentares    enable row level security;
alter table public.pesagens             enable row level security;
alter table public.refeicoes            enable row level security;

revoke all on public.alimentos, public.receitas, public.receita_ingredientes,
  public.metas_alimentares, public.pesagens, public.refeicoes from anon, authenticated;
grant select on public.alimentos, public.receitas, public.receita_ingredientes to authenticated;
grant select, insert, update, delete
  on public.metas_alimentares, public.pesagens, public.refeicoes to authenticated;

create policy "catalogo visivel" on public.alimentos            for select to authenticated using (true);
create policy "catalogo visivel" on public.receitas             for select to authenticated using (true);
create policy "catalogo visivel" on public.receita_ingredientes for select to authenticated using (true);

create policy "somente meus dados" on public.metas_alimentares for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "somente meus dados" on public.pesagens for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "somente meus dados" on public.refeicoes for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- Registra uma receita: a proteína sai dos ingredientes, no banco, e não do aplicativo.
create function public.registrar_receita(p_data date, p_refeicao text, p_receita_id smallint, p_porcoes numeric)
returns bigint
language plpgsql security invoker set search_path = ''
as $$
declare
  v_id bigint;
begin
  insert into public.refeicoes (data, refeicao, receita_id, descricao, porcoes, proteina_g)
  select p_data, p_refeicao, r.id, r.nome, p_porcoes, round(p_porcoes * sum(i.gramas * a.proteina_100g / 100), 1)
  from public.receitas r
  join public.receita_ingredientes i on i.receita_id = r.id
  join public.alimentos a on a.id = i.alimento_id
  where r.id = p_receita_id
  group by r.id, r.nome
  returning id into v_id;
  if v_id is null then raise exception 'Receita desconhecida'; end if;
  return v_id;
end;
$$;
revoke all on function public.registrar_receita(date, text, smallint, numeric) from public, anon;
grant execute on function public.registrar_receita(date, text, smallint, numeric) to authenticated;
