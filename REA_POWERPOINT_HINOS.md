# REA — Relatório de Engenharia e Arquitetura
## Substituição Nativa do PowerPoint para Exibição de Hinos dentro do Letras Utility

- **Projeto:** `Letras Utility` (`LetrasUtility.dpr` — Versão atual `1.1.2` / `ULTIMA_RELEASE_CODIGO = 13`)
- **Stack:** Delphi 7 (Win32) + Firebird 2.5 + IBO 5.12.5 + Design System SaaS (`uWeb*`) + Motor Visual GDI+ (`gdiplus.dll`) + `TFormExibicao` / `uTransicao`
- **Escopo:** Eliminar a dependência do Microsoft PowerPoint (`POWERPNT.EXE` / `ShellExecute`) na projeção de hinos, reproduzindo fielmente os `.pptx` existentes da igreja **dentro do sistema** com suporte a Preview/Program, transições, múltiplos estilos visuais de telão e layouts operacionais para escolha.
- **Arquivos Complementares:** Protótipo visual interativo de escolha de layouts em [`layout_exibicao_hinos_ppt.html`](layout_exibicao_hinos_ppt.html).

---

## 1. Sumário Executivo & Diagnóstico do Fluxo Atual

### 1.1 Inventário do Acervo Auditado
Na pasta configurada em `LetrasConfig.ini` (`[PATHS] Hinos=D:\Projects\Letras Utility\02 - Hinos Luma Uberlândia`), foram auditados:
- **1.693 arquivos `.pptx`** distribuídos pelas coleções `01 - Hinário Águia` (+ edição corrigida), `02 - Corinhos Hinário Águia` (+ edição corrigida), `03 - Hinário de Uberlândia` (`Corinhos`, `Corinhos Crianças`, `Corinhos Goiânia`, `Hinos`, `Sequências`), `04 - Harpa Cristã`, `05 - Hinário Goiânia` e `CORREÇÃO DO HINÁRIO DA AGUIA CORRIGIDA`.
- Arquivos auxiliares existentes no acervo: `4` `.rar`, `3` `.mpeg`, `2` `.ini`.
- Ativos de referência na raiz do projeto: [`background_hino.png`](background_hino.png) (`1920×1080`, `32bpp ARGB`, `433.551 bytes`), [`template_hino.pptx`](template_hino.pptx) e [`gerar_hino.ps1`](gerar_hino.ps1).

### 1.2 Gargalos de Delegar ao PowerPoint Externo
Hoje, tanto [`TFormHinos.AbrirHinoAtual`](uFormHinos.pas) (acionado por clique duplo em `grdHinos`, tecla `[Enter]` ou botão `btnAbrirPPT`) quanto [`TFormGeradorHino.btnGerarPPTClick`](uFormGeradorHino.pas) chamam `dmDados.AbrirArquivoPowerPoint(CaminhoArquivo)` em [`udmDados.pas`](udmDados.pas), que executa `ShellExecute(..., 'open', ...)`. Isso gera cinco falhas operacionais:

1. **Dependência externa obrigatória:** exige `POWERPNT.EXE` licenciado e instalado na máquina de projeção.
2. **Perda de foco e troca abrupta de janelas (Alt+Tab):** ao abrir o `.pptx`, o Windows entrega o teclado ao PowerPoint; alternar entre hino, Bíblia (`TFormBibliaMens`), mensagens ou destaques causa flashes da área de trabalho no telão.
3. **Ausência de Preview vs Program:** o operador não enxerga em miniaturas reais `16:9` qual slide está selecionado no Preview e qual está no ar no telão antes de enviar ao público.
4. **Incompatibilidade com o pipeline broadcast:** slides exibidos pelo `POWERPNT.EXE` externo não alimentam diretamente o pipeline interno de overlays GC (`uTransicao.TOverlayCanalVMix` / Canal 3 `gtkHinoLetra`), `uWebController`, atalhos MIDI (`uShortcutsMidi`) nem troca instantânea de estilo visual por culto.
5. **Divisão rígida por arquivo único:** quando um dirigente pula direto para o coro, repete a 1ª estrofe ou reduz o andamento, o operador precisa caçar slides cegamente no PowerPoint sem cards semânticos coloridos ligados ao banco `HINOS`.

---

## 2. Engenharia Reversa do Padrão PowerPoint da Igreja

