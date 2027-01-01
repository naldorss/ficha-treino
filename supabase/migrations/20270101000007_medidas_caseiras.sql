-- 7. Registrar o que a pessoa comeu por alimento e medida caseira, sem ela precisar saber a proteína.
alter table public.alimentos
  add column medida text,         -- uma porção comum, como "1 concha"; nulo = não aparece na lista
  add column medida_g smallint check (medida_g > 0),
  add check ((medida is null) = (medida_g is null));

-- A descrição agora pode juntar vários alimentos.
alter table public.refeicoes drop constraint refeicoes_descricao_check;
alter table public.refeicoes add constraint refeicoes_descricao_check check (length(trim(descricao)) between 1 and 400);

-- p_itens: [{"alimento_id": 1, "quantidade": 2}]. A proteína sai do catálogo, no banco, e não do aplicativo.
create function public.registrar_alimentos(p_data date, p_refeicao text, p_itens jsonb)
returns bigint
language plpgsql security invoker set search_path = ''
as $$
declare
  v_id bigint;
begin
  if jsonb_typeof(p_itens) is distinct from 'array' or jsonb_array_length(p_itens) not between 1 and 12 then
    raise exception 'Informe de 1 a 12 alimentos';
  end if;
  if exists (
    select from jsonb_to_recordset(p_itens) as i (alimento_id smallint, quantidade numeric)
    left join public.alimentos a on a.id = i.alimento_id and a.medida is not null
    where a.id is null or i.quantidade is null or i.quantidade not between 0.5 and 10
  ) then
    raise exception 'Alimento ou quantidade inválida';
  end if;
  insert into public.refeicoes (data, refeicao, descricao, proteina_g)
  select p_data, p_refeicao,
    string_agg(replace(trim_scale(i.quantidade)::text, '.', ',') || 'x ' || a.nome, ', ' order by i.ordem),
    round(sum(i.quantidade * a.medida_g * a.proteina_100g / 100), 1)
  from (
    select (x.item ->> 'alimento_id')::smallint as alimento_id, (x.item ->> 'quantidade')::numeric as quantidade, x.ordem
    from jsonb_array_elements(p_itens) with ordinality as x (item, ordem)
  ) i
  join public.alimentos a on a.id = i.alimento_id
  returning id into v_id;
  return v_id;
end;
$$;
revoke all on function public.registrar_alimentos(date, text, jsonb) from public, anon;
grant execute on function public.registrar_alimentos(date, text, jsonb) to authenticated;
