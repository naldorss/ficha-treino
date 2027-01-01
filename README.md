# Calistreino

[![testes](https://github.com/naldorss/ficha-treino/actions/workflows/testes.yml/badge.svg)](https://github.com/naldorss/ficha-treino/actions/workflows/testes.yml)

Projeto de dados de ponta a ponta para acompanhar um programa de calistenia de 12 semanas. Um aplicativo registra os treinos no Supabase (PostgreSQL), o dbt transforma os registros em um modelo estrela e um painel mostra constância, evolução e desconforto. A aba Refeições registra a proteína do dia.

**Aplicativo:** <https://naldorss.github.io/ficha-treino/> (acesso só com login; as contas são criadas pelo administrador).

**Dois programas:** `padrao` e `joelho` (sem impacto nem agachamento profundo). Cada pessoa escolhe o seu no primeiro acesso, e o banco monta as 12 semanas em três fases: base, massa, força e resistência.

**Tecnologias:** PostgreSQL 17, Supabase, dbt, SQL, Python, GitHub Actions e Power BI (próxima fase).

## O problema

O controle começou em uma planilha. Ela mostrava o que foi feito, mas não respondia bem:

- Estou cumprindo o programa? Em quais semanas atraso?
- As séries feitas acompanham as previstas em cada exercício?
- A carga está evoluindo?
- O desconforto no joelho muda conforme o treino?

## Arquitetura

```mermaid
flowchart LR
  A[Aplicativo no celular] -->|login e RLS| B[(Supabase<br>schema public)]
  B --> C[dbt staging<br>9 views]
  C --> D[dbt marts<br>10 tabelas]
  D --> E[Power BI]
  G[GitHub Actions] -.testa a cada push.-> B
  G -.-> D
```

| Camada | Onde | Papel |
|---|---|---|
| Transacional | `supabase/migrations` | Tabelas, restrições e segurança por linha |
| Staging | `dbt/models/staging` | Renomeia e padroniza, uma view por tabela |
| Marts | `dbt/models/marts` | Fatos, dimensões e resumo semanal |
| Qualidade | `testes`, `dbt/tests` | Segurança, integridade e conciliação com a origem |

## Modelo de dados

### Banco do aplicativo

```mermaid
erDiagram
  treinos ||--o{ exercicios : contem
  treinos ||--o{ programacao : agenda
  programacao ||--o| sessoes : realiza
  sessoes ||--o{ sessao_exercicios : detalha
  exercicios ||--o{ sessao_exercicios : registra
  receitas ||--|{ receita_ingredientes : leva
  alimentos ||--o{ receita_ingredientes : compoe
  receitas |o--o{ refeicoes : registra
```

| Tabela | Uma linha é |
|---|---|
| `treinos` | Um dia do ciclo semanal, por programa e fase, ou o aquecimento |
| `exercicios` | Um exercício, com séries, repetições, orientação e vídeo |
| `programacao` | Um dia do programa de uma pessoa |
| `sessoes` | Um treino feito, com data, dificuldade e dor de 0 a 10 |
| `sessao_exercicios` | As séries, as repetições de cada série e a carga de um exercício em uma sessão |
| `alimentos` | Um alimento, com proteína e energia por 100 g e uma medida caseira |
| `receitas`, `receita_ingredientes` | Uma ideia de refeição e cada ingrediente dela |
| `refeicoes` | Uma refeição registrada por uma pessoa |
| `pesagens`, `metas_alimentares` | O peso em um dia e a meta de proteína de uma pessoa |

### Camada analítica

| Modelo | Grão |
|---|---|
| `fct_treinos` | Um dia programado por pessoa, feito ou não |
| `fct_series` | Um exercício por sessão realizada |
| `fct_repeticoes` | Uma série feita, com repetições e carga |
| `dim_treino`, `dim_exercicio`, `dim_calendario` | Um treino, um exercício, um dia |
| `agg_semana` | Uma semana do programa por pessoa |
| `agg_musculo_semana` | Um grupo muscular por semana e por pessoa |
| `fct_refeicoes` | Uma refeição registrada |
| `agg_proteina_dia` | Um dia com refeição registrada, por pessoa |

| Indicador | Cálculo |
|---|---|
| Adesão | treinos feitos ÷ treinos previstos |
| Atraso médio | média de data do treino − data prevista, em dias |
| Séries por músculo | séries feitas na semana por grupo muscular; a meta é 10, seguindo a [diretriz de 2026 do ACSM](https://acsm.org/resistance-training-guidelines-update-2026/) |
| Dor média | média das sessões com dor informada; em branco não conta como zero |
| Meta de proteína | proteína do dia ÷ (peso × gramas por quilo), na faixa de 1,4 a 2,0 g da [ISSN](https://jissn.biomedcentral.com/articles/10.1186/s12970-017-0177-8) |

## Segurança e qualidade

- **RLS em todas as tabelas:** cada pessoa só acessa os próprios registros, e quem não fez login não lê nada.
- **Teste de isolamento:** uma segunda pessoa tenta ler, apagar e gravar dados da primeira, e o banco precisa impedir.
- **Testes no dbt:** unicidade, nulos, relacionamentos, valores aceitos e conciliação de sessões e repetições com a origem.
- **Integração contínua:** cada push recria o banco do zero, com dados fictícios, e roda tudo.

## Como rodar

Precisa de PostgreSQL 17 no PATH, Python 3.12 e bash (no Windows, Git Bash).

```bash
git clone https://github.com/naldorss/ficha-treino.git
cd ficha-treino
python -m venv .venv
.venv/Scripts/python -m pip install -r requirements.txt   # Linux/Mac: .venv/bin/python
bash testes/rodar.sh
```

O script cria um PostgreSQL temporário, aplica as migrações, testa e apaga tudo. Não toca no Supabase.

| Para | Comando |
|---|---|
| Verificar o estilo do SQL | `.venv/Scripts/sqlfluff lint dbt/models` |
| Abrir o aplicativo no computador | `.venv/Scripts/python -m http.server 8932 --directory app` |
| Atualizar a camada analítica no Supabase | `.venv/Scripts/dotenv run -- .venv/Scripts/dbt build --project-dir dbt --profiles-dir dbt` |

O último comando usa as credenciais do `.env`; copie de `.env.example`.

## Estrutura

```text
supabase/migrations   estrutura e segurança do banco
app                   aplicativo web, sem etapa de build
supabase/seed*.sql    catálogo de treinos, exercícios, alimentos e receitas
dbt/models            staging e marts
dbt/tests             testes de conciliação e duplicidade
testes                teste completo em banco temporário
consultas             consultas de estudo
docs/decisoes.md      por que cada escolha foi feita
.github/workflows     testes, publicação do aplicativo e dbt agendado
```

## Situação

- [x] Modelo do banco, segurança e catálogo
- [x] Camada dbt com testes
- [x] Integração contínua
- [x] Banco criado no Supabase
- [x] Camada analítica publicada no Supabase
- [x] Aplicativo ligado ao banco
- [x] Aplicativo publicado no GitHub Pages
- [x] dbt agendado todos os dias no GitHub Actions
- [ ] Ingestão em Python e monitoramento
- [ ] Painel no Power BI

## Documentação

- [Decisões de arquitetura](docs/decisoes.md)
- [Roadmap de engenharia de dados](docs/roadmap.md)
- [Trilha de aprendizado](TRILHA.md)
- Dicionário de dados: `dbt docs generate` e `dbt docs serve`

## Alimentação

A composição dos alimentos vem da TACO, 4ª edição (NEPA/UNICAMP, 2011), que permite a reprodução com citação da fonte. O leite líquido não tem valor na tabela e usa uma referência de rótulo. As receitas seguem o [Guia Alimentar para a População Brasileira](https://bvsms.saude.gov.br/bvs/publicacoes/guia_alimentar_populacao_brasileira_2ed.pdf). As medidas caseiras e os pratos de restaurante são aproximados. São ideias gerais e não substituem um nutricionista.

## Imagens

As imagens em `app/img` foram geradas com IA (Gemini) e conferidas uma a uma quanto ao movimento e ao músculo em destaque. Onde ainda não há imagem, o cartão mostra só o vídeo.

## Privacidade

O repositório não contém histórico pessoal nem senhas: eles ficam em `privado/` e no `.env`, ambos fora do Git. As orientações dos exercícios são uma adaptação pessoal e não substituem avaliação profissional.
