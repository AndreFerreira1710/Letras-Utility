---
name: ibo-standardization
description: Diretrizes e padronização para criação de telas e configuração de componentes IBO (IB Objects) no projeto Letras Utility.
---

# Guia de Padronização IBO (IB Objects) - Letras Utility

Este documento define os padrões obrigatórios para criação de novas telas, formulários e manipulação de dados utilizando a suíte de componentes **IB Objects (IBO)** no projeto **Letras Utility** (Delphi 7 + Firebird 2.5).

---

## 1. Conexão Mestre Centralizada (`cnMestre`)

- Toda e qualquer tela ou módulo que necessite de acesso ao banco de dados Firebird **deve utilizar a conexão centralizada** localizada no DataModule `udmDados`:
  - **Componente de Conexão:** `dmDados.cnMestre` (`TIB_Connection`)
  - **Componente de Transação:** `dmDados.IB_Transaction1` (`TIB_Transaction`)
- **Regra:** Nunca instancie novos componentes `TIB_Connection` soltos nas telas para o banco principal. Todas as queries devem apontar:
  ```pascal
  // No DFM da tela ou do DataModule:
  IB_Connection = dmDados.cnMestre
  IB_Transaction = dmDados.IB_Transaction1
  
  // Ou se criado dinamicamente em código:
  Query := TIB_Query.Create(Self);
  Query.IB_Connection := dmDados.cnMestre;
  Query.IB_Transaction := dmDados.IB_Transaction1;
  ```

---

## 2. Configuração Declarativa nos Componentes IBO (No DFM / Object Inspector)

O **IB Objects** possui recursos nativos avançados para gerenciar metadados de colunas, visibilidade, largura, máscaras e integridade transacional diretamente nas propriedades da `TIB_Query`.

**REGRA DE OURO:** Não polua o evento `FormShow` ou `FormCreate` com dezenas de linhas adicionando strings em listas como `FieldsVisible.Add(...)`, `FieldsDisplayLabel.Add(...)` ou `FieldsDisplayWidth.Add(...)`. Defina tudo diretamente no componente no DFM!

### Principais Propriedades a Configurar na `TIB_Query`:

| Propriedade IBO | Descrição | Exemplo de Sintaxe no DFM |
| :--- | :--- | :--- |
| **`FieldsDisplayLabel`** | Título amigável das colunas na grid | `TITULO=Título da Matéria`<br>`ORDEM=Ordem`<br>`PREGADOR=Pregador / Obreiro` |
| **`FieldsDisplayWidth`** | Largura da coluna em caracteres (não pixels) | `ORDEM=6`<br>`TITULO=30`<br>`CAMINHO_ARQUIVO=40` |
| **`FieldsVisible`** | Exibir (`TRUE`) ou Ocultar (`FALSE`) campos na grid | `ID_MATERIA=FALSE`<br>`DATA_CADASTRO=FALSE`<br>`TITULO=TRUE` |
| **`FieldsAlignment`** | Alinhamento do conteúdo nas células | `ORDEM=CENTER`<br>`VALOR=RIGHT` |
| **`FieldsDisplayFormat`**| Formatação de números e datas | `DATA_CADASTRO=DD/MM/YYYY HH:NN`<br>`VALOR=#,##0.00` |
| **`KeyLinks`** | Chave primária que identifica unicamente a linha | `MATERIAS.ID_MATERIA`<br>`HINOS.ID_HINO` |
| **`KeyRelation`** | Tabela base de gravação para geração automática de DML | `MATERIAS`<br>`HINOS` |
| **`GeneratorLinks`** | Auto-incremento via Generator/Sequence do Firebird | `MATERIAS.ID_MATERIA=GEN_MATERIAS_ID` |
| **`RequestLive`** | Habilita edição, inserção e deleção direta | `True` para cadastros / `False` para relatórios e consultas |

---

## 3. Modelo de DFM Canônico para `TIB_Query`

Ao criar ou registrar uma query em um formulário ou no `udmDados`, siga este formato canônico no DFM:

```dfm
object qrExemplo: TIB_Query
  IB_Connection = dmDados.cnMestre
  IB_Transaction = dmDados.IB_Transaction1
  SQL.Strings = (
    'SELECT ID_EXEMPLO, TITULO, DESCRICAO, ORDEM, ATIVO, DATA_CADASTRO'
    'FROM EXEMPLO'
    'ORDER BY ORDEM, ID_EXEMPLO')
  KeyLinks.Strings = (
    'EXEMPLO.ID_EXEMPLO')
  GeneratorLinks.Strings = (
    'EXEMPLO.ID_EXEMPLO=GEN_EXEMPLO_ID')
  KeyRelation = 'EXEMPLO'
  RequestLive = True
  FieldsDisplayLabel.Strings = (
    'TITULO=Título do Registro'
    'DESCRICAO=Descrição Detalhada'
    'ORDEM=Ordem'
    'ATIVO=Ativo')
  FieldsDisplayWidth.Strings = (
    'ORDEM=6'
    'TITULO=30'
    'DESCRICAO=45'
    'ATIVO=8')
  FieldsVisible.Strings = (
    'ID_EXEMPLO=FALSE'
    'DATA_CADASTRO=FALSE'
    'ORDEM=TRUE'
    'TITULO=TRUE'
    'DESCRICAO=TRUE'
    'ATIVO=TRUE')
  Left = 40
  Top = 30
end

object dsExemplo: TIB_DataSource
  Dataset = qrExemplo
  Left = 120
  Top = 30
end
```

---

## 4. Padrão para Construção de Formulários e Telas

1. **Abertura em Abas (Navegador):**
   - Todos os módulos operacionais (`Hinos`, `Matérias`, `Destaques`, `Configurações`) são abertos como abas através da unit `uAbas.pas`.
   - Chamada padrão:
     ```pascal
     uAbas.GerenciadorAbas.AbrirAba(TFormExemplo, 'Título da Aba');
     ```
   - O formulário é automaticamente encaixado com `BorderStyle := bsNone` e `Align := alClient` preenchendo 100% da área útil em tela cheia.

2. **Exceção para Telas Modais (Diálogos):**
   - Telas de cadastro rápido e diálogos de preenchimento (exemplo: `uFormCadDestaque`) **NÃO** devem ser abertas em abas nem em tela cheia.
   - Devem usar:
     - `BorderStyle = bsDialog` ou `bsSingle`
     - `Position = poScreenCenter`
     - Abertura via `.ShowModal`

3. **Operações de CRUD com IBO:**
   - Para inserir: `qrExemplo.Insert;` (o ID é preenchido automaticamente pelo `GeneratorLinks`).
   - Para editar: `qrExemplo.Edit;`.
   - Para salvar: `qrExemplo.Post; IB_Transaction1.CommitRetaining;`.
   - Para deletar: `qrExemplo.Delete; IB_Transaction1.CommitRetaining;`.
