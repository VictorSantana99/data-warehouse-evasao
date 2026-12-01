# Setup do ambiente: VS Code + DuckDB

Guia para montar do zero o ambiente de trabalho com DuckDB no VS Code: instalação, PATH, extensão de Excel, atalhos e organização do projeto.

> **Versões de referência:** DuckDB 2.0.1 (LTS) · Windows · VS Code
> **Última atualização:** dezembro de 2026

---

## Sumário

1. Estrutura do projeto
2. Instalar o DuckDB (CLI)
3. Adicionar o DuckDB ao PATH
4. Configurar o terminal do VS Code
5. Instalar a extensão `excel` do DuckDB
6. Extensões do VS Code
7. Tarefa para rodar o script inteiro (Ctrl+Shift+B)
8. Atalho para rodar trechos do script (Ctrl+Enter)
9. Fluxo de trabalho do dia a dia
10. Lendo planilhas Excel
11. Cuidados importantes
12. Solução de problemas
13. Referências

---

## 1. Estrutura do projeto

Banco, scripts e planilhas ficam todos na mesma pasta do projeto:

```
meu_projeto/
├── .vscode/
│   └── tasks.json          # tarefa para rodar scripts (seção 7)
├── dados/                  # planilhas originais (.xlsx) – não editar
├── sql/
│   ├── 01_importar.sql     # read_xlsx → tabelas brutas
│   ├── 02_tratar.sql       # limpeza, tipos, joins
│   └── 03_analises.sql
├── banco/
│   └── projeto.duckdb      # gerado pelos scripts (não versionar)
├── .gitignore
└── SETUP.md                # este documento
```

**Convenções:**

- Scripts numerados na ordem de execução. Rodando todos em sequência, o banco é recriado do zero.
- Nomes de arquivos **sem espaços e sem acentos** (ex.: `base_evasao_1026.xlsx`).
- Nos scripts, sempre **caminhos relativos** à raiz do projeto (ex.: `'dados/base_evasao_1026.xlsx'`).

> Nos exemplos deste guia, troque `banco/projeto.duckdb` pelo nome do seu banco.

---

## 2. Instalar o DuckDB (CLI)

1. Abra o menu Executar (**Win+R**) ou o Prompt de Comando e rode o script oficial de instalação (ainda em beta):

   ```
   powershell -NoExit -ExecutionPolicy Bypass -Command "irm https://install.duckdb.org/install.ps1 | iex"
   ```

2. Leia a mensagem final do script: ela mostra onde o `duckdb` foi instalado.

3. Abra um **terminal novo** e confira:

   ```
   duckdb --version
   ```

   Deve aparecer `v2.0.1` (ou mais recente).

**Requisito:** o DuckDB no Windows precisa do *Microsoft Visual C++ Redistributable*. Ele já vem na maioria dos computadores. Se aparecer erro de DLL faltando (ex.: `VCRUNTIME140.dll`), instale-o pelo site da Microsoft.

---

## 3. Adicionar o DuckDB ao PATH

Se `duckdb --version` der "comando não reconhecido" num terminal novo, o PATH não foi salvo:

1. Na janela do PowerShell que o script deixou aberta (onde o `duckdb` funciona), rode:

   ```
   where.exe duckdb
   ```

2. Copie a **pasta** do resultado (o caminho sem o `duckdb.exe` no final).
3. Iniciar → **"Editar as variáveis de ambiente para sua conta"** → selecione **Path** → **Editar** → **Novo** → cole a pasta → **OK**.
4. Feche todos os terminais e todas as janelas do VS Code e abra de novo.

---

## 4. Configurar o terminal do VS Code

