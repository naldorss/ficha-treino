-- 1. Estrutura das tabelas.
-- Catálogo (igual para todos): treinos, exercicios.
-- Dados de cada pessoa: programacao, sessoes, sessao_exercicios.

create table public.treinos (
  id          smallint primary key generated always as identity,
  nome        text not null unique,
  ordem_ciclo smallint unique check (ordem_ciclo between 1 and 5), -- nulo = aquecimento
  aula        text not null,
  video_url   text check (video_url ~ '^https://'),
  duracao_min smallint not null check (duracao_min > 0)
);

create table public.exercicios (
  id               integer primary key generated always as identity,
  treino_id        smallint not null references public.treinos (id),
  ordem            smallint not null check (ordem > 0),
  nome             text not null,
  series           smallint not null check (series >= 0), -- 0 = não fazer
  repeticoes       text not null,
  como_fazer       text not null,
  cuidado_joelhos  text not null,
  video_url        text check (video_url ~ '^https://'),
  unique (treino_id, ordem)
);

create table public.programacao (
  id            bigint primary key generated always as identity,
  user_id       uuid not null default auth.uid() references auth.users (id) on delete cascade,
  dia           smallint not null check (dia > 0),
  semana        smallint generated always as ((dia - 1) / 5 + 1) stored,
  data_prevista date not null,
  treino_id     smallint not null references public.treinos (id),
  duracao_min   smallint not null check (duracao_min > 0),
  unique (user_id, dia),
  unique (id, user_id)
);

create table public.sessoes (
  id             bigint primary key generated always as identity,
  user_id        uuid not null default auth.uid() references auth.users (id) on delete cascade,
  programacao_id bigint not null unique,
  data           date not null,
  dificuldade    text not null check (dificuldade in ('Fácil', 'Na medida', 'Difícil')),
  dor_joelho     smallint check (dor_joelho between 0 and 10), -- nulo = não informada
  observacoes    text,
  criado_em      timestamptz not null default now(),
  unique (id, user_id),
  -- a sessão e o dia programado precisam ser da mesma pessoa
  foreign key (programacao_id, user_id) references public.programacao (id, user_id) on delete cascade
);

create table public.sessao_exercicios (
  sessao_id        bigint not null,
  exercicio_id     integer not null references public.exercicios (id),
  user_id          uuid not null default auth.uid(),
  series_feitas    smallint not null check (series_feitas >= 0),
  series_previstas smallint not null check (series_previstas > 0),
  carga            text,
  primary key (sessao_id, exercicio_id),
  foreign key (sessao_id, user_id) references public.sessoes (id, user_id) on delete cascade
);

create index on public.sessoes (user_id, data);
create index on public.sessao_exercicios (user_id, exercicio_id);