A inspeção direta do gerador [`gerar_hino.ps1`](gerar_hino.ps1) e da estrutura XML (`ppt/presentation.xml`, `ppt/slides/slide*.xml`, `ppt/slideMasters/slideMaster1.xml`, `ppt/media/image1.png`) de todas as coleções reais revelou o contrato visual exato usado pela igreja:

### 2.1 Slide Master & Geometria `16:9`
- **Resolução lógica em EMUs:**
  - Padrão dominante (`gerar_hino.ps1`, `01`, `02`, `03`, `05`): `<p:sldSz cx="9144000" cy="5143500" type="screen16x9"/>` (`16:9`).
  - Variação encontrada em `04 - Harpa Cristã`: `<p:sldSz cx="12192000" cy="6858000"/>` (também exato `16:9`, escala `1,333×`).
- **Imagem Mestre (`ppt/media/image1.png`):** em todas as coleções amostradas, possui exatamente `433.551 bytes` — idêntica ao arquivo [`background_hino.png`](background_hino.png) (`1920×1080`).
  - **75% superiores:** preto sólido (`#000000`) — mantém o ambiente do templo sem clarão excessivo e deixa margem limpa caso o telão seja cortado por câmera/projetor.
  - **25% inferiores:** faixa horizontal iluminada em degradê azul-royal a índigo com pauta musical luminosa, clave de sol à esquerda e notas musicais flutuantes.

### 2.2 Estrutura Canônica de Slides do Hino
Todo arquivo `.pptx` segue uma sequência rigorosa de `N + 2` slides (onde `N` é o total de slides de letra):

| Posição | Papel do Slide | Caixa de Texto Normalizada (`X, Y, W, H`) | Alinhamento | Estilo Tipográfico | Cor |
|---|---|---|---|---|---|
| `Slide 1` | **Capa** (`TituloCapa`) | `X=0.0818`, `Y=0.8000`, `W=0.9000`, `H=0.1458` | Esquerda (`l`), base inferior | Linha 1: Título CAIXA ALTA `24pt` Negrito<br>Linha 2: `(Autor: Nome)` `16pt` Negrito | `#FFFFFF` |
| `Slides 2..N+1` | **Estrofe** (`LetraEstrofe`) | `X=0.0000`, `Y=0.7873..0.8386`, `W=1.0000`, `H=0.1614..0.2094` | Centralizado (`ctr`) Horizontal e Vertical | Letra CAIXA ALTA `32pt..40pt` Negrito (em `12192000×6858000`: `40pt..53pt`) | `#FFFFFF` |
| `Slides 2..N+1` | **Coro / Refrão** (`LetraEstrofe` com flag coro) | Mesma caixa da faixa musical inferior (`~78%–100%` da altura) | Centralizado (`ctr`) Horizontal e Vertical | Letra CAIXA ALTA `32pt..40pt` Negrito | `#FFFF00` (ou `FEE12B`, `FFE500`, `FFD700`, `FFC000`, `FFCC00`) |
| `Slide N+2` | **Slide Final em Branco** | Sem `<p:sp>` de texto (`spTree` apenas com master) | — | Exibe apenas `background_hino.png` limpa | Fundo |

### 2.3 Transição e Tipografia (Achado Crítico de Compatibilidade)
- **Transição padrão do XML:** `<p:transition p14:dur="300"><p:zoom/></p:transition>` (ou `spd="med"` com `<p:zoom/>`). Duração real: **300 ms**.
- **Fonte declarada nos `.pptx`:** `VAGRundschriftD` (pontualmente `Times New Roman` em alguns arquivos de `Corinhos Goiânia`).
- **Auditoria no host Windows:** a fonte `VAGRundschriftD` **não está instalada** neste Windows e a pasta [`FONTS/`](FONTS) contém apenas `Inter-Variable.ttf`. Quando o PowerPoint abre esses arquivos sem a fonte instalada, o sistema substitui silenciosamente por outra fonte arredondada/sans.
- **Solução obrigatória no REA:**
  1. Caso o operador possua o arquivo `VAGRundschriftD.ttf`, colocá-lo em `FONTS\VAGRundschriftD.ttf` — o projeto já registra fontes privadas via `AddFontResourceExA(..., FR_PRIVATE, nil)` no arranque (`udmDados.pas`), sem precisar instalar no Windows.
  2. Cadeia automática de fallback configurável em INI: `VAGRundschriftD` → `Arial Rounded MT Bold` → `Inter` → `Segoe UI`.

