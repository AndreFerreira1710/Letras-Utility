# REA — Relatório de Engenharia e Arquitetura: Recursos do vMix 29 para Implementação no Letras Utility

**Projeto Alvo:** `Letras Utility` (`d:\Projects\Letras Utility\`)  
**Artefato Analisado:** `C:\Users\andre\Downloads\vmix29.exe` (`vMix Setup`, versão `29.0.0.50`, `481.764.296` bytes, `StudioCoast Pty Ltd`, empacotado com `Inno Setup 6.1.0 (u)`)  
**Stack Alvo:** Object Pascal (Delphi 7 / `dcc32.exe` Win32), Firebird 2.5, IB Objects 5.12.5 (`IBO`), Design System `uWeb*` (`LetrasWebSaaS`), `uAtualizaRelease.pas` (atualmente na versão `1.0.7` / Release `8`).

---

## 1. Sumário Executivo e Diagnóstico Comparativo

O `Letras Utility` já evoluiu nas **Releases 3 (`1.0.2`)** e **8 (`1.0.7`)** para incorporar uma base inspirada no vMix nas units `uDirectShowPlayer.pas`, `uTransicao.pas`, `uFormExibicao.pas` e `uFormMaterias.pas` (Preview/Program independentes, T-Bar, Fade/Wipe/Cut/FTB, Mark In/Out, Rate 0.25x–2.0x, FrameStep, Auto-Next e 4 canais de Overlay).

A inspeção direta do manifesto de instalação contido em `C:\Users\andre\Downloads\vmix29.exe` revela o conjunto completo de módulos, DLLs, filtros DirectShow (`.ax`), plugins de captura, engines de títulos (`GT`), transporte IP (`NDI` / `OMT` / `SRT`), integração `Zoom`, navegador embutido (`CEF`), `DataSources`, `VirtualSets`, processamento de áudio (`ASIO`/`VST3`), gravação/streaming (`FFmpeg`), controle `PTZ` e superfícies de controle (`Shortcuts`/`Activators`).

Este **REA** cataloga os recursos reais verificados no instalador do **vMix 29.0.0.50**, compara-os com o estado real atual do código-fonte do **Letras Utility** e define a arquitetura híbrida viável para **Delphi 7 (Win32) + Firebird 2.5** nas próximas releases (**Releases 9 a 13**).

---

## 2. Inventário Completo de Recursos do vMix 29 (`vmix29.exe`)

Todos os módulos abaixo foram identificados diretamente a partir do cabeçalho de instalação descompactado de `C:\Users\andre\Downloads\vmix29.exe` (`2.117` referências de arquivos em `{app}\`, mais redistribuíveis e serviços):

| Domínio | Binários / Pastas / Assets Identificados em `vmix29.exe` | Capacidade Técnica |
|---|---|---|
| **2.1 Motor Switcher & GPU** | `vMix64.exe`, `vMix.exe`, `SlimDX.dll`, `D3DCompiler_43.dll`, `d3dx9_43.dll`, `D2DEngine.dll`, `GraphicsEngine.dll`, `vMixNative.dll`, `vMixNative64.dll`, `libvmx.dll`, `MediaFoundation.dll`, `DirectShowLib-2005.dll`, `WindowsMediaLib.dll`, `mfxsw.dll` (Intel QuickSync) | Composição Direct3D/Direct2D em GPU, mistura de múltiplos inputs em tempo real, decodificação acelerada por hardware. |
| **2.2 Filtros DirectShow & Codecs** | `filters\` e `filters64\`: `vMixVideo.ax`, `vMixAudio.ax`, `vMixAlphaConverter.ax`, `vMixGrabber.ax`, `vMixNullRenderer.ax`, `vMixSampleSourceFilter.ax`, `MatroskaMuxer.ax`; `VCMWrapper.dll`, `MJPEGDMO.dll`; `redist\vMixCodecSetup4.exe` (`vMix Video Codec 4.15` com `VMIXCODECLIBRARY.dll`, `avcodec-58.dll`, `avfilter-7.dll`, `srt.dll`), `redist\MagicYUV_v1.1.exe`, `redist\MatroskaSplitter.exe` | Câmera/Áudio Virtual para outros apps, conversão de canal Alpha premultiplicado, muxing MKV e codecs lossless/baixa latência para edição e replay. |
| **2.3 Captura de Hardware (AV Plugins)** | `avplugins\decklinkplugin\DecklinkPlugin.dll`, `avplugins\ajaplugin\AJAPlugin.dll` + `AJANative.dll`, `avplugins\magewellplugin\MagewellPlugin.dll` + `LibMWCapture.dll`, `avplugins\mfplugin\MFPlugin.dll` + `devices.xml` | Entrada/saída SDI/HDMI profissional (Blackmagic DeckLink, AJA, Magewell) e webcams/placas UVC via Media Foundation. |
| **2.4 Transporte IP (NDI, OMT, SRT) & Desktop Capture** | `ndi\Processing.NDI.Lib.dll`, `NDIInterop.dll`, `NDIPluginAPI.dll`, `vMixNDIHelper.exe`, `NDINode.exe`, `NDIRecord.exe`, `ndi\plugins\NewBluePlugin.dll`; `OMTHelper.exe`, `libomtnet.dll`, `vMixDesktopCaptureOMT.exe`; `vMixDesktopCapture.exe`, `vMixDesktopCaptureLibrary.dll`, `vMixCaptureServer.exe`; `srt.dll` | Recepção e envio de vídeo/áudio via rede local (NDI e Open Media Transport - OMT), gravação NDI, captura remota de telas/janelas e transporte SRT. |
| **2.5 Chamadas / Zoom Nativo** | `zoom\vMixZoomNode.exe`, `zoom\vMixZoomNodeInterop.dll`, `UWPInterop.dll` | Isolamento nativo de áudio e vídeo de participantes de reuniões Zoom como inputs independentes (sem recorte manual de tela). |
| **2.6 Browser Embutido (Web Inputs)** | `browser\V103\` e `browser\V115\` (`CefBrowserInstance.exe`, `CefSharp.OffScreen.dll`, `libcef.dll`, `vk_swiftshader.dll`, `vulkan-1.dll`) | Renderização offscreen de páginas HTML5/CSS/JS com transparência e áudio como inputs ao vivo (cronômetros web, Bíblia web, painéis). |
| **2.7 Títulos GT, Lower-Thirds, Stingers & Editor PSD** | `GT\GTDesigner.exe`, `GT\PSD\PSDImport.exe` (`Aurigma.GraphicsMill.dll`), `GT\Styles\Basic.gtxml`, `GT\Textures\` (20 categorias), `zxing.dll` (QR Code), `C1.Win.C1SpellChecker.2.dll` + `languages\`; `titles\`: **748** `.gtzip` + **64** `.xaml`/`.xaml.vb` (`GT Title`: 401, `GT Vertical`: 147, `GT Stingers`: 67, `GT Social`: 64, `GT ScoreBoard`: 19, `GT Text`: 18, `GT Timer`: 17, `GT Ticker`: 15) | Gerador de caracteres animado em Direct2D, importação de PSD por camadas, stingers de transição com alpha, tickers, timers, placares e QR Codes dinâmicos. |
| **2.8 Data Sources & Social** | `datasources\`: `DataSourceAPI.dll`, `ExcelDataSource.dll` (`GemBox.Spreadsheet.dll`), `GoogleSheetsDataSource.dll`, `JSONDataSource.dll`, `RSSDataSource.dll`, `TextDataSource.dll`, `XMLDataSource.dll`; `redist\vMixSocialSetup11.exe` | Atualização automática de textos/imagens nos títulos a partir de planilhas, JSON, XML, RSS, arquivos TXT e feeds sociais. |
| **2.9 Cenários Virtuais & MultiView** | `VirtualSets\` (476 arquivos / 61 `config.xml`: `DoubleBox`, `TriBox`, `QuadBox`, `SixBox`, `MultiView1..5`, `CircularStudio`, `NewsStudio`, `ContemporaryStudio`, `LateNightNews`, `UVMap 360 Video`) | Composição multi-camada com zoom virtual animado de câmera e caixas lado a lado (ex.: Pregador + Slide/Versículo + Intérprete). |
| **2.10 Áudio Avançado, ASIO & VST3** | `x64\bassasio.dll`, `x64\vMixVST3Library.dll`, `x64\opus.dll`, `x64\libfaac.dll`, `x64\swresample-2.dll`, `filters*\vMixAudio.ax` | Mixer multi-barramento (Master + Buses A..G), suporte ASIO multicanal, hospedagem de plugins VST3 (EQ, Compressor, Noise Gate, Limiter). |
| **2.11 Instant Replay, Sequência de Imagens & LUTs** | `Phoenix3.dll`, `PhoenixInstance3.dll`, `PhoenixLibrary.dll`; `ImageSequences\`; `{commonappdata}\vMix\luts\` (`original.png`, `blackandwhite.png`, `sepia.png`, `invert.png`, `ahhmyeyes.png`) | Gravação contínua em disco para replay instantâneo multi-câmera em câmera lenta, playback de sequências PNG com alpha e correção de cor via LUT 3D. |
| **2.12 Gravação, Transcodificação & Streaming** | `streaming\ffmpeg.exe`, `ffmpeg2.exe`, `ffmpeg6.exe`, `ffmpegformats.xml`, `profile.xml`, `providers.xml`, `libx264-144/152/164.dll`, `libSvtAv1Enc.dll`, `openh264-1.7.0-win64.dll`, `vp8native.dll`; `vMixMediaConverter.exe`, `vMixVideoTools.exe`; 28 logos/perfis (`youtube`, `facebook`, `vimeo`, `restream`, `streamingchurchtv`, `sundaystreams`, `ministeriotv`, `lightcast`, etc.) | Gravação MP4/MKV/AVI/WMV simultânea com streaming multi-destino (RTMP/RTMPS/SRT) usando x264/NVENC/QuickSync/SVT-AV1 e conversor em lote. |
| **2.13 Automação, API, Tally, Shortcuts & PTZ** | `vMixAPI.dll`, `vMixControlSurfaceLibrary.dll`, `vMixStreamDeckLibrary.dll`, `vMixTallyLightsLibrary.dll`; `shortcuts\templates\` e `diagrams\` (Teclado, MIDI, AKAI APC40 MK2/Mini, LaunchControlXL, Stream Deck, X-keys, ShuttlePROv2, Xbox 360); `activators\` (8 XMLs); `ptz\` (`PTZOptics`, `PanasonicCGI`, `SonyCGI`, `SonyVISCAIP`, `VISCAUDP`, `UVC`, `ZCam`); `drivers\vMixService.exe`, `vMixDiagnostics.exe` | API HTTP/TCP para controle remoto (Web Controller em tablet/celular), atalhos MIDI/HID, luzes Tally, automação por scripts e controle de câmeras PTZ. |

---

## 3. Auditoria do Estado Atual do `Letras Utility` vs. vMix 29

Com base na leitura direta de `uDirectShowPlayer.pas`, `uTransicao.pas`, `uFormExibicao.pas`, `uFormMaterias.pas` e `uAtualizaRelease.pas` (versão `1.0.7` / Release `8`):

### 3.1 O que já está implementado no `Letras Utility`
1. **Engine de Vídeo In-Process GPU (`uDirectShowPlayer.pas`):**
   - `TDirectShowPlayer` com pipeline primário **Media Foundation GPU** (`mfplay.dll` / `DXVA2` / `EVR`) e secundário **DirectShow EVR** (`evr.dll` / `quartz.dll`).
   - Controle de velocidade (`SetRate` de `0.25x` a `2.0x`), avanço quadro a quadro (`FrameStep` em `TDirectShowPlayer` / `AvancarQuadro` em `TFormExibicao`) e cortes `Mark In` / `Mark Out` com loop de trecho.
2. **Estúdio Dual-Deck & Playlist (`uFormMaterias.pas`):**
   - Preview (`FDSPlayerPreview`) e Program (`FDSPlayer` em `FormExibicao` + espelho local `FDSPlayerProgramMirror`).
   - Modos de deck `TDeckViewMode = (dvmCards, dvmPlaylist, dvmMixer, dvmGrade)`, reordenação (`Subir`/`Descer`) e `AutoNext`.
   - Campos persistidos na tabela `MATERIAS`: `VOLUME`, `AUDIO_ATIVO`, `LOOP_ATIVO`, `DURACAO_SEG`, `MARK_IN_SEG`, `MARK_OUT_SEG`, `VELOCIDADE`, `AUTO_NEXT`, `OVERLAY_CANAL`.
3. **Transições & 4 Canais de Overlay (`uTransicao.pas`, `uFormExibicao.pas`):**
   - `TVMixTransitionStyle = (vtsFade, vtsWipeH, vtsWipeV, vtsCut)` + `tbTBar` + `ExecutarFadeToBlack`.
   - `TOverlayCanalVMix` (`FOverlays[1..4]`): Canais 1, 2 e 4 como janelas PIP fixas nos cantos e Canal 3 como Lower-Third estático.

### 3.2 Lacunas Críticas e Limitações Encontradas no Código Atual
1. **Mixer de Áudio Simulado (`uFormMaterias.pas`, `tmrAudioVUTimer` linhas 3652–3682):**
   - Os medidores VU (`FVUMaster`, `FVUInput[0..31]`) hoje são gerados com `Random(35)` e `Random(45)`. Não há leitura real de nível PCM/pico, nem barramentos independentes (Master Telão / Monitor Fone / Live), nem **Audio-Follows-Video (AFV)**, nem captura de microfone/mesa de som, nem EQ/Compressor/Limiter.
2. **Transições Congelam o Vídeo de Saída (`uTransicao.pas`, `CapturarRegiao`):**
   - `CapturarCenaParaTransicao` usa `BitBlt` da tela para um `TBitmap` estático dentro de `TOverlayPreto` (`WS_EX_LAYERED`). Isso congela o frame anterior durante Fade/Wipe, não suporta transparência per-pixel (PNG/alpha channel real via `UpdateLayeredWindow`), não suporta **Stingers**, **Slide**, **Zoom** ou **Chroma Key**.
3. **Overlays Estáticos e Desconectados do Acervo do Culto (`uTransicao.pas`):**
   - `TOverlayCanalVMix` exibe apenas imagem/vídeo ou um card fixo com `FTitulo`. Não existe data-binding ao vivo com os dados já presentes no `Letras Utility`: versículos de `BIBLIA`, parágrafos de `WMB_PARAGRAFOS`, estrofes de `HINOS`, notas de `DESTAQUES`, cronômetros/contagens regressivas ou tickers.
4. **Dependência Externa para Hinos & Ausência de Entradas Ao Vivo:**
   - `dmDados.AbrirArquivoPowerPoint` delega os hinos ao PowerPoint externo em vez de ter um player/captura integrada no switcher. Não há suporte a câmeras (UVC/Capture Card), captura de janela/tela, navegador Web embutido ou NDI/OMT.
5. **Sem Saída de Transmissão/Gravação e Sem Controle Remoto:**
   - Não há módulo de gravação local, streaming RTMP/SRT, servidor HTTP/WebSocket para controle por celular/tablet, atalhos globais/MIDI/Stream Deck ou controle de câmeras PTZ.

---

## 4. Arquitetura Alvo para o `Letras Utility` (Delphi 7 Win32 + Firebird 2.5)

### 4.1 Restrição Fundamental de ABI (32-bit vs. 64-bit)
O compilador oficial do projeto (`Borland DCC32 15.0`) gera exclusivamente binários **Win32 (x86)**. Portanto:
- Bibliotecas **x64** do `vmix29.exe` (como `x64\vMixVST3Library.dll`, `browser\V115\libcef.dll` x64 ou `ndi\x64\Processing.NDI.Lib.dll`) **não podem** ser carregadas via `LoadLibrary` dentro de `LetrasUtility.exe`.
- Limite de espaço de endereçamento virtual de um processo Win32: **2 GB** (ou 3–4 GB com `IMAGE_FILE_LARGE_ADDRESS_AWARE`). Carregar múltiplos decodificadores pesados, Chromium e buffers 1080p in-process causaria exaustão de memória.

### 4.2 Arquitetura Híbrida em 3 Camadas

```text
+-------------------------------------------------------------------------+
|                    LetrasUtility.exe (Delphi 7 Win32)                   |
|  - UI Modern SaaS Clean (uWeb* + GDI+ / Direct2D COM)                   |
|  - Orquestrador Switcher (uFormMaterias, uFormExibicao, uTransicao)     |
|  - Audio Engine x86 (WASAPI / bass.dll + bassasio.dll x86)              |
|  - Captura DirectShow (ICaptureGraphBuilder2) & GDI/DXGI Window Capture |
|  - Web Controller / API REST (TIdHTTPServer - Indy ja incluso no .dof)  |
|  - Controle PTZ (TIdUDPClient / TIdHTTP - VISCA IP / CGI) & MIDI winmm  |
+-----------------------------+-----------------------+-------------------+
                              |                       |
          Firebird 2.5 (IBO)  |                       | IPC (Named Pipes /
     DATA\LETRAS.FDB + .INI   |                       | Shared Memory / CLI)
                              v                       v
+-----------------------------+-----+   +-------------+-------------------+
|     Camada de Persistencia        |   |   Workers Auxiliares (x64/CLI)  |
| - uAtualizaRelease.pas (Rel 9..13)|   | 1. ffmpeg.exe (Stream/Rec/Trans)|
| - LetrasConfig.ini (Parametros)   |   | 2. Bridge WebView2/CEF/NDI/OMT  |
+-----------------------------------+   +---------------------------------+
```

1. **Camada In-Process (Delphi 7 Win32):**
   - Áudio real, captura DirectShow UVC/HDMI, captura de janela/monitor, renderização de Lower-Thirds com **alpha channel per-pixel real** (`UpdateLayeredWindow` + GDI+), servidor HTTP/API (`Indy`), MIDI (`winmm.dll`), atalhos globais (`RegisterHotKey`), PTZ (`VISCA over IP` UDP).
2. **Camada Out-of-Process / Sidecar (IPC):**
   - `ffmpeg.exe` gerenciado via `CreateProcess` com redirecionamento de `stdin`/`stderr` para gravação local, streaming RTMP/SRT e extração de thumbnails/duração real (substituindo a dependência frágil de Shell thumbnails).
   - Worker auxiliar opcional (x64) via `CreateFileMapping` (memória compartilhada de frames BGRA) + Named Pipe para **WebView2/Browser Input** e **NDI / OMT**, isolando memória e compatibilidade x64 fora do processo Delphi 7.
3. **Camada de Configuração & Banco (Zero Constantes Fabricadas):**
   - Todos os caminhos de binários externos, portas de rede, dispositivos de áudio/vídeo, chaves de stream, IPs de câmeras PTZ e offsets/handles de janela são lidos de `LetrasConfig.ini` e do banco `LETRAS.FDB`.

---

## 5. Especificação de Configuração (`LetrasConfig.ini`) e Migrações Firebird 2.5

### 5.1 Novas Seções Nomeadas em `LetrasConfig.ini`
Nenhum endereço IP, porta, token de stream, índice de dispositivo ou caminho de ferramenta externa deve ficar fixo no código-fonte. Estrutura a adicionar em `LetrasConfig.ini`:

```ini
[MEDIA_ENGINE]
FFmpegPath=bin\ffmpeg.exe
FFprobePath=bin\ffprobe.exe
HardwareAccel=auto
DefaultTransitionStyle=FADE
DefaultTransitionMs=500
DefaultFtbMs=450

[AUDIO_MIXER]
Engine=WASAPI
MasterDeviceId=DEFAULT
MonitorDeviceId=NONE
BufferMs=40
EnableAFV=1
DuckingEnabled=0
DuckingMicDeviceId=NONE
DuckingAttenuationDb=-12

[CAPTURE]
PreferredBackend=DirectShow
DefaultResolution=1920x1080
DefaultFps=30

[NDI_OMT]
BridgeEnabled=0
BridgeExePath=bin\LetrasIpBridge.exe
BridgePipeName=\\.\pipe\LetrasIpBridge
SendProgramNdi=0
NdiProgramName=LetrasUtility - Telao

[STREAMING]
RtmpPrimaryUrl=
RtmpPrimaryKey=ENC:
RtmpSecondaryUrl=
RtmpSecondaryKey=ENC:
SrtTargetUrl=
VideoBitrateKbps=4500
AudioBitrateKbps=160
EncoderPreset=veryfast
RecordWhileStreaming=1
RecordOutputDir=GRAVACOES

[WEB_CONTROLLER]
Enabled=1
BindHost=0.0.0.0
Port=8088
RequirePin=1
AccessPinHash=

[PTZ]
DefaultProtocol=VISCA_UDP
DefaultPort=52381
PollIntervalMs=250
```

> **Nota de segurança:** Chaves de transmissão (`RtmpPrimaryKey`, `RtmpSecondaryKey`) devem reutilizar `CriptografarTexto` / `DescriptografarTexto` de `uCriptografia.pas` com prefixo `ENC:`, no mesmo padrão já adotado em `udmDados.pas` para `DATABASE.Password`.

### 5.2 Migrações DDL Firebird 2.5 (`uAtualizaRelease.pas` — Releases 9 a 13)

Todas as migrações seguem estritamente os helpers de `uAtualizaRelease.pas` (`AdicionarCampoSeNaoExistir`, `CriarTabelaSeNaoExistir`, `CriarGeneratorSeNaoExistir`, `CriarIndiceSeNaoExistir`, `CriarTriggerSeNaoExistir`):

#### Release 9 (`1.0.8`) — Entradas Ao Vivo, Mixer de Áudio Real, Chroma Key & Presets de Culto
- **Novos campos em `MATERIAS`:**
  - `FONTE_SUBTIPO VARCHAR(30) DEFAULT 'ARQUIVO'` (`ARQUIVO`, `CAMERA`, `TELA`, `JANELA`, `BROWSER`, `NDI`, `OMT`, `AUDIO`, `COR`)
  - `DISPOSITIVO_ID VARCHAR(300)` (Moniker DirectShow, HWND/Título de janela, URL Web/NDI)
  - `CHROMA_ATIVO CHAR(1) DEFAULT 'N'`
  - `CHROMA_COR INTEGER DEFAULT 65280` (RGB verde padrão ou configurável)
  - `CHROMA_TOLERANCIA INTEGER DEFAULT 35`
  - `AFV_ATIVO CHAR(1) DEFAULT 'S'` (Audio-Follows-Video)
  - `BUS_DESTINO VARCHAR(20) DEFAULT 'M'` (`M` = Master, `A` = Bus A, `B` = Bus B, `MA` = Master+A)
  - `GANHO_DB INTEGER DEFAULT 0`
- **Nova tabela `AUDIO_BUSES`:**
  - `ID_BUS INTEGER NOT NULL PRIMARY KEY`, `CODIGO VARCHAR(10) NOT NULL`, `NOME VARCHAR(60) NOT NULL`, `VOLUME INTEGER DEFAULT 100`, `MUDO CHAR(1) DEFAULT 'N'`, `DISPOSITIVO_SAIDA VARCHAR(300)`
- **Nova tabela `CULTOS_PRESETS` e `CULTOS_PRESETS_ITENS`:**
  - Armazenamento de setups completos de culto (ordem de inputs, volumes, cortes Mark In/Out, overlays atribuídos, estilo/duração de transição) + `GEN_CULTOS_PRESETS_ID` e `GEN_CULTOS_PRESETS_ITENS_ID`.

#### Release 10 (`1.0.9`) — Gerador de Caracteres (GC / Lower-Thirds Dinâmicos) & DataSources
- **Nova tabela `TITULOS_TEMPLATES`:**
  - `ID_TEMPLATE INTEGER NOT NULL PRIMARY KEY`
  - `NOME VARCHAR(100) NOT NULL`
  - `CATEGORIA VARCHAR(30) NOT NULL` (`LOWER_THIRD`, `VERSICULO`, `WMB_CITACAO`, `HINO_LETRA`, `TIMER`, `TICKER`, `CARD_AVISO`)
  - `LAYOUT_JSON BLOB SUB_TYPE TEXT` (posições, fontes, cores, bordas, animações In/Out)
  - `CANAL_PADRAO INTEGER DEFAULT 3`
  - `DURACAO_AUTO_SEG INTEGER DEFAULT 0`
- **Nova tabela `TITULOS_DATA_BINDING`:**
  - `ID_BINDING INTEGER NOT NULL PRIMARY KEY`
  - `ID_TEMPLATE INTEGER NOT NULL`
  - `CAMPO_CHAVE VARCHAR(50) NOT NULL` (`TITULO`, `SUBTITULO`, `CORPO`, `CONTADOR`)
  - `ORIGEM_TIPO VARCHAR(30) NOT NULL` (`BIBLIA`, `WMB_PARAGRAFOS`, `HINOS`, `DESTAQUES`, `TEXTO_TXT`, `JSON_URL`, `RSS_URL`, `CRONOMETRO`)
  - `ORIGEM_PARAM VARCHAR(500)`
  - `INTERVALO_SYNC_SEG INTEGER DEFAULT 5`

#### Release 11 (`1.1.0`) — Gravação Local, Streaming Multi-Destino & MultiView
- **Nova tabela `STREAM_PERFIS`:**
  - `ID_PERFIL INTEGER NOT NULL PRIMARY KEY`, `NOME VARCHAR(80) NOT NULL`, `DESTINO_TIPO VARCHAR(20) NOT NULL` (`RTMP`, `RTMPS`, `SRT`, `ARQUIVO`), `URL_SERVIDOR VARCHAR(400)`, `CHAVE_ENC VARCHAR(300)`, `RESOLUCAO VARCHAR(20) DEFAULT '1920x1080'`, `FPS INTEGER DEFAULT 30`, `BITRATE_KBPS INTEGER DEFAULT 4500`, `ATIVO CHAR(1) DEFAULT 'S'`
- **Nova tabela `MULTIVIEW_CAMADAS`:**
  - `ID_CAMADA INTEGER NOT NULL PRIMARY KEY`, `ID_MATERIA_PAI INTEGER NOT NULL`, `INDICE_CAMADA INTEGER NOT NULL` (1..10), `ID_MATERIA_FONTE INTEGER`, `ORIGEM_DINAMICA VARCHAR(30)`, `POS_X_PCT INTEGER`, `POS_Y_PCT INTEGER`, `LARGURA_PCT INTEGER`, `ALTURA_PCT INTEGER`, `CROP_LEFT_PCT INTEGER DEFAULT 0`, `CROP_RIGHT_PCT INTEGER DEFAULT 0`, `OPACIDADE INTEGER DEFAULT 255`, `VISIVEL CHAR(1) DEFAULT 'S'`

#### Release 12 (`1.1.1`) — Automação, Shortcuts, MIDI/Tally & Controle PTZ
- **Nova tabela `ATALHOS_MAPEAMENTO`:**
  - `ID_ATALHO INTEGER NOT NULL PRIMARY KEY`, `ORIGEM_TIPO VARCHAR(20) NOT NULL` (`TECLADO`, `MIDI_NOTE`, `MIDI_CC`, `HTTP_API`), `CODIGO_ENTRADA VARCHAR(80) NOT NULL`, `ACAO_COMANDO VARCHAR(60) NOT NULL`, `ALVO_INPUT INTEGER DEFAULT 0`, `PARAMETRO VARCHAR(200)`, `ATIVO CHAR(1) DEFAULT 'S'`
- **Nova tabela `PTZ_CAMERAS` e `PTZ_PRESETS`:**
  - `PTZ_CAMERAS`: `ID_CAMERA`, `NOME`, `PROTOCOLO` (`VISCA_UDP`, `VISCA_TCP`, `HTTP_CGI`, `UVC`), `IP_HOST`, `PORTA`, `USUARIO`, `SENHA_ENC`, `ID_MATERIA_VINCULADA`.
  - `PTZ_PRESETS`: `ID_PRESET`, `ID_CAMERA`, `NUMERO_SLOT`, `NOME_POSICAO` (ex.: `Pulpito`, `Altar`, `Coro`, `Geral`), `PAN`, `TILT`, `ZOOM`, `VELOCIDADE`.

---

## 6. Roadmap de Implementação por Releases no `Letras Utility`

### Fase 1 — Release 9 (`1.0.8`): Áudio Real, Entradas Ao Vivo e Presets de Culto
**Objetivo:** Eliminar simulações no mixer atual e transformar o módulo `uFormMaterias.pas` em um switcher de culto capaz de misturar arquivos, câmeras, janelas e áudio real.

1. **Unit Nova `uAudioMixer.pas` (Substituição do VU Simulado):**
   - Implementar leitura real de pico L/R via **Windows Core Audio (WASAPI)** (`IMMDeviceEnumerator`, `IAudioMeterInformation` em `AudioClient`/`EndpointVolume`) ou `bass.dll` (x86) / `bassasio.dll` (x86).
   - Substituir `Random(35)` / `Random(45)` em `TFormMaterias.tmrAudioVUTimer` pelos valores reais normalizados (`0.0..1.0`) com queda suave (*peak hold decay*).
   - Implementar roteamento **Master + Bus A (Monitor/Fones) + Bus B (Stream)**, controle individual de ganho em dB, **Solo (PFL)** e **AFV (Audio-Follows-Video)** sincronizado no momento do `Cut`/`Fade`/`T-Bar`.
2. **Unit Nova `uCaptureDevice.pas` (Câmeras UVC/HDMI e Captura de Janela/Tela):**
   - Enumerar dispositivos DirectShow (`CLSID_VideoInputDeviceCategory` via `ICreateDevEnum`) e integrá-los como um `TDirectShowPlayer` ao vivo em `uDirectShowPlayer.pas`.
   - Captura de Janela/Monitor específica (ex.: PowerPoint aberto sem sair da tela de operação, ou janela do Zoom/Meet) via `PrintWindow` / `BitBlt` em thread de captura com cadência configurável (`DefaultFps`), permitindo transição limpa do slide de hino para vídeo/imagem sem piscar a área de trabalho.
3. **Presets de Culto (`CULTOS_PRESETS`):**
   - Salvar e restaurar o conjunto completo de matérias, volumes, pontos Mark In/Out, estado de Loop/AutoNext e atribuições de Overlay para cultos específicos (ex.: *Culto Quarta-Feira*, *Culto Domingo Manhã*, *Santa Ceia*).

### Fase 2 — Release 10 (`1.0.9`): Motor de Títulos GC / Lower-Thirds Dinâmicos & Chroma Key
**Objetivo:** Trazer o poder dos `GT Titles`, `GT Timers`, `GT Tickers` e `DataSources` do vMix diretamente para o contexto do culto (Bíblia, Mensagens WMB, Hinos e Avisos).

1. **Evolução de `uTransicao.pas` (`TOverlayCanalVMix` com Alpha Per-Pixel Real):**
   - Migrar a renderização das janelas de overlay de `SetLayeredWindowAttributes(..., LWA_ALPHA)` (transparência uniforme retangular) para **`UpdateLayeredWindow` com `BLENDFUNCTION` (`AC_SRC_ALPHA`)** sobre `TBitmap` 32bpp premultiplicado desenhado via **GDI+ (`gdiplus.dll`)** (já usado pelo projeto via `CarregarImagemGdiPlus`).
   - Isso habilita cantos arredondados reais sem serrilhado, sombras suaves, gradientes translúcidos, animações de entrada/saída (`SlideInLeft`, `FadeScale`, `RevealBar`) e exibição de imagens PNG com transparência nativa.
2. **Unit Nova `uGtTitler.pas` (DataSources Nativos do Culto):**
   - Ligação direta (1 clique) nos formulários existentes:
     - `uFormBibliaMens.pas` -> botão **"Enviar para Overlay 3 (Lower-Third)"**: projeta referência + texto do versículo ARC ou parágrafo de William Marrion Branham (`WMB_PARAGRAFOS`) sobre câmera ou vídeo de fundo, sem interromper o Program!
     - `uFormHinos.pas` -> projeção de estrofe de hino em terço inferior sobre vídeo de louvor.
     - `uFormDestaques.pas` -> exibição de avisos ou cronômetro regressivo de pré-culto (`GT Timer`) e barra rolante (`GT Ticker`).
     - DataSource externo via `TIdHTTP`: leitura periódica de `.txt`, `.json` ou `.rss` conforme `TITULOS_DATA_BINDING`.
3. **Chroma Key / Luma Key em Tempo Real:**
   - Para mídia/câmera/vídeo de letra com fundo verde ou preto, aplicar filtro de máscara de cor (`RGB` + tolerância configurável) no compositor ou filtro DirectShow customizado antes de compor no `TFormExibicao`.

### Fase 3 — Release 11 (`1.1.0`): Compositor MultiView, Transições Avançadas e Stingers
**Objetivo:** Superar a limitação de snapshot estático em `uTransicao.pas` e oferecer composições multi-camada estilo `VirtualSets` / `MultiView`.

1. **Compositor de Camadas `MULTIVIEW_CAMADAS`:**
   - Cada Input em `MATERIAS` passa a poder compor até 10 camadas (`Z-order` configurável com `PosX%`, `PosY%`, `W%`, `H%`, `Crop` e borda):
     - *Template Igreja 1 (Pregação + Versículo):* Fundo temático + Câmera do Pregador à esquerda + Card de Versículo/Parágrafo WMB à direita.
     - *Template Igreja 2 (Libras PIP):* Slide/Vídeo em tela cheia + Câmera do Intérprete de Libras em PIP ajustável.
2. **Transições Dinâmicas e Stinger:**
   - Ampliar `TVMixTransitionStyle` em `uTransicao.pas` para: `vtsFade`, `vtsWipeH`, `vtsWipeV`, `vtsCut`, `vtsSlideH`, `vtsZoom`, `vtsStinger`.
   - **Stinger:** Reproduzir um clipe curto (ex.: logo animada da igreja *Somente Crer*) no `TOverlayPreto` ou overlay superior, disparando a troca Preview -> Program exatamente no milissegundo do ponto de corte (`StingerCutPointMs` configurado no perfil).
   - **Substituição progressiva do `BitBlt` estático:** Para transições entre dois vídeos simultâneos, usar renderização dual-surface em **Direct3D 9** (`IDirect3DDevice9` / `EVR Presenter`) ou `VMR9` / `EVR` mixer, permitindo crossfade de vídeo em movimento sem congelar o frame anterior.

### Fase 4 — Release 12 (`1.1.1`): Gravação Local, Streaming Multi-Destino e Ponte IP (NDI/OMT)
**Objetivo:** Permitir gravar e transmitir o culto diretamente pelo `Letras Utility` ou enviar o telão via rede local para outra estação de transmissão.

1. **Unit Nova `uStreamRecorder.pas` (Orquestrador FFmpeg):**
   - Captura do vídeo composto da saída Program (`TFormExibicao` / áudio do barramento selecionado) enviada para `ffmpeg.exe` via pipe/GDIgrab/DirectShow virtual source.
   - Suporte simultâneo a gravação local (`MP4 H.264/AAC` ou `MKV` seguro contra queda de energia) e transmissão **RTMP/RTMPS/SRT** para múltiplos alvos (YouTube, Facebook, Restream, Vimeo, MinistérioTV) usando perfis de `STREAM_PERFIS`.
   - Monitoramento em tempo real (lendo `stderr` do `ffmpeg.exe`): FPS atual, bitrate (`kbps`), tempo no ar (`ON AIR`), quadros perdidos (*dropped frames*) e reconexão automática.
2. **Unit Nova `uNdiOmtBridge.pas` (Ponte Rede Local NDI / OMT):**
   - Processo auxiliar isolado (`BridgeExePath` lido de `LetrasConfig.ini`) comunicando via Shared Memory (`CreateFileMapping`) e Named Pipe para publicar o sinal do Telão/Program como fonte **NDI** ou **OMT** na rede da igreja, e opcionalmente receber câmeras/fontes NDI da rede como inputs no `uFormMaterias.pas`.

### Fase 5 — Release 13 (`1.1.2`): Web Controller, API REST, Shortcuts, MIDI e Câmeras PTZ
**Objetivo:** Permitir operação remota por tablet/celular no púlpito ou mesa de som, atalhos físicos e controle de câmeras robóticas.

1. **Unit Nova `uWebController.pas` (Servidor HTTP/API usando `Indy`):**
   - `TIdHTTPServer` rodando em thread dedicada (porta configurável em `[WEB_CONTROLLER]`), servindo uma SPA HTML5 leve e endpoints REST compatíveis com automações externas:
     - `GET /api/state` (retorna JSON com Input em Preview, Input em Program, estado dos Overlays 1..4, estado de gravação/stream, tempo restante do vídeo).
     - `POST /api/action?Function=Cut|Fade|OverlayInput1|NextVerse|NextHinoSlide|StartStopRecording&Input=N`
   - Autenticação por PIN configurável (`AccessPinHash` com SHA-256 usando `uCriptografia.pas`).
2. **Unit Nova `uShortcutsMidi.pas`:**
   - Mapeamento configurável (`ATALHOS_MAPEAMENTO`) para teclas de atalho globais (`RegisterHotKey`), mensagens **MIDI** (`midiInOpen` de `winmm.dll` para controladoras tipo AKAI/Launchpad/Behringer) e gatilhos HTTP (compatível com Elgato Stream Deck via HTTP requests).
   - **Tally Lights:** Endpoint WebSocket/HTTP SSE informando qual input está `PROGRAM` (vermelho) e `PREVIEW` (âmbar/verde) para tablets/ESP32 nas câmeras.
3. **Unit Nova `uPtzControl.pas`:**
   - Controle Pan / Tilt / Zoom / Speed e disparo de presets (`PTZ_PRESETS`) via **VISCA over IP (UDP)** (`TIdUDPClient`) ou **HTTP CGI** (Sony, PTZOptics, Panasonic, câmeras IP da igreja), integrado diretamente nos cards de câmera em `uFormMaterias.pas`.

---

## 7. Contratos de Implementação (Pascal Delphi 7 — Base de Referência)

Abaixo estão os contratos estruturais prontos para adoção incremental nas units do projeto, com todas as referências externas parametrizadas via `LetrasConfig.ini`:

```pascal
unit uVMixContracts;

interface

uses
  Windows, Classes, Graphics;

type
  TVMixInputSubType = (
    istArquivo,
    istCameraDirectShow,
    istCapturaJanela,
    istCapturaMonitor,
    istBrowserOffscreen,
    istNdiOmtRemote,
    istAudioOnly,
    istCorSolida
  );

  TVMixTransitionStyleEx = (
    vtsFade,
    vtsWipeH,
    vtsWipeV,
    vtsCut,
    vtsSlideH,
    vtsZoom,
    vtsStinger
  );

  TAudioBusMetrics = record
    PeakLeft: Single;       // 0.0 .. 1.0 real (WASAPI / BASS)
    PeakRight: Single;      // 0.0 .. 1.0 real
    VolumePct: Integer;     // 0 .. 100
    Muted: Boolean;
    FollowsVideo: Boolean;  // AFV
    SoloPFL: Boolean;
    BusMask: Byte;          // Bit 0=Master, Bit 1=BusA, Bit 2=BusB
  end;

  TGtTitlePayload = record
    TemplateId: Integer;
    OverlayChannel: Integer; // 1..4
    Titulo: string;
    Subtitulo: string;
    Corpo: string;
    Referencia: string;      // Ex: "Joao 3:16 (ARC)" ou "A Fe Perfeita §42"
    AutoHideSeg: Integer;
  end;

  TVMixRuntimeConfig = record
    FFmpegExePath: string;
    FFprobeExePath: string;
    IpBridgeExePath: string;
    IpBridgePipeName: string;
    AudioEngine: string;
    MasterAudioDeviceId: string;
    MonitorAudioDeviceId: string;
    WebControllerEnabled: Boolean;
    WebBindHost: string;
    WebPort: Integer;
    PtzDefaultProtocol: string;
    PtzDefaultPort: Integer;
  end;

  IVMixAudioMeter = interface
    ['{7B4B6C21-2A93-4F2C-9F6A-3E19B91A0001}']
    function Inicializar(const ADeviceId: string; out AErro: string): Boolean;
    function ObterNiveisPico(out ALeft, ARight: Single): Boolean;
    procedure Encerrar;
  end;

  IVMixTitleOverlayRenderer = interface
    ['{7B4B6C21-2A93-4F2C-9F6A-3E19B91A0002}']
    procedure RenderizarAlpha32(const APayload: TGtTitlePayload; ABmp32: TBitmap);
    procedure AplicarLayeredWindow(AHwnd: HWND; ABmp32: TBitmap; AAlphaGlobal: Byte);
  end;

implementation

end.
```

---

## 8. Matriz de Priorização para o Contexto do Culto (*Somente Crer*)

| Prioridade | Release | Funcionalidade Inspirada no vMix 29 | Impacto Operacional Direto no Culto |
|---|---|---|---|
| **P0 (Imediata)** | **9 (`1.0.8`)** | Mixer de Áudio Real (WASAPI/AFV) + Captura Câmera/Janela + Presets de Culto | Elimina VU falso (`Random`), permite capturar slides/câmeras sem sair do app e carregar o roteiro do culto em 1 clique. |
| **P1 (Alta)** | **10 (`1.0.9`)** | Lower-Thirds Dinâmicos Alpha 32bpp (`UpdateLayeredWindow`) + DataSource Bíblia/WMB/Hinos + Cronômetro | Projeta versículos ARC, citações WMB e cronômetros sobre o vídeo ao vivo sem trocar a cena principal. |
| **P2 (Alta)** | **11 (`1.1.0`)** | MultiView (Pregador + Versículo / Libras PIP) + Transição Stinger + Chroma Key | Eleva o padrão visual do telão e da transmissão com layouts prontos e vinhetas animadas. |
| **P3 (Média)** | **12 (`1.1.1`)** | Gravação MP4/MKV + Streaming Multi-Destino (`FFmpeg`) + Ponte NDI/OMT | Permite gravar/transmitir cultos diretamente ou enviar a saída do telão pela rede para o OBS/ilha de vídeo. |
| **P4 (Complementar)** | **13 (`1.1.2`)** | Web Controller (Tablet/Celular) + API REST + Shortcuts/MIDI + Controle PTZ | Permite operação móvel por obreiros e controle direto de câmeras robóticas do templo. |

---

## 9. Verificação e Build do Projeto Alvo

Para compilar o `Letras Utility` após a implementação de cada release prevista neste REA (usando o compilador Win32 oficial documentado em `README.md` e `LetrasUtility.dof`):

```powershell
& "C:\Program Files (x86)\Borland\Delphi7\Bin\dcc32.exe" -B -U"C:\Program Files (x86)\Borland\Delphi7\lib;C:\ibo5_12_5_3125_Source\lib\d7\Win32\Release" LetrasUtility.dpr
```

**Critério de sucesso:** `dcc32.exe` encerra com código `0`, gera `LetrasUtility.exe` atualizado e, no primeiro login após o build, `ExecutarAtualizacaoReleases` (`uAtualizaRelease.pas`) aplica as DDL incrementais no Firebird 2.5 registrando o status `SUCESSO` em `CONTROLE_RELEASES`, `CONTROLE_VERSAO` e `Releases.log`.
