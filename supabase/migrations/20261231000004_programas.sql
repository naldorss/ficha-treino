-- 4. Mais de um programa, 12 semanas em 3 fases e repetições de cada série.

alter table public.treinos drop constraint treinos_nome_key;
alter table public.treinos drop constraint treinos_ordem_ciclo_key;
alter table public.treinos
  add column programa text not null default 'inicial' check (programa in ('inicial', 'joelho', 'padrao')),
  add column fase     smallint not null default 0 check (fase between 0 and 3),
  add unique (programa, fase, nome),
  add unique (programa, fase, ordem_ciclo);

alter table public.exercicios
  add column grupo        text, -- músculo principal; nulo = mobilidade, aquecimento ou catálogo antigo
  add column rep_min      smallint check (rep_min > 0), -- nulo = medido em tempo
  add column rep_max      smallint,
  add column descanso_seg smallint not null default 60 check (descanso_seg > 0),
  add check ((rep_min is null) = (rep_max is null) and rep_max >= rep_min);

alter table public.programacao
  add column leve boolean not null default false; -- semana leve: metade das séries

alter table public.sessao_exercicios
  add column repeticoes smallint[], -- uma posição por série; nulo = não registrado
  add check (repeticoes is null or cardinality(repeticoes) = series_feitas);

-- Monta as 12 semanas de quem chama, de segunda a sexta. Dias que já existem não mudam.
create function public.criar_programa(p_programa text, p_inicio date) returns integer
language plpgsql security invoker set search_path = ''
as $$
declare
  v_dias integer;
begin
  if p_programa is null or p_programa not in ('joelho', 'padrao') then
    raise exception 'Programa desconhecido';
  end if;
  if p_inicio is null or extract(isodow from p_inicio) <> 1 then
    raise exception 'O programa precisa começar em uma segunda-feira';
  end if;

  insert into public.programacao (dia, data_prevista, treino_id, duracao_min, leve)
  select d.dia, p_inicio + d.semana * 7 + d.posicao, t.id,
         case when d.leve then round(t.duracao_min * 0.6) else t.duracao_min end, d.leve
  from (
    select n as dia, (n - 1) / 5 as semana, (n - 1) % 5 as posicao, (n - 1) / 5 in (7, 11) as leve
    from generate_series(1, 60) n
  ) d
  join public.treinos t
    on t.programa = p_programa and t.fase = d.semana / 4 + 1 and t.ordem_ciclo = d.posicao + 1
  on conflict (user_id, dia) do nothing;

  get diagnostics v_dias = row_count;
  return v_dias;
end;
$$;

-- Mesma assinatura de antes; agora também guarda as repetições e respeita a semana leve.
create or replace function public.salvar_sessao(
  p_programacao_id bigint,
  p_data           date,
  p_dificuldade    text,
  p_dor_joelho     smallint,
  p_observacoes    text,
  p_exercicios     jsonb -- [{"exercicio_id": 1, "series_feitas": 3, "carga": "Tubo verde", "repeticoes": [12, 11, 10]}]
) returns bigint
language plpgsql security invoker set search_path = ''
as $$
declare
  v_sessao bigint;
begin
  insert into public.sessoes (programacao_id, data, dificuldade, dor_joelho, observacoes)
  values (p_programacao_id, p_data, p_dificuldade, p_dor_joelho, nullif(trim(p_observacoes), ''))
  on conflict (programacao_id) do update
    set data = excluded.data, dificuldade = excluded.dificuldade,
        dor_joelho = excluded.dor_joelho, observacoes = excluded.observacoes
  returning id into v_sessao;

  delete from public.sessao_exercicios where sessao_id = v_sessao;

  insert into public.sessao_exercicios (sessao_id, exercicio_id, series_feitas, series_previstas, carga, repeticoes)
  select v_sessao, e.id, x.series_feitas,
         case when p.leve then ceil(e.series / 2.0) else e.series end, nullif(trim(x.carga), ''), x.repeticoes
  from jsonb_to_recordset(p_exercicios)
    as x (exercicio_id integer, series_feitas smallint, carga text, repeticoes smallint[])
  join public.exercicios e on e.id = x.exercicio_id
  join public.programacao p on p.id = p_programacao_id
  where e.series > 0;

  return v_sessao;
end;
$$;

revoke all on function public.criar_programa(text, date) from public, anon;
grant execute on function public.criar_programa(text, date) to authenticated;