---

## 3. Auditoria de Capacidades Já Existentes no `Letras Utility`

Não é necessário criar motor gráfico externo, instalar pacotes VCL de terceiros (`TPNGObject`) nem usar COM Automation do Office. O projeto já possui os quatro pilares essenciais:

1. **Parser ZIP / PPTX nativo em memória ([`uFormHinos.pas`](uFormHinos.pas)):**
   - `TFormHinos.ExtrairSlidesDoPPTX` lê o *ZIP Central Directory* usando `ZLib` (`TDecompressionStream`), encontra `ppt/slides/slide*.xml` em ordem numérica e chama `ExtrairTextoECoroDeSlideXML`.
   - **Lacunas atuais do parser existente para exibição real:**
     - Pula `slide1.xml` quando há mais de 1 slide (perdendo a **Capa** e o **Autor** no slide 1);
     - Junta todos os `<a:p>` com `' '` em uma única string via `StringReplace(LinhasSlide.Text, #13#10, ' ', ...)`, perdendo as **quebras de linha exatas** projetadas no PowerPoint;
     - Não lê `ppt/presentation.xml` (`sldSz`), `ppt/media/image1.*` (background customizado eventual dentro do `.pptx`) nem detecta o **Slide Final em Branco** (`slideN+2`).
2. **Fallback imediato via Banco de Dados ([`index_hinos.ps1`](index_hinos.ps1) + `HINOS.LETRA_TEXTO`):**
   - `index_hinos.ps1` indexa cada slide separado pelo delimitador ASCII `#1` (`[char]1`) e envolve slides com texto amarelo (`FFFF00|FEE12B|FFE500|FFD700|FFC000|FFCC00`) entre `*...*`.
   - Se um hino cadastrado manualmente não tiver `.pptx` no disco, o compositor sintetiza exatamente a mesma sequência (`Capa [Autor]` + slides via `LETRA_TEXTO` + `Slide Final em Branco`).
3. **Motor GDI+ 32bpp nativo sem dependências ([`uGtTitler.pas`](uGtTitler.pas) & `_DEPENDENCIAS/WebButton/uWebIcons.pas`):**
   - `uGtTitler.pas` já carrega `gdiplus.dll` dinamicamente (`LoadLibrary('gdiplus.dll')`, `GdiplusStartup`, `GdipCreateBitmapFromScan0`).
   - Expandindo apenas `GdipCreateBitmapFromFile` e `GdipCreateBitmapFromStream` (via `CreateStreamOnHGlobal` + `TMemoryStream`), decodificamos **PNG, JPEG e BMP** tanto do disco (`background_hino.png`) quanto direto de `ppt/media/image1.*` dentro do `.pptx` em memória, desenhando texto anti-aliased com sombra/contorno (`GdipDrawString` / `GdipAddPathString` + `GdipFillPath` + `GdipDrawPath`).
4. **Projeção Dual-Monitor & Transições Hardware-Smooth ([`uFormExibicao.pas`](uFormExibicao.pas) & [`uTransicao.pas`](uTransicao.pas)):**
   - `TFormExibicao` já implementa `ConfigurarMonitor(Indice)`, `ExibirBitmap(ABitmap, False)` (sem roubar foco do operador), `PararExibicao`, overlays (`FOverlays[1..4]`), transição sobre `TOverlayPreto` incluindo **`vtsZoom`** (`AplicarProgressoTransicao` com `FZoomScale` + alpha!), `vtsFade`, `vtsWipeH`, `vtsWipeV`, `vtsSlideH` e `vtsCut`.
   - `uVMixContracts.pas` já declara explicitamente **`gtkHinoLetra`** em `TGtTitleKind` (Canal 3 Lower Third / GC)!

---

## 4. Arquitetura Proposta do Módulo Nativo (`PowerPoint Dentro do Sistema`)

### 4.1 Pipeline Ponta a Ponta

