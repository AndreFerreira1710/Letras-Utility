unit uFormBuscaLetraWeb;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ShellAPI, WinInet, uWebButton, uWebLabel, uWebPanel,
  uWebInput, uWebToggle, uWebListBox, uLetraWebProvedores;

const
  WM_WEB_BUSCA_DONE = WM_APP + 245;
  WM_WEB_LETRA_DONE = WM_APP + 246;

type
  { Hino do acervo local (tabela HINOS), para o aviso "ja existe no seu acervo" (I7). }
  TItemAcervoLocal = record
    IdHino: Integer;
    Numero: Integer;
    Titulo: string;
    Autor: string;
    Pasta: string;
    ChaveTitulo: string;
  end;

  TEstrofePreviewWeb = record
    Titulo: string;
    Texto: string;
    EhCoro: Boolean;
  end;

  TFormBuscaLetraWeb = class(TForm)
    pnlHeader: TWebPanel;
    lblTituloForm: TWebLabel;
    lblSubTitulo: TWebLabel;
    pnlBarraBusca: TWebPanel;
    pnlBadgeWeb: TWebPanel;
    edtBuscaWeb: TWebEdit;
    btnPesquisarWeb: TWebButton;
    chkLetrasMusBr: TWebToggle;
    chkFonteLetrasComBr: TWebToggle;
    chkFonteHarpa: TWebToggle;
    chkFonteVagalume: TWebToggle;
    chkFonteGenius: TWebToggle;
    chkFonteLrcLib: TWebToggle;
    pnlCorpo: TWebPanel;
    pnlEsquerda: TWebPanel;
    pnlHeaderResultados: TWebPanel;
    lblTotalResultados: TLabel;
    lstResultados: TWebListBox;
    pnlDireita: TWebPanel;
    pnlHeaderPreview: TWebPanel;
    lblTituloSelecionado: TLabel;
    lblMetaSelecionado: TLabel;
    btnAlternarEdicao: TWebButton;
    pnlOpcoesPreview: TWebPanel;
    chkDetectarCoro: TWebToggle;
    chkDuasLinhasSlide: TWebToggle;
    lstPreviewEstrofes: TWebListBox;
    mmoEdicaoManual: TWebMemo;
    pnlRodape: TWebPanel;
    lblDicaRodape: TWebLabel;
    btnAbrirNavegador: TWebButton;
    btnUsarLetra: TWebButton;
    btnFechar: TWebButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtBuscaWebKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnPesquisarWebClick(Sender: TObject);
    procedure FonteToggleClick(Sender: TObject);
    procedure lstResultadosDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure lstResultadosClick(Sender: TObject);
    procedure lstResultadosDblClick(Sender: TObject);
    procedure lstResultadosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure lstPreviewEstrofesMeasureItem(Control: TWinControl; Index: Integer;
      var Height: Integer);
    procedure lstPreviewEstrofesDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure OpcoesFormatacaoClick(Sender: TObject);
    procedure btnAlternarEdicaoClick(Sender: TObject);
    procedure btnAbrirNavegadorClick(Sender: TObject);
    procedure btnUsarLetraClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
  private
    FResultados: array of TResultadoLetraWeb;
    FEstrofesPreview: array of TEstrofePreviewWeb;
    FTermoInicial: string;
    FTituloEscolhido: string;
    FAutorEscolhido: string;
    FLetraEscolhida: string;
    FFormatarDuasLinhas: Boolean;
    FBuscaGeneration: Integer;
    FBuscaEmAndamento: Boolean;
    FConsulta: TConsultaHino;
    FBuscasPendentes: Integer;
    FBuscaFinalizada: Boolean;
    FFontesAtrasadas: Integer;
    FTimerBusca: TTimer;
    FProximoId: Integer;
    FFavoritos: TStringList;
    FAcervo: array of TItemAcervoLocal;
    FAcervoCarregado: Boolean;
    FUsuarioEscolheu: Boolean;
    FPastaCache: string;
    FTogglesFonte: array of TWebToggle;
    FIdsFonte: array of string;
    FCarregandoFontes: Boolean;
    procedure RegistrarToggleFonte(AToggle: TWebToggle; const AId: string);
    procedure CarregarFontesSalvas;
    procedure SalvarFontes;
    procedure AtualizarBadgeFontes;
    function ProvedoresAtivos: string;
    function AlgumaFonteComPesquisaAtiva: Boolean;
    procedure WMWebBuscaDone(var Msg: TMessage); message WM_WEB_BUSCA_DONE;
    procedure WMWebLetraDone(var Msg: TMessage); message WM_WEB_LETRA_DONE;
    procedure ExecutarPesquisaWeb;
    procedure PesquisarTermo(const ATermo: string);
    procedure TimerBuscaTimer(Sender: TObject);
    procedure MesclarResultadosWeb(const AItems: array of TResultadoLetraWeb);
    procedure ReordenarResultados;
    procedure AtualizarListaResultados;
    procedure AtualizarCabecalhoResultados;
    procedure FinalizarBusca(APorTempo: Boolean);
    procedure RemoverSugestoes;
    function ContarTipo(ATipo: TTipoResultadoWeb): Integer;
    function IndicePorId(AId: Integer): Integer;
    procedure IniciarCargaLetra(AIndex: Integer);
    procedure PreCarregarLetras;
    procedure CarregarAcervoLocal;
    procedure PesquisarAcervoLocal;
    procedure CarregarLetraDoAcervo(AIndex: Integer);
    procedure CarregarFavoritos;
    procedure RegistrarFavorito(const AArtista: string);
    procedure AcionarItemSelecionado;
    procedure CarregarLetraDoItem(AIndex: Integer);
    procedure AplicarLetraNaPreview(AIndex: Integer; const ALetraObtida, AFonteLetra: string;
      AReconstruida: Boolean);
    procedure MostrarLetraIndisponivel(AIndex: Integer);
    procedure MontarEstrofesPreview(const ALetraBase: string);
    function GerarTextoFinalParaGerador: string;
    function ReconstruirEstrofesLetrasMusBr(const ALetraSolr: string): string;
  public
    property TermoInicial: string read FTermoInicial write FTermoInicial;
    property TituloEscolhido: string read FTituloEscolhido;
    property AutorEscolhido: string read FAutorEscolhido;
    property LetraEscolhida: string read FLetraEscolhida;
    property FormatarDuasLinhas: Boolean read FFormatarDuasLinhas;
  end;

var
  FormBuscaLetraWeb: TFormBuscaLetraWeb;

implementation

uses IniFiles, IB_Components, IB_Access, uWebDialog, uFormAguarde, uTextoUtils, udmDados;

{$R *.dfm}

function NormalizarParaComparacao(const S: string): string;
var
  I: Integer;
  C: Char;