- **Sempre abra a pasta do projeto** em *Arquivo → Abrir Pasta*. A tarefa, os atalhos e os caminhos relativos dependem disso.
- **Instalou o DuckDB com o VS Code aberto?** Feche **todas** as janelas do VS Code e abra de novo. No painel do terminal, apague os terminais antigos (ícone da lixeira) e abra um novo (Ctrl+`). O VS Code guarda o PATH do momento em que foi aberto e restaura terminais antigos.
- **Use PowerShell ou Command Prompt** como terminal. Git Bash e WSL podem não enxergar o DuckDB instalado no Windows. Para definir o padrão: Ctrl+Shift+P → **"Terminal: Select Default Profile"**.

---

## 5. Instalar a extensão `excel` do DuckDB

A leitura de `.xlsx` é feita pela extensão `excel`.

### Caso normal (rede liberada)

Dentro do DuckDB:

```sql
INSTALL excel;
LOAD excel;
```

A instalação é feita **uma vez por versão do DuckDB**. Os arquivos ficam em
`C:\Users\SEU_USUARIO\.duckdb\extensions\v2.0.1\windows_amd64\`.
**Ao atualizar o DuckDB, instale a extensão de novo.**

### Rede corporativa (erro `Failed to read connection`)

O firewall ou o proxy da empresa pode bloquear o download feito pelo DuckDB. Nesse caso:

1. **Baixe pelo navegador** (troque a versão se for diferente):

   ```
   https://extensions.duckdb.org/v2.0.1/windows_amd64/excel.duckdb_extension.gz
   ```

2. **Instale a partir do arquivo:**

   ```sql
   INSTALL 'C:/Users/SEU_USUARIO/Downloads/excel.duckdb_extension.gz';
   LOAD excel;
   ```

3. **Se o `INSTALL` não aceitar o `.gz`**, descompacte no PowerShell e instale o arquivo sem `.gz`:

   ```powershell
   $in  = "$env:USERPROFILE\Downloads\excel.duckdb_extension.gz"
   $out = "$env:USERPROFILE\Downloads\excel.duckdb_extension"
   $i = [IO.File]::OpenRead($in); $o = [IO.File]::Create($out)
   $g = New-Object IO.Compression.GZipStream($i, [IO.Compression.CompressionMode]::Decompress)
   $g.CopyTo($o); $g.Close(); $o.Close(); $i.Close()
   ```

   ```sql
   INSTALL 'C:/Users/SEU_USUARIO/Downloads/excel.duckdb_extension';
   LOAD excel;
   ```

4. **Se nem o navegador conseguir baixar:**
   - conecte em outra rede uma única vez (ex.: roteador do celular) e rode `INSTALL excel;`; ou
   - peça à TI para liberar `extensions.duckdb.org`; ou
   - enquanto isso, salve a planilha como CSV no Excel e use `read_csv(...)`, que já vem embutido no DuckDB.

---

## 6. Extensões do VS Code

Não é preciso nenhuma extensão para rodar SQL: o fluxo usa o próprio DuckDB no terminal, com uma tarefa e um atalho (seções 7 e 8).

| Extensão | Situação | Para quê |
|---|---|---|
| **Excel Viewer** (MESCIUS) | Recomendada | Visualizar `.xlsx` e `.csv` dentro do VS Code (somente leitura, com ordenação e filtro). Útil para conferir abas, cabeçalho e linhas vazias antes de importar. |
| DuckDB Driver for SQLTools (Evidence) | **Evitar** | Usa o DuckDB 1.0: não carrega a extensão `excel` e não abre bancos criados no DuckDB 2.0. |

---

## 7. Tarefa para rodar o script inteiro (Ctrl+Shift+B)

Crie o arquivo `.vscode/tasks.json` na raiz do projeto:

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "DuckDB: rodar script aberto",
      "type": "process",
      "command": "duckdb",
      "args": ["banco/projeto.duckdb", "-f", "${relativeFile}"],
      "options": { "cwd": "${workspaceFolder}" },
      "group": { "kind": "build", "isDefault": true },
      "problemMatcher": []
    }
  ]
}
```

**Uso:** com um `.sql` aberto, aperte **Ctrl+Shift+B**. O script inteiro roda no banco do projeto, a partir da raiz, e o processo fecha ao terminar.

> Se o `duckdb` não estiver no PATH, use o caminho completo em `command`, com barras duplas:
> `"command": "C:\\caminho\\para\\duckdb.exe"`

---

## 8. Atalho para rodar trechos do script (Ctrl+Enter)

O VS Code **não vem** com atalho para executar SQL. O comando **"Terminal: Run Selected Text In Active Terminal"** envia o trecho selecionado para o terminal aberto (onde o DuckDB estará rodando), mas não tem atalho de fábrica.

### Opção A: pela interface

1. **Ctrl+K** e depois **Ctrl+S** (atalhos de teclado).
2. Busque **run selected text**.
3. Dois cliques em *Terminal: Run Selected Text In Active Terminal* → aperte **Ctrl+Enter** → Enter.
4. Clique com o botão direito no atalho → **Change When Expression** → cole:

   ```
   editorTextFocus && editorLangId == 'sql'
   ```

### Opção B: pelo JSON

Ctrl+Shift+P → **"Preferences: Open Keyboard Shortcuts (JSON)"** e adicione:

```json
[
  {
    "key": "ctrl+enter",
    "command": "workbench.action.terminal.runSelectedText",
    "when": "editorTextFocus && editorLangId == 'sql'"
  }
]
```

O atalho é configuração do **usuário**, não do projeto: vale para todos os projetos. Com o `when`, o Ctrl+Enter só muda nos arquivos `.sql`.

---

## 9. Fluxo de trabalho do dia a dia

1. Abra a **pasta do projeto** no VS Code.
2. Abra o terminal (**Ctrl+`**) e inicie o DuckDB **a partir da raiz**:

   ```
   duckdb banco/projeto.duckdb
   ```

3. No arquivo `.sql`, selecione um trecho e aperte **Ctrl+Enter**. Sem seleção, vai só a linha atual.
4. Para rodar um script inteiro: saia da sessão (`.exit`) e use **Ctrl+Shift+B**.

**Regras da sessão interativa:**

- Todo comando termina com `;`. Sem ele, o DuckDB fica esperando o resto.
- A sessão mantém o estado (tabelas temporárias, `SET`, `LOAD`) até você sair com `.exit`.
- Para facilitar a seleção, separe o script em blocos com comentários:

```sql
-- ===== 1. Importar =====
-- ===== 2. Conferir =====
-- ===== 3. Tratar =====
```

---

## 10. Lendo planilhas Excel

### Leitura simples

```sql
SELECT * FROM 'dados/base_evasao_1026.xlsx';
```

### Leitura com opções

```sql
SELECT *
FROM read_xlsx(
    'dados/base_evasao_1026.xlsx',
    sheet            = 'Plan1',     -- nome da aba (padrão: primeira)
    header           = true,        -- primeira linha = nomes das colunas
    range            = 'A1:F500',   -- intervalo de células (opcional)
    all_varchar      = false,       -- true = lê tudo como texto
    ignore_errors    = true,        -- células que não convertem viram NULL
    empty_as_varchar = true         -- células vazias inferidas como texto
);
```

### Conferir colunas e dados

```sql
-- nomes e tipos das colunas
DESCRIBE SELECT * FROM 'dados/base_evasao_1026.xlsx';

-- resumo por coluna: mínimo, máximo, nulos, valores distintos...
SUMMARIZE SELECT * FROM 'dados/base_evasao_1026.xlsx';
```

Se a lista for longa e aparecer cortada com "…", rode `.maxrows 1000` antes.

### Modelo de `sql/01_importar.sql`

```sql
-- 01_importar.sql
-- Lê as planilhas de dados/ e cria as tabelas brutas no banco.

LOAD excel;

CREATE OR REPLACE TABLE evasao_bruto AS
SELECT *
FROM read_xlsx('dados/base_evasao_1026.xlsx', header = true);

-- conferência
DESCRIBE evasao_bruto;
SELECT COUNT(*) AS linhas FROM evasao_bruto;
```

### Observações

- Arquivos **`.xls` não são suportados**. Salve como `.xlsx`.
- Os tipos das colunas são inferidos pela **primeira linha de dados**. Se ela tiver células vazias, use `empty_as_varchar = true`, ou `all_varchar = true` e faça `CAST` depois.
- Sem `range`, a leitura para na primeira linha vazia. Se a planilha tem linhas em branco no meio, informe o `range`.
- Colunas com nomes A, B, C… indicam que o cabeçalho não foi reconhecido: use `header = true` e, se o cabeçalho não estiver na linha 1, ajuste o `range`.

---

## 11. Cuidados importantes

### Caminhos relativos

Caminhos relativos são contados a partir da **pasta onde o DuckDB foi aberto**, e **não** da pasta onde o `.sql` está salvo. Abrindo o DuckDB na raiz do projeto, use `'dados/arquivo.xlsx'`, **sem `../`**.

Para conferir o que o DuckDB enxerga:

```sql
SELECT * FROM glob('dados/*');
```

### Bloqueio do banco

Só **um processo por vez** consegue abrir o `.duckdb` para escrita. Enquanto houver uma sessão aberta no terminal, a DuckDB UI ou uma conexão no DBeaver, os outros não conseguem abrir o banco. Saia com `.exit` (ou desconecte) antes de usar outra ferramenta.

### Compatibilidade de versões

Bancos gravados pelo DuckDB 2.0 **não abrem em versões anteriores**. Qualquer outra ferramenta que abra o banco (DBeaver, extensões, colegas) precisa estar no DuckDB 2.0 ou superior. No DBeaver, atualize o driver do DuckDB.

### Git

O banco é recriado pelos scripts, então não precisa ser versionado. No `.gitignore`:

```
banco/*.duckdb
banco/*.duckdb.wal
```

Se as planilhas tiverem dados sensíveis ou forem muito grandes, avalie incluir `dados/` também.

### DuckDB UI (opcional)

Interface web local, em formato de notebook, para explorar os dados:

```
duckdb -ui banco/projeto.duckdb
```

Ela depende da extensão `ui` (em rede bloqueada, mesmo processo manual da seção 5) e carrega a interface de `ui.duckdb.org`, então pode não funcionar em rede restrita. Enquanto estiver aberta, ela também bloqueia o banco.

---

## 12. Solução de problemas

| Sintoma | Causa provável | Solução |
|---|---|---|
| `duckdb` não é reconhecido no terminal do VS Code, mas funciona fora | VS Code aberto antes da instalação | Fechar todas as janelas do VS Code, reabrir e apagar terminais antigos (seção 4) |
| `duckdb` não é reconhecido em nenhum terminal novo | PATH não foi salvo | Adicionar a pasta ao PATH (seção 3) |
| Terminal do VS Code usa Git Bash / WSL | Perfil de terminal errado | "Terminal: Select Default Profile" → PowerShell |
| Erro de DLL faltando (`VCRUNTIME140.dll`) | Falta o Visual C++ Redistributable | Instalar pelo site da Microsoft |
| `Failed to download extension ... Failed to read connection` | Rede bloqueando o download | Instalação manual da extensão (seção 5) |
| `Extension "excel" ... not found` ao rodar `LOAD excel` | Extensão não instalada nesta versão | `INSTALL excel;` (ou manual) |
| Arquivo não encontrado com caminho relativo | DuckDB aberto em outra pasta ou uso de `../` | Abrir o DuckDB na raiz e usar `'dados/...'`; conferir com `glob('dados/*')` |
| Arquivo aparece no `glob`, mas a consulta falha | Espaços ou acentos no nome | Renomear o arquivo sem espaços e acentos |
| `Could not set lock on file` | Banco aberto em outro processo | `.exit` na sessão, fechar a UI ou desconectar o DBeaver |
| Ctrl+Enter não faz nada ou o DuckDB fica esperando | Sessão não aberta no terminal, ou falta `;` | Abrir `duckdb banco/projeto.duckdb` e terminar os comandos com `;` |
| Colunas chamadas A, B, C… | Cabeçalho não reconhecido | `header = true` e/ou `range` |
| Erros de conversão de tipo | Primeira linha de dados não representativa | `ignore_errors`, `empty_as_varchar` ou `all_varchar` |
| Outra ferramenta não abre o banco | Ferramenta com DuckDB anterior ao 2.0 | Atualizar a ferramenta ou o driver para 2.0+ |

---

## 13. Referências

- Instalação do DuckDB: https://duckdb.org/docs/2.0/installation
- Script de instalação: https://duckdb.org/docs/2.0/operations_manual/installing_duckdb/install_script
- Extensão Excel: https://duckdb.org/docs/2.0/core_extensions/excel
- Problemas com extensões: https://duckdb.org/docs/2.0/extensions/troubleshooting.html
- Comandos do CLI (`.exit`, `.maxrows` etc.): https://duckdb.org/docs/2.0/clients/cli/dot_commands
- DuckDB UI: https://duckdb.org/docs/2.0/core_extensions/ui.html