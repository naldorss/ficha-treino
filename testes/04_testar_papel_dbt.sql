-- O usuário do dbt lê o que precisa e não altera os registros das pessoas. Nada fica gravado.
begin;
insert into auth.users values ('00000000-0000-0000-0000-0000000000a1');
insert into public.pesagens (user_id, data, peso_kg) values ('00000000-0000-0000-0000-0000000000a1', date '2027-01-04', 80);
set local role dbt_agendador;
do $$ begin
  assert (select count(*) from public.pesagens where data = date '2027-01-04') = 1, 'dbt não leu os registros';
  begin update public.pesagens set peso_kg = 70; assert false, 'dbt alterou uma pesagem';
  exception when insufficient_privilege then null; end;
  begin delete from public.sessoes; assert false, 'dbt apagou treinos';
  exception when insufficient_privilege then null; end;
  begin perform count(*) from auth.users; assert false, 'dbt leu as contas';
  exception when insufficient_privilege then null; end;
  begin create table public.x (id int); assert false, 'dbt criou tabela fora da análise';
  exception when insufficient_privilege then null; end;
  create table analytics.x (id int);
end $$;
set local role authenticated;
do $$ begin perform count(*) from analytics.x; assert false, 'o aplicativo leu a análise';
exception when insufficient_privilege then null; end $$;
rollback;
\echo PAPEL DO DBT OK
