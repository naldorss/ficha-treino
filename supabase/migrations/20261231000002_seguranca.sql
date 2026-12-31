-- 2. Segurança por linha (RLS): o próprio banco impede ver dados de outra pessoa.

alter table public.treinos           enable row level security;
alter table public.exercicios        enable row level security;
alter table public.programacao       enable row level security;
alter table public.sessoes           enable row level security;
alter table public.sessao_exercicios enable row level security;

revoke all on public.treinos, public.exercicios, public.programacao,
  public.sessoes, public.sessao_exercicios from anon, authenticated;
grant select on public.treinos, public.exercicios to authenticated;
grant select, insert, update, delete
  on public.programacao, public.sessoes, public.sessao_exercicios to authenticated;

create policy "catalogo visivel" on public.treinos    for select to authenticated using (true);
create policy "catalogo visivel" on public.exercicios for select to authenticated using (true);

create policy "somente meus dados" on public.programacao for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "somente meus dados" on public.sessoes for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "somente meus dados" on public.sessao_exercicios for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
