unit uFormCadDestaque;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, IB_Components, IB_Controls,
  IB_Access, Mask, IB_EditButton, uWebButton, uWebLabel, uWebPanel, uWebInput,
  uVSCodeThemeConfig, uVSCodeEditorWidgets;

type
  TVSCodeActiveTab = (vatDocument, vatSettingsJson);

  TFormCadDestaque = class(TForm)
    pnlHeader: TWebPanel;
    lblTituloForm: TWebLabel;
    lblSubTitulo: TWebLabel;
    btnGerenciarSnippets: TWebButton;
    pnlCorpo: TWebPanel;
    lblSnippets: TWebLabel;
    lblSubSnippet: TWebLabel;
    lblCampoTitulo: TWebLabel;
    lblCampoPregador: TWebLabel;
    lblCampoDestaques: TWebLabel;
    lblAtalhosVSCode: TWebLabel;
    cboSnippets: TWebComboBox;
    IB_EditTitulo: TWebIBEdit;
    IB_EditPregador: TWebIBEdit;
    IB_MemoDestaques: TWebIBMemo;
    pnlRodape: TWebPanel;
    lblStatusArquivo: TWebLabel;
    btnSalvar: TWebButton;
    btnCancelar: TWebButton;
    qrDestaque: TIB_Query;
    dsDestaque: TIB_DataSource;
    qSnippetsCultos: TIB_Query;
    dsSnippetsCultos: TIB_DataSource;
    WebLabel1: TWebLabel;
    edtTamFonte: TWebEdit;
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure cboSnippetsChange(Sender: TObject);
    procedure btnGerenciarSnippetsClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure edtTamFonteEnter(Sender: TObject);
    procedure edtTamFonteExit(Sender: TObject);
    procedure lblAtalhosVSCodeClick(Sender: TObject);
  private
    FIdDestaque: Integer;
    FCarregandoSnippets: Boolean;
    FCarregandoRegistro: Boolean;
    FStatusPadrao, sTamFonteOld: string;
    FOrigTitulo: string;
    FOrigPregador: string;
    FOrigDescricao: string;
    FIgnorarCloseQuery: Boolean;
    FAlterado: Boolean;

    { Workbench VS Code 1.147.0 }
    FWorkbenchMontado: Boolean;
    FVSConfig: TVSCodeSettings;
    FVSPalette: TVSCodeThemePalette;
    FActiveView: TVSCodeActivityView;
    FActiveTab: TVSCodeActiveTab;
    FSyncingSettingsUI: Boolean;
    FSnipIds: array of Integer;
    FRecentIds: array of Integer;
    FSearchLineNums: array of Integer;
    FOutlineLineNums: array of Integer;

    { Chrome / Shell }
    FpnlTitleBar: TPanel;
    FlblTitleDoc: TLabel;
    FlblTitleDirty: TLabel;
    FpnlCommandCenter: TPanel;
    FlblCommandCenter: TLabel;
    FBtnTopOvl3: TWebButton;
    FBtnTopSalvar: TWebButton;
    FBtnTopFechar: TWebButton;

    FpnlStatusBar: TPanel;
    FpnlStatusRemote: TPanel;
    FlblStatusRemote: TLabel;
    FlblStatusMsg: TLabel;
    FlblStatusWords: TLabel;
    FlblStatusLnCol: TLabel;
    FlblStatusSpaces: TLabel;
    FlblStatusEncoding: TLabel;
    FlblStatusWrap: TLabel;
    FlblStatusMinimap: TLabel;
    FlblStatusPopup: TLabel;
    FlblStatusTheme: TLabel;

    FpnlWorkspace: TPanel;
    FActivityBar: TVSCodeActivityBar;
    FpnlSideBar: TPanel;
    FSplitSideBar: TSplitter;
    FpnlSideHeader: TPanel;
    FlblSideTitle: TLabel;
    FBtnSideClose: TLabel;

    { Views da Side Bar }
    FpnlViewExplorer: TPanel;
    FlblExpMetaHdr: TLabel;
    FlblExpTitulo: TLabel;
    FlblExpPregador: TLabel;
    FlblExpSnipQuick: TLabel;
    FBtnExpGerSnip: TWebButton;
    FlblExpRecentHdr: TLabel;
    FlstDestaquesRecentes: TListBox;
    FlblExpAtalhosHdr: TLabel;
    FlblExpAtalhosBody: TLabel;

    FpnlViewSearch: TPanel;
    FlblSideFindCap: TLabel;
    FEdtSideFind: TEdit;
    FlblSideReplaceCap: TLabel;
    FEdtSideReplace: TEdit;
    FBtnSideFindRun: TWebButton;
    FBtnSideReplaceAll: TWebButton;
    FlstSearchResults: TListBox;

    FpnlViewSnippets: TPanel;
    FEdtSnippetFilter: TEdit;
    FlstSnippets: TListBox;
    FBtnSideAddSnip: TWebButton;

    FpnlViewOutline: TPanel;
    FlblOutlineHint: TLabel;
    FlstOutline: TListBox;

    FpnlViewSettings: TPanel;
    FsbSettings: TScrollBox;
    FcboSetTheme: TComboBox;
    FcboSetLayout: TComboBox;
    FcboSetFontFamily: TComboBox;
    FEdtSetFontSize: TEdit;
    FcboSetTabSize: TComboBox;
    FChkSetInsertSpaces: TCheckBox;
    FChkSetWordWrap: TCheckBox;
    FcboSetLineNumbers: TComboBox;
    FChkSetLineHighlight: TCheckBox;
    FChkSetIndentGuides: TCheckBox;
    FcboSetWhitespace: TComboBox;
    FcboSetRuler: TComboBox;
    FChkSetMinimap: TCheckBox;
    FcboSetMinimapAuto: TComboBox;
    FcboSetMinimapSize: TComboBox;
    FChkSetAutoClosingBrackets: TCheckBox;
    FChkSetAutoClosingQuotes: TCheckBox;
    FChkSetAutoSurround: TCheckBox;
    FChkSetAutoIndent: TCheckBox;
    FChkSetQuickSuggest: TCheckBox;
    FcboSetCursorStyle: TComboBox;
    FChkSetMouseWheelZoom: TCheckBox;
    FChkSetTrimOnSave: TCheckBox;
    FcboSetAutoSave: TComboBox;
    FEdtSetAutoSaveDelay: TEdit;
    FChkSetBreadcrumbs: TCheckBox;
    FChkSetStatusBar: TCheckBox;
    FChkSetActivityBar: TCheckBox;
    FBtnOpenJsonTab: TWebButton;
    FBtnResetSettings: TWebButton;

    { Editor Group }
    FpnlEditorGroup: TPanel;
    FpnlCompactMeta: TPanel;
    FlblCmpTitulo: TLabel;
    FlblCmpPregador: TLabel;
    FlblCmpSnip: TLabel;
    FpnlTabsBar: TPanel;
    FpnlTabDoc: TPanel;
    FpnlTabDocTop: TPanel;
    FlblTabDoc: TLabel;
    FlblTabDocDirty: TLabel;
    FpnlTabJson: TPanel;
    FpnlTabJsonTop: TPanel;
    FlblTabJson: TLabel;
    FBtnTabFind: TLabel;
    FBtnTabWrap: TLabel;
    FBtnTabMinimap: TLabel;
    FBtnTabCmd: TLabel;
    FpnlBreadcrumbs: TPanel;
    FlblBreadcrumbs: TLabel;

    FpnlEditorHost: TPanel;
    FGutter: TVSCodeLineGutter;
    FMinimap: TVSCodeMinimap;

    { Tab 2: settings.json editor }
    FpnlJsonBar: TPanel;
    FBtnJsonApply: TWebButton;
    FBtnJsonReset: TWebButton;
    FMemoSettingsJson: TMemo;

    { Floating Inline Find / Replace Widget }
    FpnlInlineFind: TPanel;
    FpnlFindRow: TPanel;
    FpnlReplaceRow: TPanel;
    FEdtFindInline: TEdit;
    FEdtReplaceInline: TEdit;
    FlblFindCount: TLabel;
    FBtnFindToggleRep: TLabel;
    FBtnFindCase: TLabel;
    FBtnFindPrev: TLabel;
    FBtnFindNext: TLabel;
    FBtnFindClose: TLabel;
    FBtnReplaceOne: TWebButton;
    FBtnReplaceAll: TWebButton;
    FFindMatchCase: Boolean;

    FTimerAutoSave: TTimer;

    procedure GarantirConexaoQueries;
    procedure RegistrarSnapshotOriginal;
    function TemAlteracoesPendentes: Boolean;
    function SalvarDestaque(AMostrarConfirmacao: Boolean): Boolean;
    procedure AoEditarCampo(Sender: TObject);
    procedure AoMudarStatusMultiCursor(Sender: TObject; AAtivo: Boolean;
      AQtdOcorrencias: Integer; const APalavra: string);
    procedure AoExpandirPrefixoSnippet(Sender: TObject; const APrefixo: string;
      var AConteudoSnippet: string; var AExpandir: Boolean);
    procedure AoObterSugestoesExternas(Sender: TObject; ALista: TStrings);
    procedure AoAtualizarTelemetriaEditor(Sender: TObject; ALinha, AColuna,
      APalavras, ACaracteres: Integer; AEstiloPopup: TVSCodePopupStyle);
    procedure btnEstiloPopupClick(Sender: TObject);
    procedure AtualizarTextoBotaoEstilo;
    procedure AoSalvarAtalhoCtrlS(Sender: TObject);
    procedure AoKeyPressSuprimirCtrl(Sender: TObject; var Key: Char);
    procedure btnLowerThirdOvl3Click(Sender: TObject);

    { Workbench Construction & Synchronization }
    procedure MontarWorkbenchVSCode;
    procedure AjustarLayoutCabecalhoEFind;
    procedure CriarSettingsControls;
    procedure SyncSettingsUIToConfig;
    procedure ApplyVSCodeConfig(ASaveINI: Boolean);
    procedure AtualizarCoresWorkbench;
    procedure AtualizarBreadcrumbsESecoes;
    procedure AtualizarListaDestaquesRecentes;
    procedure AtualizarListaSnippetsSide;
    procedure ExecutarBuscaSide;
    procedure SelecionarActivityView(Sender: TObject; AView: TVSCodeActivityView);
    procedure AlternarSideBar;
    procedure DefinirAbaAtiva(ATab: TVSCodeActiveTab);
    procedure AbrirFindInline(AComReplace: Boolean);
    procedure FecharFindInline;
    procedure AtualizarContagemFindInline;

    { Eventos Workbench }
    procedure OnActivitySelectView(Sender: TObject; AView: TVSCodeActivityView);
    procedure OnSideCloseClick(Sender: TObject);
    procedure OnSideBarResize(Sender: TObject);
    procedure OnCommandCenterClick(Sender: TObject);
    procedure OnTabDocClick(Sender: TObject);
    procedure OnTabJsonClick(Sender: TObject);
    procedure OnTabFindClick(Sender: TObject);
    procedure OnTabWrapClick(Sender: TObject);
    procedure OnTabMinimapClick(Sender: TObject);
    procedure OnStatusRemoteOrThemeClick(Sender: TObject);
    procedure OnStatusLnColClick(Sender: TObject);
    procedure OnStatusSpacesClick(Sender: TObject);
    procedure OnStatusPopupClick(Sender: TObject);
    procedure OnEditorViewportChange(Sender: TObject);
    procedure OnEditorRequestFindReplace(Sender: TObject; AWithReplace: Boolean);
    procedure OnEditorToggleWordWrap(Sender: TObject);
    procedure OnEditorToggleSideBar(Sender: TObject);
    procedure OnEditorFontSizeZoom(Sender: TObject);
    procedure OnDestaquesRecentesDblClick(Sender: TObject);
    procedure OnSnippetFilterChange(Sender: TObject);
    procedure OnSnippetsSideDblClick(Sender: TObject);
    procedure OnSearchResultsClick(Sender: TObject);
    procedure OnOutlineClick(Sender: TObject);
    procedure OnSideFindKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure OnSideFindRunClick(Sender: TObject);
    procedure OnSideReplaceAllClick(Sender: TObject);
    procedure OnAnySettingChanged(Sender: TObject);
    procedure OnJsonApplyClick(Sender: TObject);
    procedure OnJsonResetClick(Sender: TObject);
    procedure OnOpenJsonTabBtnClick(Sender: TObject);
    procedure OnFindInlineChange(Sender: TObject);
    procedure OnFindInlineKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure OnFindToggleRepClick(Sender: TObject);
    procedure OnFindCaseClick(Sender: TObject);
    procedure OnFindPrevClick(Sender: TObject);
    procedure OnFindNextClick(Sender: TObject);
    procedure OnFindCloseClick(Sender: TObject);
    procedure OnReplaceOneClick(Sender: TObject);
    procedure OnReplaceAllClick(Sender: TObject);
    procedure OnTimerAutoSaveTimer(Sender: TObject);
  protected
    procedure DoCreate; override;
    procedure Resize; override;
  public
    procedure CarregarListaSnippets;
    procedure IniciarNovoDestaque;
    procedure CarregarDestaque(AIdDestaque: Integer);
    procedure DescartarAlteracoesSemConfirmar;
    procedure ProjetarLowerThirdOvl3;
    property IdDestaque: Integer read FIdDestaque;
  end;

const
  { Aliases legados Dracula ($00BBGGRR) }
  CLR_DRACULA_BG      = $00362A28;
  CLR_DRACULA_MANTLE  = $002C2221;
  CLR_DRACULA_CHROME  = $00291F1E;
  CLR_DRACULA_CURRENT = $005A4744;
  CLR_DRACULA_FG      = $00F2F8F8;
  CLR_DRACULA_COMMENT = $00C98878;
  CLR_DRACULA_PURPLE  = $00F993BD;
  CLR_DRACULA_PINK    = $00C679FF;
  CLR_DRACULA_CYAN    = $00FDE98B;
  CLR_DRACULA_GREEN   = $007BFA50;
  CLR_DRACULA_ORANGE  = $006CB8FF;

var
  FormCadDestaque: TFormCadDestaque;

implementation

uses Math, udmDados, uAbas, uFormSnippetsCultos, uWebDialog, uWebIcons,
     uHistoricoCultoService, uVMixContracts, uGtTitler, uProjectionManager;

{$R *.dfm}

function PadLabel(const S: string; ALeft: Integer; ATop: Integer; AParent: TWinControl;
  ACol: TColor; ABold: Boolean = False; ASize: Integer = 8): TLabel;
begin
  Result := TLabel.Create(AParent.Owner);
  Result.Parent := AParent;
  Result.Left := ALeft;
  Result.Top := ATop;
  Result.Caption := S;
  Result.Font.Name := 'Segoe UI';
  Result.Font.Size := ASize;
  Result.Font.Color := ACol;
  if ABold then Result.Font.Style := [fsBold];
  Result.Transparent := True;
end;

procedure StyleFlatButton(B: TWebButton; const ACap: string; ALeft, ATop, AW, AH: Integer;
  AStyle: TWebButtonStyle; const AHint: string; AClick: TNotifyEvent);
begin
  B.Caption := ACap;
  B.SetBounds(ALeft, ATop, AW, AH);
  B.ButtonStyle := AStyle;
  B.Font.Name := 'Segoe UI';
  B.Font.Size := 8;
  B.Font.Style := [fsBold];
  B.Hint := AHint;
  B.ShowHint := AHint <> '';
  B.TabStop := False;
  B.OnClick := AClick;
end;

procedure TFormCadDestaque.GarantirConexaoQueries;
begin
  qrDestaque.IB_Connection := dmDados.cnMestre;
  qrDestaque.IB_Transaction := dmDados.IB_Transaction1;

  qSnippetsCultos.IB_Connection := dmDados.cnMestre;
  qSnippetsCultos.IB_Transaction := dmDados.IB_Transaction1;
end;

procedure TFormCadDestaque.DoCreate;
begin
  inherited DoCreate;
  Position := poDesigned;
  FVSConfig := LoadVSCodeSettingsFromINI(GetDefaultVSCodeIniPath);
  FVSPalette := GetVSCodeThemePalette(FVSConfig.ColorTheme);
  FActiveView := vavExplorer;
  FActiveTab := vatDocument;
  MontarWorkbenchVSCode;
end;

procedure TFormCadDestaque.Resize;
begin
  inherited Resize;
  AjustarLayoutCabecalhoEFind;
  if FGutter <> nil then FGutter.SincronizarComMemo;
  if FMinimap <> nil then FMinimap.SincronizarComMemo;
end;