```text
  [Origem Híbrida]               [Deck em Memória]              [Saída / Destinos]
  ┌──────────────────┐           ┌──────────────────────┐       ┌──────────────────────────┐
  │ 1) Arquivo .pptx │──ZIP/ZLib─▶│ THinoPresentation    │       │ Preview 16:9 (Operador)  │
  │    - slide1.xml  │  + XML    │  • Capa (Slide 1)    │─GDI+─▶│ Program 16:9 (Operador)  │
  │    - slide2..N   │           │  • Estrofes (#FFFFFF)│       ├──────────────────────────┤
  │    - media/img1  │           │  • Coros (#FFFF00)   │─vMix─▶│ TFormExibicao (Telão)    │
  │                  │           │  • Final Branco      │ Zoom  │   + FOverlayTransicao    │
  │ 2) Fallback DB   │──#1 / *─▶ │                      │ Fade  ├──────────────────────────┤
  │    LETRA_TEXTO   │           │ Preserva quebras \n  │       │ TOverlayCanalVMix [3 GC] │
  └──────────────────┘           └──────────────────────┘       │ WebController / MIDI     │
                                                                 └──────────────────────────┘
```

### 4.2 Regras de Fidelidade ao PowerPoint
1. **Capa Automática e Editável (Slide 1):** extrai os dois parágrafos reais de `slide1.xml` (preservando linhas múltiplas de título + linha `(Autor: ...)`), ou gera a partir de `HINOS.TITULO` + `HINOS.AUTOR` quando usar `LETRA_TEXTO`.
2. **Preservação de Quebra de Linhas:** ao ler `slide2..N+1.xml`, manter `#13#10` entre cada `<a:p>` não-vazio no objeto `THinoDeckSlide.Linhas` (não apenas texto corrido), garantindo que versos de 2, 3 ou 4 linhas quebrem exatamente no ponto desenhado no `.pptx`. A busca/cards podem continuar exibindo ou ajustando altura automaticamente.
3. **Auto-Fit de Fonte (Anti-Corte):** replicar o comportamento de `EstilosBiblia` — se um slide tiver 3–4 linhas ou verso longo na caixa de `20,9%` de altura sobre a pauta musical, reduzir progressivamente de `40pt → 32pt → 26pt → 22pt` (escala 1080p) antes de aplicar quebra automática, evitando texto cortado na borda inferior.
4. **Slide Final em Branco (Slide N+2):** sempre disponibilizado ao final do deck (`hskBlankFinal`). Quando selecionado, mantém o telão aberto apenas com o fundo limpo (`background_hino.png`), aguardando o próximo hino ou `Esc` para encerrar sem mostrar a tela do sistema.
5. **Fundo por Prioridade Configurável:**
   - Se `UsarFundoEmbutidoPPTX = True` e o `.pptx` possuir `ppt/media/image1.*` válido → decodificar em memória (com cache MD5/tamanho para evitar re-decodificar os mesmos `433.551 bytes` a cada hino!).
   - Senão, se `TEstiloSlideHino.CaminhoImagemFundo` existir no disco (padrão [`background_hino.png`](background_hino.png)) → usar imagem configurada no estilo ativo.
   - Senão → fallback gradiente `#000000 → #081A4B` garantindo que nunca haja falha visual mesmo sem arquivo PNG.

### 4.3 Controle de Palco, Foco de Janela & Atalhos
Durante o culto, o operador nunca deve perder teclas para a barra de tarefas nem para caixas de busca por acidente:
- **Monitor & Foco:** `TFormExibicao.ExibirBitmap(Bmp, False)` projeta no monitor secundário via `SWP_NOACTIVATE` mantendo foco contínuo no controle do operador.
- **Atalhos Padrão do Apresentador de Hinos** (ativos sempre que o foco não estiver digitando em `edtPesquisa`, ou via atalho global opcional):
  - `Seta Direita` / `Seta Baixo` / `PgDn` / `Espaço`: Próximo slide (`Atual + 1`).
  - `Seta Esquerda` / `Seta Cima` / `PgUp`: Slide anterior (`Atual - 1`).
  - `Home` / `End`: Ir para Capa (Slide 1) / Ir para Slide Final em Branco (`Slide N+2`).
  - `C`: **Salto instantâneo ao Coro** (avança para o próximo slide de coro ou primeiro coro do hino — resolve a maior dor do operador no PowerPoint linear).
  - `1`..`9`: Pular diretamente ao 1º slide da Estrofe `N`.
  - `F5`: Iniciar / Reenviar slide selecionado no Preview para o Telão (`Program`).
  - `B`: Alternar **Blackout** (tela preta instantânea sem fechar a sessão de projeção).
  - `F`: Alternar **Fundo Limpo** (esconde só o texto do slide atual mantendo a pauta musical de fundo).
  - `Esc`: Encerrar apresentação do Telão (`PararExibicao`).
  - `F4`: Abrir Editor Visual de Estilo do Slide de Hinos (padrão `uFormEditorBiblia`).
