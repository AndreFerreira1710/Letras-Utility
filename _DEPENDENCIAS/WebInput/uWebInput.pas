unit uWebInput;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls,
  Clipbrd, IniFiles, Math, IB_Components, IB_Controls, uWebButton, uWebIcons, Dialogs;

type
  TMultiCursorStatusEvent = procedure(Sender: TObject; AAtivo: Boolean;
    AQtdOcorrencias: Integer; const APalavra: string) of object;

  TExpandirPrefixoSnippetEvent = procedure(Sender: TObject; const APrefixo: string;
    var AConteudoSnippet: string; var AExpandir: Boolean) of object;

  TVSCodeSuggestKind = (
    vskWordExact,
    vskWordSimilar,
    vskSnippet,
    vskBibleTerm,
    vskCommand
  );

  TVSCodePopupStyle = (
    vpsDarkMonaco,
    vpsLightClean,
    vpsAcrylicEmerald,
    vpsCompactPill
  );

  TVSCodePopupMode = (
    vpmSuggest,
    vpmCommandPalette
  );

  TVSCodeSuggestItem = record
    Caption: string;
    InsertText: string;
    Detail: string;
    CategoryBadge: string;
    CommandId: string;
    Kind: TVSCodeSuggestKind;
    Score: Integer;
    Frequency: Integer;
  end;
  TVSCodeSuggestArray = array of TVSCodeSuggestItem;

  TObterSugestoesExternasEvent = procedure(Sender: TObject; ALista: TStrings) of object;
  TCursorTelemetryEvent = procedure(Sender: TObject; ALinha, AColuna, APalavras,
    ACaracteres: Integer; AEstiloPopup: TVSCodePopupStyle) of object;
  TSelecionarItemPopupEvent = procedure(Sender: TObject; const AItem: TVSCodeSuggestItem) of object;
  TFindReplaceRequestEvent = procedure(Sender: TObject; AWithReplace: Boolean) of object;

  TWebEditKind = (
    wekAuto,
    wekText,
    wekSearch,
    wekPassword,
    wekUser,
    wekNumber
  );

  TWebEdit = class(StdCtrls.TEdit)
  private
    FHot: Boolean;
    FHotRightBtn: Boolean;
    FSwallowUp: Boolean;
    FWasEmpty: Boolean;
    FRevealPassword: Boolean;
    FOrigPasswordChar: Char;
    FCurLeftMargin: Integer;
    FCurRightMargin: Integer;
    FEditKind: TWebEditKind;
    FPlaceholder: string;
    FShortcutBadge: string;
    FShowClearButton: Boolean;
    procedure SetEditKind(Value: TWebEditKind);
    procedure SetPlaceholder(const Value: string);
    procedure SetShortcutBadge(const Value: string);
    procedure SetShowClearButton(Value: Boolean);
    function ResolveEditKind: TWebEditKind;
    function ResolvePlaceholder: string;
    function ResolveShortcutBadge: string;
    function HasLeftIcon: Boolean;
    function RightActionKind: Integer;
    function GetRightButtonRect(const AClientR: TRect): TRect;
    procedure UpdateMargins;
    procedure PaintFlatBorder;
    procedure PaintClientDecorations(ATargetDC: HDC = 0);
    procedure WMNCPaint(var Message: TWMNCPaint); message WM_NCPAINT;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
    procedure WMPrintClient(var Message: TMessage); message WM_PRINTCLIENT;
    procedure WMSetText(var Message: TWMSetText); message WM_SETTEXT;
    procedure WMSize(var Message: TWMSize); message WM_SIZE;
    procedure WMLButtonDown(var Message: TWMLButtonDown); message WM_LBUTTONDOWN;
    procedure WMLButtonUp(var Message: TWMLButtonUp); message WM_LBUTTONUP;
    procedure WMMouseMove(var Message: TWMMouseMove); message WM_MOUSEMOVE;
    procedure WMSetCursor(var Message: TWMSetCursor); message WM_SETCURSOR;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure Loaded; override;
    procedure Change; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property EditKind: TWebEditKind read FEditKind write SetEditKind default wekAuto;
    property Placeholder: string read FPlaceholder write SetPlaceholder;
    property ShortcutBadge: string read FShortcutBadge write SetShortcutBadge;
    property ShowClearButton: Boolean read FShowClearButton write SetShowClearButton default True;
  end;

  TWebMemo = class(StdCtrls.TMemo)
  private
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Loaded; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property BorderStyle default bsNone;
    property Ctl3D default False;
    property ParentCtl3D default False;
  end;

  TWebComboBox = class(StdCtrls.TComboBox)
  private
    FHot: Boolean;
    FDroppedDown: Boolean;
    FTargetHeight: Integer;
    procedure PaintModernCombo;
    procedure PaintModernComboToDC(ADC: HDC);
    procedure UpdateDropDownWidth;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
    procedure WMNCPaint(var Message: TWMNCPaint); message WM_NCPAINT;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
    procedure CNCommand(var Message: TWMCommand); message CN_COMMAND;
    procedure CNDrawItem(var Message: TWMDrawItem); message CN_DRAWITEM;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure Loaded; override;
    procedure DrawItem(Index: Integer; Rect: TRect; State: TOwnerDrawState); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  TWebIBEdit = class(IB_Controls.TIB_Edit)
  private
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
  protected
    procedure Loaded; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property BorderStyle default bsNone;
    property Ctl3D default False;
    property ParentCtl3D default False;
  end;

  TWebVSCodeSuggestPopup = class(TCustomForm)
  private
    FItems: TVSCodeSuggestArray;
    FSelectedIndex: Integer;
    FHoverIndex: Integer;
    FScrollOffset: Integer;
    FStyle: TVSCodePopupStyle;
    FMode: TVSCodePopupMode;
    FQueryPrefix: string;
    FPopupVisivel: Boolean;
    FBackBmp: TBitmap;
    FOnAceitarItem: TSelecionarItemPopupEvent;
    function RowHeightPx: Integer;
    function HeaderHeightPx: Integer;
    function FooterHeightPx: Integer;
    function MaxVisibleRows: Integer;
    function HitTestRow(Y: Integer): Integer;
    procedure EnsureSelectionVisible;
    procedure UpdateRoundedRegion;
    procedure WMMouseActivate(var Message: TWMMouseActivate); message WM_MOUSEACTIVATE;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint): Boolean; override;
  public
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
    destructor Destroy; override;
    procedure ShowPopupAt(AXScreen, AYScreen, ACaretHeight: Integer;
      const AQueryPrefix: string; const AItems: TVSCodeSuggestArray;
      AMode: TVSCodePopupMode; AStyle: TVSCodePopupStyle);
    procedure HidePopup;
    procedure MoveSelection(ADelta: Integer);
    function SelectedItem(out AItem: TVSCodeSuggestItem): Boolean;
    property PopupVisivel: Boolean read FPopupVisivel;
    property Mode: TVSCodePopupMode read FMode;
    property Style: TVSCodePopupStyle read FStyle write FStyle;
    property OnAceitarItem: TSelecionarItemPopupEvent read FOnAceitarItem write FOnAceitarItem;
  end;

  TWebMemoUndoEntry = record
    Texto: string;
    SelStart: Integer;
    SelLength: Integer;
  end;

  TWebIBMemo = class(IB_Controls.TIB_Memo)
  private
    FOcorrencias: array of TPoint; // X = StartPos (0-based), Y = Length
    FPalavraOriginal: string;
    FSubstituindoMulti: Boolean;
    FSuprimirProximoKeyPress: Boolean;
    FTextoUltimaBusca: string;
    FTextoUltimaSubstituicao: string;
    FSuggestPopup: TWebVSCodeSuggestPopup;
    FPopupStyle: TVSCodePopupStyle;
    FAutoCompleteAtivo: Boolean;
    FDigitandoSuggest: Boolean;
    FGhostSuffix: string;
    FSuggestWordStart0: Integer;
    FSuggestWordLen: Integer;
    FPaletteFiltro: string;
    FSelHistoryStart: array of Integer;
    FSelHistoryLen: array of Integer;
    FAtualizandoSmartSel: Boolean;
    FUndoStack: array of TWebMemoUndoEntry;
    FRedoStack: array of TWebMemoUndoEntry;
    FUltimoTextoUndo: string;
    FUltimoSelStartUndo: Integer;
    FUltimoSelLenUndo: Integer;
    FUltimoTickUndo: Cardinal;
    FUltimoDeltaSinal: Integer;
    FUndoBatchDepth: Integer;
    FEmUndoRedo: Boolean;
    FBloquearResetUndo: Boolean;
    FTabSize: Integer;
    FInsertSpaces: Boolean;
    FAutoClosingBrackets: Boolean;
    FAutoClosingQuotes: Boolean;
    FAutoSurround: Boolean;
    FAutoIndent: Boolean;
    FMouseWheelZoom: Boolean;
    FRenderLineHighlight: Boolean;
    FGuidesIndentation: Boolean;
    FRenderWhitespaceMode: Integer;
    FRulerColumn: Integer;
    FCursorStyle: Integer;
    FHighlightLineColor: TColor;
    FIndentGuideColor: TColor;
    FWhitespaceColor: TColor;
    FRulerColor: TColor;
    FOnMultiCursorChange: TMultiCursorStatusEvent;
    FOnExpandirPrefixo: TExpandirPrefixoSnippetEvent;
    FOnObterSugestoesExternas: TObterSugestoesExternasEvent;
    FOnCursorTelemetry: TCursorTelemetryEvent;
    FOnSaveShortcut: TNotifyEvent;
    FOnViewportChange: TNotifyEvent;
    FOnRequestFindReplace: TFindReplaceRequestEvent;
    FOnToggleWordWrap: TNotifyEvent;
    FOnToggleSideBar: TNotifyEvent;
    FOnFontSizeZoom: TNotifyEvent;
    procedure SetTabSize(Value: Integer);
    procedure SetRenderLineHighlight(Value: Boolean);
    procedure SetGuidesIndentation(Value: Boolean);
    procedure SetRenderWhitespaceMode(Value: Integer);
    procedure SetRulerColumn(Value: Integer);
    procedure SetCursorStyle(Value: Integer);
    procedure NotificarViewportChange;
    procedure AtualizarCaretEstilo;
    procedure DesenharDecoracoesVSCode;
    procedure GarantirEdicaoDataset;
    procedure EmpilharSnapshotUndo(const ATxt: string; ASelIni, ASelLen: Integer);
    procedure SincronizarEstadoBaseUndo;
    procedure BeginUndoBatch;
    procedure EndUndoBatch;
    procedure GarantirSuggestPopup;
    procedure CarregarConfigVSCodeINI;
    procedure SalvarConfigVSCodeINI;
    procedure NotificarMultiCursor;
    procedure NotificarTelemetriaCursor;
    procedure OrdenarOcorrencias;
    function OcorrenciaJaExiste(AStartPos: Integer): Boolean;
    procedure ExtrairPalavraNoCursor(out AStartPos, ALen: Integer; out APalavra: string);
    procedure ExtrairPrefixoWordEsquerda(out AStartPos0, ALen: Integer; out APrefixo: string);
    procedure ExecutarCtrlD;
    procedure DesfazerUltimoCursor;
    procedure ExecutarSelecionarTodasOcorrencias;
    procedure AplicarTextoMultiCursor(const ANovoTexto: string; AModo: Integer);
    procedure MoverLinhaAtual(ADirecao: Integer);
    procedure DuplicarLinhaAtual(ADirecao: Integer);
    procedure ExcluirLinhaAtual;
    procedure SelecionarLinhaAtual;
    procedure CopiarLinhaAtual;
    procedure InserirLinhaAcimaOuAbaixo(AAcima: Boolean);
    procedure AlternarMarcadorLinha;
    procedure AlternarPrefixoLinha(const APrefixo: string);
    function TentarExpandirSnippetNoTab: Boolean;
    procedure IndentarOuDesindentarLinha(ADesindentar: Boolean);
    procedure ExcluirPalavraAEsquerda;
    procedure ExcluirPalavraADireita;
    procedure TransformarCaixaTexto(AModo: Integer);
    procedure AlternarNegritoMarkdown;
    procedure AlternarItalicoMarkdown;
    procedure JuntarLinhas;
    procedure SmartHome(ASelect: Boolean);
    procedure EnvolverSelecao(AOpen, AClose: Char);
    function TentarAutoFecharOuPularPar(Key: Char): Boolean;
    function TentarApagarParVazioBackspace: Boolean;
    function TentarContinuarIndentacaoOuListaEnter: Boolean;
    procedure ExpandirSelecaoInteligente;
    procedure ContrairSelecaoInteligente;
    procedure OrdenarLinhas(ADescendente: Boolean);
    procedure LimparEspacosFinais;
    procedure RemoverLinhasDuplicadas;
    procedure TransporCaracteres;
    procedure IncrementarOuDecrementarEmCursor(ADelta: Integer);
    procedure LocalizarTexto(ANovoPrompt: Boolean; ADirecao: Integer);
    procedure LocalizarESubstituir;
    procedure IrParaLinha;
    procedure PularParaDelimitadorCorrespondente;
    function CalcularCoordsTelaCursor(ACharPos0: Integer; out AXScreen, AYScreen, ACaretH: Integer): Boolean;
    procedure AtualizarSugestoesAutocomplete(AForcarManual: Boolean);
    procedure AtualizarListaCommandPalette;
    procedure AoAceitarItemSuggestPopup(Sender: TObject; const AItem: TVSCodeSuggestItem);
    procedure ExecutarComandoPaleta(const ACommandId: string);
    procedure DesenharOverlayMultiCursor;
    procedure DesenharOverlayGhostText;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
    procedure WMVScroll(var Message: TWMVScroll); message WM_VSCROLL;
    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
    procedure WMSize(var Message: TWMSize); message WM_SIZE;
    procedure WMMouseWheel(var Message: TWMMouseWheel); message WM_MOUSEWHEEL;
    procedure CNKeyDown(var Message: TWMKeyDown); message CN_KEYDOWN;
    procedure CNSysKeyDown(var Message: TWMSysKeyDown); message CN_SYSKEYDOWN;
    procedure CMDialogKey(var Message: TCMDialogKey); message CM_DIALOGKEY;
    procedure WMGetDlgCode(var Message: TWMGetDlgCode); message WM_GETDLGCODE;
    procedure WMCut(var Message: TMessage); message WM_CUT;
    procedure WMPaste(var Message: TMessage); message WM_PASTE;
  protected
    procedure DestroyWindowHandle; override;
    procedure Loaded; override;
    procedure Change; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyPress(var Key: Char); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure LimparMultiCursor;
    function MultiCursorAtivo: Boolean;
    procedure FecharSuggestPopup;
    procedure AbrirSuggestManual;
    procedure ExibirPaletaComandosVSCode;
    procedure AlternarEstiloPopupVSCode;
    procedure DefinirEstiloPopupVSCode(AEstilo: TVSCodePopupStyle);
    function ObterNomeEstiloPopup: string;
    function PopupSugestoesVisivel: Boolean;
    procedure ExibirGuiaAtalhosVSCode;
    procedure RegistrarPontoUndo;
    procedure ResetarHistoricoUndo;
    procedure ExecutarUndo;
    procedure ExecutarRedo;
    function ContarOcorrenciasTexto(const ATerm: string; AMatchCase: Boolean): Integer;
    function LocalizarProximoInline(const ATerm: string; AForward, AMatchCase: Boolean;
      out AAtualIdx, ATotal: Integer): Boolean;
    function SubstituirInline(const AFind, AReplace: string; ATudo, AMatchCase: Boolean): Integer;
    procedure IrParaLinhaNumero(ALinha1Based: Integer);
    procedure RemoverEspacosFinaisAoSalvar;
    property BloquearResetUndo: Boolean read FBloquearResetUndo write FBloquearResetUndo;
    property PopupStyle: TVSCodePopupStyle read FPopupStyle write DefinirEstiloPopupVSCode;
    property AutoCompleteAtivo: Boolean read FAutoCompleteAtivo write FAutoCompleteAtivo;
    property TabSize: Integer read FTabSize write SetTabSize;
    property InsertSpaces: Boolean read FInsertSpaces write FInsertSpaces;
    property AutoClosingBrackets: Boolean read FAutoClosingBrackets write FAutoClosingBrackets;
    property AutoClosingQuotes: Boolean read FAutoClosingQuotes write FAutoClosingQuotes;
    property AutoSurround: Boolean read FAutoSurround write FAutoSurround;
    property AutoIndent: Boolean read FAutoIndent write FAutoIndent;
    property MouseWheelZoom: Boolean read FMouseWheelZoom write FMouseWheelZoom;
    property RenderLineHighlight: Boolean read FRenderLineHighlight write SetRenderLineHighlight;
    property GuidesIndentation: Boolean read FGuidesIndentation write SetGuidesIndentation;
    property RenderWhitespaceMode: Integer read FRenderWhitespaceMode write SetRenderWhitespaceMode;
    property RulerColumn: Integer read FRulerColumn write SetRulerColumn;
    property CursorStyle: Integer read FCursorStyle write SetCursorStyle;
    property HighlightLineColor: TColor read FHighlightLineColor write FHighlightLineColor;
    property IndentGuideColor: TColor read FIndentGuideColor write FIndentGuideColor;
    property WhitespaceColor: TColor read FWhitespaceColor write FWhitespaceColor;
    property RulerColor: TColor read FRulerColor write FRulerColor;
    property OnMultiCursorChange: TMultiCursorStatusEvent read FOnMultiCursorChange write FOnMultiCursorChange;
    property OnExpandirPrefixo: TExpandirPrefixoSnippetEvent read FOnExpandirPrefixo write FOnExpandirPrefixo;
    property OnObterSugestoesExternas: TObterSugestoesExternasEvent read FOnObterSugestoesExternas write FOnObterSugestoesExternas;
    property OnCursorTelemetry: TCursorTelemetryEvent read FOnCursorTelemetry write FOnCursorTelemetry;
    property OnSaveShortcut: TNotifyEvent read FOnSaveShortcut write FOnSaveShortcut;
    property OnViewportChange: TNotifyEvent read FOnViewportChange write FOnViewportChange;
    property OnRequestFindReplace: TFindReplaceRequestEvent read FOnRequestFindReplace write FOnRequestFindReplace;
    property OnToggleWordWrap: TNotifyEvent read FOnToggleWordWrap write FOnToggleWordWrap;
    property OnToggleSideBar: TNotifyEvent read FOnToggleSideBar write FOnToggleSideBar;
    property OnFontSizeZoom: TNotifyEvent read FOnFontSizeZoom write FOnFontSizeZoom;
  published
    property BorderStyle default bsNone;
    property Ctl3D default False;
    property ParentCtl3D default False;
  end;

type
  TWebInputPromptHook = function(const ATitulo, APrompt, APlaceholder,
    AConfirmCaption, AShortcutHint: string; var AValor: string): Boolean;

  TWebInputChoiceHook = function(const ATitulo, AMensagem,
    ATextoSim, ATextoMeio, ATextoCancelar: string): TModalResult;

var
  WebInputPromptHook: TWebInputPromptHook = nil;
  WebInputChoiceHook: TWebInputChoiceHook = nil;

procedure Register;

implementation

procedure DrawFlatControlBorder(AHandle: HWND; AWidth, AHeight: Integer;
  ABorderColor, AInnerColor: TColor);
var
  DC: HDC;
  PenOuter, PenInner, OldPen: HPEN;
  OldBrush: HBRUSH;
begin
  if not IsWindowVisible(AHandle) then Exit;
  DC := GetWindowDC(AHandle);
  if DC = 0 then Exit;
  try
    OldBrush := SelectObject(DC, GetStockObject(NULL_BRUSH));
    PenOuter := CreatePen(PS_SOLID, 1, ColorToRGB(ABorderColor));
    PenInner := CreatePen(PS_SOLID, 1, ColorToRGB(AInnerColor));
    try
      OldPen := SelectObject(DC, PenOuter);
      Rectangle(DC, 0, 0, AWidth, AHeight);
      SelectObject(DC, PenInner);
      Rectangle(DC, 1, 1, AWidth - 1, AHeight - 1);
      SelectObject(DC, OldPen);
    finally
      DeleteObject(PenOuter);
      DeleteObject(PenInner);
      SelectObject(DC, OldBrush);
    end;
  finally
    ReleaseDC(AHandle, DC);
  end;
end;

function EhCaracterePalavra(C: Char): Boolean;
begin
  Result := (C in ['A'..'Z', 'a'..'z', '0'..'9', '_', '.', '-']) or (Byte(C) >= 192);
end;

function EhCorEscuraInput(AColor: TColor): Boolean;
var
  C: Longint;
  Luma: Integer;
begin
  C := ColorToRGB(AColor);
  Luma := (GetRValue(C) * 299 + GetGValue(C) * 587 + GetBValue(C) * 114) div 1000;
  Result := Luma < 96;
end;

const
  WEB_EM_SETMARGINS = $00D3;
  WEB_EC_LEFTMARGIN = 1;
  WEB_EC_RIGHTMARGIN = 2;

{ TWebEdit }

constructor TWebEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Ctl3D := False;
  ParentCtl3D := False;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  Color := clWhite;
  FEditKind := wekAuto;
  FShowClearButton := True;
  FCurLeftMargin := -1;
  FCurRightMargin := -1;
  FOrigPasswordChar := #0;
  FRevealPassword := False;
  FWasEmpty := True;
end;

procedure TWebEdit.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  StrPCopy(Params.WinClassName, 'TLetrasWebEdit');
end;

procedure TWebEdit.CreateWnd;
begin
  inherited CreateWnd;
  FCurLeftMargin := -1;
  FCurRightMargin := -1;
  FWasEmpty := (Text = '');
  UpdateMargins;
end;

procedure TWebEdit.Loaded;
begin
  inherited Loaded;
  Ctl3D := False;
  if not EhCorEscuraInput(Color) then
    Color := clWhite;
  Font.Name := ObterNomeFonte;
  if Font.Size = 8 then
    Font.Size := 9;
  if PasswordChar <> #0 then
    FOrigPasswordChar := PasswordChar;
  FWasEmpty := (Text = '');
  FCurLeftMargin := -1;
  FCurRightMargin := -1;
  if HandleAllocated then
    UpdateMargins;
end;

procedure TWebEdit.SetEditKind(Value: TWebEditKind);
begin
  if FEditKind <> Value then
  begin
    FEditKind := Value;
    UpdateMargins;
    Invalidate;
  end;
end;

procedure TWebEdit.SetPlaceholder(const Value: string);
begin
  if FPlaceholder <> Value then
  begin
    FPlaceholder := Value;
    Invalidate;
  end;
end;

procedure TWebEdit.SetShortcutBadge(const Value: string);
begin
  if FShortcutBadge <> Value then
  begin
    FShortcutBadge := Value;
    UpdateMargins;
    Invalidate;
  end;
end;

procedure TWebEdit.SetShowClearButton(Value: Boolean);
begin
  if FShowClearButton <> Value then
  begin
    FShowClearButton := Value;
    UpdateMargins;
    Invalidate;
  end;
end;

function TWebEdit.ResolveEditKind: TWebEditKind;
var
  UpperName: string;