procedure TFormCadDestaque.FormShow(Sender: TObject);
begin
  GarantirConexaoQueries;
  if not FWorkbenchMontado then
  begin
    FVSConfig := LoadVSCodeSettingsFromINI(GetDefaultVSCodeIniPath);
    FVSPalette := GetVSCodeThemePalette(FVSConfig.ColorTheme);
    FActiveView := vavExplorer;
    FActiveTab := vatDocument;
    MontarWorkbenchVSCode;
  end;

  CarregarListaSnippets;
  OnCloseQuery := FormCloseQuery;
  IB_EditTitulo.OnChange := AoEditarCampo;
  IB_EditPregador.OnChange := AoEditarCampo;
  IB_EditTitulo.OnKeyDown := FormKeyDown;
  IB_EditTitulo.OnKeyPress := AoKeyPressSuprimirCtrl;
  IB_EditPregador.OnKeyDown := FormKeyDown;
  IB_EditPregador.OnKeyPress := AoKeyPressSuprimirCtrl;
  cboSnippets.OnKeyDown := FormKeyDown;
  edtTamFonte.OnKeyDown := FormKeyDown;
  edtTamFonte.OnKeyPress := AoKeyPressSuprimirCtrl;
  IB_MemoDestaques.OnChange := AoEditarCampo;
  IB_MemoDestaques.OnSaveShortcut := AoSalvarAtalhoCtrlS;
  IB_MemoDestaques.OnMultiCursorChange := AoMudarStatusMultiCursor;
  IB_MemoDestaques.OnExpandirPrefixo := AoExpandirPrefixoSnippet;
  IB_MemoDestaques.OnObterSugestoesExternas := AoObterSugestoesExternas;
  IB_MemoDestaques.OnCursorTelemetry := AoAtualizarTelemetriaEditor;
  IB_MemoDestaques.OnViewportChange := OnEditorViewportChange;
  IB_MemoDestaques.OnRequestFindReplace := OnEditorRequestFindReplace;
  IB_MemoDestaques.OnToggleWordWrap := OnEditorToggleWordWrap;
  IB_MemoDestaques.OnToggleSideBar := OnEditorToggleSideBar;
  IB_MemoDestaques.OnFontSizeZoom := OnEditorFontSizeZoom;

  if FTimerAutoSave = nil then
  begin
    FTimerAutoSave := TTimer.Create(Self);
    FTimerAutoSave.Enabled := False;
    FTimerAutoSave.OnTimer := OnTimerAutoSaveTimer;
  end;

  if Trim(G_TamFontDestaques) <> '' then
    edtTamFonte.Text := Trim(G_TamFontDestaques);

  ApplyVSCodeConfig(False);
  AtualizarListaDestaquesRecentes;
  AtualizarListaSnippetsSide;
  AtualizarBreadcrumbsESecoes;
  Realign;
  AjustarLayoutCabecalhoEFind;
  Invalidate;
end;

procedure TFormCadDestaque.MontarWorkbenchVSCode;
  function MakeHeaderPill(AParent: TWinControl; const ACap, AHint: string;
    AClick: TNotifyEvent): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := AParent;
    Result.AutoSize := True;
    Result.Caption := '  ' + ACap + '  ';
    Result.Layout := tlCenter;
    Result.Cursor := crHandPoint;
    Result.Font.Name := 'Segoe UI';
    Result.Font.Size := 8;
    Result.Hint := AHint;
    Result.ShowHint := True;
    Result.OnClick := AClick;
  end;

  function MakeStatusItem(const ACap, AHint: string; AAlign: TAlign;
    AClick: TNotifyEvent): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := FpnlStatusBar;
    Result.AutoSize := True;
    Result.Caption := ' ' + ACap + ' ';
    Result.Layout := tlCenter;
    Result.Font.Name := 'Segoe UI';
    Result.Font.Size := 8;
    Result.Transparent := True;
    if Assigned(AClick) then
    begin
      Result.Cursor := crHandPoint;
      Result.OnClick := AClick;
    end;
    if AHint <> '' then
    begin
      Result.Hint := AHint;
      Result.ShowHint := True;
    end;
    Result.Tag := Ord(AAlign);
  end;
