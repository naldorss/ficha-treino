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

## Repetições em uma coluna de lista

`sessao_exercicios.repeticoes` guarda uma lista, como `{12,11,10}`, em vez de uma tabela com uma linha por série. O aplicativo grava e lê tudo de uma vez, e o banco confere se a lista tem uma posição por série feita. Na camada analítica, o dbt abre a lista em `fct_repeticoes`, com uma linha por série.

## Contas criadas pelo administrador

O cadastro público continua desligado enquanto forem poucas pessoas. Para abrir, antes é preciso configurar um serviço de envio de e-mails (confirmação e recuperação de senha), pedir consentimento para guardar dados de saúde e permitir que a pessoa apague a própria conta.

## Alimentação educativa, sem prescrição

O aplicativo mostra uma faixa geral de proteína e ideias de refeição iguais para todos. Não monta plano alimentar: a prescrição dietética é privativa do nutricionista (Lei 8.234/1991), e o conselho da profissão orienta a fiscalização de aplicativos. Se isso mudar, um nutricionista precisa assinar a parte individual.

A proteína de cada refeição é calculada no banco e gravada no registro. Se uma receita mudar depois, o histórico continua igual.

## Análise atualizada todo dia, com um usuário próprio

O GitHub Actions roda o dbt de madrugada. O usuário `dbt_agendador` lê as tabelas de origem e escreve só em `analytics`: a senha de administrador do banco não sai do computador. O `bypassrls` é necessário porque a análise soma todas as pessoas; por isso o acesso dele a `public` é só de leitura.