- **Compatibilidade com Hardware / Rede já existentes:** expor ações `HINO_NEXT`, `HINO_PREV`, `HINO_CORO`, `HINO_BLACKOUT`, `HINO_SLIDE` para [`uShortcutsMidi.pas`](uShortcutsMidi.pas) (pedais USB/MIDI, controladores de palco) e [`uWebController.pas`](uWebController.pas) (controle remoto via celular/tablet na porta `8088`).

---

## 5. Layouts Propostos para Escolha do Operador

O protótipo interativo [`layout_exibicao_hinos_ppt.html`](layout_exibicao_hinos_ppt.html) apresenta as combinações clicáveis em tempo real. Resumo técnico das opções para decisão antes de codificar:

### 5.1 Eixo 1 — Layout do Operador dentro do `Letras Utility`

| Opção | Arquitetura UI | Pontos Fortes | Impacto de Implementação |
|---|---|---|---|
| **Opção A: Modo "Apresentador PowerPoint" em Tela Única / Aba Dedicada** | Abre como modal fullscreen/maximizado ou nova aba dedicada (`Presenter`) quando dá duplo clique/[F5] no hino. Esquerda: grade visual com miniaturas reais `16:9` de todos os slides (Capa, Estrofes, Coro amarelo, Final Branco). Direita: Monitor **AO VIVO (Program)** grande + **PRÓXIMO SLIDE** + atalhos de palco e seletor de tema. | Curva de aprendizado zero para quem já usava PowerPoint Presenter; visão panorâmica instantânea de 12–25 slides na tela sem rolar texto corrido; `Esc` volta direto para a busca em `TFormHinos`. | Novo form `TFormApresentadorHino` reutilizando `TWebPanel`, `TPaintBox` (grid virtual com cache GDI+) e `TFormExibicao`. |
| **Opção B: Deck Dual Integrado no Topo do `TFormHinos` (Padrão `uFormBibliaMens`)** | Replica exatamente `pnlStudioDeck` da tela de Bíblia/Mensagens no topo do `uFormHinos`: esquerda `PREVIEW` `16:9`, centro botões `ZOOM`, `FADE`, `CORTE`, `BLACKOUT [B]`, `LIMPAR [Esc]`, `cboMonitores`, `EDITAR ESTILO [F4]`; direita `PROGRAM AO VIVO`. Embaixo: à esquerda `grdHinos` (busca contínua durante o culto) e à direita os cards clicáveis de slides/estrofes. | Permanece na mesma aba **`Letras de Hinos`** sem trocar de tela; operador troca de hino com 1 clique mantendo o hino anterior no ar (`Preview → Program` só ao dar Enter/Fade/Zoom); visual idêntico ao resto do sistema. | Alteração direta em `uFormHinos.pas/.dfm` reaproveitando o fluxo de `uFormBibliaMens.pas`. |
| **Opção C: Console Rápido de Culto (Playlist + Pad de Salto + Mini Program)** | Coluna esquerda: busca + **Lista de Hinos do Culto (Roteiro)**. Centro: cards em bloco grande (número gigante, badge `CAPA`, `1ª ESTROFE`, `CORO` âmbar, `FINAL BRANCO` clicáveis por slide individual). Direita: Monitor `AO VIVO` + `PRÓXIMO` + Barra de Modo (`Telão Completo` vs `GC Overlay 3 vMix`). | Mais rápido para cultos dinâmicos (múltiplos corinhos seguidos em sequência e retorno frequente ao coro); elimina abrir arquivos um por um no meio do louvor. | Painel lateral colapsável de roteiro + clique individual por sub-slide nos cards já existentes de `pbCards`. |

> *Observação arquitetural:* As Opções **A** e **B** são totalmente compatíveis entre si — podemos adotar a **B** como padrão imediato no `TFormHinos` com um botão **"Modo Palco / Tela Cheia (Presenter)"** abrindo a **A**, ou escolher apenas a preferida para manter a interface enxuta.

### 5.2 Eixo 2 — Estilo Visual do Telão (`16:9` / Projeção)