begin
  if FWorkbenchMontado then Exit;
  FWorkbenchMontado := True;

  { Preserva os componentes DFM ocultando e tirando do fluxo de alinhamento os containers legados }
  if pnlHeader <> nil then begin pnlHeader.Visible := False; pnlHeader.Align := alNone; pnlHeader.SetBounds(-2000, -2000, 1, 1); end;
  if pnlRodape <> nil then begin pnlRodape.Visible := False; pnlRodape.Align := alNone; pnlRodape.SetBounds(-2000, -2000, 1, 1); end;
  if pnlCorpo <> nil then begin pnlCorpo.Visible := False; pnlCorpo.Align := alNone; pnlCorpo.SetBounds(-2000, -2000, 1, 1); end;

  { 1. TOP TITLE BAR (35px, Estilo VS Code 1.147) }
  FpnlTitleBar := TPanel.Create(Self);
  FpnlTitleBar.Parent := Self;
  FpnlTitleBar.Align := alTop;
  FpnlTitleBar.Height := 35;
  FpnlTitleBar.BevelOuter := bvNone;
  FpnlTitleBar.ParentBackground := False;

  FlblTitleDoc := TLabel.Create(Self);
  FlblTitleDoc.Parent := FpnlTitleBar;
  FlblTitleDoc.SetBounds(12, 9, 260, 17);
  FlblTitleDoc.Font.Name := 'Segoe UI';
  FlblTitleDoc.Font.Size := 9;
  FlblTitleDoc.Font.Style := [fsBold];
  FlblTitleDoc.Caption := 'DestaquesCad - destaque_culto.txt';

  FlblTitleDirty := TLabel.Create(Self);
  FlblTitleDirty.Parent := FpnlTitleBar;
  FlblTitleDirty.SetBounds(278, 9, 120, 17);
  FlblTitleDirty.Font.Name := 'Segoe UI';
  FlblTitleDirty.Font.Size := 8;
  FlblTitleDirty.Caption := '';

  FpnlCommandCenter := TPanel.Create(Self);
  FpnlCommandCenter.Parent := FpnlTitleBar;
  FpnlCommandCenter.SetBounds(408, 5, 360, 24);
  FpnlCommandCenter.BevelOuter := bvNone;
  FpnlCommandCenter.BorderStyle := bsSingle;
  FpnlCommandCenter.ParentBackground := False;
  FpnlCommandCenter.Cursor := crHandPoint;
  FpnlCommandCenter.Anchors := [akTop, akLeft, akRight];
  FpnlCommandCenter.OnClick := OnCommandCenterClick;

  FlblCommandCenter := TLabel.Create(Self);
  FlblCommandCenter.Parent := FpnlCommandCenter;
  FlblCommandCenter.Align := alClient;
  FlblCommandCenter.Alignment := taCenter;
  FlblCommandCenter.Layout := tlCenter;
  FlblCommandCenter.Cursor := crHandPoint;
  FlblCommandCenter.Font.Name := 'Segoe UI';
  FlblCommandCenter.Font.Size := 8;
  FlblCommandCenter.Caption := 'Letras Utility  |  Paleta de Comandos  [F1 / Ctrl+Shift+P]';
  FlblCommandCenter.OnClick := OnCommandCenterClick;

  FBtnTopOvl3 := TWebButton.Create(Self);
  FBtnTopOvl3.Parent := FpnlTitleBar;
  StyleFlatButton(FBtnTopOvl3, 'Lower-Third (Ovl 3)', FpnlTitleBar.ClientWidth - 386, 4, 146, 27,
    wbsAmber, 'Projetar ou alternar Lower-Third no Overlay 3 (vMix)', btnLowerThirdOvl3Click);
  FBtnTopOvl3.Anchors := [akTop, akRight];

  FBtnTopSalvar := TWebButton.Create(Self);
  FBtnTopSalvar.Parent := FpnlTitleBar;
  StyleFlatButton(FBtnTopSalvar, 'Salvar [Ctrl+S]', FpnlTitleBar.ClientWidth - 232, 4, 122, 27,
    wbsSuccess, 'Salvar Destaque no banco e gerar arquivo TXT (Ctrl+S)', btnSalvarClick);
  FBtnTopSalvar.Anchors := [akTop, akRight];

  FBtnTopFechar := TWebButton.Create(Self);
  FBtnTopFechar.Parent := FpnlTitleBar;
  StyleFlatButton(FBtnTopFechar, 'Fechar Aba', FpnlTitleBar.ClientWidth - 102, 4, 90, 27,
    wbsDarkSlate, 'Fechar esta aba de destaque', btnCancelarClick);
  FBtnTopFechar.Anchors := [akTop, akRight];

  { 2. BOTTOM STATUS BAR (22px, Estilo VS Code 1.147) }
  FpnlStatusBar := TPanel.Create(Self);
  FpnlStatusBar.Parent := Self;
  FpnlStatusBar.Align := alBottom;
  FpnlStatusBar.Height := 22;
  FpnlStatusBar.BevelOuter := bvNone;
  FpnlStatusBar.ParentBackground := False;

  FpnlStatusRemote := TPanel.Create(Self);
  FpnlStatusRemote.Parent := FpnlStatusBar;
  FpnlStatusRemote.Width := 112;
  FpnlStatusRemote.BevelOuter := bvNone;
  FpnlStatusRemote.ParentBackground := False;
  FpnlStatusRemote.Cursor := crHandPoint;
  FpnlStatusRemote.OnClick := OnStatusRemoteOrThemeClick;

  FlblStatusRemote := TLabel.Create(Self);
  FlblStatusRemote.Parent := FpnlStatusRemote;
  FlblStatusRemote.Align := alClient;
  FlblStatusRemote.Alignment := taCenter;
  FlblStatusRemote.Layout := tlCenter;
  FlblStatusRemote.Font.Name := 'Segoe UI';
  FlblStatusRemote.Font.Size := 8;
  FlblStatusRemote.Font.Style := [fsBold];
  FlblStatusRemote.Cursor := crHandPoint;
  FlblStatusRemote.Caption := 'VS Code 1.147';
  FlblStatusRemote.Hint := 'Clique para alternar o Tema de Cores do Workbench';
  FlblStatusRemote.ShowHint := True;
  FlblStatusRemote.OnClick := OnStatusRemoteOrThemeClick;

  FlblStatusMsg := MakeStatusItem('Pronto para edi'#231#227'o.', 'Estado do salvamento e Auto Save', alLeft, nil);
  FlblStatusWords := MakeStatusItem('0 palavras | 0 chars', 'Contagem de palavras no destaque', alLeft, nil);

  { Posicoes Left explicitas antes de Align := alLeft garantem badge roxo na ponta esquerda }
  FpnlStatusRemote.Left := 0;
  FlblStatusMsg.Left := 200;
  FlblStatusWords.Left := 600;
  FpnlStatusRemote.Align := alLeft;
  FlblStatusMsg.Align := alLeft;
  FlblStatusWords.Align := alLeft;

  FlblStatusTheme := MakeStatusItem('Dracula', 'Alternar Tema (Dracula / 2026 Dark / Dark Modern / Light Modern / Monokai)', alRight, OnStatusRemoteOrThemeClick);
  FlblStatusPopup := MakeStatusItem('PopUp: Dark Monaco', 'Alternar estilo do PopUp (Ctrl+Alt+P)', alRight, OnStatusPopupClick);
  FlblStatusMinimap := MakeStatusItem('Minimap: On', 'Mostrar/ocultar Minimapa', alRight, OnTabMinimapClick);
  FlblStatusWrap := MakeStatusItem('Wrap: On', 'Alternar Quebra de Linha (Alt+Z)', alRight, OnTabWrapClick);
  FlblStatusEncoding := MakeStatusItem('UTF-8  CRLF', 'Codifica'#231#227'o do TXT gerado', alRight, nil);
  FlblStatusSpaces := MakeStatusItem('Spaces: 2', 'Alternar tamanho da tabula'#231#227'o (2 / 4)', alRight, OnStatusSpacesClick);
  FlblStatusLnCol := MakeStatusItem('Ln 1, Col 1', 'Ir para Linha (Ctrl+G)', alRight, OnStatusLnColClick);

  { Ordem visual esquerda -> direita no lado direito: Ln/Col | Spaces | UTF-8 | Wrap | Minimap | PopUp | Tema }
  FlblStatusTheme.Left := 2000;
  FlblStatusPopup.Left := 1900;
  FlblStatusMinimap.Left := 1800;
  FlblStatusWrap.Left := 1700;
  FlblStatusEncoding.Left := 1600;
  FlblStatusSpaces.Left := 1500;
  FlblStatusLnCol.Left := 1400;
  FlblStatusTheme.Align := alRight;
  FlblStatusPopup.Align := alRight;
  FlblStatusMinimap.Align := alRight;
  FlblStatusWrap.Align := alRight;
  FlblStatusEncoding.Align := alRight;
  FlblStatusSpaces.Align := alRight;
  FlblStatusLnCol.Align := alRight;

  { 3. WORKSPACE PRINCIPAL (Activity Bar + Side Bar + Editor Group) }
  FpnlWorkspace := TPanel.Create(Self);
  FpnlWorkspace.Parent := Self;
  FpnlWorkspace.Align := alClient;
  FpnlWorkspace.BevelOuter := bvNone;
  FpnlWorkspace.ParentBackground := False;

  FActivityBar := TVSCodeActivityBar.Create(Self);
  FActivityBar.Parent := FpnlWorkspace;
  FActivityBar.Align := alLeft;
  FActivityBar.Width := 48;
  FActivityBar.OnSelectView := OnActivitySelectView;

  FpnlSideBar := TPanel.Create(Self);
  FpnlSideBar.Parent := FpnlWorkspace;
  FpnlSideBar.Align := alLeft;
  FpnlSideBar.Width := EnsureRange(FVSConfig.SideBarWidth, 180, 480);
  FpnlSideBar.BevelOuter := bvNone;
  FpnlSideBar.ParentBackground := False;

  FSplitSideBar := TSplitter.Create(Self);
  FSplitSideBar.Parent := FpnlWorkspace;
  FSplitSideBar.Align := alLeft;
  FSplitSideBar.Width := 3;
  FSplitSideBar.MinSize := 180;
  FSplitSideBar.OnMoved := OnSideBarResize;

  FpnlSideHeader := TPanel.Create(Self);
  FpnlSideHeader.Parent := FpnlSideBar;
  FpnlSideHeader.Align := alTop;
  FpnlSideHeader.Height := 35;
  FpnlSideHeader.BevelOuter := bvNone;
  FpnlSideHeader.ParentBackground := False;

  FlblSideTitle := TLabel.Create(Self);
  FlblSideTitle.Parent := FpnlSideHeader;
  FlblSideTitle.SetBounds(12, 10, 190, 15);
  FlblSideTitle.Font.Name := 'Segoe UI';
  FlblSideTitle.Font.Size := 8;
  FlblSideTitle.Font.Style := [fsBold];
  FlblSideTitle.Caption := 'EXPLORER: DESTAQUE';

  FBtnSideClose := TLabel.Create(Self);
  FBtnSideClose.Parent := FpnlSideHeader;
  FBtnSideClose.Align := alRight;
  FBtnSideClose.Width := 28;
  FBtnSideClose.Alignment := taCenter;
  FBtnSideClose.Layout := tlCenter;
  FBtnSideClose.Cursor := crHandPoint;
  FBtnSideClose.Font.Name := 'Segoe UI';
  FBtnSideClose.Font.Size := 10;
  FBtnSideClose.Caption := 'x';
  FBtnSideClose.Hint := 'Ocultar Side Bar (Ctrl+B)';
  FBtnSideClose.ShowHint := True;
  FBtnSideClose.OnClick := OnSideCloseClick;

  { 3A. Side View: Explorer }
  FpnlViewExplorer := TPanel.Create(Self);
  FpnlViewExplorer.Parent := FpnlSideBar;
  FpnlViewExplorer.Align := alClient;
  FpnlViewExplorer.BevelOuter := bvNone;
  FpnlViewExplorer.ParentBackground := False;

  FlblExpMetaHdr := PadLabel('METADADOS DO CULTO', 12, 10, FpnlViewExplorer, clSilver, True, 8);
  FlblExpTitulo := PadLabel('T'#237'tulo do Culto:', 12, 30, FpnlViewExplorer, clSilver, False, 8);
  FlblExpPregador := PadLabel('Pregador / Obreiro:', 12, 78, FpnlViewExplorer, clSilver, False, 8);
  FlblExpSnipQuick := PadLabel('Aplicar Snippet:', 12, 126, FpnlViewExplorer, clSilver, False, 8);

  { Reparent dos campos DFM reais mantendo DataSource e eventos }
  IB_EditTitulo.Parent := FpnlViewExplorer;
  IB_EditTitulo.Anchors := [akLeft, akTop, akRight];
  IB_EditTitulo.SetBounds(12, 48, FpnlSideBar.Width - 24, 24);

  IB_EditPregador.Parent := FpnlViewExplorer;
  IB_EditPregador.Anchors := [akLeft, akTop, akRight];
  IB_EditPregador.SetBounds(12, 96, FpnlSideBar.Width - 24, 24);

  cboSnippets.Parent := FpnlViewExplorer;
  cboSnippets.Anchors := [akLeft, akTop, akRight];
  cboSnippets.SetBounds(12, 144, FpnlSideBar.Width - 24, 24);

  FBtnExpGerSnip := TWebButton.Create(Self);
  FBtnExpGerSnip.Parent := FpnlViewExplorer;
  FBtnExpGerSnip.Anchors := [akLeft, akTop, akRight];
  StyleFlatButton(FBtnExpGerSnip, 'Gerenciar Snippets...', 12, 174, FpnlSideBar.Width - 24, 26,
    wbsDarkSlate, 'Abrir cadastro completo de snippets de cultos', btnGerenciarSnippetsClick);

  FlblExpRecentHdr := PadLabel('DESTAQUES RECENTES (DUPLO CLIQUE)', 12, 212, FpnlViewExplorer, clSilver, True, 8);
  FlstDestaquesRecentes := TListBox.Create(Self);
  FlstDestaquesRecentes.Parent := FpnlViewExplorer;
  FlstDestaquesRecentes.BorderStyle := bsSingle;
  FlstDestaquesRecentes.Anchors := [akLeft, akTop, akRight, akBottom];
  FlstDestaquesRecentes.SetBounds(12, 230, FpnlSideBar.Width - 24, 220);
  FlstDestaquesRecentes.ItemHeight := 18;
  FlstDestaquesRecentes.Font.Name := 'Segoe UI';
  FlstDestaquesRecentes.Font.Size := 8;
  FlstDestaquesRecentes.OnDblClick := OnDestaquesRecentesDblClick;

  FlblExpAtalhosHdr := PadLabel('ATALHOS ESSENCIAIS', 12, FpnlViewExplorer.Height - 102, FpnlViewExplorer, clSilver, True, 8);
  FlblExpAtalhosHdr.Anchors := [akLeft, akBottom];
  FlblExpAtalhosBody := PadLabel(
    'Ctrl+S: Salvar | Ctrl+F/H: Buscar' + #13#10 +
    'Ctrl+D: Multi-Cursor | Alt+Z: Wrap' + #13#10 +
    'F1: Paleta | Ctrl+B: Side Bar',
    12, FpnlViewExplorer.Height - 84, FpnlViewExplorer, clSilver, False, 8);
  FlblExpAtalhosBody.Anchors := [akLeft, akBottom];
  FlblExpAtalhosBody.Cursor := crHandPoint;
  FlblExpAtalhosBody.OnClick := lblAtalhosVSCodeClick;

  { 3B. Side View: Search }
  FpnlViewSearch := TPanel.Create(Self);
  FpnlViewSearch.Parent := FpnlSideBar;
  FpnlViewSearch.Align := alClient;
  FpnlViewSearch.BevelOuter := bvNone;
  FpnlViewSearch.ParentBackground := False;
  FpnlViewSearch.Visible := False;

  FlblSideFindCap := PadLabel('Localizar no texto:', 12, 12, FpnlViewSearch, clSilver, False, 8);
  FEdtSideFind := TEdit.Create(Self);
  FEdtSideFind.Parent := FpnlViewSearch;
  FEdtSideFind.Anchors := [akLeft, akTop, akRight];
  FEdtSideFind.SetBounds(12, 30, FpnlSideBar.Width - 24, 23);
  FEdtSideFind.OnKeyDown := OnSideFindKeyDown;

  FlblSideReplaceCap := PadLabel('Substituir por:', 12, 60, FpnlViewSearch, clSilver, False, 8);
  FEdtSideReplace := TEdit.Create(Self);
  FEdtSideReplace.Parent := FpnlViewSearch;
  FEdtSideReplace.Anchors := [akLeft, akTop, akRight];
  FEdtSideReplace.SetBounds(12, 78, FpnlSideBar.Width - 24, 23);

  FBtnSideFindRun := TWebButton.Create(Self);
  FBtnSideFindRun.Parent := FpnlViewSearch;
  StyleFlatButton(FBtnSideFindRun, 'Buscar', 12, 108, 108, 25, wbsGhostBlue,
    'Listar ocorrencias no destaque', OnSideFindRunClick);

  FBtnSideReplaceAll := TWebButton.Create(Self);
  FBtnSideReplaceAll.Parent := FpnlViewSearch;
  StyleFlatButton(FBtnSideReplaceAll, 'Substituir Tudo', 126, 108, 120, 25, wbsDarkSlate,
    'Substituir todas as ocorrencias', OnSideReplaceAllClick);

  FlstSearchResults := TListBox.Create(Self);
  FlstSearchResults.Parent := FpnlViewSearch;
  FlstSearchResults.Anchors := [akLeft, akTop, akRight, akBottom];
  FlstSearchResults.SetBounds(12, 142, FpnlSideBar.Width - 24, 380);
  FlstSearchResults.Font.Name := 'Consolas';
  FlstSearchResults.Font.Size := 8;
  FlstSearchResults.OnClick := OnSearchResultsClick;

  { 3C. Side View: Snippets }
  FpnlViewSnippets := TPanel.Create(Self);
  FpnlViewSnippets.Parent := FpnlSideBar;
  FpnlViewSnippets.Align := alClient;
  FpnlViewSnippets.BevelOuter := bvNone;
  FpnlViewSnippets.ParentBackground := False;
  FpnlViewSnippets.Visible := False;

  FEdtSnippetFilter := TEdit.Create(Self);
  FEdtSnippetFilter.Parent := FpnlViewSnippets;
  FEdtSnippetFilter.Anchors := [akLeft, akTop, akRight];
  FEdtSnippetFilter.SetBounds(12, 12, FpnlSideBar.Width - 24, 23);
  FEdtSnippetFilter.OnChange := OnSnippetFilterChange;

  FlstSnippets := TListBox.Create(Self);
  FlstSnippets.Parent := FpnlViewSnippets;
  FlstSnippets.Anchors := [akLeft, akTop, akRight, akBottom];
  FlstSnippets.SetBounds(12, 42, FpnlSideBar.Width - 24, 440);
  FlstSnippets.Font.Name := 'Segoe UI';
  FlstSnippets.Font.Size := 8;
  FlstSnippets.Hint := 'Duplo clique para inserir snippet no cursor do editor';
  FlstSnippets.ShowHint := True;
  FlstSnippets.OnDblClick := OnSnippetsSideDblClick;

  FBtnSideAddSnip := TWebButton.Create(Self);
  FBtnSideAddSnip.Parent := FpnlViewSnippets;
  FBtnSideAddSnip.Anchors := [akLeft, akRight, akBottom];
  StyleFlatButton(FBtnSideAddSnip, '+ Gerenciar Snippets', 12, FpnlViewSnippets.Height - 36,
    FpnlSideBar.Width - 24, 26, wbsDarkSlate, 'Cadastrar ou editar snippets', btnGerenciarSnippetsClick);

  { 3D. Side View: Outline }
  FpnlViewOutline := TPanel.Create(Self);
  FpnlViewOutline.Parent := FpnlSideBar;
  FpnlViewOutline.Align := alClient;
  FpnlViewOutline.BevelOuter := bvNone;
  FpnlViewOutline.ParentBackground := False;
  FpnlViewOutline.Visible := False;

  FlblOutlineHint := PadLabel('Se'#231#245'es iniciadas por # ou t'#237'tulos:', 12, 10, FpnlViewOutline, clSilver, False, 8);
  FlstOutline := TListBox.Create(Self);
  FlstOutline.Parent := FpnlViewOutline;
  FlstOutline.Anchors := [akLeft, akTop, akRight, akBottom];
  FlstOutline.SetBounds(12, 30, FpnlSideBar.Width - 24, 480);
  FlstOutline.Font.Name := 'Segoe UI';
  FlstOutline.Font.Size := 8;
  FlstOutline.OnClick := OnOutlineClick;

  { 3E. Side View: Settings UI }
  FpnlViewSettings := TPanel.Create(Self);
  FpnlViewSettings.Parent := FpnlSideBar;
  FpnlViewSettings.Align := alClient;
  FpnlViewSettings.BevelOuter := bvNone;
  FpnlViewSettings.ParentBackground := False;
  FpnlViewSettings.Visible := False;
  CriarSettingsControls;

  { 4. EDITOR GROUP }
  FpnlEditorGroup := TPanel.Create(Self);
  FpnlEditorGroup.Parent := FpnlWorkspace;
  FpnlEditorGroup.Align := alClient;
  FpnlEditorGroup.BevelOuter := bvNone;
  FpnlEditorGroup.ParentBackground := False;

  FpnlCompactMeta := TPanel.Create(Self);
  FpnlCompactMeta.Parent := FpnlEditorGroup;
  FpnlCompactMeta.Align := alTop;
  FpnlCompactMeta.Height := 34;
  FpnlCompactMeta.BevelOuter := bvNone;
  FpnlCompactMeta.ParentBackground := False;
  FpnlCompactMeta.Visible := False;
  FlblCmpTitulo := PadLabel('T'#237'tulo:', 10, 9, FpnlCompactMeta, clSilver, True, 8);
  FlblCmpPregador := PadLabel('Pregador:', 300, 9, FpnlCompactMeta, clSilver, True, 8);
  FlblCmpSnip := PadLabel('Snippet:', 550, 9, FpnlCompactMeta, clSilver, True, 8);

  { Tabs Bar (35px) }
  FpnlTabsBar := TPanel.Create(Self);
  FpnlTabsBar.Parent := FpnlEditorGroup;
  FpnlTabsBar.Align := alTop;
  FpnlTabsBar.Height := 35;
  FpnlTabsBar.BevelOuter := bvNone;
  FpnlTabsBar.ParentBackground := False;

  FpnlTabDoc := TPanel.Create(Self);
  FpnlTabDoc.Parent := FpnlTabsBar;
  FpnlTabDoc.Left := 0;
  FpnlTabDoc.Width := 185;
  FpnlTabDoc.Align := alLeft;
  FpnlTabDoc.BevelOuter := bvNone;
  FpnlTabDoc.ParentBackground := False;
  FpnlTabDoc.Cursor := crHandPoint;
  FpnlTabDoc.OnClick := OnTabDocClick;

  FpnlTabDocTop := TPanel.Create(Self);
  FpnlTabDocTop.Parent := FpnlTabDoc;
  FpnlTabDocTop.Align := alTop;
  FpnlTabDocTop.Height := 2;
  FpnlTabDocTop.BevelOuter := bvNone;
  FpnlTabDocTop.ParentBackground := False;

  FlblTabDoc := TLabel.Create(Self);
  FlblTabDoc.Parent := FpnlTabDoc;
  FlblTabDoc.SetBounds(12, 9, 148, 17);
  FlblTabDoc.Font.Name := 'Segoe UI';
  FlblTabDoc.Font.Size := 8;
  FlblTabDoc.Font.Style := [fsBold];
  FlblTabDoc.Caption := 'TXT  destaque_culto.txt';
  FlblTabDoc.Cursor := crHandPoint;
  FlblTabDoc.OnClick := OnTabDocClick;

  FlblTabDocDirty := TLabel.Create(Self);
  FlblTabDocDirty.Parent := FpnlTabDoc;
  FlblTabDocDirty.SetBounds(165, 8, 16, 17);
  FlblTabDocDirty.Font.Name := 'Segoe UI';
  FlblTabDocDirty.Font.Size := 9;
  FlblTabDocDirty.Font.Style := [fsBold];
  FlblTabDocDirty.Caption := '';
  FlblTabDocDirty.OnClick := OnTabDocClick;

  FpnlTabJson := TPanel.Create(Self);
  FpnlTabJson.Parent := FpnlTabsBar;
  FpnlTabJson.Left := 200;
  FpnlTabJson.Width := 136;
  FpnlTabJson.Align := alLeft;
  FpnlTabJson.BevelOuter := bvNone;
  FpnlTabJson.ParentBackground := False;
  FpnlTabJson.Cursor := crHandPoint;
  FpnlTabJson.OnClick := OnTabJsonClick;

  FpnlTabJsonTop := TPanel.Create(Self);
  FpnlTabJsonTop.Parent := FpnlTabJson;
  FpnlTabJsonTop.Align := alTop;
  FpnlTabJsonTop.Height := 2;
  FpnlTabJsonTop.BevelOuter := bvNone;
  FpnlTabJsonTop.ParentBackground := False;

  FlblTabJson := TLabel.Create(Self);
  FlblTabJson.Parent := FpnlTabJson;
  FlblTabJson.Align := alClient;
  FlblTabJson.Alignment := taCenter;
  FlblTabJson.Layout := tlCenter;
  FlblTabJson.Font.Name := 'Segoe UI';
  FlblTabJson.Font.Size := 8;
  FlblTabJson.Caption := '{ } settings.json';
  FlblTabJson.Cursor := crHandPoint;
  FlblTabJson.OnClick := OnTabJsonClick;

  FBtnTabCmd := MakeHeaderPill(FpnlTabsBar, 'Paleta [F1]', 'Abrir Paleta de Comandos (F1)', OnCommandCenterClick);
  FBtnTabMinimap := MakeHeaderPill(FpnlTabsBar, 'Minimap', 'Alternar Minimapa', OnTabMinimapClick);
  FBtnTabWrap := MakeHeaderPill(FpnlTabsBar, 'Alt+Z Wrap', 'Alternar Quebra de Linha (Alt+Z)', OnTabWrapClick);
  FBtnTabFind := MakeHeaderPill(FpnlTabsBar, 'Ctrl+F Find', 'Abrir Localizar/Substituir inline (Ctrl+F)', OnTabFindClick);
  FBtnTabCmd.Left := 2000;
  FBtnTabMinimap.Left := 1900;
  FBtnTabWrap.Left := 1800;
  FBtnTabFind.Left := 1700;
  FBtnTabCmd.Align := alRight;
  FBtnTabMinimap.Align := alRight;
  FBtnTabWrap.Align := alRight;
  FBtnTabFind.Align := alRight;

  { Breadcrumbs (22px) }
  FpnlBreadcrumbs := TPanel.Create(Self);
  FpnlBreadcrumbs.Parent := FpnlEditorGroup;
  FpnlBreadcrumbs.Align := alTop;
  FpnlBreadcrumbs.Height := 22;
  FpnlBreadcrumbs.BevelOuter := bvNone;
  FpnlBreadcrumbs.ParentBackground := False;

  FlblBreadcrumbs := TLabel.Create(Self);
  FlblBreadcrumbs.Parent := FpnlBreadcrumbs;
  FlblBreadcrumbs.Align := alClient;
  FlblBreadcrumbs.Layout := tlCenter;
  FlblBreadcrumbs.Font.Name := 'Segoe UI';
  FlblBreadcrumbs.Font.Size := 8;
  FlblBreadcrumbs.Caption := '  DESTAQUES  >  Novo Destaque';

  { Editor Host }
  FpnlEditorHost := TPanel.Create(Self);
  FpnlEditorHost.Parent := FpnlEditorGroup;
  FpnlEditorHost.Align := alClient;
  FpnlEditorHost.BevelOuter := bvNone;
  FpnlEditorHost.ParentBackground := False;

  FGutter := TVSCodeLineGutter.Create(Self);
  FGutter.Parent := FpnlEditorHost;
  FGutter.Align := alLeft;

  FMinimap := TVSCodeMinimap.Create(Self);
  FMinimap.Parent := FpnlEditorHost;
  FMinimap.Align := alRight;

  { Reparent do IB_MemoDestaques real mantendo DataField/DataSource }
  IB_MemoDestaques.Parent := FpnlEditorHost;
  IB_MemoDestaques.Align := alClient;
  IB_MemoDestaques.BorderStyle := bsNone;
  IB_MemoDestaques.Ctl3D := False;

  FGutter.Memo := IB_MemoDestaques;
  FMinimap.Memo := IB_MemoDestaques;

  { Tab settings.json }
  FpnlJsonBar := TPanel.Create(Self);
  FpnlJsonBar.Parent := FpnlEditorHost;
  FpnlJsonBar.Align := alTop;
  FpnlJsonBar.Height := 34;
  FpnlJsonBar.BevelOuter := bvNone;
  FpnlJsonBar.ParentBackground := False;
  FpnlJsonBar.Visible := False;

  FBtnJsonApply := TWebButton.Create(Self);
  FBtnJsonApply.Parent := FpnlJsonBar;
  StyleFlatButton(FBtnJsonApply, 'Aplicar settings.json', 10, 4, 150, 26, wbsSuccess,
    'Aplicar e salvar configuracoes JSON no LetrasConfig.ini', OnJsonApplyClick);

  FBtnJsonReset := TWebButton.Create(Self);
  FBtnJsonReset.Parent := FpnlJsonBar;
  StyleFlatButton(FBtnJsonReset, 'Restaurar Padrao Dracula', 168, 4, 175, 26, wbsDarkSlate,
    'Restaurar padrao VS Code 1.147 Dracula', OnJsonResetClick);

  FMemoSettingsJson := TMemo.Create(Self);
  FMemoSettingsJson.Parent := FpnlEditorHost;
  FMemoSettingsJson.Align := alClient;
  FMemoSettingsJson.BorderStyle := bsNone;
  FMemoSettingsJson.ScrollBars := ssBoth;
  FMemoSettingsJson.Font.Name := 'Consolas';
  FMemoSettingsJson.Font.Size := 10;
  FMemoSettingsJson.Visible := False;

  { Floating Inline Find/Replace Widget }
  FpnlInlineFind := TPanel.Create(Self);
  FpnlInlineFind.Parent := FpnlEditorHost;
  FpnlInlineFind.SetBounds(FpnlEditorHost.ClientWidth - 436, 8, 344, 34);
  FpnlInlineFind.Anchors := [akTop, akRight];
  FpnlInlineFind.BevelOuter := bvNone;
  FpnlInlineFind.BorderStyle := bsSingle;
  FpnlInlineFind.ParentBackground := False;
  FpnlInlineFind.Visible := False;

  FpnlFindRow := TPanel.Create(Self);
  FpnlFindRow.Parent := FpnlInlineFind;
  FpnlFindRow.Align := alTop;
  FpnlFindRow.Height := 32;
  FpnlFindRow.BevelOuter := bvNone;
  FpnlFindRow.ParentBackground := False;

  FBtnFindToggleRep := TLabel.Create(Self);
  FBtnFindToggleRep.Parent := FpnlFindRow;
  FBtnFindToggleRep.SetBounds(4, 6, 16, 20);
  FBtnFindToggleRep.Alignment := taCenter;
  FBtnFindToggleRep.Layout := tlCenter;
  FBtnFindToggleRep.Cursor := crHandPoint;
  FBtnFindToggleRep.Caption := '>';
  FBtnFindToggleRep.Hint := 'Expandir Substituir (Ctrl+H)';
  FBtnFindToggleRep.ShowHint := True;
  FBtnFindToggleRep.OnClick := OnFindToggleRepClick;

  FEdtFindInline := TEdit.Create(Self);
  FEdtFindInline.Parent := FpnlFindRow;
  FEdtFindInline.SetBounds(22, 5, 168, 22);
  FEdtFindInline.OnChange := OnFindInlineChange;
  FEdtFindInline.OnKeyDown := OnFindInlineKeyDown;

  FlblFindCount := TLabel.Create(Self);
  FlblFindCount.Parent := FpnlFindRow;
  FlblFindCount.SetBounds(194, 8, 52, 16);
  FlblFindCount.AutoSize := False;
  FlblFindCount.Alignment := taCenter;
  FlblFindCount.Caption := '0/0';

  FBtnFindCase := TLabel.Create(Self);
  FBtnFindCase.Parent := FpnlFindRow;
  FBtnFindCase.SetBounds(248, 6, 22, 20);
  FBtnFindCase.Alignment := taCenter;
  FBtnFindCase.Layout := tlCenter;
  FBtnFindCase.Cursor := crHandPoint;
  FBtnFindCase.Font.Style := [fsBold];
  FBtnFindCase.Caption := 'Aa';
  FBtnFindCase.Hint := 'Diferenciar mai'#250'sculas/min'#250'sculas';
  FBtnFindCase.ShowHint := True;
  FBtnFindCase.OnClick := OnFindCaseClick;

  FBtnFindPrev := TLabel.Create(Self);
  FBtnFindPrev.Parent := FpnlFindRow;
  FBtnFindPrev.SetBounds(272, 6, 20, 20);
  FBtnFindPrev.Alignment := taCenter;
  FBtnFindPrev.Layout := tlCenter;
  FBtnFindPrev.Cursor := crHandPoint;
  FBtnFindPrev.Caption := '^';
  FBtnFindPrev.Hint := 'Anterior (Shift+Enter)';
  FBtnFindPrev.ShowHint := True;
  FBtnFindPrev.OnClick := OnFindPrevClick;

  FBtnFindNext := TLabel.Create(Self);
  FBtnFindNext.Parent := FpnlFindRow;
  FBtnFindNext.SetBounds(294, 6, 20, 20);
  FBtnFindNext.Alignment := taCenter;
  FBtnFindNext.Layout := tlCenter;
  FBtnFindNext.Cursor := crHandPoint;
  FBtnFindNext.Caption := 'v';
  FBtnFindNext.Hint := 'Pr'#243'ximo (Enter)';
  FBtnFindNext.ShowHint := True;
  FBtnFindNext.OnClick := OnFindNextClick;

  FBtnFindClose := TLabel.Create(Self);
  FBtnFindClose.Parent := FpnlFindRow;
  FBtnFindClose.SetBounds(316, 6, 20, 20);
  FBtnFindClose.Alignment := taCenter;
  FBtnFindClose.Layout := tlCenter;
  FBtnFindClose.Cursor := crHandPoint;
  FBtnFindClose.Caption := 'x';
  FBtnFindClose.Hint := 'Fechar (Esc)';
  FBtnFindClose.ShowHint := True;
  FBtnFindClose.OnClick := OnFindCloseClick;

  FpnlReplaceRow := TPanel.Create(Self);
  FpnlReplaceRow.Parent := FpnlInlineFind;
  FpnlReplaceRow.Align := alTop;
  FpnlReplaceRow.Height := 32;
  FpnlReplaceRow.BevelOuter := bvNone;
  FpnlReplaceRow.ParentBackground := False;
  FpnlReplaceRow.Visible := False;

  FEdtReplaceInline := TEdit.Create(Self);
  FEdtReplaceInline.Parent := FpnlReplaceRow;
  FEdtReplaceInline.SetBounds(22, 5, 168, 22);
  FEdtReplaceInline.OnKeyDown := OnFindInlineKeyDown;

  FBtnReplaceOne := TWebButton.Create(Self);
  FBtnReplaceOne.Parent := FpnlReplaceRow;
  StyleFlatButton(FBtnReplaceOne, 'Subst.', 196, 4, 68, 24, wbsDarkSlate,
    'Substituir ocorrencia atual', OnReplaceOneClick);

  FBtnReplaceAll := TWebButton.Create(Self);
  FBtnReplaceAll.Parent := FpnlReplaceRow;
  StyleFlatButton(FBtnReplaceAll, 'Todas', 268, 4, 68, 24, wbsGhostBlue,
    'Substituir todas as ocorrencias', OnReplaceAllClick);

  SyncSettingsUIToConfig;
end;

procedure TFormCadDestaque.AjustarLayoutCabecalhoEFind;
var
  CmdLeft, CmdRight, CmdW, FindRightOff: Integer;
begin
  if not FWorkbenchMontado then Exit;

  if (FpnlTitleBar <> nil) and (FBtnTopFechar <> nil) then
  begin
    FBtnTopFechar.SetBounds(FpnlTitleBar.ClientWidth - 100, 4, 90, 27);
    FBtnTopSalvar.SetBounds(FBtnTopFechar.Left - 130, 4, 122, 27);
    FBtnTopOvl3.SetBounds(FBtnTopSalvar.Left - 154, 4, 146, 27);

    if FpnlCommandCenter <> nil then
    begin
      CmdLeft := FlblTitleDoc.Left + FlblTitleDoc.Width + 10;
      if FlblTitleDirty.Caption <> '' then
        CmdLeft := FlblTitleDirty.Left + FlblTitleDirty.Width + 12;
      CmdRight := FBtnTopOvl3.Left - 16;
      if CmdRight - CmdLeft >= 200 then
      begin
        CmdW := Min(460, CmdRight - CmdLeft);
        FpnlCommandCenter.Visible := True;
        FpnlCommandCenter.SetBounds(CmdLeft + ((CmdRight - CmdLeft - CmdW) div 2), 5, CmdW, 24);
      end
      else
        FpnlCommandCenter.Visible := False;
    end;
  end;

  if (FpnlEditorHost <> nil) and (FpnlInlineFind <> nil) then
  begin
    if (FMinimap <> nil) and FMinimap.Visible then
      FindRightOff := FMinimap.Width + 14
    else
      FindRightOff := 14;
    FpnlInlineFind.Left := Max(8, FpnlEditorHost.ClientWidth - FpnlInlineFind.Width - FindRightOff);
    FpnlInlineFind.Top := 8;
  end;
end;

procedure TFormCadDestaque.CriarSettingsControls;
var
  Y: Integer;

  procedure AddTitle(const S: string);
  var
    L: TLabel;
  begin
    L := TLabel.Create(Self);
    L.Parent := FsbSettings;
    L.SetBounds(8, Y, 225, 15);
    L.Font.Name := 'Segoe UI';
    L.Font.Size := 8;
    L.Font.Style := [fsBold];
    L.Caption := S;
    Inc(Y, 20);
  end;

  function AddCombo(const ACap: string; const Items: array of string): TComboBox;
  var
    L: TLabel;
    I: Integer;
  begin
    L := TLabel.Create(Self);
    L.Parent := FsbSettings;
    L.SetBounds(8, Y, 220, 14);
    L.Font.Name := 'Segoe UI';
    L.Font.Size := 8;
    L.Caption := ACap;
    Inc(Y, 16);

    Result := TComboBox.Create(Self);
    Result.Parent := FsbSettings;
    Result.Style := csDropDownList;
    Result.SetBounds(8, Y, 220, 21);
    Result.Font.Name := 'Segoe UI';
    Result.Font.Size := 8;
    for I := Low(Items) to High(Items) do
      Result.Items.Add(Items[I]);
    Result.OnChange := OnAnySettingChanged;
    Inc(Y, 27);
  end;

  function AddCheck(const ACap: string): TCheckBox;
  begin
    Result := TCheckBox.Create(Self);
    Result.Parent := FsbSettings;
    Result.SetBounds(8, Y, 222, 18);
    Result.Font.Name := 'Segoe UI';
    Result.Font.Size := 8;
    Result.Caption := ACap;
    Result.OnClick := OnAnySettingChanged;
    Inc(Y, 21);
  end;

  function AddEditLine(const ACap: string): TEdit;
  var
    L: TLabel;
  begin
    L := TLabel.Create(Self);
    L.Parent := FsbSettings;
    L.SetBounds(8, Y + 3, 156, 14);
    L.Font.Name := 'Segoe UI';
    L.Font.Size := 8;
    L.Caption := ACap;

    Result := TEdit.Create(Self);
    Result.Parent := FsbSettings;
    Result.SetBounds(168, Y, 60, 21);
    Result.Font.Name := 'Segoe UI';
    Result.Font.Size := 8;
    Result.OnExit := OnAnySettingChanged;
    Inc(Y, 26);
  end;
begin
  FsbSettings := TScrollBox.Create(Self);
  FsbSettings.Parent := FpnlViewSettings;
  FsbSettings.Align := alClient;
  FsbSettings.BorderStyle := bsNone;
  FsbSettings.VertScrollBar.Tracking := True;

  Y := 8;
  AddTitle('WORKBENCH & APAR'#202'NCIA');
  FcboSetTheme := AddCombo('workbench.colorTheme:',
    ['Dracula Official', 'VS Code 2026 Dark', 'Dark Modern', 'Light Modern', 'Monokai Classic']);
  FcboSetLayout := AddCombo('workbench.layoutStyle:',
    ['Estilo 1 - Dracula IDE Classico', 'Estilo 2 - Modern 2026 Floating', 'Estilo 3 - Compact Broadcast']);
  FChkSetBreadcrumbs := AddCheck('breadcrumbs.enabled');
  FChkSetStatusBar := AddCheck('workbench.statusBar.visible');
  FChkSetActivityBar := AddCheck('workbench.activityBar.visible');

  Inc(Y, 6);
  AddTitle('TIPOGRAFIA & RENDERIZA'#199#195'O');
  FcboSetFontFamily := AddCombo('editor.fontFamily:',
    ['Consolas', 'Cascadia Code', 'Courier New', 'Segoe UI', 'Lucida Console']);
  FEdtSetFontSize := AddEditLine('editor.fontSize (8..36):');
  FcboSetTabSize := AddCombo('editor.tabSize:', ['2', '4', '8']);
  FChkSetInsertSpaces := AddCheck('editor.insertSpaces');
  FChkSetWordWrap := AddCheck('editor.wordWrap (Alt+Z)');
  FcboSetLineNumbers := AddCombo('editor.lineNumbers:', ['on', 'relative', 'off']);
  FChkSetLineHighlight := AddCheck('editor.renderLineHighlight');
  FChkSetIndentGuides := AddCheck('editor.guides.indentation');
  FcboSetWhitespace := AddCombo('editor.renderWhitespace:', ['none', 'boundary', 'all']);
  FcboSetRuler := AddCombo('editor.rulerColumn:', ['0 (Desativado)', '80', '100', '120']);
  FcboSetCursorStyle := AddCombo('editor.cursorStyle:', ['line', 'block', 'underline']);

  Inc(Y, 6);
  AddTitle('MINIMAPA');
  FChkSetMinimap := AddCheck('editor.minimap.enabled');
  FcboSetMinimapAuto := AddCombo('editor.minimap.autohide:', ['none', 'mouseover']);
  FcboSetMinimapSize := AddCombo('editor.minimap.size:', ['proportional', 'fill']);

  Inc(Y, 6);
  AddTitle('DIGITA'#199#195'O & AUTO SAVE');
  FChkSetAutoClosingBrackets := AddCheck('editor.autoClosingBrackets');
  FChkSetAutoClosingQuotes := AddCheck('editor.autoClosingQuotes');
  FChkSetAutoSurround := AddCheck('editor.autoSurround');
  FChkSetAutoIndent := AddCheck('editor.autoIndent');
  FChkSetQuickSuggest := AddCheck('editor.quickSuggestions');
  FChkSetMouseWheelZoom := AddCheck('editor.mouseWheelZoom (Ctrl+Roda)');
  FChkSetTrimOnSave := AddCheck('files.trimTrailingWhitespace');
  FcboSetAutoSave := AddCombo('files.autoSave:', ['off', 'afterDelay']);
  FEdtSetAutoSaveDelay := AddEditLine('files.autoSaveDelay (ms):');

  Inc(Y, 6);
  FBtnOpenJsonTab := TWebButton.Create(Self);
  FBtnOpenJsonTab.Parent := FsbSettings;
  StyleFlatButton(FBtnOpenJsonTab, 'Editar settings.json...', 8, Y, 220, 26, wbsGhostBlue,
    'Abrir aba JSON editavel', OnOpenJsonTabBtnClick);
  Inc(Y, 32);

  FBtnResetSettings := TWebButton.Create(Self);
  FBtnResetSettings.Parent := FsbSettings;
  StyleFlatButton(FBtnResetSettings, 'Restaurar Padr'#227'o 1.147', 8, Y, 220, 26, wbsDarkSlate,
    'Voltar configuracoes ao padrao Dracula IDE', OnJsonResetClick);
end;

procedure TFormCadDestaque.SyncSettingsUIToConfig;
var
  Idx: Integer;
begin
  if not FWorkbenchMontado then Exit;
  FSyncingSettingsUI := True;
  try
    FcboSetTheme.ItemIndex := Ord(FVSConfig.ColorTheme);
    FcboSetLayout.ItemIndex := Ord(FVSConfig.LayoutStyle);
    FChkSetBreadcrumbs.Checked := FVSConfig.BreadcrumbsEnabled;
    FChkSetStatusBar.Checked := FVSConfig.StatusBarVisible;
    FChkSetActivityBar.Checked := FVSConfig.ActivityBarVisible;

    Idx := FcboSetFontFamily.Items.IndexOf(FVSConfig.FontFamily);
    if Idx < 0 then Idx := 0;
    FcboSetFontFamily.ItemIndex := Idx;
    FEdtSetFontSize.Text := IntToStr(FVSConfig.FontSize);

    if FVSConfig.TabSize = 4 then FcboSetTabSize.ItemIndex := 1
    else if FVSConfig.TabSize = 8 then FcboSetTabSize.ItemIndex := 2
    else FcboSetTabSize.ItemIndex := 0;

    FChkSetInsertSpaces.Checked := FVSConfig.InsertSpaces;
    FChkSetWordWrap.Checked := FVSConfig.WordWrap;
    FcboSetLineNumbers.ItemIndex := Ord(FVSConfig.LineNumbers);
    FChkSetLineHighlight.Checked := FVSConfig.RenderLineHighlight;
    FChkSetIndentGuides.Checked := FVSConfig.GuidesIndentation;
    FcboSetWhitespace.ItemIndex := Ord(FVSConfig.RenderWhitespace);

    if FVSConfig.RulerColumn = 80 then FcboSetRuler.ItemIndex := 1
    else if FVSConfig.RulerColumn = 100 then FcboSetRuler.ItemIndex := 2
    else if FVSConfig.RulerColumn = 120 then FcboSetRuler.ItemIndex := 3
    else FcboSetRuler.ItemIndex := 0;

    FcboSetCursorStyle.ItemIndex := Ord(FVSConfig.CursorStyle);
    FChkSetMinimap.Checked := FVSConfig.MinimapEnabled;
    FcboSetMinimapAuto.ItemIndex := Ord(FVSConfig.MinimapAutohide);
    FcboSetMinimapSize.ItemIndex := Ord(FVSConfig.MinimapSize);

    FChkSetAutoClosingBrackets.Checked := FVSConfig.AutoClosingBrackets;
    FChkSetAutoClosingQuotes.Checked := FVSConfig.AutoClosingQuotes;
    FChkSetAutoSurround.Checked := FVSConfig.AutoSurround;
    FChkSetAutoIndent.Checked := FVSConfig.AutoIndent;
    FChkSetQuickSuggest.Checked := FVSConfig.QuickSuggestions;
    FChkSetMouseWheelZoom.Checked := FVSConfig.MouseWheelZoom;
    FChkSetTrimOnSave.Checked := FVSConfig.TrimTrailingWhitespaceOnSave;
    FcboSetAutoSave.ItemIndex := Ord(FVSConfig.AutoSave);
    FEdtSetAutoSaveDelay.Text := IntToStr(FVSConfig.AutoSaveDelayMs);
  finally
    FSyncingSettingsUI := False;
  end;
end;

procedure TFormCadDestaque.ApplyVSCodeConfig(ASaveINI: Boolean);
var
  P: TVSCodeThemePalette;
  TabSpc: string;
begin
  FVSPalette := GetVSCodeThemePalette(FVSConfig.ColorTheme);
  P := FVSPalette;

  if ASaveINI then
  begin
    SaveVSCodeSettingsToINI(GetDefaultVSCodeIniPath, FVSConfig);
    G_TamFontDestaques := IntToStr(FVSConfig.FontSize);
    if dmDados <> nil then
      dmDados.SalvarConfiguracoes;
  end;

  if not FWorkbenchMontado then Exit;

  { Sincroniza propriedades reais do motor TWebIBMemo }
  IB_MemoDestaques.Font.Name := FVSConfig.FontFamily;
  IB_MemoDestaques.Font.Size := FVSConfig.FontSize;
  IB_MemoDestaques.TabSize := FVSConfig.TabSize;
  IB_MemoDestaques.InsertSpaces := FVSConfig.InsertSpaces;
  IB_MemoDestaques.WordWrap := FVSConfig.WordWrap;
  if FVSConfig.WordWrap then
    IB_MemoDestaques.ScrollBars := ssVertical
  else
    IB_MemoDestaques.ScrollBars := ssBoth;
  IB_MemoDestaques.AutoClosingBrackets := FVSConfig.AutoClosingBrackets;
  IB_MemoDestaques.AutoClosingQuotes := FVSConfig.AutoClosingQuotes;
  IB_MemoDestaques.AutoSurround := FVSConfig.AutoSurround;
  IB_MemoDestaques.AutoIndent := FVSConfig.AutoIndent;
  IB_MemoDestaques.AutoCompleteAtivo := FVSConfig.QuickSuggestions;
  IB_MemoDestaques.MouseWheelZoom := FVSConfig.MouseWheelZoom;
  IB_MemoDestaques.RenderLineHighlight := FVSConfig.RenderLineHighlight;
  IB_MemoDestaques.GuidesIndentation := FVSConfig.GuidesIndentation;
  IB_MemoDestaques.RenderWhitespaceMode := Ord(FVSConfig.RenderWhitespace);
  IB_MemoDestaques.RulerColumn := FVSConfig.RulerColumn;
  IB_MemoDestaques.CursorStyle := Ord(FVSConfig.CursorStyle);
  IB_MemoDestaques.HighlightLineColor := P.EditorLineHighlight;
  IB_MemoDestaques.IndentGuideColor := P.IndentGuideColor;
  IB_MemoDestaques.WhitespaceColor := P.WhitespaceColor;
  IB_MemoDestaques.RulerColor := P.RulerColor;

  { Sincroniza Layout Style (Estilo 1 = Classico IDE, Estilo 2 = Modern 2026, Estilo 3 = Compact Broadcast) }
  if FVSConfig.LayoutStyle = vlsModern2026 then
  begin
    FpnlWorkspace.BorderWidth := 6;
    FActivityBar.Width := 48;
  end
  else if FVSConfig.LayoutStyle = vlsCompactBroadcast then
  begin
    FpnlWorkspace.BorderWidth := 0;
    FActivityBar.Width := 42;
  end
  else
  begin
    FpnlWorkspace.BorderWidth := 0;
    FActivityBar.Width := 48;
  end;

  { Em Estilo 3, Título/Pregador/Snippet vão na faixa horizontal compacta; em Estilo 1 e 2 ficam na SideBar Explorer }
  FpnlCompactMeta.Visible := (FVSConfig.LayoutStyle = vlsCompactBroadcast);
  if FVSConfig.LayoutStyle = vlsCompactBroadcast then
  begin
    IB_EditTitulo.Parent := FpnlCompactMeta;
    IB_EditTitulo.Anchors := [akLeft, akTop];
    IB_EditTitulo.SetBounds(56, 5, 232, 24);
    IB_EditPregador.Parent := FpnlCompactMeta;
    IB_EditPregador.Anchors := [akLeft, akTop];
    IB_EditPregador.SetBounds(360, 5, 178, 24);
    cboSnippets.Parent := FpnlCompactMeta;
    cboSnippets.Anchors := [akLeft, akTop, akRight];
    cboSnippets.SetBounds(604, 5, Max(140, FpnlCompactMeta.ClientWidth - 616), 24);
    FlblCmpTitulo.Visible := True;
    FlblCmpPregador.Visible := True;
    FlblCmpSnip.Visible := True;
  end
  else
  begin
    IB_EditTitulo.Parent := FpnlViewExplorer;
    IB_EditTitulo.Anchors := [akLeft, akTop, akRight];
    IB_EditTitulo.SetBounds(12, 48, FpnlSideBar.ClientWidth - 24, 24);
    IB_EditPregador.Parent := FpnlViewExplorer;
    IB_EditPregador.Anchors := [akLeft, akTop, akRight];
    IB_EditPregador.SetBounds(12, 96, FpnlSideBar.ClientWidth - 24, 24);
    cboSnippets.Parent := FpnlViewExplorer;
    cboSnippets.Anchors := [akLeft, akTop, akRight];
    cboSnippets.SetBounds(12, 144, FpnlSideBar.ClientWidth - 24, 24);
  end;

  FpnlViewExplorer.Visible := FActiveView = vavExplorer;
  FpnlViewSearch.Visible := FActiveView = vavSearch;
  FpnlViewSnippets.Visible := FActiveView = vavSnippets;
  FpnlViewOutline.Visible := FActiveView = vavOutline;
  FpnlViewSettings.Visible := FActiveView = vavSettings;
  case FActiveView of
    vavExplorer: FlblSideTitle.Caption := 'EXPLORER: DESTAQUE';
    vavSearch:   FlblSideTitle.Caption := 'BUSCAR & SUBSTITUIR';
    vavSnippets: FlblSideTitle.Caption := 'SNIPPETS DE CULTO';
    vavOutline:  FlblSideTitle.Caption := 'OUTLINE (SE'#199#213'ES)';
    vavSettings: FlblSideTitle.Caption := 'CONFIGURA'#199#213'ES VS CODE';
  end;

  FActivityBar.Visible := FVSConfig.ActivityBarVisible;
  FActivityBar.ActiveView := FActiveView;
  FActivityBar.SideBarOpen := FVSConfig.SideBarVisible;

  FpnlSideBar.Visible := FVSConfig.SideBarVisible;
  FSplitSideBar.Visible := FVSConfig.SideBarVisible;
  FpnlStatusBar.Visible := FVSConfig.StatusBarVisible;
  FpnlBreadcrumbs.Visible := FVSConfig.BreadcrumbsEnabled and (FActiveTab = vatDocument);

  FGutter.LineNumbersMode := FVSConfig.LineNumbers;
  FGutter.Visible := (FActiveTab = vatDocument) and (FVSConfig.LineNumbers <> vlnOff);

  FMinimap.AutohideMode := FVSConfig.MinimapAutohide;
  FMinimap.SizeMode := FVSConfig.MinimapSize;
  FMinimap.Visible := (FActiveTab = vatDocument) and FVSConfig.MinimapEnabled;

  if FTimerAutoSave <> nil then
    FTimerAutoSave.Interval := EnsureRange(FVSConfig.AutoSaveDelayMs, 300, 15000);

  if FVSConfig.InsertSpaces then TabSpc := 'Spaces: ' else TabSpc := 'Tab Size: ';
  FlblStatusSpaces.Caption := ' ' + TabSpc + IntToStr(FVSConfig.TabSize) + ' ';
  if FVSConfig.WordWrap then FlblStatusWrap.Caption := ' Wrap: On ' else FlblStatusWrap.Caption := ' Wrap: Off ';
  if FVSConfig.MinimapEnabled then FlblStatusMinimap.Caption := ' Minimap: On ' else FlblStatusMinimap.Caption := ' Minimap: Off ';
  FlblStatusPopup.Caption := ' PopUp: ' + IB_MemoDestaques.ObterNomeEstiloPopup + ' ';
  FlblStatusTheme.Caption := ' ' + P.ShortName + ' ';

  AtualizarCoresWorkbench;
  AjustarLayoutCabecalhoEFind;
  FGutter.SincronizarComMemo;
  FMinimap.SincronizarComMemo;
  SyncSettingsUIToConfig;
  if FActiveTab = vatSettingsJson then
    FMemoSettingsJson.Text := VSCodeSettingsToJSON(FVSConfig);
end;

procedure TFormCadDestaque.AtualizarCoresWorkbench;
var
  P: TVSCodeThemePalette;
  BtnSt: TWebButtonStyle;

  procedure ColorPanelText(AParent: TWinControl; AFg: TColor);
  var
    I: Integer;
  begin
    for I := 0 to AParent.ControlCount - 1 do
    begin
      if AParent.Controls[I] is TLabel then
        TLabel(AParent.Controls[I]).Font.Color := AFg
      else if AParent.Controls[I] is TEdit then
      begin
        TEdit(AParent.Controls[I]).Color := P.InputBg;
        TEdit(AParent.Controls[I]).Font.Color := P.InputFg;
      end
      else if AParent.Controls[I] is TComboBox then
      begin
        TComboBox(AParent.Controls[I]).Color := P.InputBg;
        TComboBox(AParent.Controls[I]).Font.Color := P.InputFg;
      end
      else if AParent.Controls[I] is TCheckBox then
        TCheckBox(AParent.Controls[I]).Font.Color := AFg
      else if AParent.Controls[I] is TListBox then
      begin
        TListBox(AParent.Controls[I]).Color := P.InputBg;
        TListBox(AParent.Controls[I]).Font.Color := P.InputFg;
      end;
    end;
  end;
begin
  P := FVSPalette;
  if P.IsDark then BtnSt := wbsDarkSlate else BtnSt := wbsSecondary;

  Color := P.TitleBarBg;
  FpnlWorkspace.Color := P.TitleBarBg;

  { Title Bar }
  FpnlTitleBar.Color := P.TitleBarBg;
  FlblTitleDoc.Font.Color := P.TitleBarFg;
  FlblTitleDirty.Font.Color := P.AccentOrange;
  FpnlCommandCenter.Color := P.InputBg;
  FlblCommandCenter.Font.Color := P.TitleBarFg;
  FBtnTopFechar.ButtonStyle := BtnSt;

  { Activity Bar + Side Bar }
  FActivityBar.Palette := P;
  FpnlSideBar.Color := P.SideBarBg;
  FSplitSideBar.Color := P.SideBarBorder;
  FpnlSideHeader.Color := P.SideBarBg;
  FlblSideTitle.Font.Color := P.SideBarFg;
  FBtnSideClose.Font.Color := P.SideBarFg;

  FpnlViewExplorer.Color := P.SideBarBg;
  ColorPanelText(FpnlViewExplorer, P.SideBarFg);
  FlblExpMetaHdr.Font.Color := P.AccentPrimary;
  FlblExpRecentHdr.Font.Color := P.AccentCyan;
  FlblExpAtalhosHdr.Font.Color := P.AccentSecondary;
  FlblExpAtalhosBody.Font.Color := P.LineNumberFg;
  FBtnExpGerSnip.ButtonStyle := BtnSt;

  FpnlViewSearch.Color := P.SideBarBg;
  ColorPanelText(FpnlViewSearch, P.SideBarFg);
  FBtnSideReplaceAll.ButtonStyle := BtnSt;

  FpnlViewSnippets.Color := P.SideBarBg;
  ColorPanelText(FpnlViewSnippets, P.SideBarFg);
  FBtnSideAddSnip.ButtonStyle := BtnSt;

  FpnlViewOutline.Color := P.SideBarBg;
  ColorPanelText(FpnlViewOutline, P.SideBarFg);

  FpnlViewSettings.Color := P.SideBarBg;
  FsbSettings.Color := P.SideBarBg;
  ColorPanelText(FsbSettings, P.SideBarFg);
  FBtnResetSettings.ButtonStyle := BtnSt;

  { Editor Group + Tabs + Breadcrumbs }
  FpnlEditorGroup.Color := P.EditorBg;
  FpnlCompactMeta.Color := P.SideBarBg;
  ColorPanelText(FpnlCompactMeta, P.SideBarFg);

  FpnlTabsBar.Color := P.TabsBg;
  if FActiveTab = vatDocument then
  begin
    FpnlTabDoc.Color := P.TabActiveBg;
    FpnlTabDocTop.Color := P.TabActiveBorderTop;
    FlblTabDoc.Font.Color := P.TabActiveFg;
    FpnlTabJson.Color := P.TabInactiveBg;
    FpnlTabJsonTop.Color := P.TabInactiveBg;
    FlblTabJson.Font.Color := P.TabInactiveFg;
  end
  else
  begin
    FpnlTabDoc.Color := P.TabInactiveBg;
    FpnlTabDocTop.Color := P.TabInactiveBg;
    FlblTabDoc.Font.Color := P.TabInactiveFg;
    FpnlTabJson.Color := P.TabActiveBg;
    FpnlTabJsonTop.Color := P.TabActiveBorderTop;
    FlblTabJson.Font.Color := P.TabActiveFg;
  end;
  FlblTabDocDirty.Font.Color := P.AccentOrange;
  FBtnTabFind.Font.Color := P.TabInactiveFg;
  FBtnTabWrap.Font.Color := P.TabInactiveFg;
  FBtnTabMinimap.Font.Color := P.TabInactiveFg;
  FBtnTabCmd.Font.Color := P.TabInactiveFg;

  FpnlBreadcrumbs.Color := P.BreadcrumbBg;
  FlblBreadcrumbs.Font.Color := P.BreadcrumbFocusFg;

  { Inputs DFM reais }
  IB_EditTitulo.Color := P.InputBg;
  IB_EditTitulo.Font.Color := P.InputFg;
  IB_EditPregador.Color := P.InputBg;
  IB_EditPregador.Font.Color := P.InputFg;
  cboSnippets.Color := P.InputBg;
  cboSnippets.Font.Color := P.InputFg;

  { Editor & Widgets }
  FpnlEditorHost.Color := P.EditorBg;
  FGutter.Palette := P;
  FMinimap.Palette := P;
  IB_MemoDestaques.Color := P.EditorBg;
  IB_MemoDestaques.Font.Color := P.EditorFg;
  FpnlJsonBar.Color := P.WidgetBg;
  FBtnJsonReset.ButtonStyle := BtnSt;
  FMemoSettingsJson.Color := P.EditorBg;
  FMemoSettingsJson.Font.Color := P.EditorFg;

  { Inline Find Widget }
  FpnlInlineFind.Color := P.WidgetBg;
  FpnlFindRow.Color := P.WidgetBg;
  FpnlReplaceRow.Color := P.WidgetBg;
  FEdtFindInline.Color := P.InputBg;
  FEdtFindInline.Font.Color := P.InputFg;
  FEdtReplaceInline.Color := P.InputBg;
  FEdtReplaceInline.Font.Color := P.InputFg;
  FlblFindCount.Font.Color := P.LineNumberFg;
  FBtnFindToggleRep.Font.Color := P.EditorFg;
  if FFindMatchCase then
    FBtnFindCase.Font.Color := P.AccentSecondary
  else
    FBtnFindCase.Font.Color := P.LineNumberFg;
  FBtnFindPrev.Font.Color := P.EditorFg;
  FBtnFindNext.Font.Color := P.EditorFg;
  FBtnFindClose.Font.Color := P.EditorFg;
  FBtnReplaceOne.ButtonStyle := BtnSt;

  { Status Bar }
  FpnlStatusBar.Color := P.StatusBarBg;
  FpnlStatusRemote.Color := P.StatusBarRemoteBg;
  FlblStatusRemote.Font.Color := P.StatusBarRemoteFg;
  if FAlterado then
    FlblStatusMsg.Font.Color := P.AccentOrange
  else
    FlblStatusMsg.Font.Color := P.StatusBarFg;
  FlblStatusWords.Font.Color := P.StatusBarFg;
  FlblStatusLnCol.Font.Color := P.StatusBarFg;
  FlblStatusSpaces.Font.Color := P.StatusBarFg;
  FlblStatusEncoding.Font.Color := P.StatusBarFg;
  FlblStatusWrap.Font.Color := P.StatusBarFg;
  FlblStatusMinimap.Font.Color := P.StatusBarFg;
  FlblStatusPopup.Font.Color := P.AccentPrimary;
  FlblStatusTheme.Font.Color := P.AccentCyan;

  Invalidate;
end;

procedure TFormCadDestaque.SelecionarActivityView(Sender: TObject; AView: TVSCodeActivityView);
begin
  if (FActiveView = AView) and FVSConfig.SideBarVisible then
    FVSConfig.SideBarVisible := False
  else
  begin
    FActiveView := AView;
    FVSConfig.SideBarVisible := True;
  end;

  FpnlViewExplorer.Visible := FActiveView = vavExplorer;
  FpnlViewSearch.Visible := FActiveView = vavSearch;
  FpnlViewSnippets.Visible := FActiveView = vavSnippets;
  FpnlViewOutline.Visible := FActiveView = vavOutline;
  FpnlViewSettings.Visible := FActiveView = vavSettings;

  case FActiveView of
    vavExplorer: FlblSideTitle.Caption := 'EXPLORER: DESTAQUE';
    vavSearch:   FlblSideTitle.Caption := 'BUSCAR & SUBSTITUIR';
    vavSnippets: FlblSideTitle.Caption := 'SNIPPETS DE CULTO';
    vavOutline:
    begin
      FlblSideTitle.Caption := 'OUTLINE (SE'#199#213'ES)';
      AtualizarBreadcrumbsESecoes;
    end;
    vavSettings: FlblSideTitle.Caption := 'CONFIGURA'#199#213'ES VS CODE';
  end;

  ApplyVSCodeConfig(True);
  if FVSConfig.SideBarVisible and (FActiveView = vavSearch) and FEdtSideFind.CanFocus then
    FEdtSideFind.SetFocus;
end;

procedure TFormCadDestaque.OnActivitySelectView(Sender: TObject; AView: TVSCodeActivityView);
begin
  SelecionarActivityView(Sender, AView);
end;

procedure TFormCadDestaque.AlternarSideBar;
begin
  FVSConfig.SideBarVisible := not FVSConfig.SideBarVisible;
  ApplyVSCodeConfig(True);
end;

procedure TFormCadDestaque.OnSideCloseClick(Sender: TObject);
begin
  FVSConfig.SideBarVisible := False;
  ApplyVSCodeConfig(True);
end;

procedure TFormCadDestaque.OnSideBarResize(Sender: TObject);
begin
  if not FWorkbenchMontado then Exit;
  FVSConfig.SideBarWidth := EnsureRange(FpnlSideBar.Width, 180, 480);
  SaveVSCodeSettingsToINI(GetDefaultVSCodeIniPath, FVSConfig);
end;

procedure TFormCadDestaque.DefinirAbaAtiva(ATab: TVSCodeActiveTab);
var
  ShowEditor: Boolean;
begin
  FActiveTab := ATab;
  ShowEditor := (ATab = vatDocument);
  FpnlJsonBar.Visible := not ShowEditor;
  FMemoSettingsJson.Visible := not ShowEditor;
  IB_MemoDestaques.Visible := ShowEditor;
  FGutter.Visible := ShowEditor and (FVSConfig.LineNumbers <> vlnOff);
  FMinimap.Visible := ShowEditor and FVSConfig.MinimapEnabled;
  FpnlBreadcrumbs.Visible := ShowEditor and FVSConfig.BreadcrumbsEnabled;
  if not ShowEditor then
  begin
    FecharFindInline;
    FMemoSettingsJson.Text := VSCodeSettingsToJSON(FVSConfig);
  end;
  ApplyVSCodeConfig(False);
end;

procedure TFormCadDestaque.AtualizarBreadcrumbsESecoes;
var
  I, CurLine, Cnt: Integer;
  S, SecAtual, Tit, Preg, ItemCap: string;
begin
  if not FWorkbenchMontado then Exit;

  CurLine := 0;
  if IB_MemoDestaques.HandleAllocated then
    CurLine := SendMessage(IB_MemoDestaques.Handle, EM_LINEFROMCHAR, IB_MemoDestaques.SelStart, 0);

  SecAtual := 'In'#237'cio';
  SetLength(FOutlineLineNums, 0);
  FlstOutline.Items.BeginUpdate;
  try
    FlstOutline.Items.Clear;
    for I := 0 to IB_MemoDestaques.Lines.Count - 1 do
    begin
      S := Trim(IB_MemoDestaques.Lines[I]);
      if S = '' then Continue;
      if (S[1] = '#') or
         ((Length(S) >= 4) and (Length(S) <= 44) and (S = AnsiUpperCase(S)) and (Pos(':', S) = 0)) then
      begin
        ItemCap := Trim(StringReplace(S, '#', '', [rfReplaceAll]));
        if ItemCap = '' then ItemCap := S;
        Cnt := Length(FOutlineLineNums);
        SetLength(FOutlineLineNums, Cnt + 1);
        FOutlineLineNums[Cnt] := I + 1;
        FlstOutline.Items.Add(Format('Ln %d  |  %s', [I + 1, ItemCap]));
        if I <= CurLine then
          SecAtual := ItemCap;
      end;
    end;
  finally
    FlstOutline.Items.EndUpdate;
  end;

  Tit := Trim(IB_EditTitulo.Text);
  if Tit = '' then Tit := 'Novo Destaque';
  Preg := Trim(IB_EditPregador.Text);
  if Preg = '' then Preg := 'Sem pregador';

  FlblBreadcrumbs.Caption := Format('  DESTAQUES  >  %s  >  %s  >  %s', [Tit, Preg, SecAtual]);
  FlblTitleDoc.Caption := 'DestaquesCad - ' + Tit;
end;

procedure TFormCadDestaque.AtualizarListaDestaquesRecentes;
var
  BM: string;
  Cnt: Integer;
  Tit, Preg: string;
begin
  if (not FWorkbenchMontado) or (dmDados = nil) or (dmDados.qrDestaques = nil) then Exit;
  if not dmDados.qrDestaques.Active then Exit;

  SetLength(FRecentIds, 0);
  FlstDestaquesRecentes.Items.BeginUpdate;
  BM := dmDados.qrDestaques.Bookmark;
  try
    FlstDestaquesRecentes.Items.Clear;
    dmDados.qrDestaques.First;
    while (not dmDados.qrDestaques.Eof) and (Length(FRecentIds) < 25) do
    begin
      Cnt := Length(FRecentIds);
      SetLength(FRecentIds, Cnt + 1);
      FRecentIds[Cnt] := dmDados.qrDestaques.FieldByName('ID_DESTAQUE').AsInteger;
      Tit := Trim(dmDados.qrDestaques.FieldByName('TITULO').AsString);
      Preg := Trim(dmDados.qrDestaques.FieldByName('PREGADOR').AsString);
      if Preg <> '' then
        FlstDestaquesRecentes.Items.Add(Tit + ' (' + Preg + ')')
      else
        FlstDestaquesRecentes.Items.Add(Tit);
      dmDados.qrDestaques.Next;
    end;
    if BM <> '' then
      dmDados.qrDestaques.Bookmark := BM;
  finally
    FlstDestaquesRecentes.Items.EndUpdate;
  end;
end;

procedure TFormCadDestaque.AtualizarListaSnippetsSide;
var
  FiltroU, Tit, Pref, FullCap: string;
  Cnt, TotalCount: Integer;
  BM: string;
begin
  if not FWorkbenchMontado then Exit;
  GarantirConexaoQueries;
  if not qSnippetsCultos.Active then Exit;

  FiltroU := AnsiUpperCase(Trim(FEdtSnippetFilter.Text));
  SetLength(FSnipIds, 0);
  TotalCount := 0;
  FlstSnippets.Items.BeginUpdate;
  BM := qSnippetsCultos.Bookmark;
  try
    FlstSnippets.Items.Clear;
    qSnippetsCultos.First;
    while not qSnippetsCultos.Eof do
    begin
      Inc(TotalCount);
      Tit := Trim(qSnippetsCultos.FieldByName('TITULO').AsString);
      Pref := Trim(qSnippetsCultos.FieldByName('PREFIXO').AsString);
      if Pref <> '' then FullCap := '[' + Pref + '] ' + Tit
      else FullCap := Tit;

      if (FiltroU = '') or
         (Pos(FiltroU, AnsiUpperCase(Tit)) > 0) or
         (Pos(FiltroU, AnsiUpperCase(Pref)) > 0) then
      begin
        Cnt := Length(FSnipIds);
        SetLength(FSnipIds, Cnt + 1);
        FSnipIds[Cnt] := qSnippetsCultos.FieldByName('ID_SNIPPET').AsInteger;
        FlstSnippets.Items.Add(FullCap);
      end;
      qSnippetsCultos.Next;
    end;
    if BM <> '' then
      qSnippetsCultos.Bookmark := BM;
  finally
    FlstSnippets.Items.EndUpdate;
  end;

  if FActivityBar <> nil then
    FActivityBar.SnippetsCount := TotalCount;
end;

procedure TFormCadDestaque.ExecutarBuscaSide;
var
  TermU, Ln: string;
  I, Cnt: Integer;
begin
  TermU := AnsiUpperCase(Trim(FEdtSideFind.Text));
  SetLength(FSearchLineNums, 0);
  FlstSearchResults.Items.BeginUpdate;
  try
    FlstSearchResults.Items.Clear;
    if TermU = '' then Exit;
    for I := 0 to IB_MemoDestaques.Lines.Count - 1 do
    begin
      Ln := IB_MemoDestaques.Lines[I];
      if Pos(TermU, AnsiUpperCase(Ln)) > 0 then
      begin
        Cnt := Length(FSearchLineNums);
        SetLength(FSearchLineNums, Cnt + 1);
        FSearchLineNums[Cnt] := I + 1;
        FlstSearchResults.Items.Add(Format('Ln %d: %s', [I + 1, Trim(Ln)]));
      end;
    end;
    FMinimap.SearchTerm := FEdtSideFind.Text;
  finally
    FlstSearchResults.Items.EndUpdate;
  end;
end;

procedure TFormCadDestaque.AbrirFindInline(AComReplace: Boolean);
begin
  if not FWorkbenchMontado then Exit;
  DefinirAbaAtiva(vatDocument);
  FpnlReplaceRow.Visible := AComReplace;
  if AComReplace then
  begin
    FpnlInlineFind.Height := 68;
    FBtnFindToggleRep.Caption := 'v';
  end
  else
  begin
    FpnlInlineFind.Height := 36;
    FBtnFindToggleRep.Caption := '>';
  end;

  if IB_MemoDestaques.SelLength > 0 then
    FEdtFindInline.Text := IB_MemoDestaques.SelText;
  FpnlInlineFind.Visible := True;
  FpnlInlineFind.BringToFront;
  AtualizarContagemFindInline;
  if FEdtFindInline.CanFocus then
  begin
    FEdtFindInline.SetFocus;
    FEdtFindInline.SelectAll;
  end;
end;

procedure TFormCadDestaque.FecharFindInline;
begin
  if not FWorkbenchMontado then Exit;
  FpnlInlineFind.Visible := False;
  FMinimap.SearchTerm := '';
  if IB_MemoDestaques.Visible and IB_MemoDestaques.CanFocus then
    IB_MemoDestaques.SetFocus;
end;

procedure TFormCadDestaque.AtualizarContagemFindInline;
var
  Tot: Integer;
begin
  if not FWorkbenchMontado then Exit;
  FMinimap.SearchTerm := FEdtFindInline.Text;
  Tot := IB_MemoDestaques.ContarOcorrenciasTexto(FEdtFindInline.Text, FFindMatchCase);
  FlblFindCount.Caption := IntToStr(Tot) + ' enc.';
end;

procedure TFormCadDestaque.OnCommandCenterClick(Sender: TObject);
begin
  DefinirAbaAtiva(vatDocument);
  IB_MemoDestaques.ExibirPaletaComandosVSCode;
end;

procedure TFormCadDestaque.OnTabDocClick(Sender: TObject);
begin
  DefinirAbaAtiva(vatDocument);
  if IB_MemoDestaques.CanFocus then IB_MemoDestaques.SetFocus;
end;

procedure TFormCadDestaque.OnTabJsonClick(Sender: TObject);
begin
  DefinirAbaAtiva(vatSettingsJson);
end;

procedure TFormCadDestaque.OnTabFindClick(Sender: TObject);
begin
  AbrirFindInline(False);
end;

procedure TFormCadDestaque.OnTabWrapClick(Sender: TObject);
begin
  FVSConfig.WordWrap := not FVSConfig.WordWrap;
  ApplyVSCodeConfig(True);
end;

procedure TFormCadDestaque.OnTabMinimapClick(Sender: TObject);
begin
  FVSConfig.MinimapEnabled := not FVSConfig.MinimapEnabled;
  ApplyVSCodeConfig(True);
end;

procedure TFormCadDestaque.OnStatusRemoteOrThemeClick(Sender: TObject);
begin
  FVSConfig.ColorTheme := TVSCodeThemeId((Ord(FVSConfig.ColorTheme) + 1) mod (Ord(High(TVSCodeThemeId)) + 1));
  ApplyVSCodeConfig(True);
end;

procedure TFormCadDestaque.OnStatusLnColClick(Sender: TObject);
var
  S: string;
  N: Integer;
begin
  DefinirAbaAtiva(vatDocument);
  S := '1';
  if IB_MemoDestaques.HandleAllocated then
    S := IntToStr(SendMessage(IB_MemoDestaques.Handle, EM_LINEFROMCHAR, IB_MemoDestaques.SelStart, 0) + 1);
  if WebInputQuery('Ir para Linha (Ctrl+G)',
     'N'#250'mero da linha (1..' + IntToStr(Max(1, IB_MemoDestaques.Lines.Count)) + '):', S,
     wikSearch, 'Ir para Linha', 'Ctrl+G', 'Ex: 1, 25...') then
  begin
    N := StrToIntDef(Trim(S), 1);
    IB_MemoDestaques.IrParaLinhaNumero(N);
  end;
end;

procedure TFormCadDestaque.OnStatusSpacesClick(Sender: TObject);
begin
  if FVSConfig.TabSize = 2 then FVSConfig.TabSize := 4
  else FVSConfig.TabSize := 2;
  ApplyVSCodeConfig(True);
end;

procedure TFormCadDestaque.OnStatusPopupClick(Sender: TObject);
begin
  btnEstiloPopupClick(Sender);
  ApplyVSCodeConfig(False);
end;

procedure TFormCadDestaque.OnEditorViewportChange(Sender: TObject);
begin
  if not FWorkbenchMontado then Exit;
  if FGutter <> nil then FGutter.SincronizarComMemo;
  if FMinimap <> nil then FMinimap.SincronizarComMemo;
end;

procedure TFormCadDestaque.OnEditorRequestFindReplace(Sender: TObject; AWithReplace: Boolean);
begin
  AbrirFindInline(AWithReplace);
end;

procedure TFormCadDestaque.OnEditorToggleWordWrap(Sender: TObject);
begin
  FVSConfig.WordWrap := IB_MemoDestaques.WordWrap;
  ApplyVSCodeConfig(True);
end;

procedure TFormCadDestaque.OnEditorToggleSideBar(Sender: TObject);
begin
  AlternarSideBar;
end;

procedure TFormCadDestaque.OnEditorFontSizeZoom(Sender: TObject);
begin
  FVSConfig.FontSize := EnsureRange(IB_MemoDestaques.Font.Size, 8, 36);
  ApplyVSCodeConfig(True);
end;

procedure TFormCadDestaque.OnDestaquesRecentesDblClick(Sender: TObject);
var
  Idx, TargetId: Integer;
begin
  Idx := FlstDestaquesRecentes.ItemIndex;
  if (Idx < 0) or (Idx > High(FRecentIds)) then Exit;
  TargetId := FRecentIds[Idx];
  if TargetId = FIdDestaque then Exit;
  if CloseQuery then
    CarregarDestaque(TargetId);
end;

procedure TFormCadDestaque.OnSnippetFilterChange(Sender: TObject);
begin
  AtualizarListaSnippetsSide;
end;

procedure TFormCadDestaque.OnSnippetsSideDblClick(Sender: TObject);
var
  Idx, IdSnip: Integer;
  Conteudo: string;
begin
  Idx := FlstSnippets.ItemIndex;
  if (Idx < 0) or (Idx > High(FSnipIds)) then Exit;
  IdSnip := FSnipIds[Idx];
  GarantirConexaoQueries;
  if not qSnippetsCultos.Active then qSnippetsCultos.Open;
  if qSnippetsCultos.Locate('ID_SNIPPET', IdSnip, []) then
  begin
    Conteudo := AdjustLineBreaks(qSnippetsCultos.FieldByName('CONTEUDO').AsString);
    if Conteudo <> '' then
    begin
      DefinirAbaAtiva(vatDocument);
      IB_MemoDestaques.RegistrarPontoUndo;
      if not (qrDestaque.State in [dssInsert, dssEdit]) then qrDestaque.Edit;
      IB_MemoDestaques.SelText := Conteudo;
      IB_MemoDestaques.SetFocus;
    end;
  end;
end;

procedure TFormCadDestaque.OnSearchResultsClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := FlstSearchResults.ItemIndex;
  if (Idx < 0) or (Idx > High(FSearchLineNums)) then Exit;
  DefinirAbaAtiva(vatDocument);
  IB_MemoDestaques.IrParaLinhaNumero(FSearchLineNums[Idx]);
end;

procedure TFormCadDestaque.OnOutlineClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := FlstOutline.ItemIndex;
  if (Idx < 0) or (Idx > High(FOutlineLineNums)) then Exit;
  DefinirAbaAtiva(vatDocument);
  IB_MemoDestaques.IrParaLinhaNumero(FOutlineLineNums[Idx]);
end;

procedure TFormCadDestaque.OnSideFindKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    ExecutarBuscaSide;
  end;
end;

procedure TFormCadDestaque.OnSideFindRunClick(Sender: TObject);
begin
  ExecutarBuscaSide;
end;

procedure TFormCadDestaque.OnSideReplaceAllClick(Sender: TObject);
var
  Qtd: Integer;
begin
  if FEdtSideFind.Text = '' then Exit;
  DefinirAbaAtiva(vatDocument);
  Qtd := IB_MemoDestaques.SubstituirInline(FEdtSideFind.Text, FEdtSideReplace.Text, True, False);
  FlblStatusMsg.Caption := Format(' %d substituicao(oes) aplicada(s).', [Qtd]);
  ExecutarBuscaSide;
end;

procedure TFormCadDestaque.OnAnySettingChanged(Sender: TObject);
begin
  if FSyncingSettingsUI or (not FWorkbenchMontado) then Exit;

  if FcboSetTheme.ItemIndex >= 0 then
    FVSConfig.ColorTheme := TVSCodeThemeId(FcboSetTheme.ItemIndex);
  if FcboSetLayout.ItemIndex >= 0 then
    FVSConfig.LayoutStyle := TVSCodeLayoutStyle(FcboSetLayout.ItemIndex);
  FVSConfig.BreadcrumbsEnabled := FChkSetBreadcrumbs.Checked;
  FVSConfig.StatusBarVisible := FChkSetStatusBar.Checked;
  FVSConfig.ActivityBarVisible := FChkSetActivityBar.Checked;

  if FcboSetFontFamily.ItemIndex >= 0 then
    FVSConfig.FontFamily := FcboSetFontFamily.Text;
  FVSConfig.FontSize := EnsureRange(StrToIntDef(Trim(FEdtSetFontSize.Text), FVSConfig.FontSize), 8, 36);

  case FcboSetTabSize.ItemIndex of
    1: FVSConfig.TabSize := 4;
    2: FVSConfig.TabSize := 8;
  else
    FVSConfig.TabSize := 2;
  end;

  FVSConfig.InsertSpaces := FChkSetInsertSpaces.Checked;
  FVSConfig.WordWrap := FChkSetWordWrap.Checked;
  if FcboSetLineNumbers.ItemIndex >= 0 then
    FVSConfig.LineNumbers := TVSCodeLineNumbersMode(FcboSetLineNumbers.ItemIndex);
  FVSConfig.RenderLineHighlight := FChkSetLineHighlight.Checked;
  FVSConfig.GuidesIndentation := FChkSetIndentGuides.Checked;
  if FcboSetWhitespace.ItemIndex >= 0 then
    FVSConfig.RenderWhitespace := TVSCodeWhitespaceMode(FcboSetWhitespace.ItemIndex);

  case FcboSetRuler.ItemIndex of
    1: FVSConfig.RulerColumn := 80;
    2: FVSConfig.RulerColumn := 100;
    3: FVSConfig.RulerColumn := 120;
  else
    FVSConfig.RulerColumn := 0;
  end;

  if FcboSetCursorStyle.ItemIndex >= 0 then
    FVSConfig.CursorStyle := TVSCodeCursorStyle(FcboSetCursorStyle.ItemIndex);
  FVSConfig.MinimapEnabled := FChkSetMinimap.Checked;
  if FcboSetMinimapAuto.ItemIndex >= 0 then
    FVSConfig.MinimapAutohide := TVSCodeMinimapAutohide(FcboSetMinimapAuto.ItemIndex);
  if FcboSetMinimapSize.ItemIndex >= 0 then
    FVSConfig.MinimapSize := TVSCodeMinimapSize(FcboSetMinimapSize.ItemIndex);

  FVSConfig.AutoClosingBrackets := FChkSetAutoClosingBrackets.Checked;
  FVSConfig.AutoClosingQuotes := FChkSetAutoClosingQuotes.Checked;
  FVSConfig.AutoSurround := FChkSetAutoSurround.Checked;
  FVSConfig.AutoIndent := FChkSetAutoIndent.Checked;
  FVSConfig.QuickSuggestions := FChkSetQuickSuggest.Checked;
  FVSConfig.MouseWheelZoom := FChkSetMouseWheelZoom.Checked;
  FVSConfig.TrimTrailingWhitespaceOnSave := FChkSetTrimOnSave.Checked;
  if FcboSetAutoSave.ItemIndex >= 0 then
    FVSConfig.AutoSave := TVSCodeAutoSaveMode(FcboSetAutoSave.ItemIndex);
  FVSConfig.AutoSaveDelayMs := EnsureRange(StrToIntDef(Trim(FEdtSetAutoSaveDelay.Text), FVSConfig.AutoSaveDelayMs), 300, 15000);

  ApplyVSCodeConfig(True);
end;

procedure TFormCadDestaque.OnOpenJsonTabBtnClick(Sender: TObject);
begin
  DefinirAbaAtiva(vatSettingsJson);
end;

procedure TFormCadDestaque.OnJsonApplyClick(Sender: TObject);
var
  Cfg: TVSCodeSettings;
begin
  Cfg := FVSConfig;
  if ParseVSCodeJSONSettings(FMemoSettingsJson.Text, Cfg) then
  begin
    FVSConfig := Cfg;
    ApplyVSCodeConfig(True);
    FlblStatusMsg.Caption := ' Configuracoes JSON aplicadas e salvas.';
  end
  else
    WebAlerta('Nenhuma chave valida reconhecida no settings.json.', 'Settings JSON');
end;

procedure TFormCadDestaque.OnJsonResetClick(Sender: TObject);
begin
  FVSConfig := DefaultVSCodeSettings;
  ApplyVSCodeConfig(True);
  FlblStatusMsg.Caption := ' Configuracoes restauradas para o padrao VS Code 1.147 Dracula.';
end;

procedure TFormCadDestaque.OnFindInlineChange(Sender: TObject);
var
  CurIdx, Tot: Integer;
begin
  AtualizarContagemFindInline;
  if FEdtFindInline.Text <> '' then
    if IB_MemoDestaques.LocalizarProximoInline(FEdtFindInline.Text, True, FFindMatchCase, CurIdx, Tot) then
      FlblFindCount.Caption := Format('%d/%d', [CurIdx, Tot]);
end;

procedure TFormCadDestaque.OnFindInlineKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    FecharFindInline;
  end
  else if Key = VK_RETURN then
  begin
    Key := 0;
    if ssShift in Shift then OnFindPrevClick(Sender) else OnFindNextClick(Sender);
  end;
end;

procedure TFormCadDestaque.OnFindToggleRepClick(Sender: TObject);
begin
  AbrirFindInline(not FpnlReplaceRow.Visible);
end;

procedure TFormCadDestaque.OnFindCaseClick(Sender: TObject);
begin
  FFindMatchCase := not FFindMatchCase;
  AtualizarCoresWorkbench;
  OnFindNextClick(Sender);
end;

procedure TFormCadDestaque.OnFindPrevClick(Sender: TObject);
var
  CurIdx, Tot: Integer;
begin
  if IB_MemoDestaques.LocalizarProximoInline(FEdtFindInline.Text, False, FFindMatchCase, CurIdx, Tot) then
    FlblFindCount.Caption := Format('%d/%d', [CurIdx, Tot])
  else
    FlblFindCount.Caption := '0/0';
end;

procedure TFormCadDestaque.OnFindNextClick(Sender: TObject);
var
  CurIdx, Tot: Integer;
begin
  if IB_MemoDestaques.LocalizarProximoInline(FEdtFindInline.Text, True, FFindMatchCase, CurIdx, Tot) then
    FlblFindCount.Caption := Format('%d/%d', [CurIdx, Tot])
  else
    FlblFindCount.Caption := '0/0';
end;

procedure TFormCadDestaque.OnFindCloseClick(Sender: TObject);
begin
  FecharFindInline;
end;

procedure TFormCadDestaque.OnReplaceOneClick(Sender: TObject);
begin
  IB_MemoDestaques.SubstituirInline(FEdtFindInline.Text, FEdtReplaceInline.Text, False, FFindMatchCase);
  AtualizarContagemFindInline;
end;

procedure TFormCadDestaque.OnReplaceAllClick(Sender: TObject);
var
  Qtd: Integer;
begin
  Qtd := IB_MemoDestaques.SubstituirInline(FEdtFindInline.Text, FEdtReplaceInline.Text, True, FFindMatchCase);
  AtualizarContagemFindInline;
  FlblStatusMsg.Caption := Format(' %d substituicao(oes) concluida(s).', [Qtd]);
end;

procedure TFormCadDestaque.OnTimerAutoSaveTimer(Sender: TObject);
begin
  FTimerAutoSave.Enabled := False;
  if FCarregandoRegistro or (not FAlterado) or (not qrDestaque.Active) then Exit;
  if FVSConfig.AutoSave <> vasAfterDelay then Exit;
  if Trim(IB_EditTitulo.Text) = '' then Exit;
  if FpnlInlineFind.Visible and FEdtFindInline.Focused then Exit;

  if SalvarDestaque(False) and FWorkbenchMontado then
    FlblStatusMsg.Caption := ' Auto Save: salvo as ' + FormatDateTime('hh:nn:ss', Now);
end;

procedure TFormCadDestaque.RegistrarSnapshotOriginal;
begin
  FOrigTitulo := IB_EditTitulo.Text;
  FOrigPregador := IB_EditPregador.Text;
  FOrigDescricao := IB_MemoDestaques.Text;
  FAlterado := False;
  FIgnorarCloseQuery := False;
  if FWorkbenchMontado then
  begin
    FlblTitleDirty.Caption := '';
    FlblTabDocDirty.Caption := '';
  end;
end;

function TFormCadDestaque.TemAlteracoesPendentes: Boolean;
begin
  if FIgnorarCloseQuery or (not qrDestaque.Active) then
  begin
    Result := False;
    Exit;
  end;
  Result := FAlterado or
    (IB_EditTitulo.Text <> FOrigTitulo) or
    (IB_EditPregador.Text <> FOrigPregador) or
    (IB_MemoDestaques.Text <> FOrigDescricao);
end;

procedure TFormCadDestaque.DescartarAlteracoesSemConfirmar;
begin
  if FTimerAutoSave <> nil then FTimerAutoSave.Enabled := False;
  FIgnorarCloseQuery := True;
  FAlterado := False;
  IB_MemoDestaques.LimparMultiCursor;
  if qrDestaque.Active and (qrDestaque.State in [dssInsert, dssEdit]) then
    qrDestaque.Cancel;
end;

procedure TFormCadDestaque.AoEditarCampo(Sender: TObject);
begin
  if FCarregandoRegistro then Exit;
  if (IB_EditTitulo.Text <> FOrigTitulo) or
     (IB_EditPregador.Text <> FOrigPregador) or
     (IB_MemoDestaques.Text <> FOrigDescricao) then
  begin
    FAlterado := True;
    if FWorkbenchMontado then
    begin
      FlblTitleDirty.Caption := '[modificado]';
      FlblTabDocDirty.Caption := '*';
      if not IB_MemoDestaques.MultiCursorAtivo then
      begin
        FlblStatusMsg.Font.Color := FVSPalette.AccentOrange;
        if FVSConfig.AutoSave = vasAfterDelay then
          FlblStatusMsg.Caption := ' Modificado (Auto Save ativo...)'
        else
          FlblStatusMsg.Caption := ' * N'#227'o salvo (Ctrl+S para salvar)';
      end;
      if (FVSConfig.AutoSave = vasAfterDelay) and (FTimerAutoSave <> nil) then
      begin
        FTimerAutoSave.Enabled := False;
        FTimerAutoSave.Interval := EnsureRange(FVSConfig.AutoSaveDelayMs, 300, 15000);
        FTimerAutoSave.Enabled := True;
      end;
    end;
  end
  else
  begin
    FAlterado := False;
    if FTimerAutoSave <> nil then FTimerAutoSave.Enabled := False;
    if FWorkbenchMontado then
    begin
      FlblTitleDirty.Caption := '';
      FlblTabDocDirty.Caption := '';
      if not IB_MemoDestaques.MultiCursorAtivo then
      begin
        FlblStatusMsg.Font.Color := FVSPalette.StatusBarFg;
        FlblStatusMsg.Caption := ' ' + FStatusPadrao;
      end;
    end;
  end;

  AtualizarBreadcrumbsESecoes;
  if FGutter <> nil then FGutter.SincronizarComMemo;
  if FMinimap <> nil then FMinimap.SincronizarComMemo;
end;

procedure TFormCadDestaque.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
var
  Resp: TModalResult;
  Tit: string;
begin
  if not TemAlteracoesPendentes then
  begin
    CanClose := True;
    Exit;
  end;

  Tit := Trim(IB_EditTitulo.Text);
  if Tit = '' then Tit := 'Sem t'#237'tulo';

  Resp := WebPerguntar3Opcoes(
    'Salvar Altera'#231#245'es do Destaque?',
    'Existem altera'#231#245'es n'#227'o salvas em "' + Tit + '".' + #13#10 +
    'Deseja salvar antes de fechar?',
    'Salvar e Fechar',
    'Descartar',
    'Cancelar');

  if Resp = mrYes then
    CanClose := SalvarDestaque(False)
  else if Resp = mrNo then
  begin
    DescartarAlteracoesSemConfirmar;
    CanClose := True;
  end
  else
    CanClose := False;
end;

procedure TFormCadDestaque.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if FTimerAutoSave <> nil then FTimerAutoSave.Enabled := False;
  IB_MemoDestaques.FecharSuggestPopup;
  IB_MemoDestaques.LimparMultiCursor;
  if qrDestaque.Active and (qrDestaque.State in [dssInsert, dssEdit]) then
    qrDestaque.Cancel;
end;

procedure TFormCadDestaque.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = Ord('S')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    SalvarDestaque(False);
    Exit;
  end;
  if (Key = Ord('B')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) and
     (ActiveControl <> IB_MemoDestaques) then
  begin
    Key := 0;
    AlternarSideBar;
    Exit;
  end;
  if (Key = Ord('F')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) and
     (ActiveControl <> IB_MemoDestaques) then
  begin
    Key := 0;
    AbrirFindInline(False);
    Exit;
  end;
  if (Key = Ord('H')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) and
     (ActiveControl <> IB_MemoDestaques) then
  begin
    Key := 0;
    AbrirFindInline(True);
    Exit;
  end;
end;

procedure TFormCadDestaque.AoSalvarAtalhoCtrlS(Sender: TObject);
begin
  SalvarDestaque(False);
end;

procedure TFormCadDestaque.AoKeyPressSuprimirCtrl(Sender: TObject; var Key: Char);
begin
  if Key in [#19, #25, #26] then
    Key := #0;
end;

procedure TFormCadDestaque.AoMudarStatusMultiCursor(Sender: TObject; AAtivo: Boolean;
  AQtdOcorrencias: Integer; const APalavra: string);
begin
  if not FWorkbenchMontado then Exit;
  if AAtivo then
  begin
    FlblStatusMsg.Font.Color := FVSPalette.AccentSecondary;
    FlblStatusMsg.Caption := Format(' MULTI-CURSOR (Ctrl+D): %d ocorrencia(s) de "%s" [ESC p/ sair]',
      [AQtdOcorrencias, Copy(APalavra, 1, 24)]);
  end
  else
  begin
    FlblStatusMsg.Font.Color := FVSPalette.StatusBarFg;
    if FStatusPadrao <> '' then
      FlblStatusMsg.Caption := ' ' + FStatusPadrao
    else
      FlblStatusMsg.Caption := ' Pronto para edi'#231#227'o.';
  end;
end;

procedure TFormCadDestaque.AoExpandirPrefixoSnippet(Sender: TObject; const APrefixo: string;
  var AConteudoSnippet: string; var AExpandir: Boolean);
var
  PrefBuscado, PrefBanco, TitSnippet, TitUpper, Cont: string;
  BM: string;
begin
  AExpandir := False;
  AConteudoSnippet := '';
  PrefBuscado := AnsiUpperCase(Trim(APrefixo));
  if PrefBuscado = '' then Exit;

  GarantirConexaoQueries;
  if not qSnippetsCultos.Active then
    qSnippetsCultos.Open;

  BM := qSnippetsCultos.Bookmark;
  try
    qSnippetsCultos.First;
    while not qSnippetsCultos.Eof do
    begin
      PrefBanco := AnsiUpperCase(Trim(qSnippetsCultos.FieldByName('PREFIXO').AsString));
      Cont := qSnippetsCultos.FieldByName('CONTEUDO').AsString;
      if (PrefBanco <> '') and (PrefBanco = PrefBuscado) and (Trim(Cont) <> '') then
      begin
        TitSnippet := Trim(qSnippetsCultos.FieldByName('TITULO').AsString);
        AConteudoSnippet := Cont;
        AExpandir := True;
        FStatusPadrao := 'Snippet "' + TitSnippet + '" inserido.';
        if FWorkbenchMontado then
        begin
          FlblStatusMsg.Font.Color := FVSPalette.AccentGreen;
          FlblStatusMsg.Caption := ' ' + FStatusPadrao;
        end;
        Exit;
      end;
      qSnippetsCultos.Next;
    end;

    qSnippetsCultos.First;
    while not qSnippetsCultos.Eof do
    begin
      PrefBanco := AnsiUpperCase(Trim(qSnippetsCultos.FieldByName('PREFIXO').AsString));
      TitSnippet := Trim(qSnippetsCultos.FieldByName('TITULO').AsString);
      TitUpper := AnsiUpperCase(TitSnippet);
      Cont := qSnippetsCultos.FieldByName('CONTEUDO').AsString;
      if (Trim(Cont) <> '') and
         ((TitUpper = PrefBuscado) or ((PrefBanco <> '') and (Pos(PrefBuscado, PrefBanco) = 1))) then
      begin
        AConteudoSnippet := Cont;
        AExpandir := True;
        FStatusPadrao := 'Snippet "' + TitSnippet + '" inserido.';
        if FWorkbenchMontado then
        begin
          FlblStatusMsg.Font.Color := FVSPalette.AccentGreen;
          FlblStatusMsg.Caption := ' ' + FStatusPadrao;
        end;
        Exit;
      end;
      qSnippetsCultos.Next;
    end;
  finally
    try
      if BM <> '' then
        qSnippetsCultos.Bookmark := BM;
    except
    end;
  end;
end;

procedure TFormCadDestaque.AoObterSugestoesExternas(Sender: TObject; ALista: TStrings);
  procedure ExtrairPalavrasFonte(const AFonte, AOrigem: string);
  var
    I, Ini, N: Integer;
    Ch: Char;
    Tok: string;
  begin
    N := Length(AFonte);
    I := 1;
    while I <= N do
    begin
      Ch := AFonte[I];
      if (Ch in ['A'..'Z', 'a'..'z', '0'..'9', '_']) or (Byte(Ch) >= 192) then
      begin
        Ini := I;
        while (I <= N) and ((AFonte[I] in ['A'..'Z', 'a'..'z', '0'..'9', '_']) or (Byte(AFonte[I]) >= 192)) do
          Inc(I);
        Tok := Copy(AFonte, Ini, I - Ini);
        if Length(Tok) >= 3 then
          ALista.Add(Tok + '|' + AOrigem);
      end
      else
        Inc(I);
    end;
  end;
var
  Pref, TitSnip, ContSnip: string;
  BM: string;
begin
  if ALista = nil then Exit;
  ExtrairPalavrasFonte(IB_EditTitulo.Text, 't'#237'tulo do culto');
  ExtrairPalavrasFonte(IB_EditPregador.Text, 'pregador');

  if qSnippetsCultos <> nil then
  begin
    if not qSnippetsCultos.Active then
    begin
      try
        GarantirConexaoQueries;
        qSnippetsCultos.Open;
      except
      end;
    end;
    if not qSnippetsCultos.Active then Exit;

    BM := qSnippetsCultos.Bookmark;
    try
      qSnippetsCultos.First;
      while not qSnippetsCultos.Eof do
      begin
        Pref := Trim(qSnippetsCultos.FieldByName('PREFIXO').AsString);
        TitSnip := Trim(qSnippetsCultos.FieldByName('TITULO').AsString);
        ContSnip := Trim(qSnippetsCultos.FieldByName('CONTEUDO').AsString);
        if (ContSnip <> '') and (Length(Pref) >= 2) then
          ALista.Add(Pref + '|SNIPPET: ' + TitSnip)
        else if (ContSnip <> '') and (Pref = '') and (Length(TitSnip) >= 2) and (Pos(' ', TitSnip) = 0) then
          ALista.Add(TitSnip + '|SNIPPET: ' + TitSnip);

        if (TitSnip <> '') and (AnsiUpperCase(TitSnip) <> AnsiUpperCase(Pref)) then
          ExtrairPalavrasFonte(TitSnip, 'tema do culto');
        qSnippetsCultos.Next;
      end;
      if BM <> '' then
        qSnippetsCultos.Bookmark := BM;
    except
    end;
  end;
end;

procedure TFormCadDestaque.AoAtualizarTelemetriaEditor(Sender: TObject;
  ALinha, AColuna, APalavras, ACaracteres: Integer; AEstiloPopup: TVSCodePopupStyle);
begin
  if not FWorkbenchMontado then Exit;
  FlblStatusLnCol.Caption := Format(' Ln %d, Col %d ', [ALinha, AColuna]);
  FlblStatusWords.Caption := Format(' %d palavras | %d chars ', [APalavras, ACaracteres]);
  FlblStatusPopup.Caption := ' PopUp: ' + IB_MemoDestaques.ObterNomeEstiloPopup + ' ';
  AtualizarBreadcrumbsESecoes;
  if FGutter <> nil then FGutter.Invalidate;
  if FMinimap <> nil then FMinimap.Invalidate;
end;

procedure TFormCadDestaque.AtualizarTextoBotaoEstilo;
begin
  if FWorkbenchMontado and (FlblStatusPopup <> nil) and (IB_MemoDestaques <> nil) then
    FlblStatusPopup.Caption := ' PopUp: ' + IB_MemoDestaques.ObterNomeEstiloPopup + ' ';
end;

procedure TFormCadDestaque.btnEstiloPopupClick(Sender: TObject);
begin
  if IB_MemoDestaques <> nil then
  begin
    IB_MemoDestaques.AlternarEstiloPopupVSCode;
    AtualizarTextoBotaoEstilo;
    if IB_MemoDestaques.Visible and IB_MemoDestaques.CanFocus then
      IB_MemoDestaques.SetFocus;
  end;
end;

procedure TFormCadDestaque.CarregarListaSnippets;
var
  IdSnippet: Integer;
  NomeSnippet, Prefixo: string;
begin
  FCarregandoSnippets := True;
  try
    GarantirConexaoQueries;
    cboSnippets.Items.Clear;
    cboSnippets.Items.Add('-- Selecione um Snippet de Culto --');

    qSnippetsCultos.Close;
    qSnippetsCultos.Open;
    while not qSnippetsCultos.Eof do
    begin
      IdSnippet := qSnippetsCultos.FieldByName('ID_SNIPPET').AsInteger;
      NomeSnippet := Trim(qSnippetsCultos.FieldByName('TITULO').AsString);
      Prefixo := Trim(qSnippetsCultos.FieldByName('PREFIXO').AsString);
      if Prefixo <> '' then
        cboSnippets.Items.AddObject(NomeSnippet + ' [' + Prefixo + ']', TObject(IdSnippet))
      else
        cboSnippets.Items.AddObject(NomeSnippet, TObject(IdSnippet));
      qSnippetsCultos.Next;
    end;

    cboSnippets.ItemIndex := 0;
  finally
    FCarregandoSnippets := False;
  end;
  AtualizarListaSnippetsSide;
end;

procedure TFormCadDestaque.IniciarNovoDestaque;
begin
  if FTimerAutoSave <> nil then FTimerAutoSave.Enabled := False;
  FCarregandoRegistro := True;
  try
    GarantirConexaoQueries;
    CarregarListaSnippets;
    IB_MemoDestaques.LimparMultiCursor;

    FIdDestaque := 0;
    qrDestaque.Close;
    qrDestaque.ParamByName('P_ID').AsInteger := -1;
    qrDestaque.Open;
    qrDestaque.Insert;

    qrDestaque.FieldByName('TITULO').AsString := FormatDateTime('dddd dd.mm.yyyy', Now);
    qrDestaque.FieldByName('DATA_CULTO').AsDateTime := Date;

    FStatusPadrao := 'Novo registro em edi'#231#227'o (ainda n'#227'o salvo)';
    RegistrarSnapshotOriginal;
    IB_MemoDestaques.ResetarHistoricoUndo;
  finally
    FCarregandoRegistro := False;
  end;

  ApplyVSCodeConfig(False);
  if FWorkbenchMontado then
    FlblStatusMsg.Caption := ' ' + FStatusPadrao;
  AtualizarBreadcrumbsESecoes;
  if IB_EditTitulo.Visible and IB_EditTitulo.CanFocus then
    IB_EditTitulo.SetFocus;
end;

procedure TFormCadDestaque.CarregarDestaque(AIdDestaque: Integer);
var
  Tit, Arq: string;
begin
  if FTimerAutoSave <> nil then FTimerAutoSave.Enabled := False;
  FCarregandoRegistro := True;
  try
    GarantirConexaoQueries;
    CarregarListaSnippets;
    IB_MemoDestaques.LimparMultiCursor;

    FIdDestaque := AIdDestaque;
    qrDestaque.Close;
    qrDestaque.ParamByName('P_ID').AsInteger := AIdDestaque;
    qrDestaque.Open;

    if not qrDestaque.IsEmpty then
    begin
      Tit := qrDestaque.FieldByName('TITULO').AsString;
      Arq := qrDestaque.FieldByName('ARQUIVO_TXT').AsString;
      if Trim(Arq) <> '' then
        FStatusPadrao := 'Arquivo TXT: ' + Arq
      else
        FStatusPadrao := 'Registro #' + IntToStr(AIdDestaque) + ' carregado.';
      qrDestaque.Edit;
    end;
    RegistrarSnapshotOriginal;
    IB_MemoDestaques.ResetarHistoricoUndo;
  finally
    FCarregandoRegistro := False;
  end;

  ApplyVSCodeConfig(False);
  if FWorkbenchMontado then
    FlblStatusMsg.Caption := ' ' + FStatusPadrao;
  AtualizarBreadcrumbsESecoes;
  if IB_MemoDestaques.Visible and IB_MemoDestaques.CanFocus then
    IB_MemoDestaques.SetFocus;
end;

procedure TFormCadDestaque.cboSnippetsChange(Sender: TObject);
var
  IdEscolhido: Integer;
  ConteudoSnippet, TitSnippet, TextoAtual: string;
  Resp: TModalResult;
begin
  if FCarregandoSnippets then Exit;
  if cboSnippets.ItemIndex <= 0 then Exit;

  IdEscolhido := Integer(cboSnippets.Items.Objects[cboSnippets.ItemIndex]);
  if not qSnippetsCultos.Active then
    qSnippetsCultos.Open;

  if qSnippetsCultos.Locate('ID_SNIPPET', IdEscolhido, []) then
  begin
    TitSnippet := qSnippetsCultos.FieldByName('TITULO').AsString;
    ConteudoSnippet := qSnippetsCultos.FieldByName('CONTEUDO').AsString;

    if not qrDestaque.Active then
      IniciarNovoDestaque;

    if not (qrDestaque.State in [dssInsert, dssEdit]) then
      qrDestaque.Edit;

    TextoAtual := Trim(qrDestaque.FieldByName('DESCRICAO').AsString);
    if TextoAtual = '' then
    begin
      IB_MemoDestaques.RegistrarPontoUndo;
      qrDestaque.FieldByName('DESCRICAO').AsString := ConteudoSnippet;
    end
    else
    begin
      Resp := WebPerguntar3Opcoes(
        'Inserir Snippet "' + TitSnippet + '"',
        'O campo de destaques j'#225' possui anota'#231#245'es. Como deseja aplicar o modelo selecionado?',
        'Substituir Tudo',
        'Adicionar ao Final',
        'Cancelar');
      if Resp = mrYes then
      begin
        IB_MemoDestaques.RegistrarPontoUndo;
        qrDestaque.FieldByName('DESCRICAO').AsString := ConteudoSnippet;
      end
      else if Resp = mrNo then
      begin
        IB_MemoDestaques.RegistrarPontoUndo;
        qrDestaque.FieldByName('DESCRICAO').AsString := TextoAtual + #13#10#13#10 + ConteudoSnippet;
      end;
    end;

    AtualizarBreadcrumbsESecoes;
    if IB_MemoDestaques.Visible and IB_MemoDestaques.CanFocus then
      IB_MemoDestaques.SetFocus;
  end;
end;

procedure TFormCadDestaque.btnGerenciarSnippetsClick(Sender: TObject);
begin
  try
    Application.CreateForm(TFormSnippetsCultos, FormSnippetsCultos);
    FormSnippetsCultos.ShowModal;
  finally
    FreeAndNil(FormSnippetsCultos);
  end;
  CarregarListaSnippets;
end;

function TFormCadDestaque.SalvarDestaque(AMostrarConfirmacao: Boolean): Boolean;
var
  NomeArquivoTXT, AcaoDest: string;
  Tit, Preg, Desc: string;
  IdSalvo, SavedSelStart, SavedSelLen, SavedTopLine, NewTopLine, CurLen: Integer;
  EhNovoDest: Boolean;
begin
  Result := False;
  if not qrDestaque.Active then Exit;
  if FTimerAutoSave <> nil then FTimerAutoSave.Enabled := False;

  IB_MemoDestaques.LimparMultiCursor;
  if FVSConfig.TrimTrailingWhitespaceOnSave then
    IB_MemoDestaques.RemoverEspacosFinaisAoSalvar;

  SavedSelStart := IB_MemoDestaques.SelStart;
  SavedSelLen := IB_MemoDestaques.SelLength;
  if IB_MemoDestaques.HandleAllocated then
    SavedTopLine := SendMessage(IB_MemoDestaques.Handle, EM_GETFIRSTVISIBLELINE, 0, 0)
  else
    SavedTopLine := 0;

  if not (qrDestaque.State in [dssInsert, dssEdit]) then
    qrDestaque.Edit;

  if Trim(IB_EditTitulo.Text) = '' then
  begin
    WebAlerta('Por favor, informe o t'#237'tulo dos destaques do culto.', 'Campo Obrigat'#243'rio');
    if IB_EditTitulo.Visible and IB_EditTitulo.CanFocus then
      IB_EditTitulo.SetFocus;
    Exit;
  end;

  Tit  := IB_EditTitulo.Text;
  Preg := IB_EditPregador.Text;
  Desc := IB_MemoDestaques.Text;

  if qrDestaque.FieldByName('TITULO').AsString <> Tit then
    qrDestaque.FieldByName('TITULO').AsString := Tit;
  if qrDestaque.FieldByName('PREGADOR').AsString <> Preg then
    qrDestaque.FieldByName('PREGADOR').AsString := Preg;
  if qrDestaque.FieldByName('DESCRICAO').AsString <> Desc then
    qrDestaque.FieldByName('DESCRICAO').AsString := Desc;

  NomeArquivoTXT := Trim(qrDestaque.FieldByName('ARQUIVO_TXT').AsString);
  dmDados.ExportarDestaqueTXT(Tit, Preg, Desc, NomeArquivoTXT);
  if (qrDestaque.State = dssInsert) and qrDestaque.FieldByName('ID_DESTAQUE').IsNull then
    qrDestaque.FieldByName('ID_DESTAQUE').AsInteger := dmDados.ObterProximoID('GEN_DESTAQUES_ID');

  qrDestaque.FieldByName('ARQUIVO_TXT').AsString := NomeArquivoTXT;
  IdSalvo := qrDestaque.FieldByName('ID_DESTAQUE').AsInteger;
  EhNovoDest := (qrDestaque.State = dssInsert);

  IB_MemoDestaques.BloquearResetUndo := True;
  try
    qrDestaque.Post;
    dmDados.IB_Transaction1.CommitRetaining;

    FIdDestaque := IdSalvo;
    FCarregandoRegistro := True;
    try
      if qrDestaque.ParamByName('P_ID').AsInteger <> IdSalvo then
      begin
        qrDestaque.Close;
        qrDestaque.ParamByName('P_ID').AsInteger := IdSalvo;
        qrDestaque.Open;
      end;
      if not qrDestaque.IsEmpty then
        qrDestaque.Edit;
    finally
      FCarregandoRegistro := False;
    end;
  finally
    IB_MemoDestaques.BloquearResetUndo := False;
  end;

  if dmDados.qrDestaques.Active then
  begin
    dmDados.qrDestaques.Refresh;
    dmDados.qrDestaques.Locate('ID_DESTAQUE', IdSalvo, []);
  end;

  FStatusPadrao := Format('Salvo '#224's %s em %s', [FormatDateTime('hh:nn:ss', Now), NomeArquivoTXT]);
  RegistrarSnapshotOriginal;
  if FWorkbenchMontado then
  begin
    FlblStatusMsg.Font.Color := FVSPalette.AccentGreen;
    FlblStatusMsg.Caption := ' ' + FStatusPadrao;
  end;

  if IB_MemoDestaques.HandleAllocated then
  begin
    CurLen := Length(IB_MemoDestaques.Text);
    if SavedSelStart > CurLen then SavedSelStart := CurLen;
    if SavedSelStart + SavedSelLen > CurLen then SavedSelLen := CurLen - SavedSelStart;
    if SavedSelLen < 0 then SavedSelLen := 0;
    IB_MemoDestaques.SelStart := SavedSelStart;
    IB_MemoDestaques.SelLength := SavedSelLen;
    NewTopLine := SendMessage(IB_MemoDestaques.Handle, EM_GETFIRSTVISIBLELINE, 0, 0);
    if NewTopLine <> SavedTopLine then
      SendMessage(IB_MemoDestaques.Handle, EM_LINESCROLL, 0, SavedTopLine - NewTopLine);
  end;

  GerenciadorAbas.AtualizarAbaDoForm(Self, 'Destaque: ' + Tit, 'DESTAQUE_' + IntToStr(IdSalvo));
  AtualizarListaDestaquesRecentes;
  AtualizarBreadcrumbsESecoes;

  if EhNovoDest then
    AcaoDest := 'CRIOU_DESTAQUE'
  else
    AcaoDest := 'EDITOU_DESTAQUE';
  RegistrarHistoricoCulto('DESTAQUE', AcaoDest, Tit,
    Trim('Pregador: ' + Preg + ' | Arquivo: ' + NomeArquivoTXT),
    Desc, IdSalvo, NomeArquivoTXT);

  Result := True;
  if AMostrarConfirmacao then
    WebSucesso('Destaques salvos com sucesso!' + #13#10#13#10 +
               'Arquivo na pasta DESTAQUES:' + #13#10 + NomeArquivoTXT,
               'Destaque Salvo');
end;

procedure TFormCadDestaque.btnSalvarClick(Sender: TObject);
begin
  SalvarDestaque(Sender = btnSalvar);
end;

procedure TFormCadDestaque.btnCancelarClick(Sender: TObject);
begin
  if Parent is TWinControl then
    GerenciadorAbas.FecharAbaDoForm(Self)
  else if CloseQuery then
  begin
    DescartarAlteracoesSemConfirmar;
    ModalResult := mrCancel;
  end;
end;

procedure TFormCadDestaque.edtTamFonteEnter(Sender: TObject);
begin
  sTamFonteOld := edtTamFonte.Text;
end;

procedure TFormCadDestaque.edtTamFonteExit(Sender: TObject);
var
  Sz: Integer;
begin
  if (Trim(sTamFonteOld) <> Trim(edtTamFonte.Text)) and
     (Trim(edtTamFonte.Text) <> '') then
  begin
    Sz := EnsureRange(StrToIntDef(Trim(edtTamFonte.Text), 12), 8, 36);
    FVSConfig.FontSize := Sz;
    G_TamFontDestaques := IntToStr(Sz);
    dmDados.SalvarConfiguracoes;
    ApplyVSCodeConfig(True);
  end
  else if Trim(edtTamFonte.Text) = '' then
    edtTamFonte.Text := Trim(G_TamFontDestaques);
end;

procedure TFormCadDestaque.lblAtalhosVSCodeClick(Sender: TObject);
begin
  IB_MemoDestaques.ExibirGuiaAtalhosVSCode;
end;

procedure TFormCadDestaque.btnLowerThirdOvl3Click(Sender: TObject);
begin
  ProjetarLowerThirdOvl3;
end;

procedure TFormCadDestaque.ProjetarLowerThirdOvl3;
var
  Payload: TGtTitlePayload;
  Tit, Preg, DescTxt: string;
begin
  Tit := Trim(IB_EditTitulo.Text);
  Preg := Trim(IB_EditPregador.Text);
  DescTxt := Trim(IB_MemoDestaques.Text);

  Payload := DefaultGtTitlePayload(gtkLowerThird);
  if Tit <> '' then
    Payload.Headline := Tit
  else
    Payload.Headline := 'Destaque do Culto';

  if Preg <> '' then
    Payload.Subhead := Preg
  else if DescTxt <> '' then
    Payload.Subhead := Copy(StringReplace(DescTxt, #13#10, ' ', [rfReplaceAll]), 1, 120)
  else
    Payload.Subhead := FormatDateTime('dd/mm/yyyy', Now);

  if ProjectionManager.AlternarTituloOverlayGT(3, Payload) then
    RegistrarHistoricoCulto('DESTAQUE', 'PROJETOU_DESTAQUE', Payload.Headline,
      Trim('Lower-Third Ovl 3 | ' + Payload.Subhead), DescTxt, FIdDestaque, Tit);
end;

end.
