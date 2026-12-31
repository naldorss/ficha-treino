# Ficha de treino

Projeto de dados de ponta a ponta: um aplicativo de treino grava no Supabase (PostgreSQL), o dbt transforma em modelo estrela e o resultado responde perguntas sobre constância, evolução e desconforto.

## Arquitetura

```mermaid
flowchart LR
  A[Aplicativo no celular] -->|login e RLS| B[(Supabase<br>schema public)]
  B --> C[dbt staging]
  C --> D[dbt marts<br>fatos e dimensões]
  D --> E[Power BI]
  G[GitHub Actions] -.testa a cada push.-> B
  G -.-> D
```

| Camada | Onde | Papel |
|---|---|---|
| Transacional | `supabase/migrations` | Tabelas, restrições e segurança por linha |
| Staging | `dbt/models/staging` | Renomeia e padroniza, uma view por tabela |
| Marts | `dbt/models/marts` | Fatos, dimensões e resumo semanal |
| Qualidade | `testes`, `dbt/tests` | RLS, integridade, conciliação com a origem |

## Situação

- [x] Modelo do banco, segurança e carga do catálogo
- [x] Camada dbt com testes
- [x] Integração contínua escrita
- [ ] Projeto no Supabase
- [ ] Aplicativo ligado ao banco
- [ ] Painel no Power BI

## Rodar os testes

Precisa de PostgreSQL 17 no PATH, Python 3.12 e bash (no Windows, Git Bash).

```bash
python -m venv .venv
.venv/Scripts/python -m pip install -r requirements.txt   # Linux/Mac: .venv/bin/python
bash testes/rodar.sh
```

`requirements.txt` lista todas as ferramentas Python, com versões fixas: dbt, conexão com o PostgreSQL, leitura do `.env` e verificador de SQL. O ambiente `.venv` é só deste projeto e não vai para o GitHub.

Verificar o estilo do SQL: `.venv/Scripts/sqlfluff lint dbt/models`

Usar o dbt no Supabase, com o `.env` preenchido: `.venv/Scripts/dotenv run -- .venv/Scripts/dbt build --project-dir dbt --profiles-dir dbt`

O script cria um banco temporário, usa dados fictícios e apaga tudo no final.

## Documentação

- [Decisões de arquitetura](docs/decisoes.md)
- [Trilha de aprendizado](TRILHA.md)
- Dicionário de dados: `dbt docs generate` e `dbt docs serve`

## Privacidade

O repositório não contém dados pessoais nem senhas. Histórico de treino fica em `privado/` e credenciais em `.env`, ambos fora do Git.
