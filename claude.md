# CLAUDE.md — Projeto Evasão (DuckDB + VS Code)

Contexto para o Claude ao responder perguntas sobre este projeto.

## Como responder

- Em português (pt-BR), de forma direta, com SQL pronto para colar.
- Usar a sintaxe do **DuckDB 2.0**. Exemplo: lambdas no formato `lambda x: ...`, porque a sintaxe com seta (`x -> ...`) vem desativada por padrão.
- Eu venho do **R (tidyverse/stringr)**. Quando ajudar, mostre o equivalente em R. Exemplos: `gsub` → `regexp_replace(..., 'g')`; `mutate(across())` → `SELECT * REPLACE (...)`.
- Alterações nos dados devem ir para o script correspondente em `sql/`, porque o banco é recriado pelos scripts. Não sugerir alterações feitas só no terminal.
- Antes de `UPDATE`/`DELETE`, sugerir conferência com `SELECT` ou uso de transação (`BEGIN TRANSACTION` / `COMMIT` / `ROLLBACK`).
- Para versões, comandos de instalação e funções novas, conferir a documentação atual do DuckDB.

## Objetivo do projeto

Análise de evasão a partir de planilhas Excel: importação para um banco DuckDB, tratamento com scripts SQL e análises com consultas.

## Ambiente

- Windows, VS Code, terminal PowerShell.
- DuckDB CLI **2.0.1 (LTS)**, instalado pelo script oficial e adicionado ao PATH.
- **Rede corporativa:** o DuckDB não consegue baixar extensões (`Failed to read connection`). Elas são baixadas pelo navegador e instaladas a partir do arquivo, com `INSTALL 'C:/.../excel.duckdb_extension.gz'`. Ao atualizar o DuckDB, é preciso reinstalar.
- Extensão `excel` do DuckDB instalada (leitura de `.xlsx` com `read_xlsx`).
- Nenhuma extensão de DuckDB no VS Code. Extensão auxiliar: Excel Viewer (só visualização).
- Detalhes do setup: ver `SETUP.md`.

## Estrutura

```
projeto/
├── .vscode/tasks.json   # Ctrl+Shift+B roda o script aberto no banco
├── dados/               # planilhas originais (não editar)
├── sql/
│   ├── 00_macros.sql    # macros (ex.: limpa_texto)
│   ├── 01_importar.sql  # read_xlsx → tabelas
│   ├── 02_tratar.sql    # limpeza e padronização (UPDATEs ficam aqui)
│   └── 03_analises.sql
├── banco/               # arquivo .duckdb (gerado pelos scripts, fora do Git)
├── SETUP.md
└── CLAUDE.md
```

## Como eu trabalho

- Abro a pasta do projeto no VS Code e, no terminal, a partir da raiz: `duckdb banco/evasao3T.duckdb`.
- Seleciono trechos do `.sql` e rodo com **Ctrl+Enter** (atalho para "Terminal: Run Selected Text In Active Terminal", válido só em arquivos `.sql`).
- Para rodar o script inteiro: `.exit` na sessão e **Ctrl+Shift+B** (executa `duckdb banco/<banco>.duckdb -f <arquivo>`).

## Convenções

- Caminhos **relativos à raiz do projeto** (onde o DuckDB é aberto), nunca à pasta do `.sql`. Sem `../`.
- Nomes de arquivos sem espaços nem acentos.
- Scripts numerados e reexecutáveis (`CREATE OR REPLACE`).
- Textos padronizados com a macro `limpa_texto`: sem acentos, primeira letra de cada palavra maiúscula, sem espaços extras. Por isso os valores ficam como `Graduacao`, `Ensino Medio`, `Pos-graduacao`.
- `LIKE` diferencia maiúsculas de minúsculas. Para ignorar, usar `ILIKE`.

## Banco e tabelas

- Arquivo do banco: `banco/evasao3T.duckdb` <!-- confirmar -->
- Tabela principal: `evasao_nov`
- Planilha de origem: `dados/19. Base de Evasão_1026.xlsx` <!-- atualizar se renomear -->

Colunas da tabela principal (colar aqui o resultado de `DESCRIBE evasao_nov;`):

```
<!-- preencher -->
```

## Regras de tratamento

### Escolaridade (coluna `ESCOLARIDADE`)

Os 12 valores originais são agrupados em 4 categorias, com `UPDATE` + `CASE` em `02_tratar.sql`:

| Começa com | Valor final |
|---|---|
| `Ensino Fundamental` | `Ensino Fundamental Incompleto/Cursando/Completo` |
| `Ensino Medio` | `Ensino Medio Incompleto/Cursando/Completo` |
| `Graduacao` | `Graduacao Incompleta/Cursando/Completa` |
| `Pos-graduacao` | `Pos-Graduacao Incompleta/Cursando/Completa` |

Valores fora desses padrões são mantidos como estão (`ELSE ESCOLARIDADE`).

## Macros

```sql
-- Equivale a stri_trans_general("Latin-ASCII") + str_squish() + str_to_title() no R
CREATE OR REPLACE MACRO limpa_texto(s) AS (
    array_to_string(
        list_transform(
            string_split(
                trim(regexp_replace(strip_accents(s), '[\s\x{00A0}]+', ' ', 'g')),
                ' '
            ),
            lambda w: upper(substr(w, 1, 1)) || lower(substr(w, 2))
        ),
        ' '
    )
);
```

Limitação: só capitaliza depois de espaço (`maria-clara` → `Maria-clara`; `pos-graduacao` → `Pos-graduacao`).

## Problemas conhecidos

- **Banco bloqueado** (`Could not set lock on file`): há outra sessão aberta (terminal, DuckDB UI ou DBeaver). Só um processo escreve por vez.
- **Arquivo não encontrado:** DuckDB aberto fora da raiz ou caminho com `../`. Conferir com `SELECT * FROM glob('dados/*');`.
- **Leitura do Excel:** os tipos são inferidos pela primeira linha de dados. Usar `header`, `range`, `all_varchar`, `ignore_errors` ou `empty_as_varchar` quando necessário. Arquivos `.xls` não são suportados.
- **Compatibilidade:** bancos do DuckDB 2.0 não abrem em versões anteriores (o DBeaver precisa do driver 2.0 ou superior).