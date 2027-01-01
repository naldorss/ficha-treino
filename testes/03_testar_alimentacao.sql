-- Alimentação: conta da proteína, limites e isolamento entre pessoas. Nada fica gravado.
begin;
insert into auth.users values ('00000000-0000-0000-0000-0000000000a1'), ('00000000-0000-0000-0000-0000000000b2');
do $$ begin
  assert (select count(*) from public.receitas) = 26, 'deveria haver 26 receitas';
  assert (select count(*) from public.receitas r where not exists
    (select from public.receita_ingredientes i where i.receita_id = r.id)) = 0, 'receita sem ingrediente';
  assert (select count(*) from public.alimentos) = 51, 'deveria haver 51 alimentos';
  assert (select count(*) from public.alimentos where medida is null) = 0, 'alimento sem medida caseira';
end $$;

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000a1', true);
do $$ declare f smallint; ruim jsonb; begin
  select id into f from public.receitas where nome = 'Arroz, feijão, frango e salada';
  -- 120 x 32,0% + 150 x 2,5% + 140 x 4,8% + 30 x 1,3% + 80 x 1,1% = 50,14
  perform public.registrar_receita(date '2027-01-04', 'almoco', f, 1);
  perform public.registrar_receita(date '2027-01-04', 'janta', f, 0.5);
  assert (select array_agg(proteina_g order by id) from public.refeicoes) = array[50.1, 25.1], 'proteína errada';
  insert into public.refeicoes (data, refeicao, descricao, proteina_g) values (date '2027-01-04', 'lanche', 'Pastel', 9);
  -- 2 ovos (100 g x 13,0%) + 1,5 fatia de cuscuz (225 g x 2,2%) = 17,95
  perform public.registrar_alimentos(date '2027-01-04', 'cafe', (select jsonb_agg(jsonb_build_object('alimento_id', id,
    'quantidade', case nome when 'Ovo' then 2 else 1.5 end) order by nome desc) from public.alimentos where nome in ('Ovo', 'Cuscuz de milho')));
  assert (select descricao || ' = ' || proteina_g from public.refeicoes where refeicao = 'cafe')
    in ('2x Ovo, 1,5x Cuscuz de milho = 18.0'), 'conta ou descrição por alimento errada';
  for ruim in select unnest(array['[]', '{}', '[{"alimento_id": 999, "quantidade": 1}]', '[{"alimento_id": 1, "quantidade": 0}]',
    '[{"alimento_id": 1, "quantidade": 11}]', '[{"alimento_id": 1}]']::jsonb[]) loop
    begin perform public.registrar_alimentos(date '2027-01-04', 'cafe', ruim); assert false, 'aceitou ' || ruim;
    exception when raise_exception then null; end;
  end loop;
  insert into public.pesagens (data, peso_kg) values (date '2027-01-04', 80);
  insert into public.pesagens (data, peso_kg) values (date '2027-01-04', 79.5)
    on conflict (user_id, data) do update set peso_kg = excluded.peso_kg;
  insert into public.metas_alimentares (g_por_kg) values (1.8);
  assert (select peso_kg from public.pesagens) = 79.5, 'pesagem não atualizou';
  begin perform public.registrar_receita(date '2027-01-04', 'almoco', 999::smallint, 1); assert false, 'aceitou receita inexistente';
  exception when raise_exception then null; end;
  begin perform public.registrar_receita(date '2027-01-04', 'almoco', f, 9); assert false, 'aceitou 9 porções';
  exception when check_violation then null; end;
  begin update public.metas_alimentares set g_por_kg = 3; assert false, 'aceitou meta fora da faixa';
  exception when check_violation then null; end;
  begin update public.alimentos set proteina_100g = 1; assert false, 'catálogo deveria ser só leitura';
  exception when insufficient_privilege then null; end;
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000b2', true);
do $$ declare n int; begin
  assert (select count(*) from public.refeicoes) + (select count(*) from public.pesagens)
    + (select count(*) from public.metas_alimentares) = 0, 'B viu dados da A';
  delete from public.refeicoes; get diagnostics n = row_count; assert n = 0, 'B apagou refeição da A';
  begin
    insert into public.pesagens (user_id, data, peso_kg) values ('00000000-0000-0000-0000-0000000000a1', date '2027-01-05', 70);
    assert false, 'B gravou em nome da A';
  exception when insufficient_privilege then null; end;
end $$;

set local role anon;
do $$ begin perform count(*) from public.receitas; assert false, 'visitante leu as receitas';
exception when insufficient_privilege then null; end $$;
do $$ begin perform public.registrar_receita(date '2027-01-04', 'almoco', 1::smallint, 1); assert false, 'visitante registrou refeição';
exception when insufficient_privilege then null; end $$;
do $$ begin perform public.registrar_alimentos(date '2027-01-04', 'cafe', '[{"alimento_id": 1, "quantidade": 1}]'); assert false, 'visitante registrou alimentos';
exception when insufficient_privilege then null; end $$;
rollback;
\echo ALIMENTACAO OK
