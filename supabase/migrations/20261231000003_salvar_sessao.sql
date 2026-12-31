-- 3. Salva a sessão e os exercícios juntos: ou grava tudo, ou nada.
-- Salvar de novo o mesmo dia substitui o registro, sem duplicar.
-- security invoker: o RLS de quem chama continua valendo.

create function public.salvar_sessao(
  p_programacao_id bigint,
  p_data           date,
  p_dificuldade    text,
  p_dor_joelho     smallint,
  p_observacoes    text,
  p_exercicios     jsonb -- [{"exercicio_id": 1, "series_feitas": 3, "carga": "Tubo verde"}]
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

  insert into public.sessao_exercicios (sessao_id, exercicio_id, series_feitas, series_previstas, carga)
  select v_sessao, e.id, x.series_feitas, e.series, nullif(trim(x.carga), '')
  from jsonb_to_recordset(p_exercicios) as x (exercicio_id integer, series_feitas smallint, carga text)
  join public.exercicios e on e.id = x.exercicio_id
  where e.series > 0;

  return v_sessao;
end;
$$;

revoke all on function public.salvar_sessao(bigint, date, text, smallint, text, jsonb) from public, anon;
grant execute on function public.salvar_sessao(bigint, date, text, smallint, text, jsonb) to authenticated;