begin
  Result := '';
  for I := 1 to Length(S) do
  begin
    C := UpCase(S[I]);
    if C in ['A'..'Z', '0'..'9', #192..#255] then
      Result := Result + C;
  end;
end;

function PalavraMeioDeLinhaSagrada(const APalavra: string): Boolean;
var
  P: string;
  I: Integer;
begin
  P := '';
  for I := 1 to Length(APalavra) do
    if not (APalavra[I] in ['"', '''', '(', ')', '!', '?', ',', ';', ':', '.']) then
      P := P + APalavra[I];

  P := AnsiUpperCase(P);
  Result :=
    (P = 'ELE') or (P = 'SEU') or (P = 'SUA') or (P = 'SEUS') or (P = 'SUAS') or
    (P = 'TU') or (P = 'TUA') or (P = 'TEU') or (P = 'TEUS') or (P = 'TUAS') or
    (P = 'TI') or (P = 'DEUS') or (P = 'JESUS') or (P = 'SENHOR') or (P = 'CRISTO') or
    (P = 'PAI') or (P = 'SALVADOR') or (P = 'ESP'#205'RITO') or (P = 'ESPIRITO') or
    (P = 'LUZ') or (P = 'GL'#211'RIA') or (P = 'GLORIA') or (P = 'SANTA') or
    (P = 'SANTO') or (P = 'FACE') or (P = 'FILHO') or (P = 'ISRAEL') or
    (P = 'SI'#195'O') or (P = 'REI') or (P = 'CORDEIRO') or (P = 'CRIADOR');
end;

function EhLetraMaiusculaPT(C: Char): Boolean;
begin
  Result := (C in ['A'..'Z']) or (C in [#192..#221]);
end;

type
  { Resultado da pesquisa de UM provedor (I5: cada site responde sozinho). }
  TWebBuscaPayload = class
  public
    ProvedorId: string;
    Items: array of TResultadoLetraWeb;
    ErroMsg: string;
  end;

  TWebBuscaThread = class(TThread)
  private
    FOwnerWnd: HWND;
    FGeneration: Integer;
    FProvedorId: string;
    FTermo: string;
    function DevePararBusca: Boolean;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwnerWnd: HWND; AGeneration: Integer; const AProvedorId, ATermo: string);
  end;

  TWebLetraPayload = class
  public
    ItemId: Integer;
    LetraBruta: string;
    FonteLetra: string;
    EstrofesReconstruidas: Boolean;
  end;

  TWebLetraThread = class(TThread)
  private
    FOwnerWnd: HWND;
    FGeneration: Integer;
    FItem: TResultadoLetraWeb;
    FProvedoresAtivos: string;
    FPastaCache: string;
    FFalhasRede: Integer;
    function PodeContinuar: Boolean;
    procedure ContarResultadoRede;
    function Ativo(AProv: TProvedorLetra): Boolean;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwnerWnd: HWND; AGeneration: Integer; const AItem: TResultadoLetraWeb;
      const AProvedoresAtivos, APastaCache: string);
  end;

constructor TWebBuscaThread.Create(AOwnerWnd: HWND; AGeneration: Integer;
  const AProvedorId, ATermo: string);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FOwnerWnd := AOwnerWnd;
  FGeneration := AGeneration;
  FProvedorId := AProvedorId;
  FTermo := ATermo;
  Resume;
end;

function TWebBuscaThread.DevePararBusca: Boolean;
begin
  Result := Terminated or (not IsWindow(FOwnerWnd));
end;

procedure TWebBuscaThread.Execute;
var
  Lista: TListaResultadosWeb;
  Payload: TWebBuscaPayload;
  Prov: TProvedorLetra;
  I: Integer;
begin
  Payload := TWebBuscaPayload.Create;
  Payload.ProvedorId := FProvedorId;
  Lista := TListaResultadosWeb.Create;
  try
    Prov := ProvedorLetraPorId(FProvedorId);
    if Prov <> nil then
    try
      { Um site fora do ar ou que mudou de formato nao derruba os outros }
      Prov.Pesquisar(FTermo, Lista, DevePararBusca);
    except
      on E: Exception do
      begin
        Payload.ErroMsg := E.Message;
        LogBuscaWeb('Pesquisa em ' + Prov.Nome + ' falhou: ' + E.Message);
      end;
    end;
    SetLength(Payload.Items, Lista.Count);
    for I := 0 to Lista.Count - 1 do
      Payload.Items[I] := Lista.Items[I];
  finally
    Lista.Free;
  end;

  if (not Terminated) and IsWindow(FOwnerWnd) then
  begin
    if not PostMessage(FOwnerWnd, WM_WEB_BUSCA_DONE, WPARAM(FGeneration), LPARAM(Payload)) then
      Payload.Free;
  end
  else
    Payload.Free;
end;

constructor TWebLetraThread.Create(AOwnerWnd: HWND; AGeneration: Integer;
  const AItem: TResultadoLetraWeb; const AProvedoresAtivos, APastaCache: string);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FOwnerWnd := AOwnerWnd;
  FGeneration := AGeneration;
  FItem := AItem;
  { O array de fontes e compartilhado com o form: copia propria para a thread }
  FItem.Fontes := Copy(AItem.Fontes, 0, Length(AItem.Fontes));
  FProvedoresAtivos := AProvedoresAtivos;
  FPastaCache := APastaCache;
  Resume;
end;

function TWebLetraThread.PodeContinuar: Boolean;
begin
  { Duas falhas de conexao seguidas = sem internet: nao insiste em mais URLs
    (cada tentativa pode levar ate 10 s). }
  Result := (not Terminated) and IsWindow(FOwnerWnd) and (FFalhasRede < 2);
end;

procedure TWebLetraThread.ContarResultadoRede;
begin
  if UltimoStatusHttp = 0 then
    Inc(FFalhasRede)
  else
    FFalhasRede := 0;
end;

function TWebLetraThread.Ativo(AProv: TProvedorLetra): Boolean;
begin
  Result := (AProv <> nil) and (Pos(';' + AProv.Id + ';', FProvedoresAtivos) > 0);
end;

{ Ordem de busca da letra:
  0. cache em disco (letra ja baixada nos ultimos 30 dias);
  1. letra ja recebida com quebras de linha reais na pesquisa;
  2. paginas de cada site onde o hino foi encontrado (I3: varias fontes);
  3. sites com letra original pelo endereco "artista/musica" (Vagalume,
     letras.com.br), testando slugs alternativos;
  4. sites com letra original pesquisando titulo + artista (letras.com.br,
     Harpa, Genius, LRCLIB), so aceitando o mesmo hino;
  5. letra "achatada" do letras.mus.br que veio na pesquisa;
  6. letras.mus.br de novo, so com o mesmo hino/artista.
  Nos itens 5 e 6 as estrofes sao reconstruidas por heuristica. }
procedure TWebLetraThread.Execute;
var
  LetraObtida, Fonte: string;
  Reconstruida, DoCache: Boolean;
  Payload: TWebLetraPayload;
  Artistas, Musicas, Tmp: TStringList;
  Prov: TProvedorLetra;
  ItemFonte: TResultadoLetraWeb;
  I, A, M, K: Integer;

  procedure JuntarSemRepetir(AOrigem, ADestino: TStrings; AMaximo: Integer);
  var
    J: Integer;
  begin
    for J := 0 to AOrigem.Count - 1 do
      if (ADestino.IndexOf(AOrigem[J]) < 0) and (ADestino.Count < AMaximo) then
        ADestino.Add(AOrigem[J]);
  end;

begin
  Payload := TWebLetraPayload.Create;
  Payload.ItemId := FItem.Id;
  LetraObtida := '';
  Fonte := '';
  Reconstruida := False;
  DoCache := False;
  FFalhasRede := 0;
  Artistas := TStringList.Create;
  Musicas := TStringList.Create;
  Tmp := TStringList.Create;
  try
    try
      { 0. Cache }
      if LerCacheLetra(FPastaCache, FItem, LetraObtida, Fonte, Reconstruida) then
        DoCache := True;

      { 1. Letra com quebras que veio na pesquisa }
      if (LetraObtida = '') and (FItem.LetraBruta <> '') and (Pos(#10, FItem.LetraBruta) > 0) then
      begin
        LetraObtida := FItem.LetraBruta;
        if FItem.FonteLetra <> '' then
          Fonte := FItem.FonteLetra
        else
          Fonte := FItem.FonteBadge;
      end;

      { 2. Pagina de cada site onde o hino foi encontrado }
      if LetraObtida = '' then
        for K := 0 to High(FItem.Fontes) do
        begin
          if not PodeContinuar then Break;
          Prov := ProvedorLetraPorId(FItem.Fontes[K].ProvedorId);
          if Prov = nil then Continue;
          ItemFonte := FItem;
          ItemFonte.ProvedorId := FItem.Fontes[K].ProvedorId;
          ItemFonte.UrlCompleta := FItem.Fontes[K].Url;
          ItemFonte.ArtistaSlug := FItem.Fontes[K].ArtistaSlug;
          ItemFonte.MusicaSlug := FItem.Fontes[K].MusicaSlug;
          LetraObtida := Prov.LetraDoProprioItem(ItemFonte);
          ContarResultadoRede;
          if LetraObtida <> '' then
          begin
            Fonte := Prov.Nome;
            Break;
          end;
        end;

      { 3. Endereco "artista/musica" em outros sites (slugs de todas as fontes) }
      if LetraObtida = '' then
      begin
        MontarSlugsArtistaCandidatos(FItem.ArtistaSlug, Tmp);
        JuntarSemRepetir(Tmp, Artistas, 3);
        MontarSlugsMusicaCandidatos(FItem.MusicaSlug, FItem.Titulo, Tmp);
        JuntarSemRepetir(Tmp, Musicas, 3);
        for K := 0 to High(FItem.Fontes) do
        begin
          MontarSlugsArtistaCandidatos(FItem.Fontes[K].ArtistaSlug, Tmp);
          JuntarSemRepetir(Tmp, Artistas, 3);
          MontarSlugsMusicaCandidatos(FItem.Fontes[K].MusicaSlug, FItem.Titulo, Tmp);
          JuntarSemRepetir(Tmp, Musicas, 3);
        end;

        if Artistas.Count > 0 then
          for I := 0 to ProvedoresLetraCount - 1 do
          begin
            Prov := ProvedorLetra(I);
            if (not Ativo(Prov)) or (Prov.Qualidade <> qlOriginal) then Continue;
            for A := 0 to Artistas.Count - 1 do
            begin
              for M := 0 to Musicas.Count - 1 do
              begin
                if not PodeContinuar then Break;
                LetraObtida := Prov.LetraPorSlug(Artistas[A], Musicas[M]);
                ContarResultadoRede;
                if LetraObtida <> '' then Break;
              end;
              if (LetraObtida <> '') or (not PodeContinuar) then Break;
            end;
            if LetraObtida <> '' then
            begin
              Fonte := Prov.Nome;
              Break;
            end;
          end;
      end;

      { 4. Titulo + artista em sites com letra original }
      if LetraObtida = '' then
        for I := 0 to ProvedoresLetraCount - 1 do
        begin
          if not PodeContinuar then Break;
          Prov := ProvedorLetra(I);
          if (not Ativo(Prov)) or (Prov.Qualidade <> qlOriginal) then Continue;
          LetraObtida := Prov.LetraPorTituloArtista(FItem.Titulo, FItem.Autor, FItem.ArtistaSlug);
          ContarResultadoRede;
          if LetraObtida <> '' then
          begin
            Fonte := Prov.Nome;
            Break;
          end;
        end;

      { 5. Letra achatada recebida na pesquisa }
      if (LetraObtida = '') and (FItem.LetraBruta <> '') then
      begin
        LetraObtida := FItem.LetraBruta;
        Fonte := FItem.FonteBadge;
        Reconstruida := True;
      end;

      { 6. Sites que so tem a letra achatada }
      if LetraObtida = '' then
        for I := 0 to ProvedoresLetraCount - 1 do
        begin
          if not PodeContinuar then Break;
          Prov := ProvedorLetra(I);
          if (not Ativo(Prov)) or (Prov.Qualidade <> qlAchatada) then Continue;
          LetraObtida := Prov.LetraPorTituloArtista(FItem.Titulo, FItem.Autor, FItem.ArtistaSlug);
          ContarResultadoRede;
          if LetraObtida <> '' then
          begin
            Fonte := Prov.Nome;
            Reconstruida := Pos(#10, LetraObtida) = 0;
            Break;
          end;
        end;
    except
      on E: Exception do
      begin
        LogBuscaWeb('Erro ao obter letra de "' + FItem.Titulo + '": ' + E.Message);
        if (LetraObtida = '') and (FItem.LetraBruta <> '') then
        begin
          LetraObtida := FItem.LetraBruta;
          Fonte := FItem.FonteBadge;
          Reconstruida := Pos(#10, LetraObtida) = 0;
        end;
      end;
    end;
  finally
    Tmp.Free;
    Musicas.Free;
    Artistas.Free;
  end;

  if LetraObtida = '' then
    LogBuscaWeb('Nenhuma fonte trouxe a letra de "' + FItem.Titulo + '" (' + FItem.Autor + ')')
  else if not DoCache then
    GravarCacheLetra(FPastaCache, FItem, LetraObtida, Fonte, Reconstruida);

  Payload.LetraBruta := LetraObtida;
  Payload.FonteLetra := Fonte;
  Payload.EstrofesReconstruidas := Reconstruida;

  if (not Terminated) and IsWindow(FOwnerWnd) then
  begin
    if not PostMessage(FOwnerWnd, WM_WEB_LETRA_DONE, WPARAM(FGeneration), LPARAM(Payload)) then
      Payload.Free;
  end
  else
    Payload.Free;
end;

{ ============================================================================
  Implementacao de TFormBuscaLetraWeb
  ============================================================================ }

procedure TFormBuscaLetraWeb.FormCreate(Sender: TObject);
begin
  DoubleBuffered := True;
  pnlEsquerda.DoubleBuffered := True;
  pnlDireita.DoubleBuffered := True;
  lstResultados.DoubleBuffered := True;
  lstPreviewEstrofes.DoubleBuffered := True;
  SetLength(FResultados, 0);
  SetLength(FEstrofesPreview, 0);
  FTituloEscolhido := '';
  FAutorEscolhido := '';
  FLetraEscolhida := '';
  FFormatarDuasLinhas := True;
  FBuscaGeneration := 0;
  FBuscaEmAndamento := False;
  FBuscaFinalizada := True;
  FProximoId := 1;
  FPastaCache := ExtractFilePath(ParamStr(0)) + 'DATA\cache_letras_web';
  FTimerBusca := TTimer.Create(Self);
  FTimerBusca.Enabled := False;
  FTimerBusca.OnTimer := TimerBuscaTimer;
  FFavoritos := TStringList.Create;
  CarregarFavoritos;

  RegistrarToggleFonte(chkLetrasMusBr, 'letrasmus');
  RegistrarToggleFonte(chkFonteLetrasComBr, 'letrascombr');
  RegistrarToggleFonte(chkFonteHarpa, 'harpa');
  RegistrarToggleFonte(chkFonteVagalume, 'vagalume');
  RegistrarToggleFonte(chkFonteGenius, 'genius');
  RegistrarToggleFonte(chkFonteLrcLib, 'lrclib');
  CarregarFontesSalvas;
end;

procedure TFormBuscaLetraWeb.FormDestroy(Sender: TObject);
begin
  FBuscaGeneration := -1;
  FBuscaEmAndamento := False;
  if FTimerBusca <> nil then
    FTimerBusca.Enabled := False;
  FreeAndNil(FFavoritos);
  SetLength(FResultados, 0);
  SetLength(FEstrofesPreview, 0);
end;

procedure TFormBuscaLetraWeb.FormShow(Sender: TObject);
var
  TermoLimpo: string;
  P: Integer;
begin
  AtualizarBadgeFontes;
  if Trim(FTermoInicial) <> '' then
  begin
    TermoLimpo := Trim(FTermoInicial);
    { Remove prefixo numerico como "015 - " para melhorar a busca na internet }
    P := Pos('-', TermoLimpo);
    if (P > 1) and (P <= 6) and (StrToIntDef(Trim(Copy(TermoLimpo, 1, P - 1)), -1) >= 0) then
      TermoLimpo := Trim(Copy(TermoLimpo, P + 1, MaxInt));
    edtBuscaWeb.Text := TermoLimpo;
    edtBuscaWeb.SelectAll;
    if Trim(edtBuscaWeb.Text) <> '' then
      ExecutarPesquisaWeb;
  end;
  edtBuscaWeb.SetFocus;
end;

procedure TFormBuscaLetraWeb.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    ModalResult := mrCancel;
  end;
end;

procedure TFormBuscaLetraWeb.edtBuscaWebKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    ExecutarPesquisaWeb;
  end
  else if (Key = VK_DOWN) and (lstResultados.Items.Count > 0) then
  begin
    Key := 0;
    lstResultados.SetFocus;
  end;
end;

procedure TFormBuscaLetraWeb.btnPesquisarWebClick(Sender: TObject);
begin
  ExecutarPesquisaWeb;
end;

{ ----------------------------------------------------------------------------
  Fontes (provedores) ligadas/desligadas pelo usuario, salvas no LetrasConfig.ini
  ---------------------------------------------------------------------------- }

const
  SECAO_INI_FONTES = 'BUSCA_LETRA_WEB';

procedure TFormBuscaLetraWeb.RegistrarToggleFonte(AToggle: TWebToggle; const AId: string);
var
  N: Integer;
begin
  if (AToggle = nil) or (ProvedorLetraPorId(AId) = nil) then Exit;
  N := Length(FTogglesFonte);
  SetLength(FTogglesFonte, N + 1);
  SetLength(FIdsFonte, N + 1);
  FTogglesFonte[N] := AToggle;
  FIdsFonte[N] := AId;
end;

procedure TFormBuscaLetraWeb.CarregarFontesSalvas;
var
  Ini: TIniFile;
  I: Integer;
begin
  if (dmDados = nil) or (dmDados.IniFileName = '') then Exit;
  FCarregandoFontes := True;
  try
    try
      Ini := TIniFile.Create(dmDados.IniFileName);
      try
        for I := 0 to High(FTogglesFonte) do
          FTogglesFonte[I].Checked := Ini.ReadBool(SECAO_INI_FONTES, 'Fonte_' + FIdsFonte[I], True);
      finally
        Ini.Free;
      end;
    except
      { INI ilegivel: fica com o padrao do form (todas ligadas) }
    end;
  finally
    FCarregandoFontes := False;
  end;
end;

procedure TFormBuscaLetraWeb.SalvarFontes;
var
  Ini: TIniFile;
  I: Integer;
begin
  if (dmDados = nil) or (dmDados.IniFileName = '') then Exit;
  try
    Ini := TIniFile.Create(dmDados.IniFileName);
    try
      for I := 0 to High(FTogglesFonte) do
        Ini.WriteBool(SECAO_INI_FONTES, 'Fonte_' + FIdsFonte[I], FTogglesFonte[I].Checked);
    finally
      Ini.Free;
    end;
  except
    { Sem permissao de escrita: a escolha vale so para esta sessao }
  end;
end;

function TFormBuscaLetraWeb.ProvedoresAtivos: string;
var
  I: Integer;
begin
  Result := ';';
  for I := 0 to High(FTogglesFonte) do
    if FTogglesFonte[I].Checked then
      Result := Result + FIdsFonte[I] + ';';
end;

function TFormBuscaLetraWeb.AlgumaFonteComPesquisaAtiva: Boolean;
var
  I: Integer;
  Prov: TProvedorLetra;
begin
  Result := False;
  for I := 0 to High(FTogglesFonte) do
  begin
    Prov := ProvedorLetraPorId(FIdsFonte[I]);
    if FTogglesFonte[I].Checked and (Prov <> nil) and Prov.FazPesquisa then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

procedure TFormBuscaLetraWeb.AtualizarBadgeFontes;
var
  I, Ativas: Integer;
begin
  Ativas := 0;
  for I := 0 to High(FTogglesFonte) do
    if FTogglesFonte[I].Checked then
      Inc(Ativas);
  pnlBadgeWeb.Caption := Format('WEB: %d de %d fontes ativas', [Ativas, Length(FTogglesFonte)]);
  if Ativas > 0 then
  begin
    pnlBadgeWeb.Color := $00F5FDEC;
    pnlBadgeWeb.Font.Color := $00465F06;
  end
  else
  begin
    pnlBadgeWeb.Color := $00F1F5F9;
    pnlBadgeWeb.Font.Color := $00475569;
  end;
  pnlBadgeWeb.Invalidate;
end;

procedure TFormBuscaLetraWeb.FonteToggleClick(Sender: TObject);
begin
  if FCarregandoFontes then Exit;
  AtualizarBadgeFontes;
  SalvarFontes;
end;

function TFormBuscaLetraWeb.ReconstruirEstrofesLetrasMusBr(const ALetraSolr: string): string;
var
  S, Parte, EstrofeAcum, PrimPalavra, PalavraLimpa, PalavraAnt, LinhaAtualStr: string;
  Partes, EstrofesBrutas, Tokens, LinhasEstrofe, TodasEstrofes: TStringList;
  P, I, J: Integer;
  EhMaiusc, AntVirgula, AntPontuacaoForte: Boolean;
begin
  Result := '';
  S := Trim(DecodificarUTF8Seguro(ALetraSolr));
  if S = '' then Exit;

  { Se ja vier com quebras de linha reais (ex: Vagalume ou LRCLIB), apenas retorna }
  if Pos(#10, S) > 0 then
  begin
    S := StringReplace(S, #13#10, #10, [rfReplaceAll]);
    S := StringReplace(S, #13, #10, [rfReplaceAll]);
    Result := StringReplace(S, #10, #13#10, [rfReplaceAll]);
    Exit;
  end;

  Partes := TStringList.Create;
  EstrofesBrutas := TStringList.Create;
  Tokens := TStringList.Create;
  LinhasEstrofe := TStringList.Create;
  TodasEstrofes := TStringList.Create;
  try
    { 1. Divide nos espacos duplos '  ' que no Solr do letras.mus.br representam virgula ou quebra de estrofe <p> }
    while S <> '' do
    begin
      P := Pos('  ', S);
      if P > 0 then
      begin
        Parte := Trim(Copy(S, 1, P - 1));
        if Parte <> '' then Partes.Add(Parte);
        Delete(S, 1, P + 1);
        S := TrimLeft(S);
      end
      else
      begin
        Parte := Trim(S);
        if Parte <> '' then Partes.Add(Parte);
        Break;
      end;
    end;

    EstrofeAcum := '';
    for I := 0 to Partes.Count - 1 do
    begin
      Parte := Partes[I];
      if EstrofeAcum = '' then
      begin
        EstrofeAcum := Parte;
        Continue;
      end;

      P := Pos(' ', Parte);
      if P > 0 then
        PrimPalavra := Copy(Parte, 1, P - 1)
      else
        PrimPalavra := Parte;

      while (PrimPalavra <> '') and (PrimPalavra[1] in ['"', '''', '(', '[']) do
        Delete(PrimPalavra, 1, 1);

      EhMaiusc := (PrimPalavra <> '') and EhLetraMaiusculaPT(PrimPalavra[1]);
      AntPontuacaoForte := (EstrofeAcum <> '') and
        (EstrofeAcum[Length(EstrofeAcum)] in ['!', '.', '?']);

      if EhMaiusc and (Length(EstrofeAcum) >= 55) and
         ((not PalavraMeioDeLinhaSagrada(PrimPalavra)) or AntPontuacaoForte) then
      begin
        EstrofesBrutas.Add(EstrofeAcum);
        EstrofeAcum := Parte;
      end
      else
        EstrofeAcum := EstrofeAcum + ', ' + Parte;
    end;
    if EstrofeAcum <> '' then
      EstrofesBrutas.Add(EstrofeAcum);

    { 2. Dentro de cada estrofe, reconstrói as quebras de linha <br> nas palavras iniciadas com maiuscula }
    for I := 0 to EstrofesBrutas.Count - 1 do
    begin
      Tokens.Clear;
      S := EstrofesBrutas[I];
      while S <> '' do
      begin
        P := Pos(' ', S);
        if P > 0 then
        begin
          Tokens.Add(Copy(S, 1, P - 1));
          Delete(S, 1, P);
          S := TrimLeft(S);
        end
        else
        begin
          Tokens.Add(S);
          Break;
        end;
      end;

      LinhasEstrofe.Clear;
      LinhaAtualStr := '';
      for J := 0 to Tokens.Count - 1 do
      begin
        if J = 0 then
        begin
          LinhaAtualStr := Tokens[0];
          Continue;
        end;

        PalavraLimpa := Tokens[J];
        while (PalavraLimpa <> '') and (PalavraLimpa[1] in ['"', '''', '(', '[']) do
          Delete(PalavraLimpa, 1, 1);

        PalavraAnt := Tokens[J - 1];
        EhMaiusc := (PalavraLimpa <> '') and EhLetraMaiusculaPT(PalavraLimpa[1]);
        AntVirgula := (PalavraAnt <> '') and (PalavraAnt[Length(PalavraAnt)] = ',');
        AntPontuacaoForte := (PalavraAnt <> '') and (PalavraAnt[Length(PalavraAnt)] in ['!', '.', '?']);

        if EhMaiusc and (not AntVirgula) and (Length(LinhaAtualStr) >= 10) then
        begin
          if (not PalavraMeioDeLinhaSagrada(PalavraLimpa)) or
             (AntPontuacaoForte and (Length(LinhaAtualStr) >= 16)) then
          begin
            LinhasEstrofe.Add(LinhaAtualStr);
            LinhaAtualStr := Tokens[J];
            Continue;
          end;
        end;

        LinhaAtualStr := LinhaAtualStr + ' ' + Tokens[J];
      end;
      if LinhaAtualStr <> '' then
        LinhasEstrofe.Add(LinhaAtualStr);

      if TodasEstrofes.Count > 0 then
        TodasEstrofes.Add('');
      for J := 0 to LinhasEstrofe.Count - 1 do
        TodasEstrofes.Add(LinhasEstrofe[J]);
    end;

    Result := Trim(TodasEstrofes.Text);
  finally
    TodasEstrofes.Free;
    LinhasEstrofe.Free;
    Tokens.Free;
    EstrofesBrutas.Free;
    Partes.Free;
  end;
end;

{ ----------------------------------------------------------------------------
  Pesquisa (I5: um thread por fonte, resultados entram conforme chegam)
  ---------------------------------------------------------------------------- }

const
  TEMPO_LIMITE_BUSCA_MS = 8000;
  SECAO_INI_FAVORITOS = 'BUSCA_LETRA_WEB_FAVORITOS';
  QTD_PRECARGA = 3;
  MAX_ITENS_ACERVO = 5;

function DescreverConsulta(const AConsulta: TConsultaHino): string;
begin
  Result := '';
  if AConsulta.HinarioIdx >= 0 then
    Result := HinarioConhecido(AConsulta.HinarioIdx).Nome;
  if AConsulta.Numero > 0 then
  begin
    if Result <> '' then Result := Result + ', ';
    Result := Result + 'hino ' + IntToStr(AConsulta.Numero);
  end;
  if AConsulta.TermoLimpo <> '' then
  begin
    if Result <> '' then Result := Result + ', ';
    if AConsulta.EhTrecho then
      Result := Result + 'trecho da letra "' + AConsulta.TermoLimpo + '"'
    else
      Result := Result + 't'#237'tulo "' + AConsulta.TermoLimpo + '"';
  end;
end;

procedure TFormBuscaLetraWeb.PesquisarTermo(const ATermo: string);
begin
  edtBuscaWeb.Text := ATermo;
  ExecutarPesquisaWeb;
end;

procedure TFormBuscaLetraWeb.ExecutarPesquisaWeb;
var
  Termo, TermoProv, Ativos, Desc: string;
  Prov: TProvedorLetra;
  I: Integer;
begin
  Termo := Trim(edtBuscaWeb.Text);
  if Termo = '' then
  begin
    WebAlerta('Digite o t'#237'tulo do hino, o nome do cantor/hin'#225'rio ou um trecho da letra para pesquisar.',
      'Pesquisa na Internet', wdkInfo);
    edtBuscaWeb.SetFocus;
    Exit;
  end;

  { Sem nenhuma fonte com pesquisa ligada nao haveria resultados }
  if not AlgumaFonteComPesquisaAtiva then
    chkLetrasMusBr.Checked := True;

  Inc(FBuscaGeneration);
  FConsulta := InterpretarConsulta(Termo);
  FBuscasPendentes := 0;
  FFontesAtrasadas := 0;
  FBuscaFinalizada := False;
  FBuscaEmAndamento := True;
  FUsuarioEscolheu := False;
  FTimerBusca.Enabled := False;

  SetLength(FResultados, 0);
  SetLength(FEstrofesPreview, 0);
  lstResultados.Items.Clear;
  lstPreviewEstrofes.Items.Clear;
  mmoEdicaoManual.Lines.Clear;

  lblTituloSelecionado.Caption := 'AGUARDE: CONSULTANDO AS FONTES...';
  Desc := DescreverConsulta(FConsulta);
  if Desc <> '' then
    lblMetaSelecionado.Caption := 'Pesquisando: ' + Desc
  else
    lblMetaSelecionado.Caption := 'Buscando resultados sem travar a interface...';
  if btnPesquisarWeb <> nil then
  begin
    btnPesquisarWeb.Enabled := False;
    btnPesquisarWeb.Caption := 'Buscando...';
  end;

  { I7: primeiro o acervo local (instantaneo) }
  PesquisarAcervoLocal;

  Ativos := ProvedoresAtivos;
  for I := 0 to ProvedoresLetraCount - 1 do
  begin
    Prov := ProvedorLetra(I);
    if (not Prov.FazPesquisa) or (Pos(';' + Prov.Id + ';', Ativos) = 0) then
      Continue;
    TermoProv := TermoParaProvedor(FConsulta, Prov);
    if TermoProv = '' then
      Continue;
    TWebBuscaThread.Create(Handle, FBuscaGeneration, Prov.Id, TermoProv);
    Inc(FBuscasPendentes);
  end;

  ReordenarResultados;
  AtualizarListaResultados;
  if lstResultados.Items.Count > 0 then
  begin
    lstResultados.ItemIndex := 0;
    CarregarLetraDoItem(0);
  end;

  if FBuscasPendentes = 0 then
    FinalizarBusca(False)
  else
  begin
    FTimerBusca.Interval := TEMPO_LIMITE_BUSCA_MS;
    FTimerBusca.Enabled := True;
    AtualizarCabecalhoResultados;
  end;
end;

procedure TFormBuscaLetraWeb.WMWebBuscaDone(var Msg: TMessage);
var
  Payload: TWebBuscaPayload;
begin
  Payload := TWebBuscaPayload(Msg.LParam);
  try
    if (Payload = nil) or (Integer(Msg.WParam) <> FBuscaGeneration) then
      Exit;
    Dec(FBuscasPendentes);
    if FBuscaFinalizada and (FFontesAtrasadas > 0) then
      Dec(FFontesAtrasadas);
    if Length(Payload.Items) > 0 then
      MesclarResultadosWeb(Payload.Items);
    if (FBuscasPendentes <= 0) and (not FBuscaFinalizada) then
      FinalizarBusca(False)
    else
      AtualizarCabecalhoResultados;
  finally
    Payload.Free;
  end;
end;

procedure TFormBuscaLetraWeb.TimerBuscaTimer(Sender: TObject);
begin
  FTimerBusca.Enabled := False;
  if not FBuscaFinalizada then
    FinalizarBusca(True);
end;

function TFormBuscaLetraWeb.IndicePorId(AId: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(FResultados) do
    if FResultados[I].Id = AId then
    begin
      Result := I;
      Exit;
    end;
end;

function TFormBuscaLetraWeb.ContarTipo(ATipo: TTipoResultadoWeb): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to High(FResultados) do
    if FResultados[I].Tipo = ATipo then
      Inc(Result);
end;

procedure TFormBuscaLetraWeb.RemoverSugestoes;
var
  I, N: Integer;
begin
  N := 0;
  for I := 0 to High(FResultados) do
    if FResultados[I].Tipo <> trSugestao then
    begin
      if N <> I then
        FResultados[N] := FResultados[I];
      Inc(N);
    end;
  SetLength(FResultados, N);
end;

{ I3: o mesmo hino vindo de outro site vira uma fonte a mais do item existente. }
procedure TFormBuscaLetraWeb.MesclarResultadosWeb(const AItems: array of TResultadoLetraWeb);
var
  I, J, Achado, N, Sel: Integer;
begin
  if ContarTipo(trSugestao) > 0 then
    RemoverSugestoes;

  for I := 0 to High(AItems) do
  begin
    Achado := -1;
    for J := 0 to High(FResultados) do
      if MesmoHino(FResultados[J], AItems[I]) then
      begin
        Achado := J;
        Break;
      end;
    if Achado >= 0 then
      MesclarHino(FResultados[Achado], AItems[I])
    else
    begin
      N := Length(FResultados);
      SetLength(FResultados, N + 1);
      FResultados[N] := AItems[I];
      FResultados[N].Fontes := Copy(AItems[I].Fontes, 0, Length(AItems[I].Fontes));
      FResultados[N].Id := FProximoId;
      Inc(FProximoId);
    end;
  end;

  ReordenarResultados;
  AtualizarListaResultados;

  Sel := lstResultados.ItemIndex;
  if (Sel < 0) and (lstResultados.Items.Count > 0) then
  begin
    lstResultados.ItemIndex := 0;
    CarregarLetraDoItem(0);
  end
  else if (Sel >= 0) and (Sel <= High(FResultados)) and (FResultados[Sel].Tipo = trWeb) and
          (not FResultados[Sel].Carregando) and (FResultados[Sel].LetraFormatada = '') and
          (Pos(#10, FResultados[Sel].LetraBruta) > 0) then
    { Outra fonte trouxe a letra do item que estava sem letra na tela }
    CarregarLetraDoItem(Sel);
end;

{ I2: acervo primeiro, depois internet por pontuacao, sugestoes por ultimo. }
procedure TFormBuscaLetraWeb.ReordenarResultados;
var
  I, J: Integer;
  Tmp: TResultadoLetraWeb;

  function Grupo(const R: TResultadoLetraWeb): Integer;
  begin
    case R.Tipo of
      trAcervo: Result := 0;
      trWeb: Result := 1;
    else
      Result := 2;
    end;
  end;

  function VemAntes(const A, B: TResultadoLetraWeb): Boolean;
  begin
    if Grupo(A) <> Grupo(B) then
      Result := Grupo(A) < Grupo(B)
    else if A.Pontuacao <> B.Pontuacao then
      Result := A.Pontuacao > B.Pontuacao
    else
      Result := A.Id < B.Id;
  end;

begin
  for I := 0 to High(FResultados) do
    if FResultados[I].Tipo = trWeb then
      FResultados[I].Pontuacao := PontuarItem(FResultados[I], FConsulta, FFavoritos)
    else
      FResultados[I].Pontuacao := 0;

  { Insercao: listas pequenas e ordem estavel }
  for I := 1 to High(FResultados) do
  begin
    Tmp := FResultados[I];
    J := I - 1;
    while (J >= 0) and VemAntes(Tmp, FResultados[J]) do
    begin
      FResultados[J + 1] := FResultados[J];
      Dec(J);
    end;
    FResultados[J + 1] := Tmp;
  end;
end;

{ Recria a lista mantendo o item selecionado (pelo Id) e a rolagem. }
procedure TFormBuscaLetraWeb.AtualizarListaResultados;
var
  IdSel, Topo, I: Integer;
begin
  IdSel := -1;
  if (lstResultados.ItemIndex >= 0) and (lstResultados.ItemIndex < lstResultados.Items.Count) and
     (lstResultados.Items.Objects[lstResultados.ItemIndex] <> nil) then
    IdSel := Integer(lstResultados.Items.Objects[lstResultados.ItemIndex]);
  Topo := lstResultados.TopIndex;

  lstResultados.Items.BeginUpdate;
  try
    lstResultados.Items.Clear;
    for I := 0 to High(FResultados) do
      lstResultados.Items.AddObject(FResultados[I].Titulo, TObject(FResultados[I].Id));
  finally
    lstResultados.Items.EndUpdate;
  end;

  if IdSel >= 0 then
    lstResultados.ItemIndex := IndicePorId(IdSel);
  if (Topo >= 0) and (Topo < lstResultados.Items.Count) then
    lstResultados.TopIndex := Topo;
  AtualizarCabecalhoResultados;
end;

procedure TFormBuscaLetraWeb.AtualizarCabecalhoResultados;
var
  NAcervo, NWeb: Integer;
  S: string;
begin
  NAcervo := ContarTipo(trAcervo);
  NWeb := ContarTipo(trWeb);
  S := Format('%d NA INTERNET', [NWeb]);
  if NAcervo > 0 then
    S := Format('%d NO SEU ACERVO  '#149'  ', [NAcervo]) + S;
  if not FBuscaFinalizada then
    S := S + Format('  (pesquisando: %d fonte(s)...)', [FBuscasPendentes])
  else if FFontesAtrasadas > 0 then
    S := S + Format('  (%d fonte(s) sem resposta a tempo)', [FFontesAtrasadas]);
  lblTotalResultados.Caption := S;
end;

procedure TFormBuscaLetraWeb.FinalizarBusca(APorTempo: Boolean);
var
  Sugestoes: TStringList;
  I, N: Integer;
begin
  if FBuscaFinalizada then Exit;
  FBuscaFinalizada := True;
  FTimerBusca.Enabled := False;
  if APorTempo then
    FFontesAtrasadas := FBuscasPendentes;
  FBuscaEmAndamento := False;
  if btnPesquisarWeb <> nil then
  begin
    btnPesquisarWeb.Enabled := True;
    btnPesquisarWeb.Caption := 'Pesquisar na Web';
  end;
  Screen.Cursor := crDefault;

  { I8: nada na internet -> sugestoes de outro termo }
  if ContarTipo(trWeb) = 0 then
  begin
    Sugestoes := TStringList.Create;
    try
      GerarSugestoesDeBusca(FConsulta, Sugestoes);
      for I := 0 to Sugestoes.Count - 1 do
      begin
        N := Length(FResultados);
        SetLength(FResultados, N + 1);
        FResultados[N].Id := FProximoId;
        Inc(FProximoId);
        FResultados[N].Tipo := trSugestao;
        FResultados[N].Titulo := Sugestoes[I];
        FResultados[N].TermoSugerido := Sugestoes[I];
        FResultados[N].Fontes := nil;
      end;
    finally
      Sugestoes.Free;
    end;
    ReordenarResultados;
    AtualizarListaResultados;
    if ContarTipo(trAcervo) = 0 then
    begin
      lblTituloSelecionado.Caption := 'NENHUM HINO ENCONTRADO NA INTERNET';
      if ContarTipo(trSugestao) > 0 then
        lblMetaSelecionado.Caption := 'Experimente uma das sugest'#245'es da lista (clique duas vezes) ' +
          'ou pesquise por outro trecho da letra.'
      else
        lblMetaSelecionado.Caption := 'Tente pesquisar por outro trecho da letra ou s'#243' pelo nome principal do hino.';
    end;
  end;

  AtualizarCabecalhoResultados;
  PreCarregarLetras;
end;

{ ----------------------------------------------------------------------------
  Letras: carga sob demanda e pre-carga (I6)
  ---------------------------------------------------------------------------- }

procedure TFormBuscaLetraWeb.IniciarCargaLetra(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex > High(FResultados)) then Exit;
  if FResultados[AIndex].Carregando or (FResultados[AIndex].Tipo <> trWeb) then Exit;
  FResultados[AIndex].Carregando := True;
  TWebLetraThread.Create(Handle, FBuscaGeneration, FResultados[AIndex], ProvedoresAtivos, FPastaCache);
  lstResultados.Invalidate;
end;

{ Busca em segundo plano a letra dos primeiros resultados da internet, para
  que esteja pronta quando o usuario clicar. }
procedure TFormBuscaLetraWeb.PreCarregarLetras;
var
  I, Vistos: Integer;
begin
  Vistos := 0;
  for I := 0 to High(FResultados) do
  begin
    if FResultados[I].Tipo <> trWeb then Continue;
    Inc(Vistos);
    if Vistos > QTD_PRECARGA then Break;
    if FResultados[I].Carregando or FResultados[I].SemLetra or
       (FResultados[I].FonteLetra <> '') or (Pos(#10, FResultados[I].LetraBruta) > 0) then
      Continue;
    IniciarCargaLetra(I);
  end;
end;

procedure TFormBuscaLetraWeb.WMWebLetraDone(var Msg: TMessage);
var
  Payload: TWebLetraPayload;
  Idx: Integer;
begin
  Payload := TWebLetraPayload(Msg.LParam);
  try
    if (Payload = nil) or (Integer(Msg.WParam) <> FBuscaGeneration) then
      Exit;
    Idx := IndicePorId(Payload.ItemId);
    if Idx < 0 then Exit;
    FResultados[Idx].Carregando := False;
    AplicarLetraNaPreview(Idx, Payload.LetraBruta, Payload.FonteLetra,
      Payload.EstrofesReconstruidas);
  finally
    Payload.Free;
  end;
end;

procedure TFormBuscaLetraWeb.AplicarLetraNaPreview(AIndex: Integer;
  const ALetraObtida, AFonteLetra: string; AReconstruida: Boolean);
begin
  if (AIndex < 0) or (AIndex > High(FResultados)) then Exit;

  if Trim(ALetraObtida) = '' then
  begin
    FResultados[AIndex].LetraBruta := '';
    FResultados[AIndex].LetraFormatada := '';
    FResultados[AIndex].FonteLetra := '';
    FResultados[AIndex].EstrofesReconstruidas := False;
    FResultados[AIndex].SemLetra := True;
    lstResultados.Invalidate;
    { So atualiza a tela se o item ainda for o selecionado }
    if lstResultados.ItemIndex = AIndex then
      MostrarLetraIndisponivel(AIndex);
    Exit;
  end;

  FResultados[AIndex].LetraBruta := ALetraObtida;
  FResultados[AIndex].LetraFormatada := ReconstruirEstrofesLetrasMusBr(ALetraObtida);
  FResultados[AIndex].FonteLetra := AFonteLetra;
  FResultados[AIndex].EstrofesReconstruidas := AReconstruida;
  FResultados[AIndex].SemLetra := False;
  lstResultados.Invalidate;
  if lstResultados.ItemIndex <> AIndex then Exit;

  mmoEdicaoManual.Lines.Text := FResultados[AIndex].LetraFormatada;
  lblTituloSelecionado.Caption := 'PR'#201'-VISUALIZA'#199#195'O: ' + FResultados[AIndex].Titulo;
  MontarEstrofesPreview(FResultados[AIndex].LetraFormatada);
end;

procedure TFormBuscaLetraWeb.MostrarLetraIndisponivel(AIndex: Integer);
begin
  SetLength(FEstrofesPreview, 0);
  lstPreviewEstrofes.Items.Clear;
  mmoEdicaoManual.Lines.Clear;
  lblTituloSelecionado.Caption := 'LETRA N'#195'O DISPON'#205'VEL: ' + FResultados[AIndex].Titulo;
  lblMetaSelecionado.Caption :=
    'Nenhuma das fontes ativas trouxe a letra deste hino. ' +
    'Escolha outro resultado, clique de novo para tentar outra vez, use "Abrir no Navegador" ' +
    'para copiar a letra ou "Editar Texto" para col'#225'-la.';
end;

procedure TFormBuscaLetraWeb.CarregarLetraDoItem(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex > High(FResultados)) then Exit;

  case FResultados[AIndex].Tipo of
    trSugestao:
      begin
        SetLength(FEstrofesPreview, 0);
        lstPreviewEstrofes.Items.Clear;
        mmoEdicaoManual.Lines.Clear;
        lblTituloSelecionado.Caption := 'SUGEST'#195'O DE PESQUISA: ' + FResultados[AIndex].TermoSugerido;
        lblMetaSelecionado.Caption := 'Clique duas vezes (ou tecle Enter) para pesquisar este termo.';
        Exit;
      end;
    trAcervo:
      begin
        CarregarLetraDoAcervo(AIndex);
        Exit;
      end;
  end;

  { Letra ja resolvida antes (por uma fonte conhecida): usa sem nova consulta }
  if (FResultados[AIndex].FonteLetra <> '') and (FResultados[AIndex].LetraBruta <> '') then
  begin
    AplicarLetraNaPreview(AIndex, FResultados[AIndex].LetraBruta,
      FResultados[AIndex].FonteLetra, FResultados[AIndex].EstrofesReconstruidas);
    Exit;
  end;

  if (FResultados[AIndex].LetraBruta <> '') and (Pos(#10, FResultados[AIndex].LetraBruta) > 0) then
  begin
    AplicarLetraNaPreview(AIndex, FResultados[AIndex].LetraBruta,
      FResultados[AIndex].FonteBadge, False);
    Exit;
  end;

  SetLength(FEstrofesPreview, 0);
  lstPreviewEstrofes.Items.Clear;
  mmoEdicaoManual.Lines.Clear;
  lblTituloSelecionado.Caption := 'CARREGANDO LETRA: ' + FResultados[AIndex].Titulo;
  lblMetaSelecionado.Caption := 'Consultando as fontes ativas em segundo plano...';
  { Se a pre-carga ja esta buscando este item, so espera o resultado }
  if not FResultados[AIndex].Carregando then
  begin
    FResultados[AIndex].SemLetra := False;
    IniciarCargaLetra(AIndex);
  end;
end;

{ ----------------------------------------------------------------------------
  I7: acervo local (tabela HINOS)
  ---------------------------------------------------------------------------- }

procedure TFormBuscaLetraWeb.CarregarAcervoLocal;
var
  qr: TIB_Query;
  N: Integer;
begin
  if FAcervoCarregado then Exit;
  FAcervoCarregado := True;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  try
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := dmDados.IB_Transaction1;
      qr.SQL.Text := 'SELECT ID_HINO, NUMERO, TITULO, AUTOR, PASTA FROM HINOS';
      qr.Open;
      while not qr.Eof do
      begin
        N := Length(FAcervo);
        SetLength(FAcervo, N + 1);
        FAcervo[N].IdHino := qr.FieldByName('ID_HINO').AsInteger;
        FAcervo[N].Numero := StrToIntDef(Trim(qr.FieldByName('NUMERO').AsString), 0);
        FAcervo[N].Titulo := Trim(qr.FieldByName('TITULO').AsString);
        FAcervo[N].Autor := Trim(qr.FieldByName('AUTOR').AsString);
        FAcervo[N].Pasta := Trim(qr.FieldByName('PASTA').AsString);
        FAcervo[N].ChaveTitulo := ChaveComparacaoTitulo(FAcervo[N].Titulo);
        if FAcervo[N].Numero = 0 then
          FAcervo[N].Numero := NumeroHinoDoTitulo(FAcervo[N].Titulo);
        qr.Next;
      end;
    finally
      qr.Free;
    end;
  except
    on E: Exception do
    begin
      SetLength(FAcervo, 0);
      LogBuscaWeb('Acervo local indisponivel: ' + E.Message);
    end;
  end;
end;

procedure TFormBuscaLetraWeb.PesquisarAcervoLocal;
var
  TermKey, Origem: string;
  I, N, Passo, Achados: Integer;
  Casa: Boolean;
  JaAdicionado: array of Boolean;
begin
  CarregarAcervoLocal;
  if Length(FAcervo) = 0 then Exit;
  TermKey := ChaveComparacaoTitulo(FConsulta.TermoLimpo);
  if (TermKey = '') and (FConsulta.Numero = 0) then Exit;

  SetLength(JaAdicionado, Length(FAcervo));
  Achados := 0;
  { Passo 0: correspondencia exata; passo 1: titulo que contem o termo }
  for Passo := 0 to 1 do
    for I := 0 to High(FAcervo) do
    begin
      if Achados >= MAX_ITENS_ACERVO then Break;
      if JaAdicionado[I] then Continue;
      Origem := FAcervo[I].Autor + ' ' + FAcervo[I].Pasta;
      Casa := False;
      if FConsulta.Numero > 0 then
      begin
        if FAcervo[I].Numero = FConsulta.Numero then
        begin
          if FConsulta.HinarioIdx >= 0 then
            Casa := ArtistaEhDoHinario(Origem, FConsulta.HinarioIdx) and
              ((TermKey = '') or (Passo = 1) or (FAcervo[I].ChaveTitulo = TermKey))
          else if TermKey <> '' then
            Casa := (FAcervo[I].ChaveTitulo = TermKey) or
              ((Passo = 1) and (Length(TermKey) >= 5) and (Pos(TermKey, FAcervo[I].ChaveTitulo) > 0));
        end;
      end
      else if Passo = 0 then
        Casa := FAcervo[I].ChaveTitulo = TermKey
      else
        Casa := (Length(TermKey) >= 5) and (Pos(TermKey, FAcervo[I].ChaveTitulo) > 0);

      if not Casa then Continue;
      JaAdicionado[I] := True;
      Inc(Achados);
      N := Length(FResultados);
      SetLength(FResultados, N + 1);
      FResultados[N].Id := FProximoId;
      Inc(FProximoId);
      FResultados[N].Tipo := trAcervo;
      FResultados[N].Titulo := FAcervo[I].Titulo;
      if FAcervo[I].Autor <> '' then
        FResultados[N].Autor := FAcervo[I].Autor
      else
        FResultados[N].Autor := FAcervo[I].Pasta;
      FResultados[N].FonteBadge := 'Seu acervo';
      FResultados[N].IdHinoLocal := FAcervo[I].IdHino;
      FResultados[N].PosicaoFonte := Achados;
      FResultados[N].Fontes := nil;
    end;
end;

procedure TFormBuscaLetraWeb.CarregarLetraDoAcervo(AIndex: Integer);
var
  qr: TIB_Query;
  Letra: string;
begin
  Letra := FResultados[AIndex].LetraBruta;
  if (Letra = '') and (dmDados <> nil) and dmDados.cnMestre.Connected then
  try
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := dmDados.IB_Transaction1;
      qr.SQL.Text := 'SELECT LETRA_TEXTO FROM HINOS WHERE ID_HINO = :ID';
      qr.ParamByName('ID').AsInteger := FResultados[AIndex].IdHinoLocal;
      qr.Open;
      if not qr.IsEmpty then
        Letra := Trim(qr.FieldByName('LETRA_TEXTO').AsString);
    finally
      qr.Free;
    end;
  except
    on E: Exception do
      LogBuscaWeb('Erro ao ler a letra do acervo: ' + E.Message);
  end;

  { Normaliza quebras (o texto pode vir so com CR) }
  Letra := StringReplace(Letra, #13#10, #10, [rfReplaceAll]);
  Letra := StringReplace(Letra, #13, #10, [rfReplaceAll]);
  Letra := StringReplace(Letra, #10, #13#10, [rfReplaceAll]);

  if Trim(Letra) = '' then
  begin
    SetLength(FEstrofesPreview, 0);
    lstPreviewEstrofes.Items.Clear;
    mmoEdicaoManual.Lines.Clear;
    lblTituloSelecionado.Caption := 'NO SEU ACERVO (SEM TEXTO): ' + FResultados[AIndex].Titulo;
    lblMetaSelecionado.Caption := 'Este hino j'#225' existe no seu acervo, mas a letra em texto n'#227'o est'#225' salva. ' +
      'Escolha um resultado da internet para importar a letra.';
    Exit;
  end;
  AplicarLetraNaPreview(AIndex, Letra, 'Seu acervo', False);
end;

{ ----------------------------------------------------------------------------
  I2: hinarios/artistas que o usuario mais importa pesam no ranking
  ---------------------------------------------------------------------------- }

procedure TFormBuscaLetraWeb.CarregarFavoritos;
var
  Ini: TIniFile;
begin
  FFavoritos.Clear;
  if (dmDados = nil) or (dmDados.IniFileName = '') then Exit;
  try
    Ini := TIniFile.Create(dmDados.IniFileName);
    try
      Ini.ReadSectionValues(SECAO_INI_FAVORITOS, FFavoritos);
    finally
      Ini.Free;
    end;
  except
    FFavoritos.Clear;
  end;
end;

procedure TFormBuscaLetraWeb.RegistrarFavorito(const AArtista: string);
var
  Ini: TIniFile;
  Chave: string;
  Vezes: Integer;
begin
  Chave := ChaveArtistaFavorito(AArtista);
  if Chave = '' then Exit;
  Vezes := StrToIntDef(FFavoritos.Values[Chave], 0) + 1;
  FFavoritos.Values[Chave] := IntToStr(Vezes);
  if (dmDados = nil) or (dmDados.IniFileName = '') then Exit;
  try
    Ini := TIniFile.Create(dmDados.IniFileName);
    try
      Ini.WriteInteger(SECAO_INI_FAVORITOS, Chave, Vezes);
    finally
      Ini.Free;
    end;
  except
    { sem permissao de escrita: vale so nesta sessao }
  end;
end;

procedure TFormBuscaLetraWeb.MontarEstrofesPreview(const ALetraBase: string);
var
  Linhas, BlocosTexto, BlocosNorm, LinhasBloco: TStringList;
  I, J, K, ContagemRepeticao, RepInterna, NumEstrofe, QtdCoros: Integer;
  L, BlocoAtual, NormAtual, LinhaNorm1, LinhaNorm2, FonteTxt: string;
  EhCoroDetectado, TemVersoRepetidoInterno: Boolean;
begin
  SetLength(FEstrofesPreview, 0);
  lstPreviewEstrofes.Items.Clear;

  if Trim(ALetraBase) = '' then
  begin
    lblMetaSelecionado.Caption := 'N'#227'o foi poss'#237'vel extrair o texto automaticamente deste item. Clique em "Abrir no Navegador" ou "Editar Texto".';
    Exit;
  end;

  Linhas := TStringList.Create;
  BlocosTexto := TStringList.Create;
  BlocosNorm := TStringList.Create;
  LinhasBloco := TStringList.Create;
  try
    Linhas.Text := DecodificarUTF8Seguro(ALetraBase);
    BlocoAtual := '';
    for I := 0 to Linhas.Count - 1 do
    begin
      L := Trim(Linhas[I]);
      if L <> '' then
      begin
        if BlocoAtual = '' then
          BlocoAtual := L
        else
          BlocoAtual := BlocoAtual + #13#10 + L;
      end
      else if BlocoAtual <> '' then
      begin
        BlocosTexto.Add(BlocoAtual);
        BlocosNorm.Add(NormalizarParaComparacao(BlocoAtual));
        BlocoAtual := '';
      end;
    end;
    if BlocoAtual <> '' then
    begin
      BlocosTexto.Add(BlocoAtual);
      BlocosNorm.Add(NormalizarParaComparacao(BlocoAtual));
    end;

    SetLength(FEstrofesPreview, BlocosTexto.Count);
    NumEstrofe := 0;
    QtdCoros := 0;

    for I := 0 to BlocosTexto.Count - 1 do
    begin
      NormAtual := BlocosNorm[I];
      ContagemRepeticao := 0;
      for J := 0 to BlocosNorm.Count - 1 do
        if (NormAtual <> '') and (BlocosNorm[J] = NormAtual) then
          Inc(ContagemRepeticao);

      { Verifica tambem se e a 2a estrofe (tipico coro da Harpa/Hinario quando escrito so 1 vez)
        com versos identicos repetidos dentro do proprio bloco (ex: "Jamais se contou ao mortal!") }
      TemVersoRepetidoInterno := False;
      if (I = 1) and (BlocosTexto.Count >= 3) then
      begin
        LinhasBloco.Text := BlocosTexto[I];
        if (LinhasBloco.Count >= 2) and (LinhasBloco.Count <= 6) then
        begin
          for J := 0 to LinhasBloco.Count - 1 do
          begin
            LinhaNorm1 := NormalizarParaComparacao(LinhasBloco[J]);
            if Length(LinhaNorm1) >= 10 then
            begin
              RepInterna := 0;
              for K := 0 to LinhasBloco.Count - 1 do
              begin
                LinhaNorm2 := NormalizarParaComparacao(LinhasBloco[K]);
                if LinhaNorm1 = LinhaNorm2 then
                  Inc(RepInterna);
              end;
              if RepInterna >= 2 then
              begin
                TemVersoRepetidoInterno := True;
                Break;
              end;
            end;
          end;
        end;
      end;

      EhCoroDetectado := chkDetectarCoro.Checked and (
        (ContagemRepeticao >= 2) or
        TemVersoRepetidoInterno or
        (Pos('[CORO', AnsiUpperCase(BlocosTexto[I])) > 0) or
        (Pos('[REFR', AnsiUpperCase(BlocosTexto[I])) > 0) or
        ((BlocosTexto[I] <> '') and (BlocosTexto[I][1] = '*'))
      );

      FEstrofesPreview[I].EhCoro := EhCoroDetectado;
      if EhCoroDetectado then
      begin
        Inc(QtdCoros);
        FEstrofesPreview[I].Titulo := '* CORO / REFR'#195'O DETECTADO (Amarelo no Slide) *';
        FEstrofesPreview[I].Texto := '*' + StringReplace(BlocosTexto[I], '*', '', [rfReplaceAll]) + '*';
      end
      else
      begin
        Inc(NumEstrofe);
        FEstrofesPreview[I].Titulo := Format('%d'#170' ESTROFE', [NumEstrofe]);
        FEstrofesPreview[I].Texto := BlocosTexto[I];
      end;
    end;

    if (lstResultados.ItemIndex >= 0) and (lstResultados.ItemIndex <= High(FResultados)) then
    begin
      if FResultados[lstResultados.ItemIndex].FonteLetra <> '' then
        FonteTxt := FResultados[lstResultados.ItemIndex].FonteLetra
      else
        FonteTxt := FResultados[lstResultados.ItemIndex].UrlCompleta;
      lblMetaSelecionado.Caption := Format('Autor: %s  '#149'  Letra: %s  '#149'  %d Estrofe(s) + %d Coro(s)',
        [FResultados[lstResultados.ItemIndex].Autor, FonteTxt, NumEstrofe, QtdCoros]);
      if FResultados[lstResultados.ItemIndex].EstrofesReconstruidas and
         (not mmoEdicaoManual.Visible) then
        lblMetaSelecionado.Caption := lblMetaSelecionado.Caption +
          '  '#149'  Estrofes montadas automaticamente: confira antes de usar';
    end;

    lstPreviewEstrofes.Items.BeginUpdate;
    try
      for I := 0 to High(FEstrofesPreview) do
        lstPreviewEstrofes.Items.Add(FEstrofesPreview[I].Titulo);
    finally
      lstPreviewEstrofes.Items.EndUpdate;
    end;
  finally
    LinhasBloco.Free;
    BlocosNorm.Free;
    BlocosTexto.Free;
    Linhas.Free;
  end;
end;

{ Pilula de texto alinhada a direita terminando em ADireita; devolve a borda esquerda. }
function DesenharPilula(C: TCanvas; const ATexto: string; ADireita, ATopo: Integer;
  ABg, AFg: TColor): Integer;
var
  R: TRect;
  W: Integer;
begin
  W := C.TextWidth(ATexto) + 16;
  R := Classes.Rect(ADireita - W, ATopo, ADireita, ATopo + 18);
  DrawSmoothRoundRect(C, R, 6, ABg, clNone, 0);
  C.Brush.Style := bsClear;
  C.Font.Color := AFg;
  DrawText(C.Handle, PChar(ATexto), Length(ATexto), R,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  Result := R.Left;
end;

procedure TFormBuscaLetraWeb.lstResultadosDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  CardR, BarR, TxtR: TRect;
  Sel, IsHot: Boolean;
  CardBg, CardBorder, PillBg, PillFg, StBg, StFg: TColor;
  BadgeTxt, StatusTxt, Linha2, Linha3, Distintos: string;
  X, K, NSites: Integer;
begin
  if (Index < 0) or (Index > High(FResultados)) then Exit;
  C := lstResultados.Canvas;
  Sel := odSelected in State;
  IsHot := (not Sel) and (lstResultados.HotIndex = Index);

  C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);

  CardR := Classes.Rect(Rect.Left + 10, Rect.Top + 4, Rect.Right - 10, Rect.Bottom - 4);
  if Sel then
  begin
    CardBg := $00FFF6EF;
    CardBorder := $00EB6325;
    DrawSmoothRoundRect(C, CardR, 8, CardBg, CardBorder, 2);
  end
  else if IsHot then
  begin
    CardBg := RGB(248, 250, 252);
    CardBorder := RGB(147, 197, 253);
    DrawSmoothRoundRect(C, CardR, 8, CardBg, CardBorder, 1);
  end
  else
  begin
    if FResultados[Index].Tipo = trAcervo then
      CardBg := RGB(240, 253, 244)
    else if FResultados[Index].Tipo = trSugestao then
      CardBg := RGB(255, 251, 235)
    else
      CardBg := clWhite;
    CardBorder := RGB(226, 232, 240);
    DrawSmoothRoundRect(C, CardR, 8, CardBg, CardBorder, 1);
  end;

  if Sel then
  begin
    BarR := Classes.Rect(CardR.Left + 2, CardR.Top + 6, CardR.Left + 6, CardR.Bottom - 6);
    DrawSmoothRoundRect(C, BarR, 2, $00EB6325, clNone, 0);
  end
  else if IsHot then
  begin
    BarR := Classes.Rect(CardR.Left + 2, CardR.Top + 8, CardR.Left + 5, CardR.Bottom - 8);
    DrawSmoothRoundRect(C, BarR, 2, RGB(147, 197, 253), clNone, 0);
  end;

  C.Font.Name := 'Inter';

  { Sugestao de pesquisa (I8) }
  if FResultados[Index].Tipo = trSugestao then
  begin
    C.Brush.Style := bsClear;
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(180, 83, 9);
    C.TextOut(CardR.Left + 14, CardR.Top + 6, 'TENTE PESQUISAR');
    C.Font.Size := 10;
    C.Font.Color := $002A170F;
    TxtR := Classes.Rect(CardR.Left + 14, CardR.Top + 22, CardR.Right - 10, CardR.Top + 40);
    DrawText(C.Handle, PChar('"' + FResultados[Index].TermoSugerido + '"'), -1, TxtR,
      DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
    C.Font.Size := 8;
    C.Font.Style := [];
    C.Font.Color := $00695547;
    C.TextOut(CardR.Left + 14, CardR.Top + 42, 'Clique duas vezes para pesquisar este termo');
    C.Brush.Style := bsSolid;
    Exit;
  end;

  { I4: situacao da letra + fonte(s) }
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  if FResultados[Index].Tipo = trAcervo then
  begin
    StatusTxt := 'NO SEU ACERVO';
    StBg := RGB(220, 252, 231);
    StFg := RGB(21, 128, 61);
    BadgeTxt := '';
  end
  else
  begin
    if FResultados[Index].Carregando then
    begin
      StatusTxt := 'CARREGANDO';
      StBg := RGB(219, 234, 254);
      StFg := RGB(29, 78, 216);
    end
    else if FResultados[Index].SemLetra then
    begin
      StatusTxt := 'SEM LETRA';
      StBg := RGB(254, 226, 226);
      StFg := RGB(185, 28, 28);
    end
    else if (Pos(#10, FResultados[Index].LetraBruta) > 0) or
            ((FResultados[Index].FonteLetra <> '') and (not FResultados[Index].EstrofesReconstruidas)) then
    begin
      StatusTxt := 'LETRA PRONTA';
      StBg := RGB(220, 252, 231);
      StFg := RGB(21, 128, 61);
    end
    else
    begin
      StatusTxt := 'A CONFIRMAR';
      StBg := RGB(254, 243, 199);
      StFg := RGB(180, 83, 9);
    end;
    BadgeTxt := FResultados[Index].FonteBadge;
    { Conta sites distintos: o mesmo site pode responder por mais de um indice }
    Distintos := ';' + FResultados[Index].ProvedorId + ';';
    for K := 0 to High(FResultados[Index].Fontes) do
      if Pos(';' + FResultados[Index].Fontes[K].ProvedorId + ';', Distintos) = 0 then
        Distintos := Distintos + FResultados[Index].Fontes[K].ProvedorId + ';';
    NSites := 0;
    for K := 1 to Length(Distintos) do
      if Distintos[K] = ';' then Inc(NSites);
    Dec(NSites, 2);
    if NSites > 0 then
      BadgeTxt := BadgeTxt + Format(' +%d', [NSites]);
  end;

  X := DesenharPilula(C, StatusTxt, CardR.Right - 8, CardR.Top + 6, StBg, StFg);
  if BadgeTxt <> '' then
  begin
    if Sel then
    begin
      PillBg := RGB(219, 234, 254);
      PillFg := RGB(29, 78, 216);
    end
    else
    begin
      PillBg := RGB(241, 245, 249);
      PillFg := RGB(71, 85, 105);
    end;
    X := DesenharPilula(C, BadgeTxt, X - 6, CardR.Top + 6, PillBg, PillFg);
  end;

  { Titulo do hino (corta com reticencias antes das pilulas) }
  C.Brush.Style := bsClear;
  C.Font.Size := 10;
  C.Font.Style := [fsBold];
  if Sel then C.Font.Color := $008A3A1E else C.Font.Color := $002A170F;
  TxtR := Classes.Rect(CardR.Left + 14, CardR.Top + 5, X - 6, CardR.Top + 24);
  DrawText(C.Handle, PChar(FResultados[Index].Titulo), -1, TxtR,
    DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  { Autor / Hinario }
  C.Font.Size := 9;
  C.Font.Style := [];
  C.Font.Color := $00695547;
  if FResultados[Index].Tipo = trAcervo then
    Linha2 := 'Hin'#225'rio / pasta: ' + FResultados[Index].Autor
  else
    Linha2 := 'Autor / Hin'#225'rio: ' + FResultados[Index].Autor;
  TxtR := Classes.Rect(CardR.Left + 14, CardR.Top + 25, CardR.Right - 10, CardR.Top + 41);
  DrawText(C.Handle, PChar(Linha2), -1, TxtR, DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  { Link ou aviso do acervo }
  C.Font.Size := 8;
  if FResultados[Index].Tipo = trAcervo then
  begin
    C.Font.Color := RGB(21, 128, 61);
    Linha3 := 'J'#225' existe no seu acervo: usa a letra salva, sem internet';
  end
  else
  begin
    C.Font.Color := $00C78402;
    Linha3 := FResultados[Index].UrlCompleta;
  end;
  TxtR := Classes.Rect(CardR.Left + 14, CardR.Top + 42, CardR.Right - 10, CardR.Top + 58);
  DrawText(C.Handle, PChar(Linha3), -1, TxtR, DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
  C.Brush.Style := bsSolid;
end;

procedure TFormBuscaLetraWeb.lstResultadosClick(Sender: TObject);
begin
  if lstResultados.ItemIndex >= 0 then
  begin
    FUsuarioEscolheu := True;
    CarregarLetraDoItem(lstResultados.ItemIndex);
  end;
end;

{ Duplo clique/Enter: sugestao pesquisa o termo; resultado importa a letra. }
procedure TFormBuscaLetraWeb.AcionarItemSelecionado;
var
  Idx: Integer;
begin
  Idx := lstResultados.ItemIndex;
  if (Idx < 0) or (Idx > High(FResultados)) then Exit;
  if FResultados[Idx].Tipo = trSugestao then
    PesquisarTermo(FResultados[Idx].TermoSugerido)
  else
    btnUsarLetraClick(nil);
end;

procedure TFormBuscaLetraWeb.lstResultadosDblClick(Sender: TObject);
begin
  AcionarItemSelecionado;
end;

procedure TFormBuscaLetraWeb.lstResultadosKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    AcionarItemSelecionado;
  end;
end;

procedure TFormBuscaLetraWeb.lstPreviewEstrofesMeasureItem(
  Control: TWinControl; Index: Integer; var Height: Integer);
var
  R: TRect;
  W, HTexto: Integer;
begin
  if (Index < 0) or (Index > High(FEstrofesPreview)) then
  begin
    Height := 70;
    Exit;
  end;

  W := lstPreviewEstrofes.ClientWidth - 48;
  if W < 200 then W := 560;

  lstPreviewEstrofes.Canvas.Font.Name := 'Inter';
  lstPreviewEstrofes.Canvas.Font.Size := 10;
  if FEstrofesPreview[Index].EhCoro then
    lstPreviewEstrofes.Canvas.Font.Style := [fsBold]
  else
    lstPreviewEstrofes.Canvas.Font.Style := [];

  R := Classes.Rect(0, 0, W, 2000);
  HTexto := DrawText(lstPreviewEstrofes.Canvas.Handle,
    PChar(FEstrofesPreview[Index].Texto), -1, R, DT_CALCRECT or DT_WORDBREAK);

  Height := HTexto + 44;
  if Height < 68 then Height := 68;
end;

procedure TFormBuscaLetraWeb.lstPreviewEstrofesDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  CardR, TextR, BarR: TRect;
  IsHot: Boolean;
  CardBg, CardBorder, BarCol: TColor;
begin
  if (Index < 0) or (Index > High(FEstrofesPreview)) then Exit;
  C := lstPreviewEstrofes.Canvas;
  IsHot := (lstPreviewEstrofes.HotIndex = Index);

  C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);

  CardR := Classes.Rect(Rect.Left + 14, Rect.Top + 5, Rect.Right - 14, Rect.Bottom - 5);
  if FEstrofesPreview[Index].EhCoro then
  begin
    CardBg := $00E8FCFE;
    if IsHot then
      CardBorder := RGB(217, 119, 6)
    else
      CardBorder := $000B9EF5;
    BarCol := RGB(217, 119, 6);
  end
  else
  begin
    if IsHot then
    begin
      CardBg := RGB(248, 250, 252);
      CardBorder := RGB(147, 197, 253);
    end
    else
    begin
      CardBg := $00FCF8F8;
      CardBorder := RGB(226, 232, 240);
    end;
    BarCol := RGB(37, 99, 235);
  end;
  DrawSmoothRoundRect(C, CardR, 8, CardBg, CardBorder, 1);

  BarR := Classes.Rect(CardR.Left + 2, CardR.Top + 6, CardR.Left + 6, CardR.Bottom - 6);
  DrawSmoothRoundRect(C, BarR, 2, BarCol, clNone, 0);

  { Cabecalho da Estrofe / Coro }
  C.Brush.Style := bsClear;
  C.Font.Name := 'Inter';
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  if FEstrofesPreview[Index].EhCoro then
    C.Font.Color := $000953B4
  else
    C.Font.Color := $00695547;
  C.TextOut(CardR.Left + 14, CardR.Top + 7, FEstrofesPreview[Index].Titulo);

  { Corpo da Estrofe }
  C.Font.Size := 10;
  if FEstrofesPreview[Index].EhCoro then
  begin
    C.Font.Style := [fsBold];
    C.Font.Color := $000E4092;
  end
  else
  begin
    C.Font.Style := [];
    C.Font.Color := $003B291E;
  end;

  TextR := Classes.Rect(CardR.Left + 14, CardR.Top + 26, CardR.Right - 12, CardR.Bottom - 8);
  DrawText(C.Handle, PChar(FEstrofesPreview[Index].Texto), -1, TextR, DT_WORDBREAK or DT_NOPREFIX);
  C.Brush.Style := bsSolid;
end;

procedure TFormBuscaLetraWeb.OpcoesFormatacaoClick(Sender: TObject);
begin
  if mmoEdicaoManual.Visible then
    MontarEstrofesPreview(mmoEdicaoManual.Lines.Text)
  else if (lstResultados.ItemIndex >= 0) and (lstResultados.ItemIndex <= High(FResultados)) then
    MontarEstrofesPreview(FResultados[lstResultados.ItemIndex].LetraFormatada);
end;

procedure TFormBuscaLetraWeb.btnAlternarEdicaoClick(Sender: TObject);
begin
  if not mmoEdicaoManual.Visible then
  begin
    mmoEdicaoManual.Lines.Text := GerarTextoFinalParaGerador;
    mmoEdicaoManual.Visible := True;
    lstPreviewEstrofes.Visible := False;
    btnAlternarEdicao.Caption := 'Ver em Cards';
    pnlDireita.Invalidate;
    mmoEdicaoManual.SetFocus;
  end
  else
  begin
    MontarEstrofesPreview(mmoEdicaoManual.Lines.Text);
    mmoEdicaoManual.Visible := False;
    lstPreviewEstrofes.Visible := True;
    btnAlternarEdicao.Caption := 'Editar Texto';
    pnlDireita.Invalidate;
  end;
end;

function TFormBuscaLetraWeb.GerarTextoFinalParaGerador: string;
var
  I: Integer;
  SL: TStringList;
begin
  if mmoEdicaoManual.Visible then
  begin
    Result := Trim(mmoEdicaoManual.Lines.Text);
    Exit;
  end;

  SL := TStringList.Create;
  try
    for I := 0 to High(FEstrofesPreview) do
    begin
      if SL.Count > 0 then
        SL.Add('');
      SL.Add(FEstrofesPreview[I].Texto);
    end;
    Result := Trim(SL.Text);
  finally
    SL.Free;
  end;
end;

procedure TFormBuscaLetraWeb.btnAbrirNavegadorClick(Sender: TObject);
var
  UrlAbrir: string;
begin
  if (lstResultados.ItemIndex >= 0) and (lstResultados.ItemIndex <= High(FResultados)) and
     (FResultados[lstResultados.ItemIndex].UrlCompleta <> '') then
    UrlAbrir := FResultados[lstResultados.ItemIndex].UrlCompleta
  else if Trim(edtBuscaWeb.Text) <> '' then
    UrlAbrir := 'https://www.letras.mus.br/?q=' + UrlEncodeUTF8(Trim(edtBuscaWeb.Text))
  else
    UrlAbrir := 'https://www.letras.mus.br/';

  ShellExecute(Handle, 'open', PChar(UrlAbrir), nil, nil, SW_SHOWNORMAL);
end;

procedure TFormBuscaLetraWeb.btnUsarLetraClick(Sender: TObject);
var
  TextoFinal: string;
begin
  if (lstResultados.ItemIndex >= 0) and (lstResultados.ItemIndex <= High(FResultados)) and
     (FResultados[lstResultados.ItemIndex].Tipo = trSugestao) then
  begin
    PesquisarTermo(FResultados[lstResultados.ItemIndex].TermoSugerido);
    Exit;
  end;

  TextoFinal := GerarTextoFinalParaGerador;
  if Trim(TextoFinal) = '' then
  begin
    WebAlerta('Selecione um hino com letra carregada antes de importar para o Gerador de Slides.',
      'Importar Letra', wdkWarning);
    Exit;
  end;

  if (lstResultados.ItemIndex >= 0) and (lstResultados.ItemIndex <= High(FResultados)) then
  begin
    FTituloEscolhido := FResultados[lstResultados.ItemIndex].Titulo;
    FAutorEscolhido  := FResultados[lstResultados.ItemIndex].Autor;
    { I2: o ranking passa a favorecer o hinario/artista que o usuario importa }
    RegistrarFavorito(FAutorEscolhido);
  end;

  FLetraEscolhida := TextoFinal;
  FFormatarDuasLinhas := chkDuasLinhasSlide.Checked;
  ModalResult := mrOk;
end;

procedure TFormBuscaLetraWeb.btnFecharClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