begin
  if FEditKind <> wekAuto then
  begin
    Result := FEditKind;
    Exit;
  end;

  if Width < 110 then
  begin
    Result := wekNumber;
    Exit;
  end;

  UpperName := UpperCase(Name);
  if (PasswordChar <> #0) or (FOrigPasswordChar <> #0) or (Pos('SENHA', UpperName) > 0) then
    Result := wekPassword
  else if (Pos('USUARIO', UpperName) > 0) or (Pos('USER', UpperName) > 0) or (Pos('LOGIN', UpperName) > 0) then
    Result := wekUser
  else if (Pos('PESQUISA', UpperName) > 0) or (Pos('BUSCA', UpperName) > 0) or
          (Pos('FILTRO', UpperName) > 0) or (Pos('TERMO', UpperName) > 0) or
          (Pos('PROMPT', UpperName) > 0) then
    Result := wekSearch
  else
    Result := wekText;
end;

function TWebEdit.ResolvePlaceholder: string;
var
  UpperName: string;
begin
  if FPlaceholder <> '' then
  begin
    Result := FPlaceholder;
    Exit;
  end;

  if Width < 110 then
  begin
    Result := '';
    Exit;
  end;

  UpperName := UpperCase(Name);
  if UpperName = 'EDTBUSCAWEB' then
    Result := 'Buscar letra online...'
  else if UpperName = 'EDTBUSCARAPIDA' then
    Result := 'Buscar referencia ou texto...'
  else if UpperName = 'EDTPESQUISA' then
    Result := 'Pesquisar hino por numero, titulo ou letra...'
  else if UpperName = 'EDTPROMPTIA' then
    Result := 'Descreva o tema do esboco ou pergunta biblica...'
  else if UpperName = 'EDTFILTROLIVRO' then
    Result := 'Filtrar livro...'
  else if UpperName = 'EDTFILTROTITULOMSG' then
    Result := 'Filtrar mensagem...'
  else if UpperName = 'EDTBUSCAINTERNAMSG' then
    Result := 'Localizar na mensagem...'
  else if UpperName = 'EDTPREVIEWBUSCA' then
    Result := 'Filtrar palavra ou termo...'
  else if UpperName = 'EDTTERMOBUSCABIB' then
    Result := 'Termo para buscar na Biblia...'
  else if UpperName = 'EDTTERMOBUSCAMSG' then
    Result := 'Termo para buscar nas mensagens...'
  else if UpperName = 'EDTUSUARIO' then
    Result := 'Digite seu usuario'
  else if UpperName = 'EDTSENHA' then
    Result := 'Digite sua senha'
  else
    Result := '';
end;

function TWebEdit.ResolveShortcutBadge: string;
var
  UpperName: string;
begin
  if FShortcutBadge <> '' then
  begin
    Result := FShortcutBadge;
    Exit;
  end;

  if Width < 190 then
  begin
    Result := '';
    Exit;
  end;

  UpperName := UpperCase(Name);
  if (UpperName = 'EDTBUSCAWEB') or (UpperName = 'EDTBUSCARAPIDA') or
     (UpperName = 'EDTPESQUISA') or (UpperName = 'EDTTERMOBUSCABIB') or
     (UpperName = 'EDTTERMOBUSCAMSG') or (UpperName = 'EDTPROMPTIA') then
    Result := 'Enter'
  else
    Result := '';
end;

function TWebEdit.HasLeftIcon: Boolean;
begin
  Result := (Width >= 110) and (ResolveEditKind in [wekSearch, wekPassword, wekUser]);
end;

function TWebEdit.RightActionKind: Integer;
var
  Kind: TWebEditKind;
begin
  Result := 0;
  if (Width < 110) or (not Enabled) then
    Exit;

  Kind := ResolveEditKind;
  if Kind = wekPassword then
    Result := 2
  else if (Kind = wekSearch) and FShowClearButton and (Text <> '') and (not ReadOnly) then
    Result := 1
  else if (Text = '') and (ResolveShortcutBadge <> '') then
    Result := 3;
end;

function TWebEdit.GetRightButtonRect(const AClientR: TRect): TRect;
var
  BtnW, TopY, BotY: Integer;
begin
  BtnW := 20;
  TopY := AClientR.Top + 1;
  BotY := AClientR.Bottom - 1;
  Result := Rect(AClientR.Right - BtnW - 2, TopY, AClientR.Right - 2, BotY);
end;

procedure TWebEdit.UpdateMargins;
var
  LeftM, RightM, RightAct, BadgeW: Integer;
  KbdText: string;
  Bmp: Graphics.TBitmap;
begin
  if not HandleAllocated then Exit;

  if HasLeftIcon then
    LeftM := 23
  else
    LeftM := 4;

  RightAct := RightActionKind;
  case RightAct of
    1: RightM := 22;
    2: RightM := 24;
    3:
      begin
        KbdText := ResolveShortcutBadge;
        Bmp := Graphics.TBitmap.Create;
        try
          Bmp.Canvas.Font.Name := Font.Name;
          Bmp.Canvas.Font.Size := 7;
          Bmp.Canvas.Font.Style := [fsBold];
          BadgeW := Bmp.Canvas.TextWidth(KbdText) + 10;
        finally
          Bmp.Free;
        end;
        RightM := BadgeW + 6;
      end;
  else
    RightM := 4;
  end;

  if (LeftM <> FCurLeftMargin) or (RightM <> FCurRightMargin) then
  begin
    FCurLeftMargin := LeftM;
    FCurRightMargin := RightM;
    SendMessage(Handle, WEB_EM_SETMARGINS,
      WEB_EC_LEFTMARGIN or WEB_EC_RIGHTMARGIN, MakeLong(LeftM, RightM));
  end;
end;

procedure TWebEdit.Change;
var
  NowEmpty: Boolean;
begin
  NowEmpty := (Text = '');
  if NowEmpty <> FWasEmpty then
  begin
    FWasEmpty := NowEmpty;
    UpdateMargins;
    if HandleAllocated then
      InvalidateRect(Handle, nil, True);
  end;
  inherited Change;
end;

procedure TWebEdit.WMSetText(var Message: TWMSetText);
var
  NowEmpty: Boolean;
begin
  inherited;
  NowEmpty := (Text = '');
  if NowEmpty <> FWasEmpty then
  begin
    FWasEmpty := NowEmpty;
    UpdateMargins;
    if HandleAllocated then
      InvalidateRect(Handle, nil, True);
  end;
end;

procedure TWebEdit.WMSize(var Message: TWMSize);
begin
  inherited;
  UpdateMargins;
end;

procedure TWebEdit.PaintFlatBorder;
var
  BorderCol: TColor;
begin
  if BorderStyle <> bsSingle then Exit;

  if (Parent <> nil) and (Parent.ClassName = 'TWebPanel') then
    BorderCol := Color
  else if EhCorEscuraInput(Color) then
  begin
    if Focused then
      BorderCol := RGB(189, 147, 249) { #BD93F9 Dracula Purple }
    else if FHot then
      BorderCol := RGB(98, 114, 164)  { #6272A4 Dracula Comment }
    else
      BorderCol := RGB(68, 71, 90);   { #44475A Dracula Border }
  end
  else if Focused then
    BorderCol := RGB(37, 99, 235)   { #2563EB Royal Blue }
  else if FHot then
    BorderCol := RGB(148, 163, 184) { #94A3B8 Slate 400 }
  else
    BorderCol := RGB(203, 213, 225); { #CBD5E1 Slate 300 }

  DrawFlatControlBorder(Handle, Width, Height, BorderCol, Color);
end;

procedure TWebEdit.PaintClientDecorations(ATargetDC: HDC = 0);
var
  DC: HDC;
  C: TCanvas;
  ClientR, ClearFillR, IconR, BtnR, PillR, PhR: TRect;
  ClientW, ClientH, LeftM, RightM, RightAct, IconSize, IconTop, CX, CY: Integer;
  Kind: TWebEditKind;
  IconKind: TWebIconKind;
  IconCol, BtnCol: TColor;
  Ph, KbdText: string;
begin
  if (not HandleAllocated) or ((ATargetDC = 0) and (not IsWindowVisible(Handle))) then Exit;
  Windows.GetClientRect(Handle, ClientR);
  ClientW := ClientR.Right - ClientR.Left;
  ClientH := ClientR.Bottom - ClientR.Top;
  if (ClientW <= 8) or (ClientH <= 8) then Exit;

  LeftM := FCurLeftMargin;
  if LeftM < 0 then LeftM := 4;
  RightM := FCurRightMargin;
  if RightM < 0 then RightM := 4;

  RightAct := RightActionKind;
  Ph := ResolvePlaceholder;
  if (not HasLeftIcon) and (RightAct = 0) and not ((Text = '') and (Ph <> '')) then
    Exit;

  if ATargetDC <> 0 then
    DC := ATargetDC
  else
  begin
    DC := GetDC(Handle);
    if DC = 0 then Exit;
  end;
  C := TCanvas.Create;
  try
    C.Handle := DC;

    { Garante fundo limpo nos espacos reservados pelas margens }
    if HasLeftIcon and (LeftM >= 20) then
    begin
      ClearFillR := Rect(0, 0, LeftM - 1, ClientH);
      C.Brush.Color := Color;
      C.Brush.Style := bsSolid;
      C.FillRect(ClearFillR);

      Kind := ResolveEditKind;
      if Kind = wekSearch then
        IconKind := wikSearch
      else if Kind = wekPassword then
        IconKind := wikLock
      else
        IconKind := wikUser;

      if ClientH <= 20 then
        IconSize := 13
      else
        IconSize := 14;
      IconTop := (ClientH - IconSize) div 2;
      if Focused then
        IconCol := RGB(37, 99, 235)
      else
        IconCol := RGB(100, 116, 139);
      IconR := Rect(5, IconTop, 5 + IconSize, IconTop + IconSize);
      DrawWebIcon(C, IconR, IconKind, IconCol, False, wisDuotone);
    end;

    if (Text = '') and (Ph <> '') then
    begin
      PhR := Rect(LeftM + 2, 0, ClientW - RightM - 2, ClientH);
      if PhR.Right > PhR.Left + 8 then
      begin
        C.Font.Assign(Font);
        C.Font.Color := RGB(148, 163, 184); { #94A3B8 Slate 400 placeholder }
        C.Brush.Style := bsClear;
        DrawText(C.Handle, PChar(Ph), Length(Ph), PhR,
          DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
      end;
    end;

    if RightAct > 0 then
    begin
      ClearFillR := Rect(ClientW - RightM + 1, 0, ClientW, ClientH);
      C.Brush.Color := Color;
      C.Brush.Style := bsSolid;
      C.FillRect(ClearFillR);

      case RightAct of
        1:
          begin
            BtnR := GetRightButtonRect(ClientR);
            if FHotRightBtn then
              DrawSmoothRoundRect(C, BtnR, 4, RGB(241, 245, 249), clNone, 0);
            if FHotRightBtn then
              BtnCol := RGB(15, 23, 42)
            else
              BtnCol := RGB(100, 116, 139);
            CX := (BtnR.Left + BtnR.Right) div 2;
            CY := (BtnR.Top + BtnR.Bottom) div 2;
            DrawWebIcon(C, Rect(CX - 5, CY - 5, CX + 6, CY + 6), wikCloseTab, BtnCol, False, wisLinear);
          end;
        2:
          begin
            BtnR := GetRightButtonRect(ClientR);
            if FHotRightBtn then
              DrawSmoothRoundRect(C, BtnR, 4, RGB(241, 245, 249), clNone, 0);
            if FRevealPassword then
            begin
              IconKind := wikEyeOff;
              BtnCol := RGB(37, 99, 235);
            end
            else
            begin
              IconKind := wikEye;
              if FHotRightBtn then
                BtnCol := RGB(37, 99, 235)
              else
                BtnCol := RGB(100, 116, 139);
            end;
            CX := (BtnR.Left + BtnR.Right) div 2;
            CY := (BtnR.Top + BtnR.Bottom) div 2;
            DrawWebIcon(C, Rect(CX - 7, CY - 7, CX + 7, CY + 7), IconKind, BtnCol, False, wisDuotone);
          end;
        3:
          begin
            KbdText := ResolveShortcutBadge;
            PillR := Rect(ClientW - RightM + 2, (ClientH - 16) div 2,
              ClientW - 3, (ClientH + 16) div 2);
            if PillR.Top < 1 then PillR.Top := 1;
            if PillR.Bottom > ClientH - 1 then PillR.Bottom := ClientH - 1;
            DrawSmoothRoundRect(C, PillR, 4, RGB(241, 245, 249), RGB(203, 213, 225), 1);
            C.Font.Name := Font.Name;
            C.Font.Size := 7;
            C.Font.Style := [fsBold];
            C.Font.Color := RGB(100, 116, 139);
            C.Brush.Style := bsClear;
            DrawText(C.Handle, PChar(KbdText), Length(KbdText), PillR,
              DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
          end;
      end;
    end;
  finally
    C.Handle := 0;
    C.Free;
    if ATargetDC = 0 then
      ReleaseDC(Handle, DC);
  end;
end;

procedure TWebEdit.WMNCPaint(var Message: TWMNCPaint);
begin
  inherited;
  PaintFlatBorder;
end;

procedure TWebEdit.WMPaint(var Message: TWMPaint);
begin
  inherited;
  PaintFlatBorder;
  PaintClientDecorations(Message.DC);
end;

procedure TWebEdit.WMPrintClient(var Message: TMessage);
begin
  inherited;
  PaintClientDecorations(HDC(Message.WParam));
end;

procedure TWebEdit.WMLButtonDown(var Message: TWMLButtonDown);
var
  RightAct: Integer;
  ClientR, BtnR: TRect;
  Pt: TPoint;
begin
  RightAct := RightActionKind;
  if RightAct in [1, 2] then
  begin
    Windows.GetClientRect(Handle, ClientR);
    BtnR := GetRightButtonRect(ClientR);
    Pt := Point(SmallInt(Message.XPos), SmallInt(Message.YPos));
    if PtInRect(BtnR, Pt) then
    begin
      FSwallowUp := True;
      if CanFocus and (not Focused) then
        SetFocus;
      if RightAct = 1 then
      begin
        Clear;
      end
      else
      begin
        if FRevealPassword then
        begin
          FRevealPassword := False;
          if FOrigPasswordChar = #0 then
            FOrigPasswordChar := '*';
          PasswordChar := FOrigPasswordChar;
        end
        else
        begin
          if PasswordChar <> #0 then
            FOrigPasswordChar := PasswordChar;
          if FOrigPasswordChar = #0 then
            FOrigPasswordChar := '*';
          FRevealPassword := True;
          PasswordChar := #0;
        end;
        Invalidate;
      end;
      Message.Result := 0;
      Exit;
    end;
  end;
  FSwallowUp := False;
  inherited;
end;

procedure TWebEdit.WMLButtonUp(var Message: TWMLButtonUp);
begin
  if FSwallowUp then
  begin
    FSwallowUp := False;
    Message.Result := 0;
    Exit;
  end;
  inherited;
end;

procedure TWebEdit.WMMouseMove(var Message: TWMMouseMove);
var
  RightAct: Integer;
  ClientR, BtnR: TRect;
  Pt: TPoint;
  NewHotBtn: Boolean;
begin
  inherited;
  RightAct := RightActionKind;
  NewHotBtn := False;
  if RightAct in [1, 2] then
  begin
    Windows.GetClientRect(Handle, ClientR);
    BtnR := GetRightButtonRect(ClientR);
    Pt := Point(SmallInt(Message.XPos), SmallInt(Message.YPos));
    NewHotBtn := PtInRect(BtnR, Pt);
  end;
  if NewHotBtn <> FHotRightBtn then
  begin
    FHotRightBtn := NewHotBtn;
    PaintClientDecorations;
  end;
end;

procedure TWebEdit.WMSetCursor(var Message: TWMSetCursor);
var
  RightAct: Integer;
  ClientR, BtnR: TRect;
  ScreenPt, ClientPt: TPoint;
begin
  if (Message.HitTest = HTCLIENT) and (RightActionKind in [1, 2]) and HandleAllocated then
  begin
    RightAct := RightActionKind;
    if (RightAct in [1, 2]) and GetCursorPos(ScreenPt) then
    begin
      ClientPt := ScreenToClient(ScreenPt);
      Windows.GetClientRect(Handle, ClientR);
      BtnR := GetRightButtonRect(ClientR);
      if PtInRect(BtnR, ClientPt) then
      begin
        Windows.SetCursor(Screen.Cursors[crHandPoint]);
        Message.Result := 1;
        Exit;
      end;
    end;
  end;
  inherited;
end;

procedure TWebEdit.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  FHot := True;
  PaintFlatBorder;
end;

procedure TWebEdit.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FHot := False;
  if FHotRightBtn then
  begin
    FHotRightBtn := False;
    PaintClientDecorations;
  end;
  PaintFlatBorder;
end;

procedure TWebEdit.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  PaintFlatBorder;
  PaintClientDecorations;
  if Parent <> nil then Parent.Invalidate;
end;

procedure TWebEdit.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  PaintFlatBorder;
  PaintClientDecorations;
  if Parent <> nil then Parent.Invalidate;
end;

{ TWebMemo }

constructor TWebMemo.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Ctl3D := False;
  ParentCtl3D := False;
  BorderStyle := bsNone;
  Color := CLR_APP_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
end;

procedure TWebMemo.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  StrPCopy(Params.WinClassName, 'TLetrasWebMemo');
end;

procedure TWebMemo.Loaded;
begin
  inherited Loaded;
  Ctl3D := False;
  BorderStyle := bsNone;
  Font.Name := ObterNomeFonte;
end;

procedure TWebMemo.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  if Parent <> nil then Parent.Invalidate;
end;

procedure TWebMemo.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  if Parent <> nil then Parent.Invalidate;
end;

{ TWebComboBox }

constructor TWebComboBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Ctl3D := False;
  ParentCtl3D := False;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  Color := clWhite;
  Style := csOwnerDrawFixed;
  ItemHeight := 28;
  FTargetHeight := 24;
end;

procedure TWebComboBox.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  StrPCopy(Params.WinClassName, 'TLetrasWebCombo');
end;

procedure TWebComboBox.CreateWnd;
var
  EditH: Integer;
begin
  inherited CreateWnd;
  if FTargetHeight < 21 then
    FTargetHeight := Height;
  if FTargetHeight < 21 then
    FTargetHeight := 24;
  EditH := FTargetHeight - 6;
  if EditH < 16 then
    EditH := 16;
  SendMessage(Handle, CB_SETITEMHEIGHT, WPARAM(-1), EditH);
  SendMessage(Handle, CB_SETITEMHEIGHT, 0, 28);
end;

procedure TWebComboBox.Loaded;
var
  SavedIdx, SavedH, EditH: Integer;
begin
  SavedH := Height;
  if SavedH < 21 then SavedH := 24;
  FTargetHeight := SavedH;
  inherited Loaded;
  Ctl3D := False;
  if not EhCorEscuraInput(Color) then
    Color := clWhite;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;

  SavedIdx := ItemIndex;
  if Style <> csOwnerDrawFixed then
    Style := csOwnerDrawFixed;
  if ItemHeight <> 28 then
    ItemHeight := 28;
  if HandleAllocated then
  begin
    EditH := FTargetHeight - 6;
    if EditH < 16 then EditH := 16;
    SendMessage(Handle, CB_SETITEMHEIGHT, WPARAM(-1), EditH);
    SendMessage(Handle, CB_SETITEMHEIGHT, 0, 28);
  end;
  if (SavedIdx >= 0) and (SavedIdx < Items.Count) then
    ItemIndex := SavedIdx;
end;

procedure TWebComboBox.UpdateDropDownWidth;
var
  I, MaxW, TextW, DropW: Integer;
  TempBmp: TBitmap;
begin
  if not HandleAllocated then Exit;
  MaxW := 0;
  TempBmp := TBitmap.Create;
  try
    TempBmp.Canvas.Font.Assign(Font);
    TempBmp.Canvas.Font.Name := ObterNomeFonte;
    TempBmp.Canvas.Font.Style := [fsBold];
    for I := 0 to Items.Count - 1 do
    begin
      TextW := TempBmp.Canvas.TextWidth(Items[I]);
      if TextW > MaxW then
        MaxW := TextW;
    end;
  finally
    TempBmp.Free;
  end;

  DropW := MaxW + 44;
  if DropW < Width then
    DropW := Width;
  SendMessage(Handle, CB_SETDROPPEDWIDTH, DropW, 0);
end;

procedure TWebComboBox.CNCommand(var Message: TWMCommand);
begin
  if Message.NotifyCode = CBN_DROPDOWN then
  begin
    FDroppedDown := True;
    UpdateDropDownWidth;
    PaintModernCombo;
  end
  else if Message.NotifyCode = CBN_CLOSEUP then
  begin
    FDroppedDown := False;
    PaintModernCombo;
  end;
  inherited;
end;

procedure TWebComboBox.CNDrawItem(var Message: TWMDrawItem);
var
  State: TOwnerDrawState;
  DIS: PDrawItemStruct;
begin
  DIS := Message.DrawItemStruct;
  if DIS = nil then Exit;
  State := TOwnerDrawState(LongRec(DIS.itemState).Lo);
  if (DIS.itemState and ODS_COMBOBOXEDIT) <> 0 then
    Include(State, odComboBoxEdit);
  if (DIS.itemState and ODS_DEFAULT) <> 0 then
    Include(State, odDefault);

  Canvas.Handle := DIS.hDC;
  try
    Canvas.Font := Font;
    Canvas.Font.Name := ObterNomeFonte;
    Canvas.Brush := Brush;
    DrawItem(Integer(DIS.itemID), DIS.rcItem, State);
  finally
    Canvas.Handle := 0;
  end;
  Message.Result := 1;
end;

procedure TWebComboBox.DrawItem(Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  PillR, TextR, AccentR: TRect;
  Txt: string;
begin
  if Assigned(OnDrawItem) then
  begin
    OnDrawItem(Self, Index, Rect, State);
    Exit;
  end;

  if (Index >= 0) and (Index < Items.Count) then
    Txt := Items[Index]
  else
    Txt := '';

  Canvas.Font.Assign(Font);
  Canvas.Font.Name := ObterNomeFonte;
  Canvas.Font.Size := 9;

  if odComboBoxEdit in State then
  begin
    if EhCorEscuraInput(Color) then
    begin
      Canvas.Brush.Color := Color;
      Canvas.Brush.Style := bsSolid;
      Canvas.FillRect(Rect);

      if not Enabled then
        Canvas.Font.Color := RGB(98, 114, 164)  { #6272A4 Dracula Comment }
      else if (Font.Color <> clWindowText) and not EhCorEscuraInput(Font.Color) then
        Canvas.Font.Color := Font.Color
      else
        Canvas.Font.Color := RGB(248, 248, 242); { #F8F8F2 Dracula FG }
    end
    else
    begin
      if Enabled then
        Canvas.Brush.Color := clWhite
      else
        Canvas.Brush.Color := RGB(248, 250, 252);
      Canvas.Brush.Style := bsSolid;
      Canvas.FillRect(Rect);

      if Enabled then
        Canvas.Font.Color := RGB(15, 23, 42)   { #0F172A }
      else
        Canvas.Font.Color := RGB(148, 163, 184);
    end;
    Canvas.Font.Style := [];
    Canvas.Brush.Style := bsClear;
    TextR := Classes.Rect(Rect.Left + 8, Rect.Top, Rect.Right - 4, Rect.Bottom);
    DrawText(Canvas.Handle, PChar(Txt), Length(Txt), TextR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
    Exit;
  end;

  { Itens do menu suspenso }
  if EhCorEscuraInput(Color) then
    Canvas.Brush.Color := Color
  else
    Canvas.Brush.Color := clWhite;
  Canvas.Brush.Style := bsSolid;
  Canvas.FillRect(Rect);

  PillR := Classes.Rect(Rect.Left + 4, Rect.Top + 2, Rect.Right - 4, Rect.Bottom - 2);
  if odSelected in State then
  begin
    if EhCorEscuraInput(Color) then
    begin
      DrawSmoothRoundRectGdip(Canvas, PillR, 6,
        RGB(68, 71, 90), RGB(189, 147, 249), 1); { #44475A / #BD93F9 }
      AccentR := Classes.Rect(PillR.Left + 2, PillR.Top + 4, PillR.Left + 5, PillR.Bottom - 4);
      DrawSmoothRoundRectGdip(Canvas, AccentR, 2, RGB(255, 121, 198), clNone, 0); { #FF79C6 }
      Canvas.Font.Color := RGB(248, 248, 242); { #F8F8F2 }
      Canvas.Font.Style := [fsBold];
    end
    else
    begin
      DrawSmoothRoundRectGdip(Canvas, PillR, 6,
        RGB(239, 246, 255), RGB(191, 219, 254), 1); { #EFF6FF / #BFDBFE }
      AccentR := Classes.Rect(PillR.Left + 2, PillR.Top + 4, PillR.Left + 5, PillR.Bottom - 4);
      DrawSmoothRoundRectGdip(Canvas, AccentR, 2, RGB(37, 99, 235), clNone, 0);
      Canvas.Font.Color := RGB(29, 78, 216); { #1D4ED8 }
      Canvas.Font.Style := [fsBold];
    end;
  end
  else
  begin
    if EhCorEscuraInput(Color) then
      Canvas.Font.Color := RGB(248, 248, 242) { #F8F8F2 }
    else
      Canvas.Font.Color := RGB(51, 65, 85);   { #334155 }
    Canvas.Font.Style := [];
  end;

  Canvas.Brush.Style := bsClear;
  TextR := Classes.Rect(PillR.Left + 11, PillR.Top, PillR.Right - 8, PillR.Bottom);
  DrawText(Canvas.Handle, PChar(Txt), Length(Txt), TextR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
end;

procedure TWebComboBox.PaintModernCombo;
begin
  PaintModernComboToDC(0);
end;

procedure TWebComboBox.PaintModernComboToDC(ADC: HDC);
var
  DC: HDC;
  C: TCanvas;
  BorderCol, PillBg, PillBorder, ArrowCol: TColor;
  PenBorder, PenInner, OldPen: HPEN;
  OldBrush: HBRUSH;
  BtnZone, PillR: TRect;
  PillRadius: Integer;
  Cx, Cy: Single;
  UseWindowDC: Boolean;
begin
  UseWindowDC := (ADC = 0);
  if UseWindowDC then
  begin
    if not HandleAllocated or not IsWindowVisible(Handle) then Exit;
  end
  else if not HandleAllocated then
    Exit;

  if EhCorEscuraInput(Color) then
  begin
    if not Enabled then
      BorderCol := RGB(52, 55, 70)
    else if Focused or FDroppedDown then
      BorderCol := RGB(189, 147, 249) { #BD93F9 Dracula Purple }
    else if FHot then
      BorderCol := RGB(98, 114, 164)  { #6272A4 Dracula Comment }
    else
      BorderCol := RGB(68, 71, 90);   { #44475A Dracula Border }

    if not Enabled then
    begin
      PillBg := RGB(44, 46, 59);
      PillBorder := RGB(52, 55, 70);
      ArrowCol := RGB(98, 114, 164);
    end
    else if FDroppedDown or Focused then
    begin
      PillBg := RGB(68, 71, 90);      { #44475A }
      PillBorder := RGB(189, 147, 249); { #BD93F9 }
      ArrowCol := RGB(255, 121, 198); { #FF79C6 }
    end
    else
    begin
      PillBg := RGB(52, 55, 70);
      PillBorder := RGB(68, 71, 90);  { #44475A }
      ArrowCol := RGB(189, 147, 249); { #BD93F9 }
    end;
  end
  else
  begin
    if not Enabled then
      BorderCol := RGB(226, 232, 240)
    else if Focused or FDroppedDown then
      BorderCol := RGB(37, 99, 235)   { #2563EB }
    else if FHot then
      BorderCol := RGB(148, 163, 184) { #94A3B8 }
    else
      BorderCol := RGB(203, 213, 225); { #CBD5E1 }

    if not Enabled then
    begin
      PillBg := RGB(241, 245, 249);
      PillBorder := RGB(226, 232, 240);
      ArrowCol := RGB(148, 163, 184);
    end
    else if FDroppedDown or Focused then
    begin
      PillBg := RGB(219, 234, 254);   { #DBEAFE }
      PillBorder := RGB(147, 197, 253);{ #93C5FD }
      ArrowCol := RGB(29, 78, 216);   { #1D4ED8 }
    end
    else
    begin
      PillBg := RGB(239, 246, 255);   { #EFF6FF }
      PillBorder := RGB(191, 219, 254);{ #BFDBFE }
      ArrowCol := RGB(37, 99, 235);   { #2563EB }
    end;
  end;

  if UseWindowDC then
    DC := GetWindowDC(Handle)
  else
    DC := ADC;
  if DC = 0 then Exit;
  try
    OldBrush := SelectObject(DC, GetStockObject(NULL_BRUSH));
    PenBorder := CreatePen(PS_SOLID, 1, ColorToRGB(BorderCol));
    PenInner := CreatePen(PS_SOLID, 1, ColorToRGB(Color));
    try
      OldPen := SelectObject(DC, PenBorder);
      Rectangle(DC, 0, 0, Width, Height);
      SelectObject(DC, PenInner);
      Rectangle(DC, 1, 1, Width - 1, Height - 1);
      SelectObject(DC, OldPen);
    finally
      DeleteObject(PenBorder);
      DeleteObject(PenInner);
      SelectObject(DC, OldBrush);
    end;

    BtnZone := Classes.Rect(Width - 26, 2, Width - 2, Height - 2);
    PillR := Classes.Rect(Width - 25, 3, Width - 3, Height - 3);
    PillRadius := 5;
    if (PillR.Bottom - PillR.Top) <= 18 then
      PillRadius := 4;

    C := TCanvas.Create;
    try
      C.Handle := DC;
      C.Brush.Color := Color;
      C.Brush.Style := bsSolid;
      C.FillRect(BtnZone);

      DrawSmoothRoundRectGdip(C, PillR, PillRadius, PillBg, PillBorder, 1);

      Cx := (PillR.Left + PillR.Right) * 0.5;
      Cy := (PillR.Top + PillR.Bottom) * 0.5;
      DrawChevronDownGdip(C, Cx, Cy, 3.6, ArrowCol, 1.7);
    finally
      C.Handle := 0;
      C.Free;
    end;
  finally
    if UseWindowDC then
      ReleaseDC(Handle, DC);
  end;
end;

procedure TWebComboBox.WMNCPaint(var Message: TWMNCPaint);
begin
  inherited;
  PaintModernCombo;
end;

procedure TWebComboBox.WMPaint(var Message: TWMPaint);
var
  EditR: TRect;
begin
  if Message.DC <> 0 then
  begin
    Canvas.Handle := Message.DC;
    try
      EditR := Classes.Rect(2, 2, Width - 26, Height - 2);
      DrawItem(ItemIndex, EditR, [odComboBoxEdit]);
    finally
      Canvas.Handle := 0;
    end;
    PaintModernComboToDC(Message.DC);
    Message.Result := 0;
    Exit;
  end;
  inherited;
  PaintModernCombo;
end;

procedure TWebComboBox.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  FHot := True;
  PaintModernCombo;
end;

procedure TWebComboBox.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FHot := False;
  PaintModernCombo;
end;

procedure TWebComboBox.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  PaintModernCombo;
  if Parent <> nil then Parent.Invalidate;
end;

procedure TWebComboBox.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  PaintModernCombo;
  if Parent <> nil then Parent.Invalidate;
end;

{ TWebIBEdit }

constructor TWebIBEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Ctl3D := False;
  ParentCtl3D := False;
  BorderStyle := bsNone;
  Color := CLR_CARD_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
end;

procedure TWebIBEdit.Loaded;
begin
  inherited Loaded;
  Ctl3D := False;
  BorderStyle := bsNone;
  if not EhCorEscuraInput(Color) then
    Color := CLR_CARD_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
end;

procedure TWebIBEdit.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  if Parent <> nil then Parent.Invalidate;
end;

procedure TWebIBEdit.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  if Parent <> nil then Parent.Invalidate;
end;

{ Helpers de Analise Gramatical e Similaridade (VS Code Suggest Engine) }

function EhCharPalavraSuggest(C: Char): Boolean;
begin
  Result := (C in ['A'..'Z', 'a'..'z', '0'..'9', '_']) or (Byte(C) >= 192);
end;

function NormalizarSemAcentoUpper(const S: string): string;
var
  I: Integer;
  Ch: Char;
  B: Byte;
begin
  SetLength(Result, Length(S));
  for I := 1 to Length(S) do
  begin
    Ch := S[I];
    B := Byte(Ch);
    if (Ch >= 'a') and (Ch <= 'z') then
      Result[I] := Chr(B - 32)
    else if (B >= 192) and (B <= 197) or (B >= 224) and (B <= 229) then
      Result[I] := 'A'
    else if (B = 199) or (B = 231) then
      Result[I] := 'C'
    else if (B >= 200) and (B <= 203) or (B >= 232) and (B <= 235) then
      Result[I] := 'E'
    else if (B >= 204) and (B <= 207) or (B >= 236) and (B <= 239) then
      Result[I] := 'I'
    else if (B = 209) or (B = 241) then
      Result[I] := 'N'
    else if (B >= 210) and (B <= 214) or (B >= 242) and (B <= 246) then
      Result[I] := 'O'
    else if (B >= 217) and (B <= 220) or (B >= 249) and (B <= 252) then
      Result[I] := 'U'
    else if (B = 221) or (B = 253) or (B = 255) then
      Result[I] := 'Y'
    else
      Result[I] := Ch;
  end;
end;

function RemoverSufixoGramaticalNorm(const SNorm: string): string;
const
  Sufixos: array[0..17] of string = (
    'ACOES', 'ICOES', 'MENTE', 'ADORES', 'ADORAS', 'IMENTO', 'AMENTO',
    'ACAO', 'ICAO', 'ADOR', 'ADORA', 'ANDO', 'ENDO', 'INDO',
    'AMOS', 'EMOS', 'IMOS', 'ES'
  );
var
  I, L, LS: Integer;
begin
  Result := SNorm;
  L := Length(Result);
  if L < 5 then Exit;
  for I := 0 to High(Sufixos) do
  begin
    LS := Length(Sufixos[I]);
    if (L - LS >= 3) and (Copy(Result, L - LS + 1, LS) = Sufixos[I]) then
    begin
      Result := Copy(Result, 1, L - LS);
      Exit;
    end;
  end;
  if (L >= 5) and (Result[L] = 'S') then
    Result := Copy(Result, 1, L - 1);
end;

function CalcularDistanciaLevenshtein(const A, B: string): Integer;
var
  LA, LB, I, J, Cost, PrevDiag, TempVal: Integer;
  Row: array[0..48] of Integer;
begin
  LA := Length(A);
  LB := Length(B);
  if LA > 48 then LA := 48;
  if LB > 48 then LB := 48;
  if LA = 0 then begin Result := LB; Exit; end;
  if LB = 0 then begin Result := LA; Exit; end;

  for J := 0 to LB do
    Row[J] := J;

  for I := 1 to LA do
  begin
    PrevDiag := Row[0];
    Row[0] := I;
    for J := 1 to LB do
    begin
      TempVal := Row[J];
      if A[I] = B[J] then
        Cost := 0
      else
        Cost := 1;
      Row[J] := Min(Min(Row[J] + 1, Row[J - 1] + 1), PrevDiag + Cost);
      PrevDiag := TempVal;
    end;
  end;
  Result := Row[LB];
end;

function EhSubsequenciaNorm(const QueryNorm, CandNorm: string): Boolean;
var
  IQ, IC: Integer;
begin
  Result := False;
  if QueryNorm = '' then Exit;
  IQ := 1;
  for IC := 1 to Length(CandNorm) do
  begin
    if CandNorm[IC] = QueryNorm[IQ] then
    begin
      Inc(IQ);
      if IQ > Length(QueryNorm) then
      begin
        Result := True;
        Exit;
      end;
    end;
  end;
end;

function PontuarSimilaridadeGramatical(const ADigitadoRaw, ACandidatoRaw: string;
  out AIsExactPrefix: Boolean): Integer;
var
  QNorm, CNorm, QStem, CStem: string;
  Dist, LQ, LC, PosSub, MaxDist: Integer;
begin
  Result := 0;
  AIsExactPrefix := False;
  QNorm := NormalizarSemAcentoUpper(Trim(ADigitadoRaw));
  CNorm := NormalizarSemAcentoUpper(Trim(ACandidatoRaw));
  LQ := Length(QNorm);
  LC := Length(CNorm);
  if (LQ = 0) or (LC = 0) then Exit;

  { Prefixo exato normalizado (com ou sem acento) }
  if Copy(CNorm, 1, LQ) = QNorm then
  begin
    AIsExactPrefix := True;
    Result := 960;
    if Pos(Trim(ADigitadoRaw), Trim(ACandidatoRaw)) = 1 then
      Inc(Result, 60);
    if CNorm = QNorm then
      Dec(Result, 220); // ja digitada inteira, prioriza variacoes ou complementos se existirem
    Exit;
  end;

  { Prefixo no radical gramatical comum (ex: pregacoes <-> pregacao / pregar) }
  QStem := RemoverSufixoGramaticalNorm(QNorm);
  CStem := RemoverSufixoGramaticalNorm(CNorm);
  if (Length(QStem) >= 3) and (Length(CStem) >= 3) then
  begin
    if (QStem = CStem) or (Pos(QStem, CStem) = 1) or (Pos(CStem, QStem) = 1) then
    begin
      Result := 810 - Abs(LC - LQ) * 5;
      if Result < 700 then Result := 700;
      Exit;
    end;
  end;

  { Substring normalizada dentro da palavra }
  PosSub := Pos(QNorm, CNorm);
  if PosSub > 1 then
  begin
    Result := 640 - PosSub * 12;
    if Result < 520 then Result := 520;
    Exit;
  end;

  { Tolerancia a erro fonetico / digitacao (ex: evanj -> Evangelho, orasao -> oracao) }
  if LQ >= 3 then
  begin
    MaxDist := 1;
    if LQ >= 5 then MaxDist := 2;
    Dist := CalcularDistanciaLevenshtein(Copy(QNorm, 1, Min(LQ, LC)), Copy(CNorm, 1, Min(LQ + 1, LC)));
    if Dist <= MaxDist then
    begin
      Result := 610 - Dist * 75 - Abs(LC - LQ) * 4;
      if Result > 430 then Exit;
    end;
  end;

  { Subsequencia fuzzy estilo VS Code Monaco }
  if (LQ >= 2) and EhSubsequenciaNorm(QNorm, CNorm) then
  begin
    Result := 460 - Abs(LC - LQ) * 6;
    if Result < 340 then Result := 340;
  end;
end;

function AplicarCaixaPreservada(const ADigitado, ASugestao: string): string;
var
  I: Integer;
  TemMinuscula, TemMaiuscula, PrimMaiuscula: Boolean;
begin
  Result := ASugestao;
  if (ADigitado = '') or (ASugestao = '') then Exit;

  TemMinuscula := False;
  TemMaiuscula := False;
  for I := 1 to Length(ADigitado) do
  begin
    if ADigitado[I] in ['a'..'z'] then
      TemMinuscula := True
    else if ADigitado[I] in ['A'..'Z'] then
      TemMaiuscula := True;
  end;

  if TemMaiuscula and (not TemMinuscula) and (Length(ADigitado) >= 2) then
  begin
    Result := AnsiUpperCase(ASugestao);
    Exit;
  end;

  PrimMaiuscula := (ADigitado[1] in ['A'..'Z']) or (Byte(ADigitado[1]) in [192..220]);
  if PrimMaiuscula and not ((ASugestao[1] in ['A'..'Z']) or (Byte(ASugestao[1]) in [192..220])) then
    Result := AnsiUpperCase(Copy(ASugestao, 1, 1)) + Copy(ASugestao, 2, MaxInt);
end;

function ContarPalavrasTexto(const ATexto: string): Integer;
var
  I: Integer;
  EmPalavra: Boolean;
begin
  Result := 0;
  EmPalavra := False;
  for I := 1 to Length(ATexto) do
  begin
    if EhCharPalavraSuggest(ATexto[I]) then
    begin
      if not EmPalavra then
      begin
        Inc(Result);
        EmPalavra := True;
      end;
    end
    else
      EmPalavra := False;
  end;
end;

{ TWebVSCodeSuggestPopup }

constructor TWebVSCodeSuggestPopup.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
  inherited CreateNew(AOwner, Dummy);
  BorderStyle := bsNone;
  FormStyle := fsStayOnTop;
  Position := poDesigned;
  DoubleBuffered := True;
  KeyPreview := False;
  FBackBmp := TBitmap.Create;
  FBackBmp.PixelFormat := pf24bit;
  FSelectedIndex := 0;
  FHoverIndex := -1;
  FScrollOffset := 0;
  FStyle := vpsDarkMonaco;
  FMode := vpmSuggest;
  FPopupVisivel := False;
  SetLength(FItems, 0);
end;

destructor TWebVSCodeSuggestPopup.Destroy;
begin
  HidePopup;
  FreeAndNil(FBackBmp);
  inherited Destroy;
end;

procedure TWebVSCodeSuggestPopup.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := WS_POPUP or WS_CLIPCHILDREN or WS_CLIPSIBLINGS;
  Params.ExStyle := WS_EX_TOPMOST or WS_EX_TOOLWINDOW or WS_EX_NOACTIVATE;
  Params.WndParent := GetDesktopWindow;
end;

procedure TWebVSCodeSuggestPopup.WMMouseActivate(var Message: TWMMouseActivate);
begin
  Message.Result := MA_NOACTIVATE;
end;

procedure TWebVSCodeSuggestPopup.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TWebVSCodeSuggestPopup.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  if FHoverIndex <> -1 then
  begin
    FHoverIndex := -1;
    Invalidate;
  end;
end;

function TWebVSCodeSuggestPopup.RowHeightPx: Integer;
begin
  if FStyle = vpsCompactPill then
    Result := 25
  else if FMode = vpmCommandPalette then
    Result := 32
  else
    Result := 29;
end;

function TWebVSCodeSuggestPopup.HeaderHeightPx: Integer;
begin
  if (FStyle = vpsCompactPill) and (FMode = vpmSuggest) then
    Result := 0
  else
    Result := 26;
end;

function TWebVSCodeSuggestPopup.FooterHeightPx: Integer;
begin
  if (FStyle = vpsCompactPill) and (FMode = vpmSuggest) then
    Result := 0
  else
    Result := 23;
end;

function TWebVSCodeSuggestPopup.MaxVisibleRows: Integer;
begin
  if FMode = vpmCommandPalette then
    Result := 9
  else
    Result := 8;
end;

procedure TWebVSCodeSuggestPopup.UpdateRoundedRegion;
var
  Rgn: HRGN;
  Rad: Integer;
begin
  if not HandleAllocated then Exit;
  if FStyle = vpsCompactPill then
    Rad := 14
  else
    Rad := 10;
  Rgn := CreateRoundRectRgn(0, 0, Width + 1, Height + 1, Rad, Rad);
  if Rgn <> 0 then
    SetWindowRgn(Handle, Rgn, True);
end;

procedure TWebVSCodeSuggestPopup.EnsureSelectionVisible;
var
  MaxVis: Integer;
begin
  MaxVis := MaxVisibleRows;
  if FSelectedIndex < FScrollOffset then
    FScrollOffset := FSelectedIndex
  else if FSelectedIndex >= FScrollOffset + MaxVis then
    FScrollOffset := FSelectedIndex - MaxVis + 1;
  if FScrollOffset < 0 then
    FScrollOffset := 0;
end;

procedure TWebVSCodeSuggestPopup.ShowPopupAt(AXScreen, AYScreen, ACaretHeight: Integer;
  const AQueryPrefix: string; const AItems: TVSCodeSuggestArray;
  AMode: TVSCodePopupMode; AStyle: TVSCodePopupStyle);
var
  I, VisCount, PopW, PopH, PosX, PosY: Integer;
  Mon: TMonitor;
  WA: TRect;
begin
  SetLength(FItems, Length(AItems));
  for I := 0 to High(AItems) do
    FItems[I] := AItems[I];

  if Length(FItems) = 0 then
  begin
    HidePopup;
    Exit;
  end;

  FMode := AMode;
  FStyle := AStyle;
  FQueryPrefix := AQueryPrefix;
  FSelectedIndex := 0;
  FHoverIndex := -1;
  FScrollOffset := 0;

  VisCount := Min(Length(FItems), MaxVisibleRows);
  if FMode = vpmCommandPalette then
    PopW := 468
  else if FStyle = vpsCompactPill then
    PopW := 326
  else
    PopW := 412;

  PopH := HeaderHeightPx + (VisCount * RowHeightPx) + FooterHeightPx + 4;

  Mon := Screen.MonitorFromPoint(Point(AXScreen, AYScreen));
  if (Mon = nil) and (Screen.MonitorCount > 0) then
    Mon := Screen.Monitors[0];
  if Mon <> nil then
    WA := Mon.WorkareaRect
  else
    WA := Rect(0, 0, Screen.Width, Screen.Height - 40);

  PosX := AXScreen;
  PosY := AYScreen + Max(16, ACaretHeight) + 3;

  if PosX + PopW > WA.Right - 8 then
    PosX := WA.Right - PopW - 8;
  if PosX < WA.Left + 8 then
    PosX := WA.Left + 8;

  if PosY + PopH > WA.Bottom - 8 then
    PosY := AYScreen - PopH - 4;
  if PosY < WA.Top + 8 then
    PosY := WA.Top + 8;

  HandleNeeded;
  SetBounds(PosX, PosY, PopW, PopH);
  UpdateRoundedRegion;
  FPopupVisivel := True;
  SetWindowPos(Handle, HWND_TOPMOST, PosX, PosY, PopW, PopH,
    SWP_NOACTIVATE or SWP_SHOWWINDOW);
  Invalidate;
end;

procedure TWebVSCodeSuggestPopup.HidePopup;
begin
  FPopupVisivel := False;
  FHoverIndex := -1;
  if HandleAllocated and IsWindowVisible(Handle) then
    ShowWindow(Handle, SW_HIDE);
end;

procedure TWebVSCodeSuggestPopup.MoveSelection(ADelta: Integer);
var
  Cnt: Integer;
begin
  Cnt := Length(FItems);
  if Cnt <= 0 then Exit;
  FSelectedIndex := FSelectedIndex + ADelta;
  if FSelectedIndex < 0 then
    FSelectedIndex := Cnt - 1
  else if FSelectedIndex >= Cnt then
    FSelectedIndex := 0;
  EnsureSelectionVisible;
  Invalidate;
end;

function TWebVSCodeSuggestPopup.SelectedItem(out AItem: TVSCodeSuggestItem): Boolean;
begin
  Result := FPopupVisivel and (FSelectedIndex >= 0) and (FSelectedIndex < Length(FItems));
  if Result then
    AItem := FItems[FSelectedIndex];
end;

function TWebVSCodeSuggestPopup.HitTestRow(Y: Integer): Integer;
var
  TopY, RelY, RowIdx: Integer;
begin
  Result := -1;
  TopY := HeaderHeightPx + 2;
  if Y < TopY then Exit;
  RelY := Y - TopY;
  RowIdx := (RelY div RowHeightPx) + FScrollOffset;
  if (RowIdx >= 0) and (RowIdx < Length(FItems)) and
     (RowIdx < FScrollOffset + MaxVisibleRows) then
    Result := RowIdx;
end;

procedure TWebVSCodeSuggestPopup.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  Idx := HitTestRow(Y);
  if Idx <> FHoverIndex then
  begin
    FHoverIndex := Idx;
    if Idx >= 0 then
      Cursor := crHandPoint
    else
      Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TWebVSCodeSuggestPopup.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  Idx: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button <> mbLeft then Exit;
  Idx := HitTestRow(Y);
  if (Idx >= 0) and (Idx < Length(FItems)) then
  begin
    FSelectedIndex := Idx;
    if Assigned(FOnAceitarItem) then
      FOnAceitarItem(Self, FItems[Idx]);
  end;
end;

function TWebVSCodeSuggestPopup.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint): Boolean;
begin
  Result := True;
  if WheelDelta < 0 then
    MoveSelection(1)
  else if WheelDelta > 0 then
    MoveSelection(-1);
end;

procedure TWebVSCodeSuggestPopup.Paint;
var
  W, H, HdrH, FtrH, RowH, VisCnt, I, Idx, YTop: Integer;
  BgCol, BorderCol, HdrBg, HdrTxt, FtrBg, FtrTxt: TColor;
  RowSelBg, RowHoverBg, RowTxt, RowSelTxt, MatchCol, MatchSelCol, SubCol, BadgeBg, BadgeTxt, AccentBar: TColor;
  IcoExactBg, IcoExactTxt, IcoSimBg, IcoSimTxt, IcoSnipBg, IcoSnipTxt, IcoCmdBg, IcoCmdTxt: TColor;
  C: TCanvas;
  Item: TVSCodeSuggestItem;
  RowR, BarR, IcoR, TextR, BadgeR, HdrR, FtrR, TmpR: TRect;
  IcoTxt, LeftTitle, RightMeta, MatchPart, RestPart, FullCapNorm, QNorm: string;
  MatchPos, CurX, MatchW, BadgeW, Rad: Integer;
  IcoBgCol, IcoFgCol: TColor;
begin
  W := ClientWidth;
  H := ClientHeight;
  if (W <= 0) or (H <= 0) then Exit;

  if (FBackBmp.Width <> W) or (FBackBmp.Height <> H) then
  begin
    FBackBmp.Width := W;
    FBackBmp.Height := H;
  end;

  case FStyle of
    vpsLightClean:
      begin
        BgCol := RGB(255, 255, 255);
        BorderCol := RGB(203, 213, 225);
        HdrBg := RGB(248, 250, 252);
        HdrTxt := RGB(71, 85, 105);
        FtrBg := RGB(248, 250, 252);
        FtrTxt := RGB(100, 116, 139);
        RowSelBg := RGB(239, 246, 255);
        RowHoverBg := RGB(241, 245, 249);
        RowTxt := RGB(30, 41, 59);
        RowSelTxt := RGB(30, 58, 138);
        MatchCol := RGB(37, 99, 235);
        MatchSelCol := RGB(29, 78, 216);
        SubCol := RGB(100, 116, 139);
        BadgeBg := RGB(241, 245, 249);
        BadgeTxt := RGB(71, 85, 105);
        AccentBar := RGB(37, 99, 235);
        IcoExactBg := RGB(219, 234, 254); IcoExactTxt := RGB(29, 78, 216);
        IcoSimBg := RGB(243, 232, 255);   IcoSimTxt := RGB(126, 34, 206);
        IcoSnipBg := RGB(254, 243, 199);  IcoSnipTxt := RGB(180, 83, 9);
        IcoCmdBg := RGB(224, 242, 254);   IcoCmdTxt := RGB(3, 105, 161);
      end;
    vpsAcrylicEmerald:
      begin
        BgCol := RGB(17, 24, 39);
        BorderCol := RGB(16, 185, 129);
        HdrBg := RGB(6, 78, 59);
        HdrTxt := RGB(167, 243, 208);
        FtrBg := RGB(9, 13, 22);
        FtrTxt := RGB(156, 163, 175);
        RowSelBg := RGB(6, 95, 70);
        RowHoverBg := RGB(31, 41, 55);
        RowTxt := RGB(241, 245, 249);
        RowSelTxt := RGB(236, 253, 245);
        MatchCol := RGB(52, 211, 153);
        MatchSelCol := RGB(167, 243, 208);
        SubCol := RGB(148, 163, 184);
        BadgeBg := RGB(31, 41, 55);
        BadgeTxt := RGB(110, 231, 183);
        AccentBar := RGB(52, 211, 153);
        IcoExactBg := RGB(5, 150, 105);   IcoExactTxt := clWhite;
        IcoSimBg := RGB(217, 119, 6);     IcoSimTxt := clWhite;
        IcoSnipBg := RGB(2, 132, 199);    IcoSnipTxt := clWhite;
        IcoCmdBg := RGB(16, 185, 129);    IcoCmdTxt := RGB(6, 78, 59);
      end;
    vpsCompactPill:
      begin
        BgCol := RGB(30, 41, 59);
        BorderCol := RGB(71, 85, 105);
        HdrBg := RGB(15, 23, 42);
        HdrTxt := RGB(148, 163, 184);
        FtrBg := RGB(15, 23, 42);
        FtrTxt := RGB(148, 163, 184);
        RowSelBg := RGB(51, 65, 85);
        RowHoverBg := RGB(38, 50, 68);
        RowTxt := RGB(241, 245, 249);
        RowSelTxt := clWhite;
        MatchCol := RGB(251, 191, 36);
        MatchSelCol := RGB(253, 224, 71);
        SubCol := RGB(148, 163, 184);
        BadgeBg := RGB(15, 23, 42);
        BadgeTxt := RGB(226, 232, 240);
        AccentBar := RGB(245, 158, 11);
        IcoExactBg := RGB(56, 189, 248);  IcoExactTxt := RGB(15, 23, 42);
        IcoSimBg := RGB(251, 191, 36);    IcoSimTxt := RGB(15, 23, 42);
        IcoSnipBg := RGB(167, 139, 250);  IcoSnipTxt := RGB(15, 23, 42);
        IcoCmdBg := RGB(56, 189, 248);    IcoCmdTxt := RGB(15, 23, 42);
      end;
  else
    begin
      { Estilo 1: VS Code Dark Monaco }
      BgCol := RGB(15, 23, 42);
      BorderCol := RGB(51, 65, 85);
      HdrBg := RGB(30, 41, 59);
      HdrTxt := RGB(148, 163, 184);
      FtrBg := RGB(11, 17, 32);
      FtrTxt := RGB(148, 163, 184);
      RowSelBg := RGB(29, 78, 216);
      RowHoverBg := RGB(30, 41, 59);
      RowTxt := RGB(226, 232, 240);
      RowSelTxt := clWhite;
      MatchCol := RGB(56, 189, 248);
      MatchSelCol := RGB(254, 240, 138);
      SubCol := RGB(148, 163, 184);
      BadgeBg := RGB(30, 41, 59);
      BadgeTxt := RGB(203, 213, 225);
      AccentBar := RGB(56, 189, 248);
      IcoExactBg := RGB(3, 105, 161);   IcoExactTxt := RGB(224, 242, 254);
      IcoSimBg := RGB(109, 40, 217);    IcoSimTxt := RGB(237, 233, 254);
      IcoSnipBg := RGB(180, 83, 9);     IcoSnipTxt := RGB(254, 243, 199);
      IcoCmdBg := RGB(37, 99, 235);     IcoCmdTxt := clWhite;
    end;
  end;

  C := FBackBmp.Canvas;
  C.Font.Name := ObterNomeFonte;
  C.Brush.Color := BgCol;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect(0, 0, W, H));

  HdrH := HeaderHeightPx;
  FtrH := FooterHeightPx;
  RowH := RowHeightPx;

  if FStyle = vpsCompactPill then Rad := 12 else Rad := 9;
  DrawSmoothRoundRect(C, Rect(0, 0, W, H), Rad, BgCol, BorderCol, 1);

  { Cabecalho }
  if HdrH > 0 then
  begin
    HdrR := Rect(1, 1, W - 1, HdrH);
    C.Brush.Color := HdrBg;
    C.FillRect(HdrR);
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := HdrTxt;
    C.Brush.Style := bsClear;
    if FMode = vpmCommandPalette then
    begin
      if Trim(FQueryPrefix) <> '' then
        LeftTitle := 'COMANDOS VS CODE  ·  Filtro: ' + FQueryPrefix
      else
        LeftTitle := 'PALETA DE COMANDOS VS CODE (Digite para filtrar)';
    end
    else
      LeftTitle := 'SUGEST'#213'ES DO DESTAQUE';
    TmpR := Rect(11, 2, W - 110, HdrH);
    DrawText(C.Handle, PChar(LeftTitle), -1, TmpR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    RightMeta := Format('%d itens', [Length(FItems)]);
    TmpR := Rect(W - 110, 2, W - 11, HdrH);
    DrawText(C.Handle, PChar(RightMeta), -1, TmpR,
      DT_RIGHT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  end;

  { Linhas de Itens }
  VisCnt := Min(Length(FItems) - FScrollOffset, MaxVisibleRows);
  QNorm := NormalizarSemAcentoUpper(Trim(FQueryPrefix));

  for I := 0 to VisCnt - 1 do
  begin
    Idx := FScrollOffset + I;
    Item := FItems[Idx];
    YTop := HdrH + 2 + I * RowH;
    RowR := Rect(2, YTop, W - 2, YTop + RowH);

    if Idx = FSelectedIndex then
    begin
      C.Brush.Color := RowSelBg;
      C.Brush.Style := bsSolid;
      C.FillRect(RowR);
      BarR := Rect(2, YTop + 2, 5, YTop + RowH - 2);
      C.Brush.Color := AccentBar;
      C.FillRect(BarR);
    end
    else if Idx = FHoverIndex then
    begin
      C.Brush.Color := RowHoverBg;
      C.Brush.Style := bsSolid;
      C.FillRect(RowR);
    end;

    { Badge esquerdo do tipo }
    case Item.Kind of
      vskWordExact:   begin IcoTxt := 'abc'; IcoBgCol := IcoExactBg; IcoFgCol := IcoExactTxt; end;
      vskWordSimilar: begin IcoTxt := '~';   IcoBgCol := IcoSimBg;   IcoFgCol := IcoSimTxt; end;
      vskSnippet:     begin IcoTxt := '{}';  IcoBgCol := IcoSnipBg;  IcoFgCol := IcoSnipTxt; end;
      vskBibleTerm:   begin IcoTxt := '*';   IcoBgCol := IcoExactBg; IcoFgCol := IcoExactTxt; end;
    else
      begin IcoTxt := '>_'; IcoBgCol := IcoCmdBg; IcoFgCol := IcoCmdTxt; end;
    end;

    IcoR := Rect(10, YTop + (RowH - 18) div 2, 34, YTop + (RowH + 18) div 2);
    DrawSmoothRoundRect(C, IcoR, 5, IcoBgCol, clNone, 0);
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := IcoFgCol;
    C.Brush.Style := bsClear;
    DrawText(C.Handle, PChar(IcoTxt), -1, IcoR, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

    { Badge direita }
    RightMeta := Item.CategoryBadge;
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    if RightMeta <> '' then
      BadgeW := Min(124, Max(44, C.TextWidth(RightMeta) + 14))
    else
      BadgeW := 0;

    if BadgeW > 0 then
    begin
      BadgeR := Rect(W - BadgeW - 10, YTop + (RowH - 18) div 2, W - 10, YTop + (RowH + 18) div 2);
      if Idx = FSelectedIndex then
        DrawSmoothRoundRect(C, BadgeR, 8, AccentBar, clNone, 0)
      else
        DrawSmoothRoundRect(C, BadgeR, 8, BadgeBg, clNone, 0);
      if Idx = FSelectedIndex then
        C.Font.Color := RowSelTxt
      else
        C.Font.Color := BadgeTxt;
      if (Idx = FSelectedIndex) and (FStyle <> vpsLightClean) and (FStyle <> vpsAcrylicEmerald) then
        C.Font.Color := RGB(15, 23, 42);
      C.Brush.Style := bsClear;
      DrawText(C.Handle, PChar(RightMeta), -1, BadgeR, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    end;

    { Texto com realce da parte coincidente }
    TextR := Rect(41, YTop, W - BadgeW - 16, YTop + RowH);
    C.Font.Size := 9;
    C.Font.Style := [fsBold];
    CurX := TextR.Left;
    FullCapNorm := NormalizarSemAcentoUpper(Item.Caption);
    if QNorm <> '' then
      MatchPos := Pos(QNorm, FullCapNorm)
    else
      MatchPos := 0;

    if (MatchPos > 0) and (MatchPos + Length(QNorm) - 1 <= Length(Item.Caption)) then
    begin
      if MatchPos > 1 then
      begin
        RestPart := Copy(Item.Caption, 1, MatchPos - 1);
        if Idx = FSelectedIndex then C.Font.Color := RowSelTxt else C.Font.Color := RowTxt;
        C.Font.Style := [];
        TmpR := Rect(CurX, TextR.Top, TextR.Right, TextR.Bottom);
        DrawText(C.Handle, PChar(RestPart), -1, TmpR,
          DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
        CurX := CurX + C.TextWidth(RestPart);
      end;

      MatchPart := Copy(Item.Caption, MatchPos, Length(QNorm));
      C.Font.Style := [fsBold];
      if Idx = FSelectedIndex then C.Font.Color := MatchSelCol else C.Font.Color := MatchCol;
      TmpR := Rect(CurX, TextR.Top, TextR.Right, TextR.Bottom);
      DrawText(C.Handle, PChar(MatchPart), -1, TmpR,
        DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
      MatchW := C.TextWidth(MatchPart);
      CurX := CurX + MatchW;

      RestPart := Copy(Item.Caption, MatchPos + Length(QNorm), MaxInt);
      if RestPart <> '' then
      begin
        C.Font.Style := [];
        if Idx = FSelectedIndex then C.Font.Color := RowSelTxt else C.Font.Color := RowTxt;
        TmpR := Rect(CurX, TextR.Top, TextR.Right, TextR.Bottom);
        DrawText(C.Handle, PChar(RestPart), -1, TmpR,
          DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
        CurX := CurX + C.TextWidth(RestPart);
      end;
    end
    else
    begin
      C.Font.Style := [fsBold];
      if Idx = FSelectedIndex then C.Font.Color := RowSelTxt else C.Font.Color := RowTxt;
      DrawText(C.Handle, PChar(Item.Caption), -1, TextR,
        DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
      CurX := CurX + C.TextWidth(Item.Caption);
    end;

    if (Item.Detail <> '') and (CurX + 36 < TextR.Right) then
    begin
      C.Font.Size := 8;
      C.Font.Style := [];
      if Idx = FSelectedIndex then C.Font.Color := RowSelTxt else C.Font.Color := SubCol;
      TmpR := Rect(CurX, TextR.Top, TextR.Right, TextR.Bottom);
      DrawText(C.Handle, PChar('  ' + Item.Detail), -1, TmpR,
        DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
    end;
  end;

  { Rodape }
  if FtrH > 0 then
  begin
    FtrR := Rect(1, H - FtrH, W - 1, H - 1);
    C.Brush.Color := FtrBg;
    C.Brush.Style := bsSolid;
    C.FillRect(FtrR);
    C.Font.Size := 8;
    C.Font.Style := [];
    C.Font.Color := FtrTxt;
    C.Brush.Style := bsClear;
    if FMode = vpmCommandPalette then
      LeftTitle := '[Enter] Executar  '#183'  [Backspace] Limpar filtro'
    else
      LeftTitle := '[Enter/Tab] Inserir  '#183'  [Ctrl+Alt+P] Estilo';
    TmpR := Rect(11, FtrR.Top, W - 76, FtrR.Bottom);
    DrawText(C.Handle, PChar(LeftTitle), -1, TmpR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    TmpR := Rect(W - 76, FtrR.Top, W - 11, FtrR.Bottom);
    DrawText(C.Handle, '[Esc] Sair', -1, TmpR,
      DT_RIGHT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  end;

  { Borda externa sobreposta }
  DrawSmoothRoundRect(C, Rect(0, 0, W, H), Rad, clNone, BorderCol, 1);

  Canvas.Draw(0, 0, FBackBmp);
end;

{ TWebIBMemo }

constructor TWebIBMemo.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Ctl3D := False;
  ParentCtl3D := False;
  BorderStyle := bsNone;
  Color := CLR_CARD_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  WantTabs := True;
  SetLength(FOcorrencias, 0);
  FSubstituindoMulti := False;
  FSuprimirProximoKeyPress := False;
  FTextoUltimaBusca := '';
  FTextoUltimaSubstituicao := '';
  FSuggestPopup := nil;
  FPopupStyle := vpsDarkMonaco;
  FAutoCompleteAtivo := True;
  FDigitandoSuggest := False;
  FGhostSuffix := '';
  FSuggestWordStart0 := 0;
  FSuggestWordLen := 0;
  FPaletteFiltro := '';
  SetLength(FSelHistoryStart, 0);
  SetLength(FSelHistoryLen, 0);
  FAtualizandoSmartSel := False;
  SetLength(FUndoStack, 0);
  SetLength(FRedoStack, 0);
  FUltimoTextoUndo := '';
  FUltimoSelStartUndo := 0;
  FUltimoSelLenUndo := 0;
  FUltimoTickUndo := 0;
  FUltimoDeltaSinal := 0;
  FUndoBatchDepth := 0;
  FEmUndoRedo := False;
  FBloquearResetUndo := False;
  FTabSize := 2;
  FInsertSpaces := True;
  FAutoClosingBrackets := True;
  FAutoClosingQuotes := True;
  FAutoSurround := True;
  FAutoIndent := True;
  FMouseWheelZoom := True;
  FRenderLineHighlight := True;
  FGuidesIndentation := True;
  FRenderWhitespaceMode := 0;
  FRulerColumn := 0;
  FCursorStyle := 0;
  FHighlightLineColor := $005A4744;
  FIndentGuideColor := $005A4744;
  FWhitespaceColor := $00706562;
  FRulerColor := $005A4744;
  CarregarConfigVSCodeINI;
end;

destructor TWebIBMemo.Destroy;
begin
  FreeAndNil(FSuggestPopup);
  SetLength(FOcorrencias, 0);
  SetLength(FSelHistoryStart, 0);
  SetLength(FSelHistoryLen, 0);
  SetLength(FUndoStack, 0);
  SetLength(FRedoStack, 0);
  inherited Destroy;
end;

procedure TWebIBMemo.DestroyWindowHandle;
begin
  if FSuggestPopup <> nil then
    FSuggestPopup.HidePopup;
  inherited DestroyWindowHandle;
end;

procedure TWebIBMemo.Loaded;
begin
  inherited Loaded;
  Ctl3D := False;
  BorderStyle := bsNone;
  if not EhCorEscuraInput(Color) then
    Color := CLR_CARD_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  WantTabs := True;
  CarregarConfigVSCodeINI;
  SincronizarEstadoBaseUndo;
end;

procedure TWebIBMemo.EmpilharSnapshotUndo(const ATxt: string; ASelIni, ASelLen: Integer);
var
  I, Cnt: Integer;
begin
  Cnt := Length(FUndoStack);
  if (Cnt > 0) and (FUndoStack[Cnt - 1].Texto = ATxt) then
  begin
    FUndoStack[Cnt - 1].SelStart := ASelIni;
    FUndoStack[Cnt - 1].SelLength := ASelLen;
    Exit;
  end;
  if Cnt >= 150 then
  begin
    for I := 0 to Cnt - 2 do
      FUndoStack[I] := FUndoStack[I + 1];
    Dec(Cnt);
  end
  else
    SetLength(FUndoStack, Cnt + 1);

  FUndoStack[Cnt].Texto := ATxt;
  FUndoStack[Cnt].SelStart := ASelIni;
  FUndoStack[Cnt].SelLength := ASelLen;
  SetLength(FRedoStack, 0);
end;

procedure TWebIBMemo.SincronizarEstadoBaseUndo;
begin
  if HandleAllocated then
  begin
    FUltimoTextoUndo := Text;
    FUltimoSelStartUndo := SelStart;
    FUltimoSelLenUndo := SelLength;
  end
  else
  begin
    FUltimoTextoUndo := '';
    FUltimoSelStartUndo := 0;
    FUltimoSelLenUndo := 0;
  end;
  FUltimoTickUndo := 0;
  FUltimoDeltaSinal := 0;
end;

procedure TWebIBMemo.RegistrarPontoUndo;
var
  CurTxt: string;
  CurIni, CurLen: Integer;
begin
  if FEmUndoRedo or not HandleAllocated then Exit;
  CurTxt := Text;
  CurIni := SelStart;
  CurLen := SelLength;
  EmpilharSnapshotUndo(CurTxt, CurIni, CurLen);
  FUltimoTextoUndo := CurTxt;
  FUltimoSelStartUndo := CurIni;
  FUltimoSelLenUndo := CurLen;
  FUltimoTickUndo := 0;
  FUltimoDeltaSinal := 0;
end;

procedure TWebIBMemo.BeginUndoBatch;
begin
  if FEmUndoRedo then Exit;
  if FUndoBatchDepth = 0 then
    RegistrarPontoUndo;
  Inc(FUndoBatchDepth);
end;

procedure TWebIBMemo.EndUndoBatch;
var
  Cnt: Integer;
begin
  if FEmUndoRedo then Exit;
  if FUndoBatchDepth > 0 then
    Dec(FUndoBatchDepth);
  if FUndoBatchDepth = 0 then
  begin
    Cnt := Length(FUndoStack);
    if (Cnt > 0) and HandleAllocated and (FUndoStack[Cnt - 1].Texto = Text) then
      SetLength(FUndoStack, Cnt - 1);
    SincronizarEstadoBaseUndo;
  end;
end;

procedure TWebIBMemo.ResetarHistoricoUndo;
begin
  if FBloquearResetUndo then
  begin
    SincronizarEstadoBaseUndo;
    Exit;
  end;
  SetLength(FUndoStack, 0);
  SetLength(FRedoStack, 0);
  SincronizarEstadoBaseUndo;
end;

procedure TWebIBMemo.ExecutarUndo;
var
  E: TWebMemoUndoEntry;
  CurTxt: string;
  CurIni, CurLen, RLen, I, TargetSel: Integer;
begin
  if MultiCursorAtivo then
    LimparMultiCursor;
  if not HandleAllocated then Exit;

  CurTxt := Text;
  CurIni := SelStart;
  CurLen := SelLength;
  while (Length(FUndoStack) > 0) and (FUndoStack[Length(FUndoStack) - 1].Texto = CurTxt) do
    SetLength(FUndoStack, Length(FUndoStack) - 1);

  if Length(FUndoStack) = 0 then Exit;

  E := FUndoStack[Length(FUndoStack) - 1];
  SetLength(FUndoStack, Length(FUndoStack) - 1);

  RLen := Length(FRedoStack);
  if RLen >= 150 then
  begin
    for I := 0 to RLen - 2 do
      FRedoStack[I] := FRedoStack[I + 1];
    Dec(RLen);
  end
  else
    SetLength(FRedoStack, RLen + 1);
  FRedoStack[RLen].Texto := CurTxt;
  FRedoStack[RLen].SelStart := CurIni;
  FRedoStack[RLen].SelLength := CurLen;

  FEmUndoRedo := True;
  try
    GarantirEdicaoDataset;
    Text := E.Texto;
    TargetSel := E.SelStart;
    if TargetSel < 0 then TargetSel := 0;
    if TargetSel > Length(E.Texto) then TargetSel := Length(E.Texto);
    SelStart := TargetSel;
    SelLength := Max(0, Min(E.SelLength, Length(E.Texto) - TargetSel));
    SincronizarEstadoBaseUndo;
  finally
    FEmUndoRedo := False;
  end;
  NotificarTelemetriaCursor;
  if Assigned(OnChange) then OnChange(Self);
  Invalidate;
end;

procedure TWebIBMemo.ExecutarRedo;
var
  E: TWebMemoUndoEntry;
  CurTxt: string;
  CurIni, CurLen, ULen, I, TargetSel: Integer;
begin
  if MultiCursorAtivo then
    LimparMultiCursor;
  if not HandleAllocated then Exit;

  CurTxt := Text;
  CurIni := SelStart;
  CurLen := SelLength;
  while (Length(FRedoStack) > 0) and (FRedoStack[Length(FRedoStack) - 1].Texto = CurTxt) do
    SetLength(FRedoStack, Length(FRedoStack) - 1);

  if Length(FRedoStack) = 0 then Exit;

  E := FRedoStack[Length(FRedoStack) - 1];
  SetLength(FRedoStack, Length(FRedoStack) - 1);

  ULen := Length(FUndoStack);
  if ULen >= 150 then
  begin
    for I := 0 to ULen - 2 do
      FUndoStack[I] := FUndoStack[I + 1];
    Dec(ULen);
  end
  else
    SetLength(FUndoStack, ULen + 1);
  FUndoStack[ULen].Texto := CurTxt;
  FUndoStack[ULen].SelStart := CurIni;
  FUndoStack[ULen].SelLength := CurLen;

  FEmUndoRedo := True;
  try
    GarantirEdicaoDataset;
    Text := E.Texto;
    TargetSel := E.SelStart;
    if TargetSel < 0 then TargetSel := 0;
    if TargetSel > Length(E.Texto) then TargetSel := Length(E.Texto);
    SelStart := TargetSel;
    SelLength := Max(0, Min(E.SelLength, Length(E.Texto) - TargetSel));
    SincronizarEstadoBaseUndo;
  finally
    FEmUndoRedo := False;
  end;
  NotificarTelemetriaCursor;
  if Assigned(OnChange) then OnChange(Self);
  Invalidate;
end;

procedure TWebIBMemo.WMCut(var Message: TMessage);
begin
  BeginUndoBatch;
  try
    GarantirEdicaoDataset;
    inherited;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.WMPaste(var Message: TMessage);
begin
  BeginUndoBatch;
  try
    GarantirEdicaoDataset;
    inherited;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.Change;
var
  CurTxt: string;
  DeltaLen, NovaSinal, CurS, CurL: Integer;
  TickNow: Cardinal;
  QuebrarGrupo: Boolean;
begin
  inherited Change;
  if not FAtualizandoSmartSel then
  begin
    SetLength(FSelHistoryStart, 0);
    SetLength(FSelHistoryLen, 0);
  end;
  if (not FEmUndoRedo) and (FUndoBatchDepth = 0) and HandleAllocated then
  begin
    CurTxt := Text;
    if CurTxt <> FUltimoTextoUndo then
    begin
      DeltaLen := Length(CurTxt) - Length(FUltimoTextoUndo);
      TickNow := GetTickCount;
      CurS := SelStart;
      CurL := SelLength;
      if DeltaLen > 0 then NovaSinal := 1
      else if DeltaLen < 0 then NovaSinal := -1
      else NovaSinal := 0;

      QuebrarGrupo :=
        (Length(FUndoStack) = 0) or
        (Abs(DeltaLen) > 1) or
        (FUltimoTickUndo = 0) or
        ((TickNow - FUltimoTickUndo) > 700) or
        ((FUltimoDeltaSinal <> 0) and (NovaSinal <> FUltimoDeltaSinal)) or
        ((NovaSinal > 0) and (CurS >= 2) and (CurS <= Length(CurTxt)) and
         (CurTxt[CurS - 1] in [' ', #13, #10, #9]) and
         not (CurTxt[CurS] in [' ', #13, #10, #9]));

      if QuebrarGrupo then
        EmpilharSnapshotUndo(FUltimoTextoUndo, FUltimoSelStartUndo, FUltimoSelLenUndo);

      FUltimoTextoUndo := CurTxt;
      FUltimoSelStartUndo := CurS;
      FUltimoSelLenUndo := CurL;
      FUltimoTickUndo := TickNow;
      FUltimoDeltaSinal := NovaSinal;
    end;
  end;
  NotificarTelemetriaCursor;
  if FDigitandoSuggest and FAutoCompleteAtivo and Focused and
     (not MultiCursorAtivo) and (SelLength = 0) then
  begin
    FDigitandoSuggest := False;
    AtualizarSugestoesAutocomplete(False);
  end
  else if FDigitandoSuggest then
    FDigitandoSuggest := False;
end;

procedure TWebIBMemo.GarantirEdicaoDataset;
begin
  if (DataSource <> nil) and (DataSource.Dataset <> nil) then
  begin
    if DataSource.Dataset.Active and not (DataSource.Dataset.State in [dssInsert, dssEdit]) then
      DataSource.Dataset.Edit;
  end;
end;

function TWebIBMemo.MultiCursorAtivo: Boolean;
begin
  Result := Length(FOcorrencias) > 0;
end;

procedure TWebIBMemo.NotificarMultiCursor;
begin
  if Assigned(FOnMultiCursorChange) then
    FOnMultiCursorChange(Self, Length(FOcorrencias) > 0, Length(FOcorrencias), FPalavraOriginal);
end;

procedure TWebIBMemo.LimparMultiCursor;
begin
  if Length(FOcorrencias) > 0 then
  begin
    SetLength(FOcorrencias, 0);
    FPalavraOriginal := '';
    FSubstituindoMulti := False;
    Invalidate;
    NotificarMultiCursor;
  end;
end;

procedure TWebIBMemo.OrdenarOcorrencias;
var
  I, J: Integer;
  Tmp: TPoint;
begin
  for I := 0 to High(FOcorrencias) - 1 do
    for J := I + 1 to High(FOcorrencias) do
      if FOcorrencias[J].X < FOcorrencias[I].X then
      begin
        Tmp := FOcorrencias[I];
        FOcorrencias[I] := FOcorrencias[J];
        FOcorrencias[J] := Tmp;
      end;
end;

function TWebIBMemo.OcorrenciaJaExiste(AStartPos: Integer): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to High(FOcorrencias) do
    if FOcorrencias[I].X = AStartPos then
    begin
      Result := True;
      Exit;
    end;
end;

procedure TWebIBMemo.ExtrairPalavraNoCursor(out AStartPos, ALen: Integer; out APalavra: string);
var
  S: string;
  Pos1Based, Ini, Fim, N: Integer;
begin
  S := Text;
  N := Length(S);
  if SelLength > 0 then
  begin
    AStartPos := SelStart;
    ALen := SelLength;
    APalavra := Copy(S, AStartPos + 1, ALen);
    Exit;
  end;

  Pos1Based := SelStart + 1;
  if (Pos1Based > 1) and ((Pos1Based > N) or not EhCaracterePalavra(S[Pos1Based])) and
     EhCaracterePalavra(S[Pos1Based - 1]) then
    Dec(Pos1Based);

  if (Pos1Based >= 1) and (Pos1Based <= N) and EhCaracterePalavra(S[Pos1Based]) then
  begin
    Ini := Pos1Based;
    while (Ini > 1) and EhCaracterePalavra(S[Ini - 1]) do
      Dec(Ini);
    Fim := Pos1Based;
    while (Fim < N) and EhCaracterePalavra(S[Fim + 1]) do
      Inc(Fim);

    AStartPos := Ini - 1;
    ALen := Fim - Ini + 1;
    APalavra := Copy(S, Ini, ALen);
  end
  else
  begin
    AStartPos := SelStart;
    ALen := 0;
    APalavra := '';
  end;
end;

procedure TWebIBMemo.ExecutarCtrlD;
var
  S, SUpper, AlvoUpper, Palavra: string;
  StartPos, Len, UltimaPos, BuscaAPartir, AchouIdx, N: Integer;
begin
  S := Text;
  if S = '' then Exit;

  // 1a ativacao: se nada estava selecionado no Memo, seleciona a palavra sob o cursor
  if not MultiCursorAtivo then
  begin
    if SelLength = 0 then
    begin
      ExtrairPalavraNoCursor(StartPos, Len, Palavra);
      if Len = 0 then Exit;
      SelStart := StartPos;
      SelLength := Len;
      FPalavraOriginal := Palavra;
      FSubstituindoMulti := False;
      SetLength(FOcorrencias, 1);
      FOcorrencias[0] := Point(StartPos, Len);
      Invalidate;
      NotificarMultiCursor;
      Exit;
    end
    else
    begin
      StartPos := SelStart;
      Len := SelLength;
      FPalavraOriginal := Copy(S, StartPos + 1, Len);
      FSubstituindoMulti := False;
      SetLength(FOcorrencias, 1);
      FOcorrencias[0] := Point(StartPos, Len);
    end;
  end;

  // Ja esta em Multi-Cursor: busca a proxima ocorrencia igual a FPalavraOriginal
  if FPalavraOriginal = '' then Exit;
  Len := Length(FPalavraOriginal);
  SUpper := AnsiUpperCase(S);
  AlvoUpper := AnsiUpperCase(FPalavraOriginal);

  UltimaPos := FOcorrencias[High(FOcorrencias)].X + FOcorrencias[High(FOcorrencias)].Y + 1;
  BuscaAPartir := UltimaPos;
  AchouIdx := 0;

  // Busca da ultima ocorrencia ate o final do texto
  while BuscaAPartir <= Length(SUpper) - Len + 1 do
  begin
    if Copy(SUpper, BuscaAPartir, Len) = AlvoUpper then
    begin
      if not OcorrenciaJaExiste(BuscaAPartir - 1) then
      begin
        AchouIdx := BuscaAPartir;
        Break;
      end;
    end;
    Inc(BuscaAPartir);
  end;

  // Se nao achou ate o fim, faz wrap-around buscando do inicio do texto
  if AchouIdx = 0 then
  begin
    BuscaAPartir := 1;
    while BuscaAPartir < UltimaPos do
    begin
      if Copy(SUpper, BuscaAPartir, Len) = AlvoUpper then
      begin
        if not OcorrenciaJaExiste(BuscaAPartir - 1) then
        begin
          AchouIdx := BuscaAPartir;
          Break;
        end;
      end;
      Inc(BuscaAPartir);
    end;
  end;

  if AchouIdx > 0 then
  begin
    N := Length(FOcorrencias);
    SetLength(FOcorrencias, N + 1);
    FOcorrencias[N] := Point(AchouIdx - 1, Len);
    OrdenarOcorrencias;

    // Move a selecao principal para a nova ocorrencia encontrada (fazendo scroll automatico se necessario)
    SelStart := AchouIdx - 1;
    SelLength := Len;
    Perform(EM_SCROLLCARET, 0, 0);
  end;

  Invalidate;
  NotificarMultiCursor;
end;

procedure TWebIBMemo.DesfazerUltimoCursor;
var
  N: Integer;
begin
  if not MultiCursorAtivo then Exit;
  N := Length(FOcorrencias);
  if N <= 1 then
  begin
    LimparMultiCursor;
    Exit;
  end;

  SetLength(FOcorrencias, N - 1);
  SelStart := FOcorrencias[High(FOcorrencias)].X;
  SelLength := FOcorrencias[High(FOcorrencias)].Y;
  Perform(EM_SCROLLCARET, 0, 0);
  Invalidate;
  NotificarMultiCursor;
end;

procedure TWebIBMemo.ExecutarSelecionarTodasOcorrencias;
var
  S, SUpper, AlvoUpper, Palavra: string;
  StartPos, Len, I, N: Integer;
begin
  S := Text;
  if S = '' then Exit;

  if not MultiCursorAtivo then
  begin
    ExtrairPalavraNoCursor(StartPos, Len, Palavra);
    if Len = 0 then Exit;
    FPalavraOriginal := Palavra;
  end;

  if FPalavraOriginal = '' then Exit;
  Len := Length(FPalavraOriginal);
  SUpper := AnsiUpperCase(S);
  AlvoUpper := AnsiUpperCase(FPalavraOriginal);

  SetLength(FOcorrencias, 0);
  FSubstituindoMulti := False;

  I := 1;
  while I <= Length(SUpper) - Len + 1 do
  begin
    if Copy(SUpper, I, Len) = AlvoUpper then
    begin
      N := Length(FOcorrencias);
      SetLength(FOcorrencias, N + 1);
      FOcorrencias[N] := Point(I - 1, Len);
      Inc(I, Len);
    end
    else
      Inc(I);
  end;

  if Length(FOcorrencias) > 0 then
  begin
    SelStart := FOcorrencias[0].X;
    SelLength := FOcorrencias[0].Y;
  end;

  Invalidate;
  NotificarMultiCursor;
end;

{ AModo: 0 = Digitar/Colar texto, 1 = Backspace, 2 = Delete }
procedure TWebIBMemo.AplicarTextoMultiCursor(const ANovoTexto: string; AModo: Integer);
var
  I, OldStart, OldLen, NewLen, AcumuladoDelta, Delta: Integer;
  S, AtualTrecho, NovoTrecho: string;
  Deltas, NovosLens, NovosStarts: array of Integer;
begin
  if not MultiCursorAtivo then Exit;

  BeginUndoBatch;
  try
  GarantirEdicaoDataset;
  OrdenarOcorrencias;
  S := Text;

  SetLength(Deltas, Length(FOcorrencias));
  SetLength(NovosLens, Length(FOcorrencias));
  SetLength(NovosStarts, Length(FOcorrencias));

  SendMessage(Handle, WM_SETREDRAW, 0, 0);
  try
    for I := High(FOcorrencias) downto 0 do
    begin
      OldStart := FOcorrencias[I].X;
      OldLen   := FOcorrencias[I].Y;
      AtualTrecho := Copy(S, OldStart + 1, OldLen);

      if not FSubstituindoMulti then
      begin
        // Primeira edicao apos selecionar com Ctrl+D: substitui a palavra selecionada inteira
        if AModo = 0 then
          NovoTrecho := ANovoTexto
        else
          NovoTrecho := '';
        NewLen := Length(NovoTrecho);
        SelStart := OldStart;
        SelLength := OldLen;
        SelText := NovoTrecho;
        NovosStarts[I] := OldStart;
        NovosLens[I] := NewLen;
        Deltas[I] := NewLen - OldLen;
      end
      else
      begin
        // Edicoes subsequentes: anexa ao final da ocorrencia ou apaga 1 caractere
        if AModo = 0 then
        begin
          NovoTrecho := AtualTrecho + ANovoTexto;
          NewLen := Length(NovoTrecho);
          SelStart := OldStart;
          SelLength := OldLen;
          SelText := NovoTrecho;
          NovosStarts[I] := OldStart;
          NovosLens[I] := NewLen;
          Deltas[I] := NewLen - OldLen;
        end
        else if AModo = 1 then // Backspace
        begin
          if OldLen > 0 then
          begin
            NovoTrecho := Copy(AtualTrecho, 1, OldLen - 1);
            NewLen := Length(NovoTrecho);
            SelStart := OldStart;
            SelLength := OldLen;
            SelText := NovoTrecho;
            NovosStarts[I] := OldStart;
            NovosLens[I] := NewLen;
            Deltas[I] := NewLen - OldLen;
          end
          else if OldStart > 0 then
          begin
            SelStart := OldStart - 1;
            SelLength := 1;
            SelText := '';
            NovosStarts[I] := OldStart - 1;
            NovosLens[I] := 0;
            Deltas[I] := -1;
          end
          else
          begin
            NovosStarts[I] := OldStart;
            NovosLens[I] := 0;
            Deltas[I] := 0;
          end;
        end
        else // Delete
        begin
          SelStart := OldStart + OldLen;
          SelLength := 1;
          SelText := '';
          NovosStarts[I] := OldStart;
          NovosLens[I] := OldLen;
          Deltas[I] := -1;
        end;
      end;
    end;

    FSubstituindoMulti := True;

    AcumuladoDelta := 0;
    for I := 0 to High(FOcorrencias) do
    begin
      Delta := Deltas[I];
      FOcorrencias[I].X := NovosStarts[I] + AcumuladoDelta;
      FOcorrencias[I].Y := NovosLens[I];
      Inc(AcumuladoDelta, Delta);
    end;

    // Posiciona o cursor nativo no final da primeira ocorrencia
    SelStart := FOcorrencias[0].X + FOcorrencias[0].Y;
    SelLength := 0;
  finally
    SendMessage(Handle, WM_SETREDRAW, 1, 0);
    InvalidateRect(Handle, nil, True);
  end;

  NotificarMultiCursor;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.MoverLinhaAtual(ADirecao: Integer);
var
  LinhaIdx, DestIdx, ColOffset, LineStartChar: Integer;
  Tmp: string;
begin
  LimparMultiCursor;
  BeginUndoBatch;
  try
  GarantirEdicaoDataset;

  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  ColOffset := SelStart - LineStartChar;

  DestIdx := LinhaIdx + ADirecao;
  if (DestIdx < 0) or (DestIdx >= Lines.Count) then Exit;

  SendMessage(Handle, WM_SETREDRAW, 0, 0);
  try
    Tmp := Lines[LinhaIdx];
    Lines[LinhaIdx] := Lines[DestIdx];
    Lines[DestIdx] := Tmp;

    LineStartChar := SendMessage(Handle, EM_LINEINDEX, DestIdx, 0);
    if ColOffset > Length(Lines[DestIdx]) then
      ColOffset := Length(Lines[DestIdx]);
    SelStart := LineStartChar + ColOffset;
    SelLength := 0;
  finally
    SendMessage(Handle, WM_SETREDRAW, 1, 0);
    Invalidate;
  end;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.DuplicarLinhaAtual(ADirecao: Integer);
var
  LinhaIdx, NovoIdx, ColOffset, LineStartChar: Integer;
  TextoLinha: string;
begin
  LimparMultiCursor;
  BeginUndoBatch;
  try
  GarantirEdicaoDataset;

  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count) then Exit;

  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  ColOffset := SelStart - LineStartChar;
  TextoLinha := Lines[LinhaIdx];

  SendMessage(Handle, WM_SETREDRAW, 0, 0);
  try
    if ADirecao > 0 then
    begin
      NovoIdx := LinhaIdx + 1;
      Lines.Insert(NovoIdx, TextoLinha);
    end
    else
    begin
      NovoIdx := LinhaIdx;
      Lines.Insert(NovoIdx, TextoLinha);
    end;

    LineStartChar := SendMessage(Handle, EM_LINEINDEX, NovoIdx, 0);
    if ColOffset > Length(TextoLinha) then
      ColOffset := Length(TextoLinha);
    SelStart := LineStartChar + ColOffset;
    SelLength := 0;
  finally
    SendMessage(Handle, WM_SETREDRAW, 1, 0);
    Invalidate;
  end;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.ExcluirLinhaAtual;
var
  LinhaIdx, LineStartChar: Integer;
begin
  LimparMultiCursor;
  BeginUndoBatch;
  try
  GarantirEdicaoDataset;

  if Lines.Count = 0 then Exit;
  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count) then Exit;

  SendMessage(Handle, WM_SETREDRAW, 0, 0);
  try
    Lines.Delete(LinhaIdx);
    if LinhaIdx >= Lines.Count then
      LinhaIdx := Lines.Count - 1;
    if LinhaIdx >= 0 then
    begin
      LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
      SelStart := LineStartChar;
    end
    else
      SelStart := 0;
    SelLength := 0;
  finally
    SendMessage(Handle, WM_SETREDRAW, 1, 0);
    Invalidate;
  end;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.SelecionarLinhaAtual;
var
  LinhaIdx, LineStartChar, LineLen: Integer;
begin
  LimparMultiCursor;
  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count) then Exit;

  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  LineLen := Length(Lines[LinhaIdx]);
  SelStart := LineStartChar;
  SelLength := LineLen;
end;

procedure TWebIBMemo.CopiarLinhaAtual;
var
  LinhaIdx: Integer;
begin
  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx >= 0) and (LinhaIdx < Lines.Count) then
    Clipboard.AsText := Lines[LinhaIdx] + #13#10;
end;

procedure TWebIBMemo.InserirLinhaAcimaOuAbaixo(AAcima: Boolean);
var
  LinhaIdx, NovoIdx, LineStartChar: Integer;
begin
  LimparMultiCursor;
  BeginUndoBatch;
  try
  GarantirEdicaoDataset;

  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if LinhaIdx < 0 then LinhaIdx := 0;

  SendMessage(Handle, WM_SETREDRAW, 0, 0);
  try
    if AAcima then
    begin
      NovoIdx := LinhaIdx;
      Lines.Insert(NovoIdx, '');
    end
    else
    begin
      NovoIdx := LinhaIdx + 1;
      if NovoIdx > Lines.Count then
        Lines.Add('')
      else
        Lines.Insert(NovoIdx, '');
    end;

    LineStartChar := SendMessage(Handle, EM_LINEINDEX, NovoIdx, 0);
    SelStart := LineStartChar;
    SelLength := 0;
  finally
    SendMessage(Handle, WM_SETREDRAW, 1, 0);
    Invalidate;
  end;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.AlternarMarcadorLinha;
var
  LinhaIdx, LineStartChar, ColOffset: Integer;
  S: string;
begin
  LimparMultiCursor;
  BeginUndoBatch;
  try
  GarantirEdicaoDataset;

  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count) then Exit;

  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  ColOffset := SelStart - LineStartChar;
  S := Lines[LinhaIdx];

  if Copy(TrimLeft(S), 1, 2) = '- ' then
  begin
    Delete(S, Pos('- ', S), 2);
    Dec(ColOffset, 2);
    if ColOffset < 0 then ColOffset := 0;
  end
  else
  begin
    S := '- ' + S;
    Inc(ColOffset, 2);
  end;

  Lines[LinhaIdx] := S;
  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  SelStart := LineStartChar + ColOffset;
  SelLength := 0;
  finally
    EndUndoBatch;
  end;
end;

function TWebIBMemo.TentarExpandirSnippetNoTab: Boolean;
var
  S, Prefixo, ConteudoSnippet: string;
  PosCursor, Ini: Integer;
  Expandir: Boolean;
begin
  Result := False;
  if not Assigned(FOnExpandirPrefixo) then Exit;
  if SelLength > 0 then Exit;

  S := Text;
  PosCursor := SelStart; // 0-based
  if (PosCursor <= 0) or (PosCursor > Length(S)) then Exit;

  Ini := PosCursor;
  while (Ini > 0) and (EhCharPalavraSuggest(S[Ini]) or (S[Ini] = '-')) do
    Dec(Ini);

  if Ini = PosCursor then Exit;
  Prefixo := Copy(S, Ini + 1, PosCursor - Ini);

  ConteudoSnippet := '';
  Expandir := False;
  FOnExpandirPrefixo(Self, Prefixo, ConteudoSnippet, Expandir);

  if Expandir and (ConteudoSnippet <> '') then
  begin
    BeginUndoBatch;
    try
      GarantirEdicaoDataset;
      SelStart := Ini;
      SelLength := PosCursor - Ini;
      SelText := AdjustLineBreaks(ConteudoSnippet);
      Result := True;
    finally
      EndUndoBatch;
    end;
  end;
end;

procedure TWebIBMemo.IndentarOuDesindentarLinha(ADesindentar: Boolean);
var
  LinhaIni, LinhaFim, L, LineStartChar, ColOffset, RemoveCount, TabCols: Integer;
  S, IndentUnit, Bloco: string;
  SL: TStringList;
begin
  TabCols := FTabSize;
  if TabCols < 1 then TabCols := 2;
  if FInsertSpaces then
    IndentUnit := StringOfChar(' ', TabCols)
  else
    IndentUnit := #9;

  BeginUndoBatch;
  try
    GarantirEdicaoDataset;
    if SelLength > 0 then
    begin
      LinhaIni := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
      LinhaFim := SendMessage(Handle, EM_LINEFROMCHAR, SelStart + SelLength - 1, 0);
      if LinhaFim > LinhaIni then
      begin
        SL := TStringList.Create;
        try
          for L := LinhaIni to LinhaFim do
          begin
            S := Lines[L];
            if ADesindentar then
            begin
              RemoveCount := 0;
              if (Length(S) > 0) and (S[1] = #9) then
                RemoveCount := 1
              else
                while (RemoveCount < TabCols) and (RemoveCount < Length(S)) and (S[RemoveCount + 1] = ' ') do
                  Inc(RemoveCount);
              if RemoveCount > 0 then
                Delete(S, 1, RemoveCount);
            end
            else
              S := IndentUnit + S;
            SL.Add(S);
          end;
          LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIni, 0);
          SelStart := LineStartChar;
          SelLength := (SendMessage(Handle, EM_LINEINDEX, LinhaFim, 0) + Length(Lines[LinhaFim])) - LineStartChar;
          Bloco := SL.Text;
          if (Length(Bloco) >= 2) and (Copy(Bloco, Length(Bloco) - 1, 2) = #13#10) then
            Delete(Bloco, Length(Bloco) - 1, 2);
          SelText := Bloco;
          SelStart := LineStartChar;
          SelLength := Length(Bloco);
        finally
          SL.Free;
        end;
        NotificarViewportChange;
        Exit;
      end;
    end;

    if ADesindentar then
    begin
      LinhaIni := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
      if (LinhaIni < 0) or (LinhaIni >= Lines.Count) then Exit;
      LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIni, 0);
      ColOffset := SelStart - LineStartChar;
      S := Lines[LinhaIni];
      RemoveCount := 0;
      if (Length(S) > 0) and (S[1] = #9) then
        RemoveCount := 1
      else
        while (RemoveCount < TabCols) and (RemoveCount < Length(S)) and (S[RemoveCount + 1] = ' ') do
          Inc(RemoveCount);
      if RemoveCount > 0 then
      begin
        Delete(S, 1, RemoveCount);
        Lines[LinhaIni] := S;
        Dec(ColOffset, RemoveCount);
        if ColOffset < 0 then ColOffset := 0;
        SelStart := LineStartChar + ColOffset;
      end;
    end
    else
    begin
      SelText := IndentUnit;
    end;
    NotificarViewportChange;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.ExcluirPalavraAEsquerda;
var
  S: string;
  PosIni, PosFim: Integer;
begin
  if MultiCursorAtivo then
    LimparMultiCursor;

  BeginUndoBatch;
  try
  GarantirEdicaoDataset;

  if SelLength > 0 then
  begin
    SelText := '';
    Exit;
  end;

  S := Text;
  PosFim := SelStart; // 0-based index
  if PosFim <= 0 then Exit;

  PosIni := PosFim;

  // 1. Pula espacos ou tabulacoes imediatamente a esquerda
  while (PosIni > 0) and (S[PosIni] in [' ', #9]) do
    Dec(PosIni);

  // 2. Se encontrou quebra de linha, apaga a quebra de linha
  if (PosIni > 0) and (S[PosIni] in [#13, #10]) then
  begin
    while (PosIni > 0) and (S[PosIni] in [#13, #10]) do
      Dec(PosIni);
  end
  else if (PosIni > 0) and EhCaracterePalavra(S[PosIni]) then
  begin
    while (PosIni > 0) and EhCaracterePalavra(S[PosIni]) do
      Dec(PosIni);
  end
  else if PosIni > 0 then
  begin
    while (PosIni > 0) and not EhCaracterePalavra(S[PosIni]) and
          not (S[PosIni] in [' ', #9, #13, #10]) do
      Dec(PosIni);
  end;

  SelStart := PosIni;
  SelLength := PosFim - PosIni;
  SelText := '';
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.ExcluirPalavraADireita;
var
  S: string;
  PosIni, PosFim, Tam: Integer;
begin
  if MultiCursorAtivo then
    LimparMultiCursor;

  BeginUndoBatch;
  try
  GarantirEdicaoDataset;

  if SelLength > 0 then
  begin
    SelText := '';
    Exit;
  end;

  S := Text;
  Tam := Length(S);
  PosIni := SelStart + 1; // 1-based index in S
  if PosIni > Tam then Exit;

  PosFim := PosIni;

  // 1. Pula espacos ou tabulacoes a direita
  while (PosFim <= Tam) and (S[PosFim] in [' ', #9]) do
    Inc(PosFim);

  if (PosFim <= Tam) and (S[PosFim] in [#13, #10]) then
  begin
    while (PosFim <= Tam) and (S[PosFim] in [#13, #10]) do
      Inc(PosFim);
  end
  else if (PosFim <= Tam) and EhCaracterePalavra(S[PosFim]) then
  begin
    while (PosFim <= Tam) and EhCaracterePalavra(S[PosFim]) do
      Inc(PosFim);
  end
  else if PosFim <= Tam then
  begin
    while (PosFim <= Tam) and not EhCaracterePalavra(S[PosFim]) and
          not (S[PosFim] in [' ', #9, #13, #10]) do
      Inc(PosFim);
  end;

  SelStart := PosIni - 1;
  SelLength := PosFim - PosIni;
  SelText := '';
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.TransformarCaixaTexto(AModo: Integer);
var
  S, T: string;
  PosIni, Len, Idx: Integer;
  NovaPalavra: Boolean;
begin
  BeginUndoBatch;
  try
  GarantirEdicaoDataset;
  if SelLength > 0 then
  begin
    PosIni := SelStart;
    Len := SelLength;
    S := SelText;
  end
  else
  begin
    ExtrairPalavraNoCursor(PosIni, Len, S);
    if Len = 0 then Exit;
    SelStart := PosIni;
    SelLength := Len;
  end;

  case AModo of
    0: T := AnsiUpperCase(S);
    1: T := AnsiLowerCase(S);
    2:
    begin
      T := AnsiLowerCase(S);
      NovaPalavra := True;
      for Idx := 1 to Length(T) do
      begin
        if T[Idx] in [' ', #9, #13, #10, '-', '_', '/', '(', '[', '{', '.', ',', ':', ';', '*', '"', #39] then
          NovaPalavra := True
        else if NovaPalavra then
        begin
          T[Idx] := AnsiUpperCase(T[Idx])[1];
          NovaPalavra := False;
        end;
      end;
    end;
  end;

  SelText := T;
  SelStart := PosIni;
  SelLength := Length(T);
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.AlternarNegritoMarkdown;
var
  S, T: string;
  PosIni, Len: Integer;
begin
  BeginUndoBatch;
  try
  GarantirEdicaoDataset;
  if SelLength > 0 then
  begin
    PosIni := SelStart;
    Len := SelLength;
    S := SelText;

    if (Length(S) >= 4) and (Copy(S, 1, 2) = '**') and (Copy(S, Length(S) - 1, 2) = '**') then
    begin
      T := Copy(S, 3, Length(S) - 4);
      SelText := T;
      SelStart := PosIni;
      SelLength := Length(T);
    end
    else if (Length(S) >= 2) and (S[1] = '*') and (S[Length(S)] = '*') then
    begin
      T := Copy(S, 2, Length(S) - 2);
      SelText := T;
      SelStart := PosIni;
      SelLength := Length(T);
    end
    else
    begin
      T := '**' + S + '**';
      SelText := T;
      SelStart := PosIni;
      SelLength := Length(T);
    end;
  end
  else
  begin
    PosIni := SelStart;
    SelText := '****';
    SelStart := PosIni + 2;
    SelLength := 0;
  end;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.JuntarLinhas;
var
  LinhaIdx, LineStartChar: Integer;
  Linha1, Linha2, NovaLinha: string;
begin
  LimparMultiCursor;
  BeginUndoBatch;
  try
  GarantirEdicaoDataset;

  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count - 1) then Exit;

  SendMessage(Handle, WM_SETREDRAW, 0, 0);
  try
    Linha1 := Lines[LinhaIdx];
    Linha2 := TrimLeft(Lines[LinhaIdx + 1]);

    if (Length(Linha1) > 0) and (Linha1[Length(Linha1)] <> ' ') and (Length(Linha2) > 0) then
      NovaLinha := Linha1 + ' ' + Linha2
    else
      NovaLinha := Linha1 + Linha2;

    Lines[LinhaIdx] := NovaLinha;
    Lines.Delete(LinhaIdx + 1);

    LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
    SelStart := LineStartChar + Length(Linha1) + 1;
    SelLength := 0;
  finally
    SendMessage(Handle, WM_SETREDRAW, 1, 0);
    Invalidate;
  end;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.SmartHome(ASelect: Boolean);
var
  LinhaIdx, LineStartChar, ColOffset, PrimeiroNaoBranco: Integer;
  S: string;
  NovoSelStart, CursorFim: Integer;
begin
  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count) then Exit;

  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  ColOffset := SelStart - LineStartChar;
  S := Lines[LinhaIdx];

  PrimeiroNaoBranco := 0;
  while (PrimeiroNaoBranco < Length(S)) and (S[PrimeiroNaoBranco + 1] in [' ', #9]) do
    Inc(PrimeiroNaoBranco);

  if ColOffset = PrimeiroNaoBranco then
    NovoSelStart := LineStartChar
  else
    NovoSelStart := LineStartChar + PrimeiroNaoBranco;

  if ASelect then
  begin
    CursorFim := SelStart + SelLength;
    if NovoSelStart < CursorFim then
    begin
      SelStart := NovoSelStart;
      SelLength := CursorFim - NovoSelStart;
    end
    else
    begin
      SelStart := CursorFim;
      SelLength := NovoSelStart - CursorFim;
    end;
  end
  else
  begin
    SelStart := NovoSelStart;
    SelLength := 0;
  end;
end;

procedure TWebIBMemo.EnvolverSelecao(AOpen, AClose: Char);
var
  PosIni, Len: Integer;
  S: string;
begin
  BeginUndoBatch;
  try
    PosIni := SelStart;
    Len := SelLength;
    S := SelText;
    SelText := AOpen + S + AClose;
    SelStart := PosIni + 1;
    SelLength := Len;
  finally
    EndUndoBatch;
  end;
end;

function ExecutarPromptWebInput(const ATitulo, APrompt, APlaceholder,
  AConfirmCaption, AShortcutHint: string; var AValor: string): Boolean;
begin
  if Assigned(WebInputPromptHook) then
    Result := WebInputPromptHook(ATitulo, APrompt, APlaceholder,
      AConfirmCaption, AShortcutHint, AValor)
  else
    Result := InputQuery(ATitulo, APrompt, AValor);
end;

function ExecutarEscolhaWebInput(const ATitulo, AMensagem, ATextoSim,
  ATextoMeio, ATextoCancelar: string): TModalResult;
begin
  if Assigned(WebInputChoiceHook) then
    Result := WebInputChoiceHook(ATitulo, AMensagem, ATextoSim, ATextoMeio, ATextoCancelar)
  else
    Result := MessageDlg(AMensagem, mtConfirmation, [mbYes, mbNo, mbCancel], 0);
end;

procedure TWebIBMemo.CarregarConfigVSCodeINI;
var
  IniPath: string;
  Ini: TIniFile;
  Idx: Integer;
begin
  if csDesigning in ComponentState then Exit;
  IniPath := ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini';
  if not FileExists(IniPath) then Exit;
  try
    Ini := TIniFile.Create(IniPath);
    try
      Idx := Ini.ReadInteger('DESTAQUES_EDITOR', 'PopupStyle', 1) - 1;
      if (Idx < 0) or (Idx > Ord(High(TVSCodePopupStyle))) then
        Idx := 0;
      FPopupStyle := TVSCodePopupStyle(Idx);
      FAutoCompleteAtivo := Ini.ReadBool('DESTAQUES_EDITOR', 'AutoCompleteAtivo', True);
    finally
      Ini.Free;
    end;
  except
  end;
end;

procedure TWebIBMemo.SalvarConfigVSCodeINI;
var
  IniPath: string;
  Ini: TIniFile;
begin
  if csDesigning in ComponentState then Exit;
  IniPath := ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini';
  try
    Ini := TIniFile.Create(IniPath);
    try
      Ini.WriteInteger('DESTAQUES_EDITOR', 'PopupStyle', Ord(FPopupStyle) + 1);
      Ini.WriteBool('DESTAQUES_EDITOR', 'AutoCompleteAtivo', FAutoCompleteAtivo);
    finally
      Ini.Free;
    end;
  except
  end;
end;

procedure TWebIBMemo.GarantirSuggestPopup;
begin
  if FSuggestPopup = nil then
  begin
    FSuggestPopup := TWebVSCodeSuggestPopup.CreateNew(nil);
    FSuggestPopup.OnAceitarItem := AoAceitarItemSuggestPopup;
  end;
end;

function TWebIBMemo.PopupSugestoesVisivel: Boolean;
begin
  Result := (FSuggestPopup <> nil) and FSuggestPopup.PopupVisivel;
end;

procedure TWebIBMemo.FecharSuggestPopup;
begin
  if FSuggestPopup <> nil then
    FSuggestPopup.HidePopup;
  FPaletteFiltro := '';
  if FGhostSuffix <> '' then
  begin
    FGhostSuffix := '';
    Invalidate;
  end;
end;

function TWebIBMemo.ObterNomeEstiloPopup: string;
begin
  case FPopupStyle of
    vpsLightClean:     Result := 'Light Clean';
    vpsAcrylicEmerald: Result := 'Acrylic Emerald';
    vpsCompactPill:    Result := 'Compact Pill';
  else
    Result := 'Dark Monaco';
  end;
end;

procedure TWebIBMemo.DefinirEstiloPopupVSCode(AEstilo: TVSCodePopupStyle);
begin
  FPopupStyle := AEstilo;
  SalvarConfigVSCodeINI;
  NotificarTelemetriaCursor;
  if PopupSugestoesVisivel then
  begin
    if FSuggestPopup.Mode = vpmCommandPalette then
      AtualizarListaCommandPalette
    else
      AtualizarSugestoesAutocomplete(True);
  end;
end;

procedure TWebIBMemo.AlternarEstiloPopupVSCode;
var
  NextIdx: Integer;
begin
  NextIdx := (Ord(FPopupStyle) + 1) mod (Ord(High(TVSCodePopupStyle)) + 1);
  DefinirEstiloPopupVSCode(TVSCodePopupStyle(NextIdx));
end;

procedure TWebIBMemo.NotificarTelemetriaCursor;
var
  Lin, Col, LineStart: Integer;
  S: string;
begin
  if not HandleAllocated then Exit;
  if Assigned(FOnCursorTelemetry) then
  begin
    S := Text;
    Lin := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0) + 1;
    LineStart := SendMessage(Handle, EM_LINEINDEX, Lin - 1, 0);
    if LineStart < 0 then LineStart := 0;
    Col := (SelStart - LineStart) + 1;
    if Lin < 1 then Lin := 1;
    if Col < 1 then Col := 1;
    FOnCursorTelemetry(Self, Lin, Col, ContarPalavrasTexto(S), Length(S), FPopupStyle);
  end;
  NotificarViewportChange;
  if FRenderLineHighlight or FGuidesIndentation or (FRenderWhitespaceMode > 0) or (FRulerColumn > 0) then
    Invalidate;
end;

procedure TWebIBMemo.ExtrairPrefixoWordEsquerda(out AStartPos0, ALen: Integer; out APrefixo: string);
var
  S: string;
  PosCur, Ini: Integer;
begin
  S := Text;
  PosCur := SelStart; // 0-based
  if PosCur > Length(S) then PosCur := Length(S);
  Ini := PosCur;
  while (Ini > 0) and EhCharPalavraSuggest(S[Ini]) do
    Dec(Ini);
  AStartPos0 := Ini;
  ALen := PosCur - Ini;
  if ALen > 0 then
    APrefixo := Copy(S, Ini + 1, ALen)
  else
    APrefixo := '';
end;

function TWebIBMemo.CalcularCoordsTelaCursor(ACharPos0: Integer;
  out AXScreen, AYScreen, ACaretH: Integer): Boolean;
var
  LRes: LRESULT;
  PtCli, PtScr: TPoint;
  S: string;
  ChW: Integer;
  DC: HDC;
  TmpC: TCanvas;
begin
  Result := False;
  if not HandleAllocated then Exit;
  ACaretH := Abs(Font.Height) + 6;
  if ACaretH < 18 then ACaretH := 18;

  S := Text;
  if ACharPos0 <= 0 then
    PtCli := Point(4, 4)
  else if ACharPos0 >= Length(S) then
  begin
    LRes := SendMessage(Handle, EM_POSFROMCHAR, Length(S) - 1, 0);
    if LRes = -1 then Exit;
    if S[Length(S)] in [#13, #10] then
    begin
      PtCli := Point(4, SmallInt(HiWord(LRes)) + ACaretH);
    end
    else
    begin
      ChW := 7;
      DC := GetDC(Handle);
      if DC <> 0 then
      begin
        TmpC := TCanvas.Create;
        try
          TmpC.Handle := DC;
          TmpC.Font.Assign(Font);
          ChW := TmpC.TextWidth(S[Length(S)]);
        finally
          TmpC.Handle := 0;
          TmpC.Free;
          ReleaseDC(Handle, DC);
        end;
      end;
      if ChW < 4 then ChW := 6;
      PtCli := Point(SmallInt(LoWord(LRes)) + ChW, SmallInt(HiWord(LRes)));
    end;
  end
  else
  begin
    LRes := SendMessage(Handle, EM_POSFROMCHAR, ACharPos0, 0);
    if LRes = -1 then Exit;
    PtCli := Point(SmallInt(LoWord(LRes)), SmallInt(HiWord(LRes)));
  end;

  PtScr := ClientToScreen(PtCli);
  AXScreen := PtScr.X;
  AYScreen := PtScr.Y;
  Result := True;
end;

procedure TWebIBMemo.AtualizarSugestoesAutocomplete(AForcarManual: Boolean);
const
  SeedLiturgico: array[0..35] of string = (
    'Palavra', 'Escritura', 'Mensagem', 'Prega'#231#227'o', 'Testemunho', 'Ora'#231#227'o',
    'Louvor', 'Adora'#231#227'o', 'Comunh'#227'o', 'Consagra'#231#227'o', 'Evangelho', 'Revela'#231#227'o',
    'Promessa', 'Fidelidade', 'Perseveran'#231'a', 'Santifica'#231#227'o', 'Avivamento',
    'Miseric'#243'rdia', 'Sabedoria', 'Discernimento', 'Tabern'#225'culo', 'Congrega'#231#227'o',
    'Minist'#233'rio', 'Batismo', 'Santa Ceia', 'Vig'#237'lia', 'Salmos', 'Prov'#233'rbios',
    'Apocalipse', 'Ef'#233'sios', 'Romanos', 'Hebreus', 'Filipenses', 'Cor'#237'ntios',
    'Evangeliza'#231#227'o', 'Edifica'#231#227'o'
  );
var
  S, Prefixo, WordTok, RawDisplay, OrigDesc: string;
  StartPos0, PrefLen, I, N, WIni, WLen, Sc, NewCnt, J: Integer;
  PackedMeta, BaseBonus, Freq, KindOrd, PipePos: Integer;
  WordsList, MetaList, ExtInput: TStringList;
  IsExact: Boolean;
  Cands: TVSCodeSuggestArray;
  Tmp: TVSCodeSuggestItem;
  AX, AY, AH: Integer;

  procedure AddCandidateWord(const AW: string; ABonusBase: Integer; AKind: TVSCodeSuggestKind;
    const AOrigem: string);
  var
    CleanW, KeyU: string;
    IdxFound, FreqOld, MetaVal: Integer;
  begin
    CleanW := Trim(AW);
    if AKind = vskSnippet then
    begin
      if Length(CleanW) < 2 then Exit;
    end
    else if Length(CleanW) < 3 then
      Exit;
    KeyU := NormalizarSemAcentoUpper(CleanW);
    IdxFound := WordsList.IndexOf(KeyU);
    if IdxFound < 0 then
    begin
      FreqOld := 1;
      MetaVal := (ABonusBase shl 16) or (Ord(AKind) shl 12) or FreqOld;
      WordsList.AddObject(KeyU, TObject(MetaVal));
      MetaList.Add(CleanW + '|' + AOrigem);
    end
    else
    begin
      MetaVal := Integer(WordsList.Objects[IdxFound]);
      FreqOld := MetaVal and $0FFF;
      if FreqOld < 999 then Inc(FreqOld);
      if AKind = vskSnippet then
      begin
        WordsList.Objects[IdxFound] := TObject((ABonusBase shl 16) or (Ord(vskSnippet) shl 12) or FreqOld);
        MetaList[IdxFound] := CleanW + '|' + AOrigem;
      end
      else
        WordsList.Objects[IdxFound] := TObject((MetaVal and Integer($FFFFF000)) or FreqOld);
    end;
  end;
begin
  FGhostSuffix := '';
  if (not FAutoCompleteAtivo) and (not AForcarManual) then
  begin
    FecharSuggestPopup;
    Exit;
  end;
  if MultiCursorAtivo or (SelLength > 0) then
  begin
    FecharSuggestPopup;
    Exit;
  end;

  ExtrairPrefixoWordEsquerda(StartPos0, PrefLen, Prefixo);
  if (not AForcarManual and (PrefLen < 2)) or (AForcarManual and (PrefLen < 1)) then
  begin
    FecharSuggestPopup;
    Exit;
  end;

  FSuggestWordStart0 := StartPos0;
  FSuggestWordLen := PrefLen;

  WordsList := TStringList.Create;
  MetaList := TStringList.Create;
  ExtInput := TStringList.Create;
  try
    { 1. Todas as palavras do destaque aberto (maior prioridade) }
    S := Text;
    N := Length(S);
    I := 1;
    while I <= N do
    begin
      if EhCharPalavraSuggest(S[I]) then
      begin
        WIni := I;
        while (I <= N) and EhCharPalavraSuggest(S[I]) do
          Inc(I);
        WLen := I - WIni;
        if not ((WIni - 1 <= StartPos0) and (WIni - 1 + WLen >= StartPos0 + PrefLen)) then
        begin
          WordTok := Copy(S, WIni, WLen);
          AddCandidateWord(WordTok, 320, vskWordExact, 'destaque aberto');
        end;
      end
      else
        Inc(I);
    end;

    { 2. Sugestoes externas (Titulo, Pregador, Snippets) }
    if Assigned(FOnObterSugestoesExternas) then
    begin
      FOnObterSugestoesExternas(Self, ExtInput);
      for I := 0 to ExtInput.Count - 1 do
      begin
        WordTok := Trim(ExtInput[I]);
        PipePos := Pos('|', WordTok);
        if PipePos > 0 then
        begin
          RawDisplay := Copy(WordTok, 1, PipePos - 1);
          OrigDesc := Copy(WordTok, PipePos + 1, MaxInt);
          if Pos('SNIPPET:', AnsiUpperCase(OrigDesc)) = 1 then
            AddCandidateWord(RawDisplay, 360, vskSnippet, Trim(Copy(OrigDesc, 9, MaxInt)))
          else
            AddCandidateWord(RawDisplay, 220, vskWordExact, OrigDesc);
        end
        else
          AddCandidateWord(WordTok, 200, vskWordExact, 'culto atual');
      end;
    end;

    { 3. Vocabulario liturgico base (menor peso que palavras do usuario) }
    for I := 0 to High(SeedLiturgico) do
      AddCandidateWord(SeedLiturgico[I], 80, vskBibleTerm, 'vocabul'#225'rio b'#237'blico');

    SetLength(Cands, 0);
    for I := 0 to WordsList.Count - 1 do
    begin
      RawDisplay := MetaList[I];
      PipePos := Pos('|', RawDisplay);
      if PipePos > 0 then
      begin
        OrigDesc := Copy(RawDisplay, PipePos + 1, MaxInt);
        RawDisplay := Copy(RawDisplay, 1, PipePos - 1);
      end
      else
        OrigDesc := '';

      PackedMeta := Integer(WordsList.Objects[I]);
      BaseBonus := (PackedMeta shr 16) and $FFFF;
      KindOrd := (PackedMeta shr 12) and $0F;
      Freq := PackedMeta and $0FFF;

      if (TVSCodeSuggestKind(KindOrd) <> vskSnippet) and
         (NormalizarSemAcentoUpper(RawDisplay) = NormalizarSemAcentoUpper(Prefixo)) then
      begin
        if RawDisplay = Prefixo then Continue;
      end;

      Sc := PontuarSimilaridadeGramatical(Prefixo, RawDisplay, IsExact);
      if Sc <= 0 then Continue;

      NewCnt := Length(Cands);
      SetLength(Cands, NewCnt + 1);
      Cands[NewCnt].Caption := RawDisplay;
      Cands[NewCnt].InsertText := RawDisplay;
      Cands[NewCnt].CommandId := '';
      Cands[NewCnt].Frequency := Freq;
      Cands[NewCnt].Score := Sc + BaseBonus + Min(Freq * 18, 90);

      if TVSCodeSuggestKind(KindOrd) = vskSnippet then
      begin
        Cands[NewCnt].Kind := vskSnippet;
        Cands[NewCnt].Detail := OrigDesc;
        Cands[NewCnt].CategoryBadge := 'Snippet';
      end
      else if TVSCodeSuggestKind(KindOrd) = vskBibleTerm then
      begin
        Cands[NewCnt].Kind := vskBibleTerm;
        if not IsExact then Cands[NewCnt].Detail := 'similar gramatical' else Cands[NewCnt].Detail := OrigDesc;
        Cands[NewCnt].CategoryBadge := 'Termo';
      end
      else if IsExact then
      begin
        Cands[NewCnt].Kind := vskWordExact;
        Cands[NewCnt].Detail := OrigDesc;
        if Freq > 1 then
          Cands[NewCnt].CategoryBadge := Format('Exata %dx', [Freq])
        else
          Cands[NewCnt].CategoryBadge := 'Exata';
      end
      else
      begin
        Cands[NewCnt].Kind := vskWordSimilar;
        Cands[NewCnt].Detail := 'gram'#225'tica / raiz';
        Cands[NewCnt].CategoryBadge := Format('%d%%', [Min(98, Max(65, Sc * 100 div 900))]);
      end;
    end;

    { Ordenacao por relevancia + frequencia }
    for I := 0 to High(Cands) - 1 do
      for J := I + 1 to High(Cands) do
        if (Cands[J].Score > Cands[I].Score) or
           ((Cands[J].Score = Cands[I].Score) and (Length(Cands[J].Caption) < Length(Cands[I].Caption))) then
        begin
          Tmp := Cands[I];
          Cands[I] := Cands[J];
          Cands[J] := Tmp;
        end;

    if Length(Cands) > 12 then
      SetLength(Cands, 12);

    if Length(Cands) = 0 then
    begin
      FecharSuggestPopup;
      Exit;
    end;

    { Calcula Ghost Text inline caso o melhor resultado seja prefixo direto }
    if (Cands[0].Kind in [vskWordExact, vskBibleTerm]) and
       (Pos(NormalizarSemAcentoUpper(Prefixo), NormalizarSemAcentoUpper(Cands[0].Caption)) = 1) and
       (Length(Cands[0].Caption) > Length(Prefixo)) then
      FGhostSuffix := Copy(Cands[0].Caption, Length(Prefixo) + 1, MaxInt);

    GarantirSuggestPopup;
    if CalcularCoordsTelaCursor(SelStart, AX, AY, AH) then
      FSuggestPopup.ShowPopupAt(AX, AY, AH, Prefixo, Cands, vpmSuggest, FPopupStyle);
    Invalidate;
  finally
    WordsList.Free;
    MetaList.Free;
    ExtInput.Free;
  end;
end;

procedure TWebIBMemo.AtualizarListaCommandPalette;
type
  TCmdDef = record Id, Cap, Det, Badge: string; end;
const
  Cmds: array[0..21] of TCmdDef = (
    (Id: 'AUTOCOMPLETE'; Cap: 'Autocompletar Palavras'; Det: 'Sugerir palavras do destaque'; Badge: 'Ctrl+Espa'#231'o'),
    (Id: 'POPUP_STYLE'; Cap: 'Alternar Estilo do PopUp'; Det: 'Dark / Light / Emerald / Pill'; Badge: 'Ctrl+Alt+P'),
    (Id: 'FIND'; Cap: 'Localizar Texto'; Det: 'Buscar ocorr'#234'ncia no destaque'; Badge: 'Ctrl+F'),
    (Id: 'REPLACE'; Cap: 'Localizar e Substituir'; Det: 'Substituir pr'#243'xima ou todas'; Badge: 'Ctrl+H'),
    (Id: 'GOTO_LINE'; Cap: 'Ir para Linha'; Det: 'Saltar direto pelo n'#250'mero'; Badge: 'Ctrl+G'),
    (Id: 'MULTICURSOR'; Cap: 'Multi-Cursor: Pr'#243'xima Ocorr'#234'ncia'; Det: 'Editar v'#225'rias palavras juntas'; Badge: 'Ctrl+D'),
    (Id: 'MULTICURSOR_ALL'; Cap: 'Selecionar Todas as Ocorr'#234'ncias'; Det: 'Multi-cursor em todo texto'; Badge: 'Ctrl+Shift+L'),
    (Id: 'SMART_EXPAND'; Cap: 'Expandir Sele'#231#227'o Inteligente'; Det: 'Palavra > Linha > Par'#225'grafo'; Badge: 'Shift+Alt+Dir'),
    (Id: 'SMART_SHRINK'; Cap: 'Contrair Sele'#231#227'o'; Det: 'Voltar n'#237'vel da sele'#231#227'o'; Badge: 'Shift+Alt+Esq'),
    (Id: 'SORT_ASC'; Cap: 'Ordenar Linhas (A-Z)'; Det: 'Classifica'#231#227'o alfab'#233'tica'; Badge: 'F9'),
    (Id: 'SORT_DESC'; Cap: 'Ordenar Linhas (Z-A)'; Det: 'Classifica'#231#227'o reversa'; Badge: 'Ctrl+F9'),
    (Id: 'TRIM_LINES'; Cap: 'Remover Espa'#231'os no Fim'; Det: 'Trim Trailing Whitespace'; Badge: 'Ctrl+Shift+T'),
    (Id: 'DEDUP_LINES'; Cap: 'Remover Linhas Duplicadas'; Det: 'Limpar linhas repetidas'; Badge: 'Ctrl+Shift+B'),
    (Id: 'JOIN_LINES'; Cap: 'Juntar Linha Atual + Pr'#243'xima'; Det: 'Unificar par'#225'grafos curtos'; Badge: 'Ctrl+J'),
    (Id: 'DUPLICATE_DOWN'; Cap: 'Duplicar Linha para Baixo'; Det: 'Copiar linha sem clipboard'; Badge: 'Ctrl+Shift+D'),
    (Id: 'BOLD'; Cap: 'Negrito Markdown (**texto**)'; Det: 'Destacar palavra/trecho'; Badge: 'Ctrl+B'),
    (Id: 'ITALIC'; Cap: 'It'#225'lico Markdown (*texto*)'; Det: 'Envolver trecho em *'; Badge: 'Ctrl+I'),
    (Id: 'QUOTE'; Cap: 'Alternar Cita'#231#227'o (> )'; Det: 'Formatar cita'#231#227'o b'#237'blica'; Badge: 'Ctrl+Shift+Q'),
    (Id: 'HEADER'; Cap: 'Alternar T'#237'tulo de Se'#231#227'o (## )'; Det: 'Cabe'#231'alho de t'#243'pico'; Badge: 'Ctrl+Shift+H'),
    (Id: 'INC_VAL'; Cap: 'Incrementar N'#250'mero / Dia'; Det: 'Vers'#237'culo, hora ou semana +1'; Badge: 'Ctrl+Alt+Cima'),
    (Id: 'DEC_VAL'; Cap: 'Decrementar N'#250'mero / Dia'; Det: 'Vers'#237'culo, hora ou semana -1'; Badge: 'Ctrl+Alt+Baixo'),
    (Id: 'GUIDE'; Cap: 'Guia Completo de Atalhos VS Code'; Det: 'Visualizar refer'#234'ncia completa'; Badge: 'Ajuda')
  );
var
  I, Cnt, Sc: Integer;
  QNorm: string;
  Cands: TVSCodeSuggestArray;
  IsExact: Boolean;
  AX, AY, AH: Integer;
begin
  SetLength(Cands, 0);
  QNorm := NormalizarSemAcentoUpper(Trim(FPaletteFiltro));
  for I := 0 to High(Cmds) do
  begin
    if QNorm <> '' then
    begin
      Sc := PontuarSimilaridadeGramatical(FPaletteFiltro, Cmds[I].Cap, IsExact);
      if (Sc <= 0) and (Pos(QNorm, NormalizarSemAcentoUpper(Cmds[I].Det)) = 0) then
        Continue;
    end;
    Cnt := Length(Cands);
    SetLength(Cands, Cnt + 1);
    Cands[Cnt].Caption := Cmds[I].Cap;
    Cands[Cnt].InsertText := '';
    Cands[Cnt].Detail := Cmds[I].Det;
    Cands[Cnt].CategoryBadge := Cmds[I].Badge;
    Cands[Cnt].CommandId := Cmds[I].Id;
    Cands[Cnt].Kind := vskCommand;
    Cands[Cnt].Score := 1000 - I;
    Cands[Cnt].Frequency := 1;
  end;

  if Length(Cands) = 0 then
  begin
    SetLength(Cands, 1);
    Cands[0].Caption := 'Nenhum comando encontrado';
    Cands[0].Detail := 'Pressione Backspace';
    Cands[0].CategoryBadge := 'Esc';
    Cands[0].CommandId := '';
    Cands[0].Kind := vskCommand;
  end;

  GarantirSuggestPopup;
  if CalcularCoordsTelaCursor(SelStart, AX, AY, AH) then
    FSuggestPopup.ShowPopupAt(AX, AY, AH, FPaletteFiltro, Cands, vpmCommandPalette, FPopupStyle);
end;

procedure TWebIBMemo.AbrirSuggestManual;
begin
  AtualizarSugestoesAutocomplete(True);
end;

procedure TWebIBMemo.ExibirPaletaComandosVSCode;
begin
  FPaletteFiltro := '';
  if CanFocus then SetFocus;
  AtualizarListaCommandPalette;
end;

procedure TWebIBMemo.ExecutarComandoPaleta(const ACommandId: string);
begin
  if ACommandId = 'AUTOCOMPLETE' then AbrirSuggestManual
  else if ACommandId = 'POPUP_STYLE' then AlternarEstiloPopupVSCode
  else if ACommandId = 'FIND' then LocalizarTexto(True, 1)
  else if ACommandId = 'REPLACE' then LocalizarESubstituir
  else if ACommandId = 'GOTO_LINE' then IrParaLinha
  else if ACommandId = 'MULTICURSOR' then ExecutarCtrlD
  else if ACommandId = 'MULTICURSOR_ALL' then ExecutarSelecionarTodasOcorrencias
  else if ACommandId = 'SMART_EXPAND' then ExpandirSelecaoInteligente
  else if ACommandId = 'SMART_SHRINK' then ContrairSelecaoInteligente
  else if ACommandId = 'SORT_ASC' then OrdenarLinhas(False)
  else if ACommandId = 'SORT_DESC' then OrdenarLinhas(True)
  else if ACommandId = 'TRIM_LINES' then LimparEspacosFinais
  else if ACommandId = 'DEDUP_LINES' then RemoverLinhasDuplicadas
  else if ACommandId = 'JOIN_LINES' then JuntarLinhas
  else if ACommandId = 'DUPLICATE_DOWN' then DuplicarLinhaAtual(1)
  else if ACommandId = 'BOLD' then AlternarNegritoMarkdown
  else if ACommandId = 'ITALIC' then AlternarItalicoMarkdown
  else if ACommandId = 'QUOTE' then AlternarPrefixoLinha('> ')
  else if ACommandId = 'HEADER' then AlternarPrefixoLinha('## ')
  else if ACommandId = 'INC_VAL' then IncrementarOuDecrementarEmCursor(1)
  else if ACommandId = 'DEC_VAL' then IncrementarOuDecrementarEmCursor(-1)
  else if ACommandId = 'GUIDE' then ExibirGuiaAtalhosVSCode;
end;

procedure TWebIBMemo.AoAceitarItemSuggestPopup(Sender: TObject; const AItem: TVSCodeSuggestItem);
var
  StartPos0, PrefLen: Integer;
  PrefixoAtual, TextoFinal, ConteudoSnippet: string;
  Expandir: Boolean;
begin
  if AItem.Kind = vskCommand then
  begin
    FecharSuggestPopup;
    if AItem.CommandId <> '' then
      ExecutarComandoPaleta(AItem.CommandId);
    Exit;
  end;

  ExtrairPrefixoWordEsquerda(StartPos0, PrefLen, PrefixoAtual);
  Expandir := False;
  ConteudoSnippet := '';
  if (AItem.Kind = vskSnippet) and Assigned(FOnExpandirPrefixo) then
    FOnExpandirPrefixo(Self, AItem.InsertText, ConteudoSnippet, Expandir);

  if Expandir and (ConteudoSnippet <> '') then
    TextoFinal := AdjustLineBreaks(ConteudoSnippet)
  else
    TextoFinal := AplicarCaixaPreservada(PrefixoAtual, AItem.InsertText);

  FecharSuggestPopup;
  BeginUndoBatch;
  try
    GarantirEdicaoDataset;
    SelStart := StartPos0;
    SelLength := PrefLen;
    SelText := TextoFinal;
    SelStart := StartPos0 + Length(TextoFinal);
    SelLength := 0;
  finally
    EndUndoBatch;
  end;
  NotificarTelemetriaCursor;
  Invalidate;
end;

procedure TWebIBMemo.LocalizarESubstituir;
var
  TermoBusca, TermoSubst, S, SUpper, AlvoUpper, NovoTexto: string;
  Resp: TModalResult;
  PosEncontrada, P: Integer;
begin
  TermoBusca := FTextoUltimaBusca;
  if SelLength > 0 then
    TermoBusca := SelText;

  if not ExecutarPromptWebInput('Localizar e Substituir (VS Code - Ctrl+H)',
    'Localizar texto:', 'Digite a palavra ou trecho a substituir...',
    'Avan'#231'ar', 'Ctrl+H', TermoBusca) then
    Exit;
  if TermoBusca = '' then Exit;
  FTextoUltimaBusca := TermoBusca;

  TermoSubst := FTextoUltimaSubstituicao;
  if not ExecutarPromptWebInput('Substituir Por (VS Code - Ctrl+H)',
    'Substituir "' + TermoBusca + '" por:', 'Digite o novo texto (ou vazio para remover)...',
    'Aplicar', 'Ctrl+H', TermoSubst) then
    Exit;
  FTextoUltimaSubstituicao := TermoSubst;

  S := Text;
  SUpper := AnsiUpperCase(S);
  AlvoUpper := AnsiUpperCase(TermoBusca);
  if Pos(AlvoUpper, SUpper) = 0 then
  begin
    ShowMessage('Nenhuma ocorr'#234'ncia encontrada para "' + TermoBusca + '".');
    Exit;
  end;

  Resp := ExecutarEscolhaWebInput('Substituir Ocorr'#234'ncias',
    'Substituir "' + TermoBusca + '" por "' + TermoSubst + '"?',
    'Substituir Todas', 'Apenas Pr'#243'xima', 'Cancelar');

  if Resp = mrYes then
  begin
    LimparMultiCursor;
    BeginUndoBatch;
    try
      GarantirEdicaoDataset;
      NovoTexto := '';
      P := 1;
      while P <= Length(S) do
      begin
        PosEncontrada := Pos(AlvoUpper, Copy(SUpper, P, MaxInt));
        if PosEncontrada > 0 then
        begin
          NovoTexto := NovoTexto + Copy(S, P, PosEncontrada - 1) + TermoSubst;
          P := P + PosEncontrada - 1 + Length(TermoBusca);
        end
        else
        begin
          NovoTexto := NovoTexto + Copy(S, P, MaxInt);
          Break;
        end;
      end;
      SelStart := 0;
      SelLength := Length(S);
      SelText := NovoTexto;
      SelStart := 0;
      SelLength := 0;
    finally
      EndUndoBatch;
    end;
    NotificarTelemetriaCursor;
  end
  else if Resp = mrNo then
  begin
    LocalizarTexto(False, 1);
    if (SelLength > 0) and (AnsiUpperCase(SelText) = AlvoUpper) then
    begin
      BeginUndoBatch;
      try
        GarantirEdicaoDataset;
        P := SelStart;
        SelText := TermoSubst;
        SelStart := P + Length(TermoSubst);
        SelLength := 0;
      finally
        EndUndoBatch;
      end;
      NotificarTelemetriaCursor;
    end;
  end;
end;

procedure TWebIBMemo.AlternarPrefixoLinha(const APrefixo: string);
var
  LinhaIdx, LineStartChar, ColOffset, PLen: Integer;
  S, Trimmed: string;
begin
  LimparMultiCursor;
  BeginUndoBatch;
  try
  GarantirEdicaoDataset;
  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count) then Exit;

  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  ColOffset := SelStart - LineStartChar;
  S := Lines[LinhaIdx];
  Trimmed := TrimLeft(S);
  PLen := Length(APrefixo);

  if Copy(Trimmed, 1, PLen) = APrefixo then
  begin
    Delete(S, Pos(APrefixo, S), PLen);
    Dec(ColOffset, PLen);
    if ColOffset < 0 then ColOffset := 0;
  end
  else
  begin
    S := APrefixo + S;
    Inc(ColOffset, PLen);
  end;

  Lines[LinhaIdx] := S;
  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  SelStart := LineStartChar + ColOffset;
  SelLength := 0;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.AlternarItalicoMarkdown;
var
  S, T: string;
  PosIni: Integer;
begin
  BeginUndoBatch;
  try
  GarantirEdicaoDataset;
  if SelLength > 0 then
  begin
    PosIni := SelStart;
    S := SelText;
    if (Length(S) >= 2) and (S[1] = '*') and (S[Length(S)] = '*') and
       not ((Length(S) >= 4) and (Copy(S, 1, 2) = '**')) then
      T := Copy(S, 2, Length(S) - 2)
    else
      T := '*' + S + '*';
    SelText := T;
    SelStart := PosIni;
    SelLength := Length(T);
  end
  else
  begin
    PosIni := SelStart;
    SelText := '**';
    SelStart := PosIni + 1;
    SelLength := 0;
  end;
  finally
    EndUndoBatch;
  end;
end;

function TWebIBMemo.TentarAutoFecharOuPularPar(Key: Char): Boolean;
var
  S: string;
  Pos0: Integer;
  NextCh, CloseCh: Char;
begin
  Result := False;
  if MultiCursorAtivo or (SelLength > 0) then Exit;

  if (Key in ['(', '[', '{', ')']) and (Key in ['(', '[', '{']) and (not FAutoClosingBrackets) then Exit;
  if (Key in [')', ']', '}']) and (not FAutoClosingBrackets) then Exit;
  if (Key in ['"', #39]) and (not FAutoClosingQuotes) then Exit;

  Pos0 := SelStart;
  S := Text;
  if (Pos0 >= 0) and (Pos0 < Length(S)) then
    NextCh := S[Pos0 + 1]
  else
    NextCh := #0;

  { Overtype: pula fechamento ja existente a direita }
  if (Key in [')', ']', '}', '"', #39]) and (NextCh = Key) then
  begin
    SelStart := Pos0 + 1;
    SelLength := 0;
    Result := True;
    Exit;
  end;

  { Auto-fechamento apenas quando o proximo char for fim/espaco/delimitador }
  if not (Key in ['(', '[', '{', '"', #39]) then Exit;
  if (NextCh <> #0) and not (NextCh in [' ', #9, #13, #10, ')', ']', '}', ',', '.', ';', ':']) then
    Exit;

  case Key of
    '(': CloseCh := ')';
    '[': CloseCh := ']';
    '{': CloseCh := '}';
    '"': CloseCh := '"';
    #39: CloseCh := #39;
  else
    Exit;
  end;

  BeginUndoBatch;
  try
    GarantirEdicaoDataset;
    SelText := Key + CloseCh;
    SelStart := Pos0 + 1;
    SelLength := 0;
    Result := True;
  finally
    EndUndoBatch;
  end;
end;

function TWebIBMemo.TentarApagarParVazioBackspace: Boolean;
var
  S: string;
  Pos0: Integer;
  PrevCh, NextCh: Char;
begin
  Result := False;
  if MultiCursorAtivo or (SelLength > 0) then Exit;
  Pos0 := SelStart;
  S := Text;
  if (Pos0 <= 0) or (Pos0 >= Length(S)) then Exit;

  PrevCh := S[Pos0];
  NextCh := S[Pos0 + 1];
  if ((PrevCh = '(') and (NextCh = ')')) or
     ((PrevCh = '[') and (NextCh = ']')) or
     ((PrevCh = '{') and (NextCh = '}')) or
     ((PrevCh = '"') and (NextCh = '"')) or
     ((PrevCh = #39) and (NextCh = #39)) then
  begin
    BeginUndoBatch;
    try
      GarantirEdicaoDataset;
      SelStart := Pos0 - 1;
      SelLength := 2;
      SelText := '';
      Result := True;
    finally
      EndUndoBatch;
    end;
  end;
end;

function TWebIBMemo.TentarContinuarIndentacaoOuListaEnter: Boolean;
var
  LinhaIdx, LineStartChar, I, NumVal, NumEnd: Integer;
  LineTxt, Indent, AfterIndent, Marker, NextPrefix: string;
begin
  Result := False;
  if MultiCursorAtivo or (SelLength > 0) then Exit;

  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count) then Exit;

  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  LineTxt := Lines[LinhaIdx];
  { Apenas aplica continuacao automatica se cursor estiver no fim da linha }
  if SelStart < LineStartChar + Length(LineTxt) then Exit;

  I := 1;
  while (I <= Length(LineTxt)) and (LineTxt[I] in [' ', #9]) do
    Inc(I);
  Indent := Copy(LineTxt, 1, I - 1);
  AfterIndent := Copy(LineTxt, I, MaxInt);

  NextPrefix := '';
  Marker := '';
  if (Copy(AfterIndent, 1, 2) = '- ') or
     (Copy(AfterIndent, 1, 2) = '* ') or
     (Copy(AfterIndent, 1, 2) = '+ ') or
     (Copy(AfterIndent, 1, 2) = '> ') then
  begin
    Marker := Copy(AfterIndent, 1, 2);
    NextPrefix := Marker;
  end
  else if (Length(AfterIndent) >= 3) and (AfterIndent[1] in ['0'..'9']) then
  begin
    NumEnd := 1;
    while (NumEnd <= Length(AfterIndent)) and (AfterIndent[NumEnd] in ['0'..'9']) do
      Inc(NumEnd);
    if (NumEnd <= Length(AfterIndent) - 1) and (AfterIndent[NumEnd] = '.') and (AfterIndent[NumEnd + 1] = ' ') then
    begin
      NumVal := StrToIntDef(Copy(AfterIndent, 1, NumEnd - 1), 0);
      Marker := Copy(AfterIndent, 1, NumEnd + 1);
      NextPrefix := IntToStr(NumVal + 1) + '. ';
    end;
  end;

  if Marker <> '' then
  begin
    BeginUndoBatch;
    try
      GarantirEdicaoDataset;
      if Trim(Copy(AfterIndent, Length(Marker) + 1, MaxInt)) = '' then
      begin
        { Item de lista vazio: Enter limpa o marcador para sair da lista }
        SelStart := LineStartChar;
        SelLength := Length(LineTxt);
        SelText := '';
        Result := True;
        Exit;
      end;
      SelText := #13#10 + Indent + NextPrefix;
      Result := True;
      Exit;
    finally
      EndUndoBatch;
    end;
  end;

  if Indent <> '' then
  begin
    BeginUndoBatch;
    try
      GarantirEdicaoDataset;
      SelText := #13#10 + Indent;
      Result := True;
    finally
      EndUndoBatch;
    end;
  end;
end;

procedure TWebIBMemo.ExpandirSelecaoInteligente;
var
  S: string;
  CurS, CurL, N, WIni, WFim, ParIni, ParFim, LIdx, LStart, LEnd, HLen: Integer;
  NewS, NewL: Integer;
  OpenCh, CloseCh: Char;
begin
  S := Text;
  N := Length(S);
  if N = 0 then Exit;

  CurS := SelStart;
  CurL := SelLength;
  NewS := -1;
  NewL := -1;

  if CurL = 0 then
  begin
    ExtrairPalavraNoCursor(WIni, WFim, S); // S nao sera mais usado aqui
    if WFim > 0 then
    begin
      NewS := WIni;
      NewL := WFim;
    end;
    S := Text;
  end;

  if NewS < 0 then
  begin
    // Tenta expandir para delimitador envolvente (, [, {, ", '
    ParIni := CurS;
    while ParIni >= 1 do
    begin
      if S[ParIni] in ['(', '[', '{'] then
      begin
        OpenCh := S[ParIni];
        case OpenCh of
          '(': CloseCh := ')';
          '[': CloseCh := ']';
          '{': CloseCh := '}';
        else
          CloseCh := ')';
        end;
        ParFim := CurS + CurL + 1;
        while (ParFim <= N) and (S[ParFim] <> CloseCh) do
          Inc(ParFim);
        if (ParFim <= N) and (S[ParFim] = CloseCh) then
        begin
          if (CurS > ParIni) or (CurS + CurL < ParFim - 1) then
          begin
            NewS := ParIni;
            NewL := (ParFim - 1) - ParIni;
          end
          else if (CurS > ParIni - 1) or (CurS + CurL < ParFim) then
          begin
            NewS := ParIni - 1;
            NewL := ParFim - ParIni + 1;
          end;
          Break;
        end;
      end;
      Dec(ParIni);
    end;
  end;

  if (NewS < 0) or ((NewS = CurS) and (NewL = CurL)) then
  begin
    { Expande para a linha atual }
    LIdx := SendMessage(Handle, EM_LINEFROMCHAR, CurS, 0);
    if (LIdx >= 0) and (LIdx < Lines.Count) then
    begin
      LStart := SendMessage(Handle, EM_LINEINDEX, LIdx, 0);
      LEnd := LStart + Length(Lines[LIdx]);
      if (CurS > LStart) or (CurS + CurL < LEnd) then
      begin
        NewS := LStart;
        NewL := LEnd - LStart;
      end;
    end;
  end;

  if (NewS < 0) or ((NewS = CurS) and (NewL = CurL)) then
  begin
    { Expande para o paragrafo delimitado por linhas vazias }
    LIdx := SendMessage(Handle, EM_LINEFROMCHAR, CurS, 0);
    WIni := LIdx;
    while (WIni > 0) and (Trim(Lines[WIni - 1]) <> '') do
      Dec(WIni);
    WFim := LIdx;
    while (WFim < Lines.Count - 1) and (Trim(Lines[WFim + 1]) <> '') do
      Inc(WFim);
    LStart := SendMessage(Handle, EM_LINEINDEX, WIni, 0);
    LEnd := SendMessage(Handle, EM_LINEINDEX, WFim, 0) + Length(Lines[WFim]);
    if (CurS > LStart) or (CurS + CurL < LEnd) then
    begin
      NewS := LStart;
      NewL := LEnd - LStart;
    end;
  end;

  if (NewS < 0) or ((NewS = CurS) and (NewL = CurL)) then
  begin
    NewS := 0;
    NewL := N;
  end;

  if (NewS <> CurS) or (NewL <> CurL) then
  begin
    HLen := Length(FSelHistoryStart);
    SetLength(FSelHistoryStart, HLen + 1);
    SetLength(FSelHistoryLen, HLen + 1);
    FSelHistoryStart[HLen] := CurS;
    FSelHistoryLen[HLen] := CurL;
    FAtualizandoSmartSel := True;
    try
      SelStart := NewS;
      SelLength := NewL;
    finally
      FAtualizandoSmartSel := False;
    end;
    NotificarTelemetriaCursor;
  end;
end;

procedure TWebIBMemo.ContrairSelecaoInteligente;
var
  HLen: Integer;
begin
  HLen := Length(FSelHistoryStart);
  if HLen <= 0 then Exit;
  FAtualizandoSmartSel := True;
  try
    SelStart := FSelHistoryStart[HLen - 1];
    SelLength := FSelHistoryLen[HLen - 1];
  finally
    FAtualizandoSmartSel := False;
  end;
  SetLength(FSelHistoryStart, HLen - 1);
  SetLength(FSelHistoryLen, HLen - 1);
  NotificarTelemetriaCursor;
end;

procedure TWebIBMemo.OrdenarLinhas(ADescendente: Boolean);
var
  LIni, LFim, I, J, CharStart, CharEnd: Integer;
  SL: TStringList;
  Tmp: string;
begin
  LimparMultiCursor;
  if Lines.Count <= 1 then Exit;
  BeginUndoBatch;
  try
  GarantirEdicaoDataset;

  if SelLength > 0 then
  begin
    LIni := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
    LFim := SendMessage(Handle, EM_LINEFROMCHAR, SelStart + SelLength, 0);
    if LFim <= LIni then
    begin
      LIni := 0;
      LFim := Lines.Count - 1;
    end;
  end
  else
  begin
    LIni := 0;
    LFim := Lines.Count - 1;
  end;

  SL := TStringList.Create;
  try
    for I := LIni to LFim do
      SL.Add(Lines[I]);

    for I := 0 to SL.Count - 2 do
      for J := I + 1 to SL.Count - 1 do
      begin
        if (not ADescendente and (NormalizarSemAcentoUpper(SL[J]) < NormalizarSemAcentoUpper(SL[I]))) or
           (ADescendente and (NormalizarSemAcentoUpper(SL[J]) > NormalizarSemAcentoUpper(SL[I]))) then
        begin
          Tmp := SL[I];
          SL[I] := SL[J];
          SL[J] := Tmp;
        end;
      end;

    CharStart := SendMessage(Handle, EM_LINEINDEX, LIni, 0);
    CharEnd := SendMessage(Handle, EM_LINEINDEX, LFim, 0) + Length(Lines[LFim]);
    SelStart := CharStart;
    SelLength := CharEnd - CharStart;
    Tmp := SL.Text;
    if (Length(Tmp) >= 2) and (Copy(Tmp, Length(Tmp) - 1, 2) = #13#10) then
      Delete(Tmp, Length(Tmp) - 1, 2);
    SelText := Tmp;
    SelStart := CharStart;
    SelLength := Length(Tmp);
  finally
    SL.Free;
  end;
  NotificarTelemetriaCursor;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.LimparEspacosFinais;
var
  I, OldPos: Integer;
  Alterou: Boolean;
begin
  LimparMultiCursor;
  if Lines.Count = 0 then Exit;
  Alterou := False;
  OldPos := SelStart;
  BeginUndoBatch;
  try
  GarantirEdicaoDataset;
  SendMessage(Handle, WM_SETREDRAW, 0, 0);
  try
    for I := 0 to Lines.Count - 1 do
      if Lines[I] <> TrimRight(Lines[I]) then
      begin
        Lines[I] := TrimRight(Lines[I]);
        Alterou := True;
      end;
  finally
    SendMessage(Handle, WM_SETREDRAW, 1, 0);
    if Alterou then Invalidate;
  end;
  if OldPos > Length(Text) then OldPos := Length(Text);
  SelStart := OldPos;
  SelLength := 0;
  NotificarTelemetriaCursor;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.RemoverLinhasDuplicadas;
var
  I: Integer;
  SLSeen, SLOut: TStringList;
  KeyNorm, OutTxt: string;
begin
  LimparMultiCursor;
  if Lines.Count <= 1 then Exit;
  BeginUndoBatch;
  try
  GarantirEdicaoDataset;
  SLSeen := TStringList.Create;
  SLOut := TStringList.Create;
  try
    SLSeen.Sorted := True;
    SLSeen.Duplicates := dupIgnore;
    for I := 0 to Lines.Count - 1 do
    begin
      if Trim(Lines[I]) = '' then
      begin
        if (SLOut.Count = 0) or (Trim(SLOut[SLOut.Count - 1]) <> '') then
          SLOut.Add('');
        Continue;
      end;
      KeyNorm := AnsiUpperCase(Trim(Lines[I]));
      if SLSeen.IndexOf(KeyNorm) < 0 then
      begin
        SLSeen.Add(KeyNorm);
        SLOut.Add(Lines[I]);
      end;
    end;
    OutTxt := SLOut.Text;
    if (Length(OutTxt) >= 2) and (Copy(OutTxt, Length(OutTxt) - 1, 2) = #13#10) then
      Delete(OutTxt, Length(OutTxt) - 1, 2);
    SelStart := 0;
    SelLength := Length(Text);
    SelText := OutTxt;
    SelStart := 0;
    SelLength := 0;
  finally
    SLSeen.Free;
    SLOut.Free;
  end;
  NotificarTelemetriaCursor;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.TransporCaracteres;
var
  S: string;
  Pos0: Integer;
  ChA, ChB: Char;
begin
  LimparMultiCursor;
  Pos0 := SelStart;
  S := Text;
  if (Pos0 <= 0) or (Pos0 >= Length(S)) then Exit;
  if (S[Pos0] in [#13, #10]) or (S[Pos0 + 1] in [#13, #10]) then Exit;
  BeginUndoBatch;
  try
    GarantirEdicaoDataset;
    ChA := S[Pos0];
    ChB := S[Pos0 + 1];
    SelStart := Pos0 - 1;
    SelLength := 2;
    SelText := ChB + ChA;
    SelStart := Pos0 + 1;
    SelLength := 0;
  finally
    EndUndoBatch;
  end;
end;

procedure TWebIBMemo.IncrementarOuDecrementarEmCursor(ADelta: Integer);
const
  Dias: array[0..6] of string = (
    'Domingo', 'Segunda', 'Ter'#231'a', 'Quarta', 'Quinta', 'Sexta', 'S'#225'bado'
  );
var
  StartPos0, Len, Val, I, ZeroPad, NewIdx: Integer;
  Pal, NewPal, NormP: string;
begin
  LimparMultiCursor;
  ExtrairPalavraNoCursor(StartPos0, Len, Pal);
  if Len = 0 then Exit;

  { 1. Numero inteiro }
  if TryStrToInt(Pal, Val) then
  begin
    BeginUndoBatch;
    try
      GarantirEdicaoDataset;
      Val := Val + ADelta;
      ZeroPad := 0;
      if (Length(Pal) > 1) and (Pal[1] = '0') and (Val >= 0) then
        ZeroPad := Length(Pal);
      if ZeroPad > 0 then
        NewPal := Format('%.*d', [ZeroPad, Val])
      else
        NewPal := IntToStr(Val);
      SelStart := StartPos0;
      SelLength := Len;
      SelText := NewPal;
      SelStart := StartPos0;
      SelLength := Length(NewPal);
    finally
      EndUndoBatch;
    end;
    Exit;
  end;

  { 2. Dia da semana }
  NormP := NormalizarSemAcentoUpper(Pal);
  for I := 0 to 6 do
  begin
    if NormP = NormalizarSemAcentoUpper(Dias[I]) then
    begin
      BeginUndoBatch;
      try
        GarantirEdicaoDataset;
        NewIdx := (I + ADelta + 7) mod 7;
        NewPal := AplicarCaixaPreservada(Pal, Dias[NewIdx]);
        SelStart := StartPos0;
        SelLength := Len;
        SelText := NewPal;
        SelStart := StartPos0;
        SelLength := Length(NewPal);
      finally
        EndUndoBatch;
      end;
      Exit;
    end;
  end;
end;

procedure TWebIBMemo.DesenharOverlayGhostText;
var
  DC: HDC;
  MemC: TCanvas;
  PtCli: TPoint;
  LRes: LRESULT;
  S: string;
  LineH, PtX, PtY, ChW: Integer;
begin
  if (FGhostSuffix = '') or (SelLength > 0) or MultiCursorAtivo or
     not HandleAllocated or not IsWindowVisible(Handle) then
    Exit;

  S := Text;
  { Mostra Ghost Text apenas quando cursor esta no fim ou antes de espaco/quebra }
  if (SelStart < Length(S)) and not (S[SelStart + 1] in [' ', #9, #13, #10]) then
    Exit;

  DC := GetDC(Handle);
  if DC = 0 then Exit;
  MemC := TCanvas.Create;
  try
    MemC.Handle := DC;
    MemC.Font.Assign(Font);
    if EhCorEscuraInput(Color) then
      MemC.Font.Color := RGB(121, 138, 196)
    else
      MemC.Font.Color := RGB(148, 163, 184);
    MemC.Font.Style := [fsItalic];
    MemC.Brush.Style := bsClear;

    LineH := Abs(Font.Height) + 5;
    if LineH < 16 then LineH := 16;

    if (SelStart >= Length(S)) and (SelStart > 0) then
    begin
      LRes := SendMessage(Handle, EM_POSFROMCHAR, SelStart - 1, 0);
      if LRes = -1 then Exit;
      ChW := MemC.TextWidth(Copy(S, SelStart, 1));
      PtCli := Point(SmallInt(LoWord(LRes)) + ChW, SmallInt(HiWord(LRes)));
    end
    else
    begin
      LRes := SendMessage(Handle, EM_POSFROMCHAR, SelStart, 0);
      if LRes = -1 then Exit;
      PtCli := Point(SmallInt(LoWord(LRes)), SmallInt(HiWord(LRes)));
    end;

    PtX := PtCli.X;
    PtY := PtCli.Y;
    if (PtY < 0) or (PtY + LineH > ClientHeight) then Exit;

    TextOut(MemC.Handle, PtX + 1, PtY, PChar(FGhostSuffix), Length(FGhostSuffix));
  finally
    MemC.Handle := 0;
    MemC.Free;
    ReleaseDC(Handle, DC);
  end;
end;

procedure TWebIBMemo.LocalizarTexto(ANovoPrompt: Boolean; ADirecao: Integer);
var
  S, SUpper, AlvoUpper, Termo: string;
  PosInicio, PosEncontrada, Len: Integer;
begin
  Termo := FTextoUltimaBusca;
  if ANovoPrompt then
  begin
    if SelLength > 0 then
      Termo := SelText;
    if not ExecutarPromptWebInput('Localizar nos Destaques (VS Code)',
      'Texto a pesquisar:', 'Digite o termo para localizar...',
      'Localizar', 'Ctrl+F', Termo) then
      Exit;
    if Trim(Termo) = '' then Exit;
    FTextoUltimaBusca := Termo;
  end;

  if FTextoUltimaBusca = '' then Exit;

  S := Text;
  SUpper := AnsiUpperCase(S);
  AlvoUpper := AnsiUpperCase(FTextoUltimaBusca);
  Len := Length(AlvoUpper);

  if ADirecao >= 0 then
  begin
    PosInicio := SelStart + SelLength + 1;
    if PosInicio > Length(S) then
      PosInicio := 1;

    PosEncontrada := Pos(AlvoUpper, Copy(SUpper, PosInicio, Length(SUpper)));
    if PosEncontrada > 0 then
      PosEncontrada := PosInicio + PosEncontrada - 1
    else
      PosEncontrada := Pos(AlvoUpper, Copy(SUpper, 1, PosInicio - 1));
  end
  else
  begin
    PosEncontrada := 0;
    PosInicio := SelStart;
    while PosInicio >= 1 do
    begin
      if Copy(SUpper, PosInicio, Len) = AlvoUpper then
      begin
        PosEncontrada := PosInicio;
        Break;
      end;
      Dec(PosInicio);
    end;
    if PosEncontrada = 0 then
    begin
      PosInicio := Length(SUpper) - Len + 1;
      while PosInicio > SelStart do
      begin
        if Copy(SUpper, PosInicio, Len) = AlvoUpper then
        begin
          PosEncontrada := PosInicio;
          Break;
        end;
        Dec(PosInicio);
      end;
    end;
  end;

  if PosEncontrada > 0 then
  begin
    SelStart := PosEncontrada - 1;
    SelLength := Len;
    Perform(EM_SCROLLCARET, 0, 0);
  end;
end;

procedure TWebIBMemo.IrParaLinha;
var
  NumLinhaStr: string;
  NumLinha, LineStartChar: Integer;
begin
  NumLinhaStr := IntToStr(SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0) + 1);
  if not ExecutarPromptWebInput('Ir para Linha (VS Code - Ctrl+G)',
    'N'#250'mero da linha (1 a ' + IntToStr(Lines.Count) + '):',
    'Ex: 1, 42, 120...', 'Ir para Linha', 'Ctrl+G', NumLinhaStr) then
    Exit;

  NumLinha := StrToIntDef(Trim(NumLinhaStr), 0) - 1;
  if (NumLinha >= 0) and (NumLinha < Lines.Count) then
  begin
    LineStartChar := SendMessage(Handle, EM_LINEINDEX, NumLinha, 0);
    SelStart := LineStartChar;
    SelLength := 0;
    Perform(EM_SCROLLCARET, 0, 0);
  end;
end;

procedure TWebIBMemo.PularParaDelimitadorCorrespondente;
var
  S: string;
  PosCur, I, Depth, Tam: Integer;
  Ch, Par: Char;
  Frente: Boolean;
begin
  S := Text;
  Tam := Length(S);
  PosCur := SelStart + 1;
  if (PosCur < 1) or (PosCur > Tam) then Exit;

  Ch := S[PosCur];
  Frente := True;
  Par := #0;

  case Ch of
    '(': begin Par := ')'; Frente := True; end;
    ')': begin Par := '('; Frente := False; end;
    '[': begin Par := ']'; Frente := True; end;
    ']': begin Par := '['; Frente := False; end;
    '{': begin Par := '}'; Frente := True; end;
    '}': begin Par := '{'; Frente := False; end;
    '"': begin Par := '"'; Frente := True; end;
    #39: begin Par := #39; Frente := True; end;
    '*': begin Par := '*'; Frente := True; end;
  else
    if (PosCur > 1) and (S[PosCur - 1] in [')', ']', '}', '"', #39, '*']) then
    begin
      Dec(PosCur);
      Ch := S[PosCur];
      case Ch of
        ')': begin Par := '('; Frente := False; end;
        ']': begin Par := '['; Frente := False; end;
        '}': begin Par := '{'; Frente := False; end;
        '"': begin Par := '"'; Frente := False; end;
        #39: begin Par := #39; Frente := False; end;
        '*': begin Par := '*'; Frente := False; end;
      end;
    end
    else
      Exit;
  end;

  if Par = #0 then Exit;

  Depth := 1;
  if Frente then
  begin
    for I := PosCur + 1 to Tam do
    begin
      if (Ch <> Par) and (S[I] = Ch) then
        Inc(Depth)
      else if S[I] = Par then
      begin
        Dec(Depth);
        if Depth = 0 then
        begin
          SelStart := I - 1;
          SelLength := 0;
          Perform(EM_SCROLLCARET, 0, 0);
          Exit;
        end;
      end;
    end;
  end
  else
  begin
    for I := PosCur - 1 downto 1 do
    begin
      if (Ch <> Par) and (S[I] = Ch) then
        Inc(Depth)
      else if S[I] = Par then
      begin
        Dec(Depth);
        if Depth = 0 then
        begin
          SelStart := I - 1;
          SelLength := 0;
          Perform(EM_SCROLLCARET, 0, 0);
          Exit;
        end;
      end;
    end;
  end;
end;

procedure TWebIBMemo.ExibirGuiaAtalhosVSCode;
var
  Msg: string;
begin
  Msg :=
    'ATALHOS E RECURSOS DO VS CODE NO EDITOR DE DESTAQUES' + #13#10 +
    '-----------------------------------------------------------------------------------' + #13#10 +
    '[AUTOCOMPLETAR INTELIGENTE & PALETA DE COMANDOS]' + #13#10 +
    '  - Digita'#231#227'o autom'#225'tica / Ctrl + Espa'#231'o : PopUp de palavras iguais ou com gram'#225'tica semelhante' + #13#10 +
    '  - Setas Cima/Baixo + Enter ou Tab : Aceita palavra selecionada no PopUp' + #13#10 +
    '  - F1 ou Ctrl + Shift + P : Paleta de Comandos VS Code pesquis'#225'vel' + #13#10 +
    '  - Ctrl + Alt + P : Alternar estilo visual do PopUp (Dark Monaco / Light / Emerald / Pill)' + #13#10 +
    '  - [prefixo] + Tab : Expande Snippet de culto cadastrado (ex: ceia + Tab)' + #13#10#13#10 +
    '[EDI'#199#195'O, AUTO-PARES E MULTI-CURSOR]' + #13#10 +
    '  - Auto-Pares + Overtype : (, [, {, ", '' fecham sozinhos e saltam ao redigitar' + #13#10 +
    '  - Auto-Listas + Auto-Indent : Enter continua "- ", "* ", "> " ou "1. ", "2. "' + #13#10 +
    '  - Ctrl + D / Ctrl + U / Ctrl + Shift + L : Multi-Cursor seletivo, desfazer ou todas ocorr'#234'ncias' + #13#10 +
    '  - Shift + Alt + Seta Dir / Esq : Expandir / Contrair Sele'#231#227'o Inteligente (Smart Select)' + #13#10 +
    '  - Ctrl + L : Seleciona a linha inteira atual' + #13#10#13#10 +
    '[MANIPULA'#199#195'O DE LINHAS E FORMATA'#199#195'O]' + #13#10 +
    '  - Alt + Seta Cima / Baixo : Move a linha | Shift + Alt + Seta (Ctrl+Shift+D) : Duplica' + #13#10 +
    '  - Ctrl + Shift + K : Exclui a linha | Ctrl + J : Junta linhas' + #13#10 +
    '  - Ctrl + Enter / Ctrl + Shift + Enter : Nova linha abaixo / acima' + #13#10 +
    '  - F9 / Ctrl + F9 : Ordenar linhas A-Z / Z-A' + #13#10 +
    '  - Ctrl + Shift + T : Remover espa'#231'os no fim das linhas (Trim)' + #13#10 +
    '  - Ctrl + Shift + B : Remover linhas duplicadas' + #13#10 +
    '  - Ctrl + Alt + Seta Cima / Baixo : Incrementar / Decrementar n'#250'mero ou dia da semana' + #13#10 +
    '  - Ctrl + T : Transpor caracteres no cursor' + #13#10 +
    '  - Ctrl + B / Ctrl + I / Ctrl + Shift + Q / Ctrl + Shift + H : Negrito / It'#225'lico / Cita'#231#227'o / T'#237'tulo' + #13#10 +
    '  - Ctrl + Shift + U / Y / Shift + Alt + C : MAI'#218'SCULAS / min'#250'sculas / Capitalizado' + #13#10#13#10 +
    '[BUSCA, SUBSTITUI'#199#195'O E NAVEGA'#199#195'O]' + #13#10 +
    '  - Ctrl + F / F3 / Shift + F3 : Localizar texto (pr'#243'ximo / anterior)' + #13#10 +
    '  - Ctrl + H : Localizar e Substituir (1 ou todas)' + #13#10 +
    '  - Ctrl + G : Ir para linha | Ctrl + Shift + \ : Pular para par correspondente' + #13#10 +
    '  - Ctrl + Backspace / Delete : Apagar palavra '#224' esquerda / direita | Ctrl + S : Salvar';
  ShowMessage(Msg);
end;

procedure TWebIBMemo.CMDialogKey(var Message: TCMDialogKey);
begin
  if (Message.CharCode = VK_ESCAPE) and (PopupSugestoesVisivel or MultiCursorAtivo) then
  begin
    if PopupSugestoesVisivel then
      FecharSuggestPopup
    else
      LimparMultiCursor;
    Message.Result := 1;
    Exit;
  end;
  inherited;
end;

procedure TWebIBMemo.WMGetDlgCode(var Message: TWMGetDlgCode);
begin
  inherited;
  if PopupSugestoesVisivel or MultiCursorAtivo then
    Message.Result := Message.Result or DLGC_WANTALLKEYS;
end;

procedure TWebIBMemo.CNKeyDown(var Message: TWMKeyDown);
var
  Sh: TShiftState;
begin
  Sh := KeyDataToShiftState(Message.KeyData);

  if PopupSugestoesVisivel and
     (Message.CharCode in [VK_UP, VK_DOWN, VK_PRIOR, VK_NEXT, VK_RETURN, VK_TAB, VK_ESCAPE]) then
  begin
    if not ((Message.CharCode in [VK_RETURN, VK_UP, VK_DOWN]) and ((ssCtrl in Sh) or (ssAlt in Sh))) then
    begin
      KeyDown(Message.CharCode, Sh);
      if Message.CharCode = 0 then
      begin
        Message.Result := 1;
        Exit;
      end;
    end;
  end;

  // Permite capturar Tab, F1 e Alt+Z dentro do Memo sem que o Form mude de foco
  if (Message.CharCode = VK_TAB) or (Message.CharCode = VK_F1) or
     ((Message.CharCode = Ord('Z')) and (ssAlt in Sh)) or
     ((Message.CharCode = VK_RETURN) and not (ssCtrl in Sh) and not (ssAlt in Sh)) then
  begin
    KeyDown(Message.CharCode, Sh);
    if Message.CharCode = 0 then
    begin
      Message.Result := 1;
      Exit;
    end;
  end;
  inherited;
end;

procedure TWebIBMemo.CNSysKeyDown(var Message: TWMSysKeyDown);
var
  Sh: TShiftState;
begin
  if Message.CharCode = VK_F4 then
  begin
    inherited;
    Exit;
  end;
  Sh := KeyDataToShiftState(Message.KeyData);
  if (GetKeyState(VK_MENU) < 0) or ((Message.KeyData and $20000000) <> 0) then
    Include(Sh, ssAlt);
  if (ssAlt in Sh) and
     (Message.CharCode in [VK_UP, VK_DOWN, VK_LEFT, VK_RIGHT, Ord('C'), Ord('P'), Ord('Z')]) then
  begin
    KeyDown(Message.CharCode, Sh);
    if Message.CharCode = 0 then
    begin
      Message.Result := 1;
      Exit;
    end;
  end;
  inherited;
end;

procedure TWebIBMemo.KeyDown(var Key: Word; Shift: TShiftState);
var
  SelItem: TVSCodeSuggestItem;
begin
  FSuprimirProximoKeyPress := False;

  { Controle prioritario quando PopUp de Sugestoes ou Paleta de Comandos esta aberto }
  if PopupSugestoesVisivel then
  begin
    if (Key = VK_DOWN) and not (ssAlt in Shift) and not (ssCtrl in Shift) then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      FSuggestPopup.MoveSelection(1);
      Exit;
    end
    else if (Key = VK_UP) and not (ssAlt in Shift) and not (ssCtrl in Shift) then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      FSuggestPopup.MoveSelection(-1);
      Exit;
    end
    else if Key = VK_NEXT then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      FSuggestPopup.MoveSelection(4);
      Exit;
    end
    else if Key = VK_PRIOR then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      FSuggestPopup.MoveSelection(-4);
      Exit;
    end
    else if Key = VK_ESCAPE then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      FecharSuggestPopup;
      Exit;
    end
    else if ((Key = VK_RETURN) and not (ssCtrl in Shift) and not (ssAlt in Shift) and not (ssShift in Shift)) or
            ((Key = VK_TAB) and not (ssCtrl in Shift) and not (ssAlt in Shift) and not (ssShift in Shift)) then
    begin
      if FSuggestPopup.SelectedItem(SelItem) then
      begin
        Key := 0;
        FSuprimirProximoKeyPress := True;
        AoAceitarItemSuggestPopup(FSuggestPopup, SelItem);
        Exit;
      end;
    end
    else if (Key = VK_BACK) and (FSuggestPopup.Mode = vpmCommandPalette) then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      if FPaletteFiltro <> '' then
      begin
        Delete(FPaletteFiltro, Length(FPaletteFiltro), 1);
        AtualizarListaCommandPalette;
      end
      else
        FecharSuggestPopup;
      Exit;
    end;
  end;

  { Ctrl + Espaco: Abre Autocompletar Inteligente manualmente }
  if (Key = VK_SPACE) and (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    AbrirSuggestManual;
    Exit;
  end;

  { F1 ou Ctrl + Shift + P: Paleta de Comandos VS Code }
  if ((Key = VK_F1) and not (ssCtrl in Shift) and not (ssAlt in Shift)) or
     ((Key = Ord('P')) and (ssCtrl in Shift) and (ssShift in Shift) and not (ssAlt in Shift)) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    ExibirPaletaComandosVSCode;
    Exit;
  end;

  { Ctrl + Alt + P: Alterna Estilo Visual do PopUp de Sugestoes }
  if (Key = Ord('P')) and (ssCtrl in Shift) and (ssAlt in Shift) and not (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    AlternarEstiloPopupVSCode;
    Exit;
  end;

  { Ctrl + H: Localizar e Substituir }
  if (Key = Ord('H')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    if Assigned(FOnRequestFindReplace) then
      FOnRequestFindReplace(Self, True)
    else
      LocalizarESubstituir;
    Exit;
  end;

  { Alt + Z: Alternar Word Wrap (VS Code) }
  if (Key = Ord('Z')) and (ssAlt in Shift) and not (ssCtrl in Shift) and not (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    WordWrap := not WordWrap;
    if WordWrap then
      ScrollBars := ssVertical
    else
      ScrollBars := ssBoth;
    if Assigned(FOnToggleWordWrap) then
      FOnToggleWordWrap(Self);
    NotificarViewportChange;
    Invalidate;
    Exit;
  end;

  { Ctrl + + / Ctrl + - : Zoom da fonte no editor }
  if (ssCtrl in Shift) and not (ssAlt in Shift) and
     (Key in [VK_ADD, 187, VK_SUBTRACT, 189]) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    if Key in [VK_ADD, 187] then
      Font.Size := EnsureRange(Font.Size + 1, 8, 36)
    else
      Font.Size := EnsureRange(Font.Size - 1, 8, 36);
    if Assigned(FOnFontSizeZoom) then
      FOnFontSizeZoom(Self);
    NotificarViewportChange;
    Invalidate;
    Exit;
  end;

  { F9 / Ctrl + F9: Ordenar linhas A-Z / Z-A }
  if (Key = VK_F9) and not (ssAlt in Shift) and not (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    OrdenarLinhas(ssCtrl in Shift);
    Exit;
  end;

  { Ctrl + Shift + T: Remover espacos no fim das linhas }
  if (Key = Ord('T')) and (ssCtrl in Shift) and (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    LimparEspacosFinais;
    Exit;
  end;

  { Ctrl + T: Transpor caracteres no cursor }
  if (Key = Ord('T')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    TransporCaracteres;
    Exit;
  end;

  { Ctrl + Shift + B: Remover linhas duplicadas e excesso de linhas vazias }
  if (Key = Ord('B')) and (ssCtrl in Shift) and (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    RemoverLinhasDuplicadas;
    Exit;
  end;

  { Ctrl + Alt + Seta Cima / Baixo: Incrementar / Decrementar numero ou dia sob o cursor }
  if (Key = VK_UP) and (ssCtrl in Shift) and (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    IncrementarOuDecrementarEmCursor(1);
    Exit;
  end;
  if (Key = VK_DOWN) and (ssCtrl in Shift) and (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    IncrementarOuDecrementarEmCursor(-1);
    Exit;
  end;

  { Shift + Alt + Seta Direita / Esquerda: Expandir / Contrair Selecao Inteligente }
  if (Key = VK_RIGHT) and (ssShift in Shift) and (ssAlt in Shift) and not (ssCtrl in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    ExpandirSelecaoInteligente;
    Exit;
  end;
  if (Key = VK_LEFT) and (ssShift in Shift) and (ssAlt in Shift) and not (ssCtrl in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    ContrairSelecaoInteligente;
    Exit;
  end;

  { Ctrl + I: Italico Markdown (*texto*) }
  if (Key = Ord('I')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    AlternarItalicoMarkdown;
    Exit;
  end;

  { Ctrl + Shift + Q: Alternar citacao (> ) }
  if (Key = Ord('Q')) and (ssCtrl in Shift) and (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    AlternarPrefixoLinha('> ');
    Exit;
  end;

  { Ctrl + Shift + H: Alternar titulo de secao (## ) }
  if (Key = Ord('H')) and (ssCtrl in Shift) and (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    AlternarPrefixoLinha('## ');
    Exit;
  end;

  // ESC: sai do Modo Multi-Cursor (Ctrl+D)
  if (Key = VK_ESCAPE) and MultiCursorAtivo then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    LimparMultiCursor;
    Exit;
  end;

  // Ctrl + Backspace: Apaga a palavra inteira a esquerda (evita caractere #127 no Windows)
  if (Key = VK_BACK) and (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    ExcluirPalavraAEsquerda;
    Exit;
  end;

  // Backspace simples dentro de par vazio (), [], {}, "", ''
  if (Key = VK_BACK) and not (ssCtrl in Shift) and not (ssAlt in Shift) and not MultiCursorAtivo then
  begin
    if TentarApagarParVazioBackspace then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      FecharSuggestPopup;
      Exit;
    end;
    FDigitandoSuggest := PopupSugestoesVisivel;
  end;

  // Ctrl + Delete: Apaga a palavra a direita
  if (Key = VK_DELETE) and (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    ExcluirPalavraADireita;
    Exit;
  end;

  // Home inteligente (Smart Home): 1a vez salta para o 1o caractere nao-branco, 2a vez coluna 0
  if (Key = VK_HOME) and not (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    SmartHome(ssShift in Shift);
    Exit;
  end;

  // Ctrl + D: Seleciona a palavra atual e adiciona a proxima ocorrencia igual
  if (Key = Ord('D')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    ExecutarCtrlD;
    Exit;
  end;

  // Ctrl + U: Desfaz o ultimo cursor adicionado (Cursor Undo no Multi-Cursor)
  if (Key = Ord('U')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    if MultiCursorAtivo then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      DesfazerUltimoCursor;
      Exit;
    end;
  end;

  // Ctrl + Shift + L: Seleciona TODAS as ocorrencias da palavra atual no texto
  if (Key = Ord('L')) and (ssCtrl in Shift) and (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    ExecutarSelecionarTodasOcorrencias;
    Exit;
  end;

  // Ctrl + Shift + K: Exclui a linha inteira atual
  if (Key = Ord('K')) and (ssCtrl in Shift) and (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    ExcluirLinhaAtual;
    Exit;
  end;

  // Ctrl + Shift + D ou Shift + Alt + Baixo: Duplica a linha atual para baixo
  if ((Key = Ord('D')) and (ssCtrl in Shift) and (ssShift in Shift)) or
     ((Key = VK_DOWN) and (ssAlt in Shift) and (ssShift in Shift)) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    DuplicarLinhaAtual(1);
    Exit;
  end;

  // Shift + Alt + Cima: Duplica a linha atual para cima
  if (Key = VK_UP) and (ssAlt in Shift) and (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    DuplicarLinhaAtual(-1);
    Exit;
  end;

  // Alt + Seta Cima / Alt + Seta Baixo: Move a linha atual para cima ou para baixo
  if (Key = VK_UP) and (ssAlt in Shift) and not (ssShift in Shift) and not (ssCtrl in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    MoverLinhaAtual(-1);
    Exit;
  end;

  if (Key = VK_DOWN) and (ssAlt in Shift) and not (ssShift in Shift) and not (ssCtrl in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    MoverLinhaAtual(1);
    Exit;
  end;

  // Ctrl + L: Seleciona a linha inteira atual
  if (Key = Ord('L')) and (ssCtrl in Shift) and not (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    SelecionarLinhaAtual;
    Exit;
  end;

  // Ctrl + Enter / Ctrl + Shift + Enter: Insere nova linha abaixo ou acima
  if (Key = VK_RETURN) and (ssCtrl in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    InserirLinhaAcimaOuAbaixo(ssShift in Shift);
    Exit;
  end;

  // Ctrl + + / Ctrl + - : Zoom da fonte no editor
  { Shift + Alt + B ou Ctrl + B sem selecao (quando OnToggleSideBar ligado): Toggle Side Bar }
  if (Key = Ord('B')) and (ssCtrl in Shift) and (ssAlt in Shift) and not (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    if Assigned(FOnToggleSideBar) then
      FOnToggleSideBar(Self);
    Exit;
  end;

  { Enter comum sem PopUp aberto: auto-indentacao e continuacao inteligente de listas }
  if (Key = VK_RETURN) and not (ssCtrl in Shift) and not (ssAlt in Shift) and not (ssShift in Shift) then
  begin
    if FAutoIndent and TentarContinuarIndentacaoOuListaEnter then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      Exit;
    end;
  end;

  // Ctrl + C (sem selecao): Copia a linha inteira atual (+ CRLF) para a area de transferencia
  if (Key = Ord('C')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    if SelLength = 0 then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      CopiarLinhaAtual;
      Exit;
    end;
  end;

  // Ctrl + X (sem selecao): Recorta a linha inteira atual (+ CRLF) e a exclui
  if (Key = Ord('X')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    if SelLength = 0 then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      FecharSuggestPopup;
      CopiarLinhaAtual;
      ExcluirLinhaAtual;
      Exit;
    end;
  end;

  // Ctrl + J: Junta a linha atual com a proxima linha (Join Lines)
  if (Key = Ord('J')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    JuntarLinhas;
    Exit;
  end;

  // Ctrl + B: Se OnToggleSideBar definido e sem selecao, alterna Side Bar (padrao VS Code); com selecao aplica Negrito Markdown
  if (Key = Ord('B')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    if (SelLength = 0) and Assigned(FOnToggleSideBar) then
      FOnToggleSideBar(Self)
    else
      AlternarNegritoMarkdown;
    Exit;
  end;

  // Ctrl + Shift + U: Transforma o texto selecionado (ou palavra atual) em MAIUSCULAS
  if (Key = Ord('U')) and (ssCtrl in Shift) and (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    TransformarCaixaTexto(0);
    Exit;
  end;

  // Ctrl + Shift + Y: Transforma o texto selecionado (ou palavra atual) em minusculas
  if (Key = Ord('Y')) and (ssCtrl in Shift) and (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    TransformarCaixaTexto(1);
    Exit;
  end;

  // Shift + Alt + C: Transforma o texto em Capitalizado / Title Case
  if (Key = Ord('C')) and (ssAlt in Shift) and (ssShift in Shift) and not (ssCtrl in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    TransformarCaixaTexto(2);
    Exit;
  end;

  // Ctrl + / ou Ctrl + ; : Alterna marcador "- " no inicio da linha
  if ((Key in [191, 193, 186]) or (Key = VK_DIVIDE)) and (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    AlternarMarcadorLinha;
    Exit;
  end;

  // Ctrl + F: Localizar texto (Widget Inline quando conectado ou Prompt rapido)
  if (Key = Ord('F')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    if Assigned(FOnRequestFindReplace) then
      FOnRequestFindReplace(Self, False)
    else
      LocalizarTexto(True, 1);
    Exit;
  end;

  // F3 / Shift + F3: Localizar proximo / anterior
  if (Key = VK_F3) and not (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    if ssShift in Shift then
      LocalizarTexto(False, -1)
    else
      LocalizarTexto(False, 1);
    Exit;
  end;

  // Ctrl + G: Ir para linha (Go to Line)
  if (Key = Ord('G')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    IrParaLinha;
    Exit;
  end;

  // Ctrl + Z: Desfazer (Undo multinivel VS Code)
  if (Key = Ord('Z')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    ExecutarUndo;
    Exit;
  end;

  // Ctrl + Y ou Ctrl + Shift + Z: Redo (Refazer multinivel VS Code)
  if ((Key = Ord('Y')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift)) or
     ((Key = Ord('Z')) and (ssCtrl in Shift) and (ssShift in Shift) and not (ssAlt in Shift)) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    ExecutarRedo;
    Exit;
  end;

  // Ctrl + S: Salvar destaque imediatamente sem perder o foco/cursor
  if (Key = Ord('S')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    if Assigned(FOnSaveShortcut) then
      FOnSaveShortcut(Self);
    Exit;
  end;

  // Ctrl + Shift + \: Pula para o delimitador/par correspondente (), [], {}, "", '', **
  if (Key = 220) and (ssCtrl in Shift) and (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    FecharSuggestPopup;
    PularParaDelimitadorCorrespondente;
    Exit;
  end;

  // Tab / Shift + Tab: Expande prefixo de Snippet (ex: ceia + Tab) ou indenta
  if Key = VK_TAB then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    if MultiCursorAtivo then
      LimparMultiCursor;

    if not (ssShift in Shift) then
    begin
      if not TentarExpandirSnippetNoTab then
        IndentarOuDesindentarLinha(False);
    end
    else
      IndentarOuDesindentarLinha(True);
    Exit;
  end;

  // Se o Modo Multi-Cursor estiver ativo, intercepta Backspace, Delete, Ctrl+V e Setas
  if MultiCursorAtivo then
  begin
    if Key = VK_BACK then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      AplicarTextoMultiCursor('', 1);
      Exit;
    end
    else if Key = VK_DELETE then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      AplicarTextoMultiCursor('', 2);
      Exit;
    end
    else if (Key = Ord('V')) and (ssCtrl in Shift) then
    begin
      if Clipboard.HasFormat(CF_TEXT) then
      begin
        Key := 0;
        FSuprimirProximoKeyPress := True;
        AplicarTextoMultiCursor(Clipboard.AsText, 0);
        Exit;
      end;
    end
    else if Key in [VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN, VK_HOME, VK_END, VK_PRIOR, VK_NEXT] then
    begin
      LimparMultiCursor;
    end;
  end
  else if Key in [VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN, VK_HOME, VK_END, VK_PRIOR, VK_NEXT] then
  begin
    FecharSuggestPopup;
  end;

  inherited KeyDown(Key, Shift);
end;

procedure TWebIBMemo.KeyPress(var Key: Char);
begin
  if FSuprimirProximoKeyPress then
  begin
    FSuprimirProximoKeyPress := False;
    Key := #0;
    Exit;
  end;

  if Key = #9 then
  begin
    Key := #0;
    Exit;
  end;

  // Suprime caractere #127 (Ctrl+Backspace no Windows Edit)
  if Key = #127 then
  begin
    Key := #0;
    Exit;
  end;

  { Filtragem ao vivo dentro da Paleta de Comandos sem alterar o texto do destaque }
  if PopupSugestoesVisivel and (FSuggestPopup.Mode = vpmCommandPalette) then
  begin
    if Key = #8 then
    begin
      if FPaletteFiltro <> '' then
      begin
        Delete(FPaletteFiltro, Length(FPaletteFiltro), 1);
        AtualizarListaCommandPalette;
      end;
      Key := #0;
      Exit;
    end
    else if Byte(Key) >= 32 then
    begin
      FPaletteFiltro := FPaletteFiltro + Key;
      AtualizarListaCommandPalette;
      Key := #0;
      Exit;
    end;
  end;

  if MultiCursorAtivo then
  begin
    if Key = #27 then // ESC
    begin
      Key := #0;
      LimparMultiCursor;
      Exit;
    end
    else if Key = #8 then // Backspace ja tratado no KeyDown
    begin
      Key := #0;
      Exit;
    end
    else if Key = #13 then // Enter encerra o modo multi-cursor
    begin
      LimparMultiCursor;
    end
    else if Byte(Key) >= 32 then
    begin
      AplicarTextoMultiCursor(Key, 0);
      Key := #0;
      Exit;
    end;
  end;

  { Protege contra #27 (TIB_CustomMemo.SysDataChange apagaria edicoes) e caracteres Ctrl }
  if Key in [#19, #25, #26, #27] then
  begin
    Key := #0;
    Exit;
  end;

  // Auto-Surround no estilo VS Code: ao selecionar texto e digitar delimitadores,
  // envolve a selecao em vez de substitui-la
  if FAutoSurround and (SelLength > 0) and not MultiCursorAtivo and
     (Key in ['(', '[', '{', '"', #39, '*', '`', '<', '_']) then
  begin
    GarantirEdicaoDataset;
    case Key of
      '(': EnvolverSelecao('(', ')');
      '[': EnvolverSelecao('[', ']');
      '{': EnvolverSelecao('{', '}');
      '"': EnvolverSelecao('"', '"');
      #39: EnvolverSelecao(#39, #39);
      '*': EnvolverSelecao('*', '*');
      '`': EnvolverSelecao('`', '`');
      '<': EnvolverSelecao('<', '>');
      '_': EnvolverSelecao('_', '_');
    end;
    Key := #0;
    Exit;
  end;

  { Auto-Closing Pairs e Overtype sem selecao }
  if (SelLength = 0) and not MultiCursorAtivo and
     (Key in ['(', ')', '[', ']', '{', '}', '"', #39]) then
  begin
    if TentarAutoFecharOuPularPar(Key) then
    begin
      FecharSuggestPopup;
      Key := #0;
      Exit;
    end;
  end;

  { Disparo do PopUp de Autocompletar apos inserir caractere de palavra }
  if not MultiCursorAtivo then
  begin
    if EhCharPalavraSuggest(Key) then
      FDigitandoSuggest := True
    else if (Key = #8) and PopupSugestoesVisivel then
      FDigitandoSuggest := True
    else if (Byte(Key) >= 32) or (Key in [#13, #27]) then
      FecharSuggestPopup;
  end;

  inherited KeyPress(Key);
end;

procedure TWebIBMemo.KeyUp(var Key: Word; Shift: TShiftState);
begin
  inherited KeyUp(Key, Shift);
  if (not FEmUndoRedo) and (FUndoBatchDepth = 0) and HandleAllocated and (Text = FUltimoTextoUndo) then
  begin
    FUltimoSelStartUndo := SelStart;
    FUltimoSelLenUndo := SelLength;
  end;
  AtualizarCaretEstilo;
  NotificarTelemetriaCursor;
end;

procedure TWebIBMemo.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if MultiCursorAtivo then
    LimparMultiCursor;
  FecharSuggestPopup;
  inherited MouseDown(Button, Shift, X, Y);
  if (not FEmUndoRedo) and (FUndoBatchDepth = 0) and HandleAllocated and (Text = FUltimoTextoUndo) then
  begin
    FUltimoSelStartUndo := SelStart;
    FUltimoSelLenUndo := SelLength;
  end;
  AtualizarCaretEstilo;
  NotificarTelemetriaCursor;
end;

procedure TWebIBMemo.DesenharOverlayMultiCursor;
var
  DC: HDC;
  MemCanvas: TCanvas;
  I, StartPos, Len, PtX, PtY, WordW, LineH: Integer;
  LRes: LRESULT;
  S, Trecho: string;
  BoxR: TRect;
begin
  if not MultiCursorAtivo or not HandleAllocated or not IsWindowVisible(Handle) then Exit;

  DC := GetDC(Handle);
  if DC = 0 then Exit;
  MemCanvas := TCanvas.Create;
  try
    MemCanvas.Handle := DC;
    MemCanvas.Font.Assign(Font);
    S := Text;
    LineH := Abs(Font.Height) + 5;
    if LineH < 16 then LineH := 16;

    for I := 0 to High(FOcorrencias) do
    begin
      StartPos := FOcorrencias[I].X;
      Len      := FOcorrencias[I].Y;
      PtX      := 0;
      PtY      := 0;
      if StartPos < 0 then Continue;

      if (StartPos >= Length(S)) and (StartPos > 0) then
      begin
        LRes := SendMessage(Handle, EM_POSFROMCHAR, StartPos - 1, 0);
        if LRes = -1 then Continue;
        PtX := SmallInt(LoWord(LRes)) + MemCanvas.TextWidth(Copy(S, StartPos, 1));
        PtY := SmallInt(HiWord(LRes));
      end
      else
      begin
        LRes := SendMessage(Handle, EM_POSFROMCHAR, StartPos, 0);
        if LRes = -1 then Continue;
        PtX := SmallInt(LoWord(LRes));
        PtY := SmallInt(HiWord(LRes));
      end;

      if (PtY < -LineH) or (PtY > ClientHeight) then Continue;

      Trecho := Copy(S, StartPos + 1, Len);
      WordW := MemCanvas.TextWidth(Trecho);

      if Len > 0 then
      begin
        BoxR := Rect(PtX - 1, PtY, PtX + WordW + 2, PtY + LineH);

        // Moldura destacando cada ocorrencia selecionada (Cyan/Pink no tema escuro, Royal Blue no claro)
        MemCanvas.Brush.Style := bsClear;
        MemCanvas.Pen.Style := psSolid;
        MemCanvas.Pen.Width := 2;
        if EhCorEscuraInput(Color) then
          MemCanvas.Pen.Color := RGB(139, 233, 253)  { #8BE9FD Dracula Cyan }
        else
          MemCanvas.Pen.Color := RGB(37, 99, 235);
        MemCanvas.Rectangle(BoxR.Left, BoxR.Top, BoxR.Right, BoxR.Bottom);

        // Cursor vertical pulsante na ponta direita de cada ocorrencia
        MemCanvas.Pen.Width := 2;
        if EhCorEscuraInput(Color) then
          MemCanvas.Pen.Color := RGB(255, 121, 198)  { #FF79C6 Dracula Pink }
        else
          MemCanvas.Pen.Color := RGB(29, 78, 216);
        MemCanvas.MoveTo(BoxR.Right, BoxR.Top - 1);
        MemCanvas.LineTo(BoxR.Right, BoxR.Bottom + 1);
      end
      else
      begin
        // Multi-Cursores com largura zero (ex: apos apagar a palavra com Backspace)
        MemCanvas.Pen.Style := psSolid;
        MemCanvas.Pen.Width := 2;
        if EhCorEscuraInput(Color) then
          MemCanvas.Pen.Color := RGB(255, 121, 198)  { #FF79C6 Dracula Pink }
        else
          MemCanvas.Pen.Color := RGB(37, 99, 235);
        MemCanvas.MoveTo(PtX, PtY);
        MemCanvas.LineTo(PtX, PtY + LineH);
        MemCanvas.MoveTo(PtX - 2, PtY);
        MemCanvas.LineTo(PtX + 3, PtY);
        MemCanvas.MoveTo(PtX - 2, PtY + LineH);
        MemCanvas.LineTo(PtX + 3, PtY + LineH);
      end;
    end;
  finally
    MemCanvas.Handle := 0;
    MemCanvas.Free;
    ReleaseDC(Handle, DC);
  end;
end;

type
  TMemoAlphaBlend = function(hdcDest: HDC; xoriginDest, yoriginDest, wDest, hDest: Integer;
    hdcSrc: HDC; xoriginSrc, yoriginSrc, wSrc, hSrc: Integer; ftn: TBlendFunction): BOOL; stdcall;

var
  GMemoMsImg: HMODULE = 0;
  GMemoAlphaBlend: TMemoAlphaBlend = nil;
  GMemoAlphaInit: Boolean = False;

procedure FillRectAlphaMemo(ADC: HDC; const ARect: TRect; AColor: TColor; AAlpha: Byte);
var
  MemDC: HDC;
  Bmp, OldBmp: HBITMAP;
  BI: TBitmapInfo;
  Bits: Pointer;
  PixelVal, RGBVal: Cardinal;
  BF: TBlendFunction;
begin
  if (ADC = 0) or (ARect.Right <= ARect.Left) or (ARect.Bottom <= ARect.Top) then Exit;
  if not GMemoAlphaInit then
  begin
    GMemoAlphaInit := True;
    GMemoMsImg := LoadLibrary('msimg32.dll');
    if GMemoMsImg <> 0 then
      @GMemoAlphaBlend := GetProcAddress(GMemoMsImg, 'AlphaBlend');
  end;
  if not Assigned(GMemoAlphaBlend) then Exit;

  RGBVal := ColorToRGB(AColor);
  PixelVal := (Cardinal(255) shl 24) or (Cardinal(GetRValue(RGBVal)) shl 16) or
    (Cardinal(GetGValue(RGBVal)) shl 8) or Cardinal(GetBValue(RGBVal));

  FillChar(BI, SizeOf(BI), 0);
  BI.bmiHeader.biSize := SizeOf(TBitmapInfoHeader);
  BI.bmiHeader.biWidth := 1;
  BI.bmiHeader.biHeight := 1;
  BI.bmiHeader.biPlanes := 1;
  BI.bmiHeader.biBitCount := 32;
  BI.bmiHeader.biCompression := BI_RGB;

  Bits := nil;
  MemDC := CreateCompatibleDC(ADC);
  if MemDC = 0 then Exit;
  Bmp := CreateDIBSection(ADC, BI, DIB_RGB_COLORS, Bits, 0, 0);
  if (Bmp = 0) or (Bits = nil) then
  begin
    if Bmp <> 0 then DeleteObject(Bmp);
    DeleteDC(MemDC);
    Exit;
  end;
  try
    PCardinal(Bits)^ := PixelVal;
    OldBmp := SelectObject(MemDC, Bmp);
    try
      BF.BlendOp := AC_SRC_OVER;
      BF.BlendFlags := 0;
      BF.SourceConstantAlpha := AAlpha;
      BF.AlphaFormat := 0;
      GMemoAlphaBlend(ADC, ARect.Left, ARect.Top, ARect.Right - ARect.Left, ARect.Bottom - ARect.Top,
        MemDC, 0, 0, 1, 1, BF);
    finally
      SelectObject(MemDC, OldBmp);
    end;
  finally
    DeleteObject(Bmp);
    DeleteDC(MemDC);
  end;
end;

procedure TWebIBMemo.SetTabSize(Value: Integer);
begin
  FTabSize := EnsureRange(Value, 1, 8);
  Invalidate;
end;

procedure TWebIBMemo.SetRenderLineHighlight(Value: Boolean);
begin
  if FRenderLineHighlight <> Value then
  begin
    FRenderLineHighlight := Value;
    Invalidate;
  end;
end;

procedure TWebIBMemo.SetGuidesIndentation(Value: Boolean);
begin
  if FGuidesIndentation <> Value then
  begin
    FGuidesIndentation := Value;
    Invalidate;
  end;
end;

procedure TWebIBMemo.SetRenderWhitespaceMode(Value: Integer);
begin
  Value := EnsureRange(Value, 0, 2);
  if FRenderWhitespaceMode <> Value then
  begin
    FRenderWhitespaceMode := Value;
    Invalidate;
  end;
end;

procedure TWebIBMemo.SetRulerColumn(Value: Integer);
begin
  Value := EnsureRange(Value, 0, 240);
  if FRulerColumn <> Value then
  begin
    FRulerColumn := Value;
    Invalidate;
  end;
end;

procedure TWebIBMemo.SetCursorStyle(Value: Integer);
begin
  Value := EnsureRange(Value, 0, 2);
  if FCursorStyle <> Value then
  begin
    FCursorStyle := Value;
    AtualizarCaretEstilo;
  end;
end;

procedure TWebIBMemo.NotificarViewportChange;
begin
  if Assigned(FOnViewportChange) then
    FOnViewportChange(Self);
end;

procedure TWebIBMemo.AtualizarCaretEstilo;
var
  DC: HDC;
  TmpC: TCanvas;
  CharW, LineH: Integer;
begin
  if not HandleAllocated or not Focused then Exit;
  if FCursorStyle = 0 then Exit;

  CharW := 8;
  LineH := 16;
  DC := GetDC(Handle);
  if DC <> 0 then
  begin
    TmpC := TCanvas.Create;
    try
      TmpC.Handle := DC;
      TmpC.Font.Assign(Font);
      CharW := Max(6, TmpC.TextWidth('M'));
      LineH := Max(12, TmpC.TextHeight('Wg'));
    finally
      TmpC.Handle := 0;
      TmpC.Free;
      ReleaseDC(Handle, DC);
    end;
  end;

  DestroyCaret;
  if FCursorStyle = 1 then
    CreateCaret(Handle, 0, CharW, LineH)
  else
    CreateCaret(Handle, 0, CharW, 2);
  ShowCaret(Handle);
end;

procedure TWebIBMemo.DesenharDecoracoesVSCode;
var
  DC: HDC;
  C: TCanvas;
  FmtR: TRect;
  FirstVisLine, CurLine, VisLinesCount, LineIdx, LastLine, CharW, LineH: Integer;
  LineStartIdx, LineY, XPos, ColIdx, I, LeadCols, FirstNonSpace, LastNonSpace: Integer;
  LRes: LRESULT;
  LineTxt: string;
  Ch: Char;
  CurLineR: TRect;
  CurStartChar, SelEndLine: Integer;
begin
  if not HandleAllocated or not IsWindowVisible(Handle) then Exit;
  if (not FRenderLineHighlight) and (not FGuidesIndentation) and
     (FRenderWhitespaceMode = 0) and (FRulerColumn <= 0) then
    Exit;

  DC := GetDC(Handle);
  if DC = 0 then Exit;
  C := TCanvas.Create;
  try
    C.Handle := DC;
    C.Font.Assign(Font);
    SendMessage(Handle, EM_GETRECT, 0, Longint(@FmtR));
    if FmtR.Right <= FmtR.Left then FmtR := ClientRect;
    CharW := Max(5, C.TextWidth(' '));
    LineH := Max(12, C.TextHeight('Wg'));
    FirstVisLine := SendMessage(Handle, EM_GETFIRSTVISIBLELINE, 0, 0);
    CurLine := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
    VisLinesCount := ((FmtR.Bottom - FmtR.Top) div LineH) + 2;
    LastLine := Min(Lines.Count - 1, FirstVisLine + VisLinesCount);

    { 1. Ruler Vertical }
    if FRulerColumn > 0 then
    begin
      XPos := FmtR.Left + (FRulerColumn * CharW);
      if (XPos >= FmtR.Left) and (XPos < FmtR.Right) then
      begin
        C.Pen.Color := ColorToRGB(FRulerColor);
        C.Pen.Width := 1;
        C.MoveTo(XPos, FmtR.Top);
        C.LineTo(XPos, FmtR.Bottom);
      end;
    end;

    { 2. Active Line Highlight (sem sobrepor selecao multi-linha) }
    if FRenderLineHighlight then
    begin
      SelEndLine := SendMessage(Handle, EM_LINEFROMCHAR, SelStart + SelLength, 0);
      if (SelLength = 0) or (SelEndLine = CurLine) then
      begin
        CurStartChar := SendMessage(Handle, EM_LINEINDEX, CurLine, 0);
        LineY := -1;
        if (CurStartChar >= 0) and (CurStartChar < Length(Text)) then
        begin
          LRes := SendMessage(Handle, EM_POSFROMCHAR, CurStartChar, 0);
          if LRes <> -1 then
            LineY := SmallInt(HiWord(LRes));
        end
        else if (CurLine >= FirstVisLine) and (CurLine <= FirstVisLine + VisLinesCount) then
          LineY := FmtR.Top + ((CurLine - FirstVisLine) * LineH);

        if (LineY >= FmtR.Top - LineH) and (LineY < FmtR.Bottom) then
        begin
          CurLineR := Rect(FmtR.Left, Max(FmtR.Top, LineY), FmtR.Right, Min(FmtR.Bottom, LineY + LineH));
          FillRectAlphaMemo(DC, CurLineR, FHighlightLineColor, 42);
        end;
      end;
    end;

    { 3. Indent Guides & Render Whitespace nas linhas visiveis }
    if FGuidesIndentation or (FRenderWhitespaceMode > 0) then
    begin
      for LineIdx := FirstVisLine to LastLine do
      begin
        if (LineIdx < 0) or (LineIdx >= Lines.Count) then Continue;
        LineTxt := Lines[LineIdx];
        if LineTxt = '' then Continue;

        LineStartIdx := SendMessage(Handle, EM_LINEINDEX, LineIdx, 0);
        LRes := SendMessage(Handle, EM_POSFROMCHAR, LineStartIdx, 0);
        if LRes = -1 then Continue;
        LineY := SmallInt(HiWord(LRes));
        if (LineY + LineH < FmtR.Top) or (LineY > FmtR.Bottom) then Continue;

        { Indent Guides }
        if FGuidesIndentation and (FTabSize > 0) then
        begin
          LeadCols := 0;
          for I := 1 to Length(LineTxt) do
          begin
            if LineTxt[I] = ' ' then Inc(LeadCols)
            else if LineTxt[I] = #9 then Inc(LeadCols, FTabSize)
            else Break;
          end;
          ColIdx := FTabSize;
          while ColIdx <= LeadCols do
          begin
            XPos := FmtR.Left + (ColIdx * CharW);
            if (XPos > FmtR.Left) and (XPos < FmtR.Right) then
            begin
              C.Pen.Color := ColorToRGB(FIndentGuideColor);
              C.Pen.Width := 1;
              C.MoveTo(XPos, LineY);
              C.LineTo(XPos, Min(FmtR.Bottom, LineY + LineH));
            end;
            Inc(ColIdx, FTabSize);
          end;
        end;

        { Render Whitespace (1=boundary, 2=all) }
        if FRenderWhitespaceMode > 0 then
        begin
          FirstNonSpace := 1;
          while (FirstNonSpace <= Length(LineTxt)) and (LineTxt[FirstNonSpace] in [' ', #9]) do
            Inc(FirstNonSpace);
          LastNonSpace := Length(LineTxt);
          while (LastNonSpace >= 1) and (LineTxt[LastNonSpace] in [' ', #9]) do
            Dec(LastNonSpace);

          for I := 1 to Length(LineTxt) do
          begin
            Ch := LineTxt[I];
            if not (Ch in [' ', #9]) then Continue;
            if (FRenderWhitespaceMode = 1) and (I >= FirstNonSpace) and (I <= LastNonSpace) then Continue;

            LRes := SendMessage(Handle, EM_POSFROMCHAR, LineStartIdx + I - 1, 0);
            if LRes = -1 then Continue;
            XPos := SmallInt(LoWord(LRes));
            if (XPos < FmtR.Left) or (XPos >= FmtR.Right - 4) then Continue;

            if Ch = ' ' then
            begin
              C.Brush.Color := ColorToRGB(FWhitespaceColor);
              C.Brush.Style := bsSolid;
              C.FillRect(Rect(XPos + (CharW div 2) - 1, LineY + (LineH div 2) - 1,
                XPos + (CharW div 2) + 1, LineY + (LineH div 2) + 1));
            end
            else
            begin
              C.Pen.Color := ColorToRGB(FWhitespaceColor);
              C.MoveTo(XPos + 2, LineY + (LineH div 2));
              C.LineTo(XPos + Max(6, CharW * 2) - 2, LineY + (LineH div 2));
            end;
          end;
        end;
      end;
    end;
  finally
    C.Handle := 0;
    C.Free;
    ReleaseDC(Handle, DC);
  end;
end;

function TWebIBMemo.ContarOcorrenciasTexto(const ATerm: string; AMatchCase: Boolean): Integer;
var
  S, Alvo: string;
  P, Step: Integer;
begin
  Result := 0;
  if ATerm = '' then Exit;
  if AMatchCase then
  begin
    S := Text;
    Alvo := ATerm;
  end
  else
  begin
    S := AnsiUpperCase(Text);
    Alvo := AnsiUpperCase(ATerm);
  end;
  Step := Length(Alvo);
  P := 1;
  while P <= Length(S) - Step + 1 do
  begin
    if Copy(S, P, Step) = Alvo then
    begin
      Inc(Result);
      Inc(P, Step);
    end
    else
      Inc(P);
  end;
end;

function TWebIBMemo.LocalizarProximoInline(const ATerm: string; AForward, AMatchCase: Boolean;
  out AAtualIdx, ATotal: Integer): Boolean;
var
  S, Alvo: string;
  Occurs: array of Integer;
  P, Step, CurPos1, ChosenIdx, I: Integer;
begin
  Result := False;
  AAtualIdx := 0;
  ATotal := 0;
  if (ATerm = '') or not HandleAllocated then Exit;

  if AMatchCase then
  begin
    S := Text;
    Alvo := ATerm;
  end
  else
  begin
    S := AnsiUpperCase(Text);
    Alvo := AnsiUpperCase(ATerm);
  end;

  Step := Length(Alvo);
  SetLength(Occurs, 0);
  P := 1;
  while P <= Length(S) - Step + 1 do
  begin
    if Copy(S, P, Step) = Alvo then
    begin
      I := Length(Occurs);
      SetLength(Occurs, I + 1);
      Occurs[I] := P - 1; // 0-based
      Inc(P, Step);
    end
    else
      Inc(P);
  end;

  ATotal := Length(Occurs);
  if ATotal = 0 then Exit;

  ChosenIdx := -1;
  if AForward then
  begin
    CurPos1 := SelStart + SelLength;
    for I := 0 to ATotal - 1 do
      if Occurs[I] >= CurPos1 then
      begin
        ChosenIdx := I;
        Break;
      end;
    if ChosenIdx < 0 then ChosenIdx := 0;
  end
  else
  begin
    CurPos1 := SelStart;
    for I := ATotal - 1 downto 0 do
      if Occurs[I] < CurPos1 then
      begin
        ChosenIdx := I;
        Break;
      end;
    if ChosenIdx < 0 then ChosenIdx := ATotal - 1;
  end;

  SelStart := Occurs[ChosenIdx];
  SelLength := Step;
  Perform(EM_SCROLLCARET, 0, 0);
  AAtualIdx := ChosenIdx + 1;
  Result := True;
  NotificarTelemetriaCursor;
end;

function TWebIBMemo.SubstituirInline(const AFind, AReplace: string;
  ATudo, AMatchCase: Boolean): Integer;
var
  S, SearchS, Alvo, NovoTxt: string;
  P, PosFound, Step, dummyIdx, dummyTot: Integer;
  IgualSel: Boolean;
begin
  Result := 0;
  if (AFind = '') or not HandleAllocated then Exit;
  LimparMultiCursor;

  if ATudo then
  begin
    if AMatchCase then
    begin
      S := Text;
      SearchS := S;
      Alvo := AFind;
    end
    else
    begin
      S := Text;
      SearchS := AnsiUpperCase(S);
      Alvo := AnsiUpperCase(AFind);
    end;
    Step := Length(AFind);
    NovoTxt := '';
    P := 1;
    while P <= Length(S) do
    begin
      PosFound := Pos(Alvo, Copy(SearchS, P, MaxInt));
      if PosFound > 0 then
      begin
        NovoTxt := NovoTxt + Copy(S, P, PosFound - 1) + AReplace;
        Inc(Result);
        Inc(P, PosFound - 1 + Step);
      end
      else
      begin
        NovoTxt := NovoTxt + Copy(S, P, MaxInt);
        Break;
      end;
    end;
    if Result > 0 then
    begin
      BeginUndoBatch;
      try
        GarantirEdicaoDataset;
        SelStart := 0;
        SelLength := Length(S);
        SelText := NovoTxt;
        SelStart := 0;
        SelLength := 0;
      finally
        EndUndoBatch;
      end;
      NotificarTelemetriaCursor;
      Invalidate;
    end;
    Exit;
  end;

  { Substituir apenas ocorrencia selecionada ou avancar para a proxima }
  IgualSel := (SelLength > 0) and
    ((AMatchCase and (SelText = AFind)) or ((not AMatchCase) and (AnsiUpperCase(SelText) = AnsiUpperCase(AFind))));

  if IgualSel then
  begin
    BeginUndoBatch;
    try
      GarantirEdicaoDataset;
      P := SelStart;
      SelText := AReplace;
      SelStart := P + Length(AReplace);
      SelLength := 0;
      Result := 1;
    finally
      EndUndoBatch;
    end;
    LocalizarProximoInline(AFind, True, AMatchCase, dummyIdx, dummyTot);
  end
  else if LocalizarProximoInline(AFind, True, AMatchCase, dummyIdx, dummyTot) then
  begin
    BeginUndoBatch;
    try
      GarantirEdicaoDataset;
      P := SelStart;
      SelText := AReplace;
      SelStart := P + Length(AReplace);
      SelLength := 0;
      Result := 1;
    finally
      EndUndoBatch;
    end;
    LocalizarProximoInline(AFind, True, AMatchCase, dummyIdx, dummyTot);
  end;
end;

procedure TWebIBMemo.IrParaLinhaNumero(ALinha1Based: Integer);
var
  Idx, LineStartChar: Integer;
begin
  if not HandleAllocated or (Lines.Count = 0) then Exit;
  Idx := EnsureRange(ALinha1Based - 1, 0, Lines.Count - 1);
  LineStartChar := SendMessage(Handle, EM_LINEINDEX, Idx, 0);
  if LineStartChar < 0 then LineStartChar := 0;
  SelStart := LineStartChar;
  SelLength := 0;
  Perform(EM_SCROLLCARET, 0, 0);
  NotificarTelemetriaCursor;
  if CanFocus then SetFocus;
end;

procedure TWebIBMemo.RemoverEspacosFinaisAoSalvar;
var
  SL: TStringList;
  I: Integer;
  Mudou: Boolean;
  NovoTxt: string;
begin
  if Lines.Count = 0 then Exit;
  SL := TStringList.Create;
  try
    SL.Text := Text;
    Mudou := False;
    for I := 0 to SL.Count - 1 do
      if SL[I] <> TrimRight(SL[I]) then
      begin
        SL[I] := TrimRight(SL[I]);
        Mudou := True;
      end;
    if Mudou then
    begin
      NovoTxt := SL.Text;
      if (Length(NovoTxt) >= 2) and (Copy(NovoTxt, Length(NovoTxt) - 1, 2) = #13#10) and
         (Copy(Text, Length(Text) - 1, 2) <> #13#10) then
        Delete(NovoTxt, Length(NovoTxt) - 1, 2);
      BeginUndoBatch;
      try
        GarantirEdicaoDataset;
        Text := NovoTxt;
      finally
        EndUndoBatch;
      end;
    end;
  finally
    SL.Free;
  end;
end;

procedure TWebIBMemo.WMPaint(var Message: TWMPaint);
begin
  inherited;
  DesenharDecoracoesVSCode;
  if MultiCursorAtivo then
    DesenharOverlayMultiCursor
  else if (FGhostSuffix <> '') and Focused and PopupSugestoesVisivel and
          (FSuggestPopup.Mode = vpmSuggest) then
    DesenharOverlayGhostText;
end;

procedure TWebIBMemo.WMVScroll(var Message: TWMVScroll);
begin
  inherited;
  NotificarViewportChange;
  if MultiCursorAtivo or FRenderLineHighlight or FGuidesIndentation or (FRenderWhitespaceMode > 0) then
    Invalidate
  else if PopupSugestoesVisivel then
    FecharSuggestPopup;
end;

procedure TWebIBMemo.WMHScroll(var Message: TWMHScroll);
begin
  inherited;
  NotificarViewportChange;
  if FRenderLineHighlight or FGuidesIndentation or (FRenderWhitespaceMode > 0) or (FRulerColumn > 0) then
    Invalidate;
end;

procedure TWebIBMemo.WMSize(var Message: TWMSize);
begin
  inherited;
  NotificarViewportChange;
end;

procedure TWebIBMemo.WMMouseWheel(var Message: TWMMouseWheel);
begin
  if FMouseWheelZoom and ((GetKeyState(VK_CONTROL) and $8000) <> 0) then
  begin
    if Message.WheelDelta > 0 then
      Font.Size := EnsureRange(Font.Size + 1, 8, 36)
    else if Message.WheelDelta < 0 then
      Font.Size := EnsureRange(Font.Size - 1, 8, 36);
    Message.Result := 0;
    if Assigned(FOnFontSizeZoom) then
      FOnFontSizeZoom(Self);
    AtualizarCaretEstilo;
    NotificarViewportChange;
    Invalidate;
    Exit;
  end;

  inherited;
  NotificarViewportChange;
  if MultiCursorAtivo or FRenderLineHighlight or FGuidesIndentation or (FRenderWhitespaceMode > 0) then
    Invalidate
  else if PopupSugestoesVisivel then
    FecharSuggestPopup;
end;

procedure TWebIBMemo.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  AtualizarCaretEstilo;
  NotificarTelemetriaCursor;
  if Parent <> nil then Parent.Invalidate;
end;

procedure TWebIBMemo.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  if MultiCursorAtivo then
    LimparMultiCursor;
  FecharSuggestPopup;
  if Parent <> nil then Parent.Invalidate;
end;

procedure Register;
begin
  RegisterComponents('Letras Web SaaS', [
    TWebEdit,
    TWebMemo,
    TWebComboBox,
    TWebIBEdit,
    TWebIBMemo
  ]);
end;

initialization
  Classes.RegisterClasses([TWebEdit, TWebMemo, TWebComboBox, TWebIBEdit, TWebIBMemo]);

end.
