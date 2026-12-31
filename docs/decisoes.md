# Decisões de arquitetura

1. **Supabase em vez de planilha.** PostgreSQL traz integridade, SQL e segurança por linha. No plano gratuito, o projeto pausa após um período sem uso.
2. **Segurança no banco (RLS).** O aplicativo fala direto com o Supabase, então o banco decide o que cada pessoa vê. `testes/01_testar_rls.sql` prova o isolamento.
3. **Chave composta com `user_id`.** Impede ligar uma sessão ao dia programado de outra pessoa, mesmo com erro no aplicativo.
4. **Transacional separado do analítico.** O dbt grava em `analytics`, que não deve ser incluído nos schemas expostos pela API: lá não há RLS.
5. **Fato com dias não feitos.** `fct_treinos` tem uma linha por dia programado; sem isso não há como medir adesão.
6. **Dor nula não é zero.** Nulo significa não informada e fica fora da média.
7. **Observações fora da camada analítica.** É texto livre e pessoal.
8. **Carga completa a cada execução.** O volume é pequeno; incremental só traria complexidade.
9. **Sessão salva por função no banco.** `salvar_sessao` grava sessão e exercícios na mesma transação e pode ser repetida sem duplicar.
