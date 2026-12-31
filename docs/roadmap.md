# Roadmap de engenharia de dados

Cada fase só é marcada como concluída quando tem teste e documentação.

| Fase | Entrega | Competência | Situação |
|---|---|---|---|
| 1 | Modelo transacional, restrições e RLS | PostgreSQL, segurança | Concluída |
| 2 | Staging, modelo estrela, testes e CI | dbt, qualidade, Git | Concluída |
| 3 | Aplicativo gravando no Supabase | Origem de dados real | Em andamento: falta publicar |
| 4 | Ingestão da planilha antiga em Python para um schema `raw`, repetível sem duplicar | Python, idempotência, ELT | A fazer |
| 5 | Pipeline agendado: ingestão, dbt e testes | Orquestração, gestão de segredos | A fazer |
| 6 | Registro de execuções, frescor dos dados e alerta de falha | Observabilidade | A fazer |
| 7 | Gerador de dados fictícios em volume, carga incremental e comparação de desempenho | Escala, índices, `explain analyze` | A fazer |
| 8 | Painel e dicionário de dados publicados com dados fictícios | Entrega ao negócio | A fazer |

## Critérios

- O volume real é pequeno. Ganhos de escala só são afirmados com medição sobre dados fictícios, identificados como tal.
- Ferramenta nova só entra se resolver um problema do projeto.

## Antes de tornar público

- [ ] Revisar textos que revelem informação de saúde
- [ ] Conferir todo o histórico do Git em busca de segredos e dados pessoais
- [ ] Trocar imagens e exemplos por dados fictícios
- [ ] Escolher a licença
