
-- 8. Um usuário só para o dbt: lê os registros e escreve apenas nas tabelas de análise.
-- Se a senha dele vazar, ninguém altera treinos nem refeições. Ele nasce sem senha: até ela ser definida, não entra.
begin;

create role dbt_agendador login connection limit 10 bypassrls; -- bypassrls: a análise soma todas as pessoas
grant dbt_agendador to current_user with inherit true, set true; -- o administrador continua lendo e rodando a análise

-- Só leitura, e só nas tabelas que o dbt usa.
grant usage on schema public to dbt_agendador;
grant select on public.treinos, public.exercicios, public.programacao, public.sessoes, public.sessao_exercicios,
  public.receitas, public.refeicoes, public.pesagens, public.metas_alimentares to dbt_agendador;

-- As tabelas de análise passam a ser dele, porque o dbt precisa recriá-las. Primeiro os schemas, depois o que há dentro.
create schema if not exists analytics;
create schema if not exists analytics_staging;
alter schema analytics owner to dbt_agendador;
alter schema analytics_staging owner to dbt_agendador;
do $$ declare t regclass; begin
  for t in select c.oid from pg_class c
    where c.relnamespace in ('analytics'::regnamespace, 'analytics_staging'::regnamespace) and c.relkind in ('r', 'v')
  loop
    execute format('alter table %s owner to dbt_agendador', t);
  end loop;
end $$;

commit;
