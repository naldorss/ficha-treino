-- Confere o isolamento entre pessoas. Qualquer falha interrompe o teste. Nada fica gravado.
begin;
insert into auth.users values ('00000000-0000-0000-0000-0000000000a1'), ('00000000-0000-0000-0000-0000000000b2');
insert into public.programacao (user_id, dia, data_prevista, treino_id, duracao_min)
select '00000000-0000-0000-0000-0000000000a1', 1, date '2027-01-04', min(id), 20 from public.treinos;

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000a1', true);
do $$ begin
  assert (select count(*) from public.programacao) = 1, 'A deveria ver só a própria linha';
  insert into public.sessoes (programacao_id, data, dificuldade) select id, date '2027-01-04', 'Fácil' from public.programacao;
  insert into public.sessao_exercicios (sessao_id, exercicio_id, series_feitas, series_previstas)
    select s.id, e.id, 1, 1 from public.sessoes s, public.exercicios e where e.nome = 'Aula TSFit';
  begin update public.exercicios set nome = 'x'; assert false, 'catálogo deveria ser só leitura';
  exception when insufficient_privilege then null; end;
end $$;

-- salvar_sessao: repetir o mesmo dia atualiza, não duplica
do $$ declare p bigint; x jsonb; begin
  select id into p from public.programacao;
  select jsonb_agg(jsonb_build_object('exercicio_id', id, 'series_feitas', 1, 'carga', '')) into x
    from public.exercicios where nome in ('Aula TSFit', 'Prancha');
  perform public.salvar_sessao(p, date '2027-01-04', 'Difícil', 2::smallint, ' ', x);
  perform public.salvar_sessao(p, date '2027-01-05', 'Na medida', null, 'ok', x);
  assert (select count(*) from public.sessoes) = 1, 'sessão duplicada';
  assert (select count(*) from public.sessao_exercicios) = 2, 'exercícios duplicados';
  assert (select dificuldade from public.sessoes) = 'Na medida', 'sessão não atualizada';
  perform set_config('teste.programacao', p::text, true);
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000b2', true);
do $$ declare n int; begin
  assert (select count(*) from public.programacao) = 0, 'B viu programação da A';
  assert (select count(*) from public.sessoes) = 0, 'B viu sessões da A';
  begin
    perform public.salvar_sessao(current_setting('teste.programacao')::bigint, date '2027-01-06', 'Fácil', null, '', '[]');
    assert false, 'B salvou no treino da A';
  exception when insufficient_privilege or foreign_key_violation then null; end;
  delete from public.sessoes; get diagnostics n = row_count; assert n = 0, 'B apagou sessão da A';
  begin
    insert into public.programacao (user_id, dia, data_prevista, treino_id, duracao_min)
      values ('00000000-0000-0000-0000-0000000000a1', 9, date '2027-01-05', 1, 20);
    assert false, 'B gravou em nome da A';
  exception when insufficient_privilege then null; end;
end $$;

set local role anon;
do $$ begin
  perform count(*) from public.exercicios; assert false, 'visitante sem login leu o catálogo';
exception when insufficient_privilege then null; end $$;
rollback;
\echo RLS OK