| Estilo | Fundo | Posição & Tipografia da Letra | Coro vs Estrofe | Uso Ideal |
|---|---|---|---|---|
| **Estilo 1: Clássico PowerPoint Fiel (`100% Igual`)** | `background_hino.png` (`1920×1080` preto + faixa musical azul inferior) ou imagem embutida no `.pptx` | Terço inferior (`Y ≈ 78%–84%` até `100%`), CAIXA ALTA Negrito `32–40pt` com contorno/sombra suave; Capa alinhada à esquerda (`Y=80%`) | Estrofe `#FFFFFF` / Coro `#FFFF00` | Substituição invisível ao PowerPoint atual; zero estranhamento da igreja. |
| **Estilo 2: Templo Centralizado (Alta Visibilidade)** | `background_hino.png` escurecida em 55% ou preto profundo com faixa musical discreta (`opacity 35%`) no rodapé | Centro absoluto da tela (`X=8%..92%, Y=18%..78%`), até `56pt` com auto-fit + título discreto no topo/rodapé | Estrofe `#FFFFFF` / Coro `#FACC15` (Amarelo Ouro) com linha lateral | Templos compridos onde fileiras do fundo têm dificuldade de ler o rodapé de 20%. |
| **Estilo 3: Culto Moderno Broadcast (Card Flutuante)** | Imagem/vídeo sutil ou azul-ardósia profundo `#020617 → #0F172A` | Card central translúcido arredondado com barra de destaque colorida; fonte `Inter` Negrito `46pt` | Estrofe: borda azul `#38BDF8` + texto `#F8FAFC`<br>Coro: fundo âmbar escuro + borda `#F59E0B` + texto `#FEF08A` | Painéis de LED, transmissões ao vivo e telas Widescreen modernas. |
| **Estilo 4: Lower Third / GC vMix (`Overlay 3` sobre Câmera)** | Transparente / Alpha GDI+ (`TOverlayCanalVMix` Canal 3, `gtkHinoLetra`) ou Chroma Key | Faixa inferior de broadcast (`Y=78%..96%`, 2 linhas por slide) com badge do nº/título do hino | Estrofe `#FFFFFF` / Coro `#FDE047` | Transmissão YouTube / gravação com pregador ou conjunto ao vivo na câmera. |

---

## 6. Contratos Técnicos (Delphi 7, INI & Firebird 2.5)

### 6.1 Nova Unit Central: `uHinoSlideEngine.pas`
Todos os parâmetros de runtime (caminhos de arquivo, monitor alvo, estilo padrão, duração da transição, cadeias de fonte e handles de janela) ficam expostos em propriedades e lidos de configuração — nenhuma constante de máquina fixa no código.

