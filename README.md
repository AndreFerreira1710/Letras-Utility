# Letras Utility - Painel de Controle de Culto

Sistema integrado para operao de multimdia, letras, projeo e anotaes de cultos evanglicos, desenvolvido em **Delphi 7** com banco de dados **Firebird 2.5** e componentes nativos **IB Objects (IBO)**.

Inspirado no visual, layout e identidade da [Igreja Evanglica Tabernculo Cristo - Somente Crer](https://www.somentecrer.org.br/estudio/admin.php) (Uberlndia/MG).

---

## 🎯 Problemas Resolvidos
Antes deste aplicativo, o operador de letras precisava manter diversos aplicativos abertos simultaneamente durante o culto (dtSearch para buscar trechos de letras, Windows Explorer para procurar hinos por nmero, Bloco de Notas para anotar destaques, reprodutores e VMix para separar imagens e vdeos), o que sobrecarregava a memria e o processador da mquina.

Com o **Letras Utility**:
- **Elimina o dtSearch:** todos os 1.688 hinos em PowerPoint (`.pptx`) tiveram seus textos de slides e metadados de criador indexados diretamente no Firebird 2.5. A busca por trecho de letra, nmero ou ttulo  instantnea (menos de 10ms).
- **Abertura Direta no PowerPoint:** duplo clique em qualquer hino da lista abre imediatamente o slide no PowerPoint.
- **Substitui o Bloco de Notas:** tela dedicada de destaques com campos especficos (Ttulo, Pregador/Obreiro e Memo de Destaques), gravando no banco e gerando automaticamente arquivos formatados na pasta `DESTAQUES`.
- **Exibio de Imagens e Vdeos no Telo:** detecta automaticamente os monitores do Windows (`Screen.Monitors`), permitindo escolher o monitor do telo para projetar imagens e vdeos em tela cheia com 1 clique (e fechar com `ESC`).

---

## 🔑 Usurios e Senhas Padres
- **Usurio:** `estudio` | **Senha:** `somentecrer2010` (Operador Geral - Administrador)
- **Usurio:** `admin` | **Senha:** `admin` (Administrador)

---

## 📂 Estrutura de Arquivos do Projeto
```
d:\Projects\Letras Utility\
├── LetrasUtility.exe          # Executvel compilado em Delphi 7 (1.7 MB, ultra leve)
├── LetrasUtility.dpr          # Projeto principal Delphi 7
├── LetrasConfig.ini           # Configuraes de conexo, pastas e telas
├── logo.png / logo.ico / bmp  # Logotipo oficial do Somente Crer
├── index_hinos.py             # Script de indexao automtica e leitura OpenXML (.pptx)
│
├── DATA\
│   └── LETRAS.FDB             # Banco de Dados Firebird 2.5 (ODS 11.2, UTF-8)
│
├── DESTAQUES\                 # Pasta onde os arquivos .txt dos cultos so salvos
│
├── 02 - Hinos Luma Uberlndia # Pasta raiz dos arquivos PowerPoint de hinos
│   ├── 01 - Hinrio guia
│   ├── 03 - Hinrio de Uberlndia
│   ├── 04 - Harpa Crist
│   └── 05 - Hinrio Goinia
│
├── udmDados.pas / .dfm        # Data Module (TIB_Connection, TIB_Transaction, Queries)
├── uFormLogin.pas / .dfm      # Tela de Login com validao no Firebird
├── uFormPrincipal.pas / .dfm  # Painel principal com botes de mdulos e dedicatrias
├── uFormHinos.pas / .dfm      # Mdulo de Hinos (Pesquisa por nmero, ttulo, letra e autor)
├── uFormMaterias.pas / .dfm   # Mdulo de Matrias (Imagens e vdeos com seletor de monitor)
├── uFormExibicao.pas / .dfm   # Janela de projeo em tela cheia sem bordas para o telo
├── uFormDestaques.pas / .dfm  # Grid de destaques e exportao TXT
├── uFormCadDestaque.pas / .dfm# Edio de anotaes com TIB_Edit e TIB_Memo
└── uFormConfiguracoes.pas / .dfm # Abas de Operadores e Caminhos de Pastas
```

---

## ⛪ Mdulos do Sistema

### 1. Tela Principal e Dedicatórias
- **Banner de Palavra do Dia & Dedicatória:** exibe versículos bíblicos na versão **Almeida Revista e Corrigida (ARC)** e parágrafos oficiais autênticos dos sermões pregados por **William Marrion Branham**, integrados diretamente com a base do [Tabernáculo da Fé](https://busca.tabernaculodafe.org.br) (traduções oficiais da *Gravações "A Voz de Deus"* e *Tabernáculo da Fé - Goiânia/GO*).
- Mensagens consagradas integradas com referência precisa do parágrafo:
  - *A Fé Perfeita (1963)*
  - *A Estatura de um Varão Perfeito (1962)*
  - *O Sinal (1963)*
  - *A União Invisível da Noiva de Cristo (1965)*
  - *Cristo é o Mistério de Deus Revelado (1963)*
  - *A Palavra Falada é a Semente Original (1962)*
  - *Olhando para o Invisível (1958)*
  - *A Festa das Trombetas (1964)*
- Botão **"Próxima Mensagem ⟳"** para alternar a qualquer momento.
- Botão na aba de Configurações para sincronizar e atualizar novas mensagens online diretamente do Tabernáculo da Fé.

### 2. Letras de Hinos
- Grid com as colunas:
  - **Nmero:** as trs primeiras posies do nome dos arquivos (ex: `001`, `045`, `114`).
  - **Nome do Hino:** ttulo formatado.
  - **Autor:** extrado dos metadados dos arquivos PowerPoint.
  - **Hinrio / Pasta:** pasta de origem (Hinrio guia, Hinrio Uberlndia, Harpa Crist, etc.).
- Campo de pesquisa gil com filtros:
  - *Todos os Campos*
  - *Nmero do Hino*
  - *Ttulo do Hino*
  - *Trecho da Letra* (pesquisa no texto de todos os slides)
  - *Autor do Hino*
- Pr-visualizao instantnea da letra completa do hino selecionado.
- **Duplo clique ou Enter:** abre o arquivo `.pptx` diretamente no PowerPoint.
- Boto de reindexao para atualizar caso novos arquivos sejam colocados na pasta.

### 3. Matrias Separadas (Imagens e Vdeos)
- L as configuraes de monitores do Windows (`Screen.Monitors`).
- ComboBox permitindo ao operador escolher livremente qual monitor deseja usar para projetar (Monitor 1 Principal, Monitor 2 Tel'o/Secundrio, etc.).
- Grid para gerenciar as matrias (Imagens e Vdeos).
- Botes para adicionar imagens (`.jpg`, `.jpeg`, `.png`, `.bmp`) e vdeos (`.mp4`, `.wmv`, `.avi`, `.mpeg`).
- Boto **EXIBIR NO MONITOR** e tecla de atalho `ESC` para parar e fechar a exibio.
- Miniatura de pr-visualizao na tela do operador.

### 4. Destaques do Culto
- Grid contendo:
  - Ttulo dos destaques (ex: `Segunda-feira 02.11.2026`).
  - Descrio dos acontecimentos do culto.
  - Pregador ou obreiro que ministrou o culto.
  - Nome do arquivo TXT gerado.
- **Duplo clique:** abre a tela de cadastro e anotaes.
- Tela de anotaes construda com componentes nativos **IB Objects**:
  - `TIB_Edit` para Ttulo.
  - `TIB_Edit` para Pregador / Obreiro.
  - `TIB_Memo` para Destaques e Anotaes.
  - Botes de **Salvar e Gerar TXT** e **Cancelar**.
- Salva o arquivo `.txt` formatado automaticamente dentro da pasta `DESTAQUES`.

### 5. Configuraes
- **Aba Cadastro de Operadores:**
  - Grid com operadores cadastrados.
  - Campos com `TIB_Edit` (Nome, Usurio, Senha, Permisso e Ativo).
  - Botes Novo, Gravar, Cancelar e Excluir.
- **Aba Caminhos de Pastas e Telas:**
  - Definio da pasta de pesquisa dos hinos em PowerPoint.
  - Definio da pasta dos arquivos TXT de destaques.
  - Definio do monitor padro para projeo.
  - Caminho do banco Firebird.
  - Boto de sincronizao e indexao em lote.

---

## 🛠️ Tecnologias e Compilao
- **Linguagem:** Object Pascal (Delphi 7)
- **Banco de Dados:** Firebird 2.5 (tcp: 127.0.0.1:3050)
- **Acesso a Dados:** IB Objects 5.12.5 (IBO - `TIB_Connection`, `TIB_Transaction`, `TIB_Query`, `TIB_Edit`, `TIB_Memo`, `TIB_Grid`)
- **Compilador:** Borland DCC32 15.0

Para recompilar pelo terminal:
```powershell
& "C:\Program Files (x86)\Borland\Delphi7\Bin\dcc32.exe" -B -U"C:\Program Files (x86)\Borland\Delphi7\lib;C:\ibo5_12_5_3125_Source\lib\d7\Win32\Release" LetrasUtility.dpr
```