```pascal
type
  THinoSlideKind = (
    hskCapa,        // Slide 1: Titulo + (Autor: ...)
    hskEstrofe,     // Estrofe normal (#FFFFFF)
    hskCoro,        // Coro / Refrao (#FFFF00 ou cor configurada)
    hskBlankFinal   // Slide final sem texto: apenas background_hino.png
  );

  THinoDeckSlide = class
  public
    SlideIndex: Integer;        // 1..N+2
    Kind: THinoSlideKind;
    BlocoNumero: Integer;       // Indice da estrofe (1..K) ou 0
    Linhas: TStringList;        // Preserva quebras reais de <a:p>
    TextoCorrido: string;       // Para cards/preview compacto
    FonteSugeridaPt: Integer;   // 0 = usa padrao do estilo; senao escala do .pptx
    CorHexCustom: string;       // Opcional (ex: 'FFFF00')
    constructor Create;
    destructor Destroy; override;
  end;

  TEstiloSlideHino = class
  public
    NomePreset: string;
    IdPreset: Integer;          // 1=Classico PPT, 2=Centralizado, 3=Moderno Card, 4=GC LowerThird
    UsarFundoEmbutidoPPTX: Boolean;
    CaminhoImagemFundo: string; // Config: default 'background_hino.png' junto ao .exe
    EscurecerFundoPct: Integer; // 0..90
    CorFundoTop: TColor;
    CorFundoBottom: TColor;
    FontePreferida: string;     // Config: 'VAGRundschriftD' -> fallback cadeia Windows
    FonteCapaPt: Integer;       // Base 1080p (ex: 44 = ~24pt em slide 9144000x5143500)
    FonteLetraPt: Integer;      // Base 1080p (ex: 68 = ~32..40pt em slide 16:9)
    CorEstrofe: TColor;         // $FFFFFF
    CorCoro: TColor;            // $FFFF00 (BGR no Delphi: RGB(255,255,0))
    SombraAtiva: Boolean;
    ContornoAtivo: Boolean;
    CaixaAlta: Boolean;
    // Geometria normalizada (0.000..1.000)
    CapaX, CapaY, CapaW, CapaH: Double;
    LetraX, LetraY, LetraW, LetraH: Double;
    AlinhamentoLetra: TAlignment; // taCenter por padrao
    TransicaoEstilo: TVMixTransitionStyle; // default vtsZoom
    TransicaoDuracaoMs: Integer;           // default 300
    procedure CarregarPreset(AIdPreset: Integer; const ARootPath: string);
    procedure CarregarDeINI(const ACaminhoINI, ASecao: string);
    procedure SalvarEmINI(const ACaminhoINI, ASecao: string);
  end;

  THinoPresentation = class
  private
    FIdHino: Integer;
    FNumero: string;
    FTitulo: string;
    FAutor: string;
    FCaminhoPPTX: string;
    FSrcSlideWidthEmu: Integer;
    FSrcSlideHeightEmu: Integer;
    FSlides: TList;             // Lista de THinoDeckSlide
    FFundoPPTXStream: TMemoryStream; // ppt/media/image1.* em memoria (nil se padrao)
  public
    constructor Create;
    destructor Destroy; override;
    function CarregarDePPTXOuTexto(const ACaminhoPPTX, ANumero, ATitulo,
      AAutor, ALetraTextoFallback: string): Boolean;
    function SlideCount: Integer;
    function ObterSlide(AIndex0Based: Integer): THinoDeckSlide;
    function EncontrarProximoCoro(APartirDe: Integer): Integer;
    function EncontrarInicioEstrofe(ANumEstrofe: Integer): Integer;
  end;

  THinoSlideRenderer = class
  public
    class procedure RenderizarSlide(const APres: THinoPresentation;
      ASlideIdx: Integer; const AEstilo: TEstiloSlideHino;
      ABitmapDestino: TBitmap; ALargura, AAltura: Integer;
      ABlackout, AFundoLimpo: Boolean);
  end;
```

### 6.2 Contratos de Configuração (`LetrasConfig.ini` & `EstilosHinos.ini`)
Novas chaves parametrizadas em [`LetrasConfig.ini`](LetrasConfig.ini) (nenhum caminho fixo em código):

```ini
[HINOS_APRESENTACAO]
UsarApresentadorNativo=1
PermitirBotaoPPTExterno=1
EstiloAtivo=1
ArquivoEstilos=EstilosHinos.ini
ImagemFundoPadrao=background_hino.png
UsarFundoEmbutidoPPTX=1
FontePrincipal=VAGRundschriftD
FonteFallback=Arial Rounded MT Bold,Inter,Segoe UI
TransicaoPadrao=Zoom
TransicaoDuracaoMs=300
AutoSlideFinalEmBranco=1
PularParaSegundoSlideAoAbrir=0
MonitorHinos=-1
```

> *Nota:* `MonitorHinos=-1` herda automaticamente `[PROJECTION] DefaultMonitor` selecionado no deck ou em `Configurações`. `EstilosHinos.ini` seguirá o padrão já consagrado de [`EstilosBiblia.ini`](EstilosBiblia.ini) com fatores milésimos (`X_Mille`, `Y_Mille`, `W_Mille`, `H_Mille`).

### 6.3 Pontos de Integração no Código Existente

| Arquivo | Método / Ponto Atual | Novo Comportamento |
|---|---|---|
| [`uFormHinos.pas`](uFormHinos.pas) | `AbrirHinoAtual`, `grdHinosDblClick`, `grdHinosKeyDown`, `btnAbrirPPTClick` | Carrega `THinoPresentation` em memória; se `UsarApresentadorNativo=1`, envia para o Deck/Apresentador interno e `TFormExibicao` (mantendo fallback opcional para `dmDados.AbrirArquivoPowerPoint` apenas em menu/botão secundário "Abrir `.pptx` externo", se `PermitirBotaoPPTExterno=1`). |
| [`uFormHinos.pas`](uFormHinos.pas) | `ExtrairTextoECoroDeSlideXML` & `ProcessarBlocosHino` | Reaproveita o mesmo leitor ZIP, extraindo `slide1.xml` (capa), preservando `#13#10` entre `<a:p>`, lendo `ppt/presentation.xml` (`sldSz`) e anexando `hskBlankFinal` ao final. |
| [`uFormGeradorHino.pas`](uFormGeradorHino.pas) | `btnGerarPPTClick` (`chkAbrirAposGerar`) | Continua gerando o `.pptx` e registrando no Firebird para arquivo/compartilhamento, mas se `UsarApresentadorNativo=1`, abre no Apresentador Nativo do sistema ao invés de invocar o PowerPoint. |
| [`uFormExibicao.pas`](uFormExibicao.pas) | `ExibirBitmap` + `FOverlayTransicao` + `OnKeyDownExibicao` | Reaproveitado integralmente sem alterar comportamento de vídeo/Bíblia; adiciona disparo da transição `vtsZoom` (300ms) ou `vtsFade` na troca de `imgExibicao`. |
| [`uGtTitler.pas`](uGtTitler.pas) | `gdiplus.dll` loader | Expõe helpers seguros `GdipDrawPngFromStream`, `GdipDrawStringShadow` e limpeza LIFO de handles `GpBitmap` / `GpGraphics` / `GpFont` / `GpPath`. |
| [`uAtualizaRelease.pas`](uAtualizaRelease.pas) | `AplicarRelease_014` *(opcional, apenas se Opção C/Roteiro usar BD)* | Cria tabela `ROTEIRO_HINOS_CULTO` (`ID_ITEM`, `DATA_CULTO`, `ORDEM`, `ID_HINO`, `ESTILO_ID`, `OBS`) incrementando `ULTIMA_RELEASE_CODIGO = 14`. |

---

## 7. Plano de Implementação em Fases & Critérios de Verificação

### 7.1 Fases de Execução (após escolha do layout pelo operador)
1. **Fase 1 — Núcleo de Decodificação e Renderização (`uHinoSlideEngine.pas` + GDI+ helpers em `uGtTitler.pas`):**
   - Extração completa de `.pptx` (`slide1.xml`, `slide2..N`, `ppt/media/image1.*`, fallback `LETRA_TEXTO`).
   - Renderização `1920×1080` fiel ao PowerPoint (`background_hino.png` + Capa + `#FFFFFF` Estrofe + `#FFFF00` Coro + Auto-Fit + Slide Final Branco).
   - Teste unitário/visual validando 5 coleções reais (`Águia`, `Corinhos Goiânia`, `Harpa Cristã 12192000×6858000`, `Uberlândia Sequências`, `Hino sem PPTX via LETRA_TEXTO`).
2. **Fase 2 — UI do Operador conforme Layout Escolhido (`A`, `B` ou `C`):**
   - Construção dos painéis `uWeb*` + grid de miniaturas `16:9` com cache em memória (sem flicker ao rolar).
   - Binding completo dos atalhos de palco (`Setas`, `Espaço`, `C`, `1..9`, `B`, `F`, `F5`, `Esc`).
3. **Fase 3 — Telão Dual-Monitor + Transição Zoom 300ms + Editor de Estilo (`EstilosHinos.ini`):**
   - Integração com `TFormExibicao` (`ExibirBitmap(..., False)` + `vtsZoom` 300ms / `vtsFade`).
   - Adição dos Presets 1–4 e tela de ajuste visual (`F4`) nos moldes de `uFormEditorBiblia`.
4. **Fase 4 — Cutover de UX + Integrações Broadcast:**
   - Substituir chamada padrão de `AbrirHinoAtual` e `FormGeradorHino`; conectar `gtkHinoLetra` (Canal 3 vMix), `uWebController` e `uShortcutsMidi`.

### 7.2 Comando Exato de Build & Smoke Check
Após a implementação das fases selecionadas, validar compilação Win32 sem erros/warnings críticos com:

```powershell
Set-Location "d:\Projects\Letras Utility"
& "C:\Program Files (x86)\Borland\Delphi7\Bin\dcc32.exe" -B "LetrasUtility.dpr"
```

- **Sucesso esperado:** `EXIT=0`, geração limpa de `LetrasUtility.exe`, abertura de qualquer um dos `1.693` `.pptx` sem invocar `POWERPNT.EXE`, renderização nítida da pauta azul com texto branco/amarelo e transição Zoom `300 ms` no monitor configurado.
