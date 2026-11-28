unit uVMixDialogs;

{==============================================================================
  Letras Utility - Modais & Controladores Visuais vMix Pro (Releases 9..13)
  Dialogos Dark Broadcast construidos em uWeb* (TWebPanel, TWebButton,
  TWebLabel, TWebEdit, TWebComboBox, TWebToggle) sobre IB Objects 5.12.5.
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Math, WinSock, FileCtrl,
  IB_Components, IB_Access,
  uWebIcons, uWebButton, uWebLabel, uWebPanel, uWebInput, uWebToggle,
  uWebDialog, uVMixContracts;

function ExecutarDialogoNovaCaptura(out ASubTipo, ADispositivoId, ATitulo: string): Boolean;
procedure ExecutarDialogoTitulosGC;
procedure ExecutarDialogoStreamRec(AMonitorIdx: Integer);
procedure ExecutarDialogoMultiView;
procedure ExecutarDialogoPresetsCulto(const AOnRecarregarDeck: TNotifyEvent);
procedure ExecutarDialogoPtzEControle(const ANotifyHwnd: HWND = 0);
procedure ExecutarDialogoConfigAvancadaVMix;
function ExecutarDialogoInputSettingsVMix(AIdMateria: Integer; const ATitulo, ATipo, ACaminho: string;
  out AChanged: Boolean): Boolean;
function ExecutarDialogoAddInputVMix(out ASubTipo, ASpec, ATitulo: string): Boolean;
function ObterUltimoBrowserCfgAddInput(out ACfg: TInputBrowserCfg): Boolean;
function ExecutarDialogoReplayVMix(const ACaminhoAtual: string; out APlayFile: string;
  out ASpeedPct: Integer): Boolean;
procedure ExecutarDialogoOverlayConfig(const ANotifyHwnd: HWND = 0);
procedure ExecutarDialogoClocksStats(const ACpuPct, ARenderMs, AFps: Double;
  const AAudioInfo, AStreamInfo: string);
function ObterIPLocalLAN: string;

implementation

uses
  IniFiles, udmDados, uAudioMixer, uCaptureDevice, uGtTitler, uTransicao,
  uStreamRecorder, uNdiOmtBridge, uWebController, uShortcutsMidi,
  uPtzControl, uFormExibicao, uFormMaterias, uMediaNetCache, uProjectionManager, uWebBrowserEngine;

var
  G_LastAddInputHasBrowser: Boolean = False;
  G_LastAddInputBrowserCfg: TInputBrowserCfg;

function ObterUltimoBrowserCfgAddInput(out ACfg: TInputBrowserCfg): Boolean;
begin
  Result := G_LastAddInputHasBrowser;
  if Result then
    ACfg := G_LastAddInputBrowserCfg
  else
    ACfg := DefaultInputProProfile(0).Browser;
end;

const
  CLR_STUDIO_BG      = $00180D09; // RGB(9, 13, 24)
  CLR_STUDIO_SURFACE = $002A170F; // RGB(15, 23, 42)
  CLR_STUDIO_CARD    = $003B291E; // RGB(30, 41, 59)
  CLR_STUDIO_BORDER  = $00554133; // RGB(51, 65, 85)
  CLR_STUDIO_TEXT    = $00F8FAFC; // #F8FAFC (GDI BGR = $FCFAF8 -> let's use RGB helper!)

function SColorBg: TColor; begin Result := RGB(9, 13, 24); end;
function SColorSurface: TColor; begin Result := RGB(15, 23, 42); end;
function SColorCard: TColor; begin Result := RGB(30, 41, 59); end;
function SColorText: TColor; begin Result := RGB(241, 245, 249); end;
function SColorMuted: TColor; begin Result := RGB(148, 163, 184); end;
function SColorSky: TColor; begin Result := RGB(56, 189, 248); end;
function SColorEmerald: TColor; begin Result := RGB(52, 211, 153); end;
function SColorAmber: TColor; begin Result := RGB(251, 191, 36); end;
function SColorRose: TColor; begin Result := RGB(251, 113, 133); end;

function ObterIPLocalLAN: string;
var
  WSAData: TWSAData;
  HostName: array[0..255] of Char;
  HostEnt: PHostEnt;
  PAddr: PInAddr;
begin
  Result := '127.0.0.1';
  if WSAStartup($0101, WSAData) <> 0 then Exit;
  try
    if gethostname(HostName, SizeOf(HostName)) = 0 then
    begin
      HostEnt := gethostbyname(HostName);
      if (HostEnt <> nil) and (HostEnt^.h_addr_list^ <> nil) then
      begin
        PAddr := PInAddr(HostEnt^.h_addr_list^);
        Result := string(inet_ntoa(PAddr^));
      end;
    end;
  finally
    WSACleanup;
  end;
end;

function CreateStudioForm(const ACaption: string; AW, AH: Integer;
  out AHeader: TWebPanel): TForm;
var
  Lbl: TWebLabel;
begin
  Result := TForm.CreateNew(Application);
  Result.Caption := ACaption;
  Result.ClientWidth := AW;
  Result.ClientHeight := AH;
  Result.Position := poScreenCenter;
  Result.BorderStyle := bsDialog;
  Result.Color := SColorBg;
  Result.Font.Name := ObterNomeFonte;
  Result.Font.Size := 9;
  Result.Font.Color := SColorText;
  Result.KeyPreview := True;

  AHeader := TWebPanel.Create(Result);
  AHeader.Parent := Result;
  AHeader.PanelRole := wprCockpitHeader;
  AHeader.CornerRadius := 0;
  AHeader.SetBounds(0, 0, AW, 52);

  Lbl := TWebLabel.Create(Result);
  Lbl.Parent := AHeader;
  Lbl.LabelStyle := wlsCustom;
  Lbl.Font.Name := ObterNomeFonte;
  Lbl.Font.Size := 13;
  Lbl.Font.Style := [fsBold];
  Lbl.Font.Color := SColorText;
  Lbl.Caption := ACaption;
  Lbl.SetBounds(18, 14, AW - 36, 26);
end;

function CreateStudioPanel(AOwner: TComponent; AParent: TWinControl;
  ALeft, ATop, AWidth, AHeight: Integer; ARole: TWebPanelRole = wprPlain;
  ACustomBg: TColor = clNone): TWebPanel;
begin
  Result := TWebPanel.Create(AOwner);
  Result.Parent := AParent;
  Result.PanelRole := ARole;
  Result.CornerRadius := 10;
  if ACustomBg <> clNone then
    Result.Color := ACustomBg
  else
    Result.Color := SColorSurface;
  Result.SetBounds(ALeft, ATop, AWidth, AHeight);
end;

function CreateStudioLabel(AOwner: TComponent; AParent: TWinControl;
  ALeft, ATop, AWidth: Integer; const ACaption: string;
  AColor: TColor = clNone; ASize: Integer = 9; ABold: Boolean = False): TWebLabel;
begin
  Result := TWebLabel.Create(AOwner);
  Result.Parent := AParent;
  Result.LabelStyle := wlsCustom;
  Result.Transparent := True;
  Result.AutoSize := False;
  Result.Font.Name := ObterNomeFonte;
  Result.Font.Size := ASize;
  if ABold then Result.Font.Style := [fsBold];
  if AColor = clNone then
    Result.Font.Color := SColorMuted
  else
    Result.Font.Color := AColor;
  Result.Caption := ACaption;
  Result.SetBounds(ALeft, ATop, AWidth, 18);
end;

function CreateStudioEdit(AOwner: TComponent; AParent: TWinControl;
  ALeft, ATop, AWidth: Integer; const AText: string = '';
  const APlaceholder: string = ''; AMasked: Boolean = False): TWebEdit;
begin
  Result := TWebEdit.Create(AOwner);
  Result.Parent := AParent;
  Result.SetBounds(ALeft, ATop, AWidth, 30);
  Result.Text := AText;
  Result.Placeholder := APlaceholder;
  Result.ShowClearButton := not AMasked;
  if AMasked then
  begin
    Result.EditKind := wekPassword;
    Result.PasswordChar := '*';
  end;
end;

function CreateStudioCombo(AOwner: TComponent; AParent: TWinControl;
  ALeft, ATop, AWidth: Integer): TWebComboBox;
begin
  Result := TWebComboBox.Create(AOwner);
  Result.Parent := AParent;
  Result.SetBounds(ALeft, ATop, AWidth, 30);
end;

function CreateStudioBtn(AOwner: TComponent; AParent: TWinControl;
  ALeft, ATop, AWidth, AHeight: Integer; const ACaption: string;
  AStyle: TWebButtonStyle; AOnClick: TNotifyEvent = nil): TWebButton;
begin
  Result := TWebButton.Create(AOwner);
  Result.Parent := AParent;
  Result.SetBounds(ALeft, ATop, AWidth, AHeight);
  Result.Caption := ACaption;
  Result.ButtonStyle := AStyle;
  Result.OnClick := AOnClick;
end;

function CreateStudioToggle(AOwner: TComponent; AParent: TWinControl;
  ALeft, ATop, AWidth: Integer; const ACaption: string;
  AChecked: Boolean): TWebToggle;
begin
  Result := TWebToggle.Create(AOwner);
  Result.Parent := AParent;
  Result.SetBounds(ALeft, ATop, AWidth, 24);
  Result.Caption := ACaption;
  Result.Checked := AChecked;
end;

function CreateDarkListBox(AOwner: TComponent; AParent: TWinControl;
  ALeft, ATop, AWidth, AHeight: Integer): TListBox;
begin
  Result := TListBox.Create(AOwner);
  Result.Parent := AParent;
  Result.SetBounds(ALeft, ATop, AWidth, AHeight);
  Result.Color := SColorCard;
  Result.Font.Color := SColorText;
  Result.Font.Name := ObterNomeFonte;
  Result.Font.Size := 9;
  Result.BorderStyle := bsNone;
  Result.ItemHeight := 24;
end;

function SafeStrToFloatDef(const S: string; const Def: Double): Double;
var
  T: string;
begin
  T := Trim(S);
  T := StringReplace(T, '.', DecimalSeparator, [rfReplaceAll]);
  T := StringReplace(T, ',', DecimalSeparator, [rfReplaceAll]);
  Result := StrToFloatDef(T, Def);
end;

{==============================================================================
  1. MODAL: NOVA CAPTURA AO VIVO (CAMERA DIRECTSHOW / MONITOR / JANELA)
 ==============================================================================}
type
  TDlgNovaCaptura = class
  public
    Frm: TForm;
    cboTipo: TWebComboBox;
    lstFontes: TListBox;
    edtTitulo: TWebEdit;
    lblSpec: TWebLabel;
    pbPrev: TPaintBox;
    PreviewBmp: TBitmap;
    CamList: TCaptureDeviceArray;
    MonList: TCaptureDeviceArray;
    WndList: TCaptureDeviceArray;
    SelSubTipo: string;
    SelSpec: string;
    SelTitulo: string;
    procedure RecarregarLista(Sender: TObject);
    procedure SelecionarItem(Sender: TObject);
    procedure PaintPreview(Sender: TObject);
    procedure ConfirmarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

procedure TDlgNovaCaptura.RecarregarLista(Sender: TObject);
var
  I, Idx: Integer;
begin
  lstFontes.Items.Clear;
  FreeAndNil(PreviewBmp);
  pbPrev.Invalidate;
  Idx := cboTipo.ItemIndex;
  if Idx < 0 then Idx := 0;

  if Idx = 0 then
  begin
    ListarCamerasDirectShow(CamList);
    for I := 0 to High(CamList) do
      lstFontes.Items.Add(CamList[I].FriendlyName);
    if lstFontes.Items.Count = 0 then
      lblSpec.Caption := 'Nenhuma camera DirectShow encontrada.'
    else
      lblSpec.Caption := Format('%d camera(s) UVC/DirectShow detectada(s).', [Length(CamList)]);
  end
  else if Idx = 1 then
  begin
    ListarMonitoresDisponiveis(MonList);
    for I := 0 to High(MonList) do
      lstFontes.Items.Add(MonList[I].FriendlyName);
    lblSpec.Caption := Format('%d monitor(es) disponivel(eis) para captura GDI.', [Length(MonList)]);
  end
  else
  begin
    ListarJanelasVisiveis(WndList, Application.Handle);
    for I := 0 to High(WndList) do
      lstFontes.Items.Add(WndList[I].FriendlyName);
    lblSpec.Caption := Format('%d janela(s) ativa(s) para captura.', [Length(WndList)]);
  end;

  if lstFontes.Items.Count > 0 then
  begin
    lstFontes.ItemIndex := 0;
    SelecionarItem(nil);
  end
  else
    edtTitulo.Text := '';
end;

procedure TDlgNovaCaptura.SelecionarItem(Sender: TObject);
var
  TipoIdx, SelIdx: Integer;
  Spec: string;
begin
  TipoIdx := cboTipo.ItemIndex;
  SelIdx := lstFontes.ItemIndex;
  if SelIdx < 0 then Exit;

  if TipoIdx = 0 then
  begin
    if SelIdx <= High(CamList) then
    begin
      if Trim(CamList[SelIdx].DevicePath) <> '' then
        Spec := 'CAMERA://' + CamList[SelIdx].DevicePath
      else
        Spec := 'CAMERA://' + CamList[SelIdx].FriendlyName;
      edtTitulo.Text := Copy(CamList[SelIdx].FriendlyName, 1, 90);
      lblSpec.Caption := 'DirectShow UVC: ' + Copy(Spec, 1, 90);
      FreeAndNil(PreviewBmp);
      pbPrev.Invalidate;
    end;
  end
  else if TipoIdx = 1 then
  begin
    if SelIdx <= High(MonList) then
    begin
      Spec := MonList[SelIdx].DevicePath;
      edtTitulo.Text := Copy('Monitor ' + IntToStr(MonList[SelIdx].MonitorIndex + 1), 1, 90);
      lblSpec.Caption := 'Captura de Tela: ' + Spec;
      FreeAndNil(PreviewBmp);
      PreviewBmp := TBitmap.Create;
      if not CapturarMonitorParaBitmap(MonList[SelIdx].MonitorIndex, PreviewBmp) then
        FreeAndNil(PreviewBmp);
      pbPrev.Invalidate;
    end;
  end
  else
  begin
    if SelIdx <= High(WndList) then
    begin
      Spec := WndList[SelIdx].DevicePath;
      edtTitulo.Text := Copy(WndList[SelIdx].FriendlyName, 1, 90);
      lblSpec.Caption := 'Captura Janela: ' + Spec;
      FreeAndNil(PreviewBmp);
      PreviewBmp := TBitmap.Create;
      if not CapturarJanelaParaBitmap(WndList[SelIdx].WindowHwnd, PreviewBmp, True) then
        FreeAndNil(PreviewBmp);
      pbPrev.Invalidate;
    end;
  end;
end;

procedure TDlgNovaCaptura.PaintPreview(Sender: TObject);
var
  R: TRect;
  Msg: string;
begin
  R := pbPrev.ClientRect;
  pbPrev.Canvas.Brush.Color := SColorBg;
  pbPrev.Canvas.FillRect(R);
  if (PreviewBmp <> nil) and (PreviewBmp.Width > 0) and (PreviewBmp.Height > 0) then
  begin
    SetStretchBltMode(pbPrev.Canvas.Handle, HALFTONE);
    pbPrev.Canvas.StretchDraw(R, PreviewBmp);
  end
  else
  begin
    pbPrev.Canvas.Font.Name := ObterNomeFonte;
    pbPrev.Canvas.Font.Size := 9;
    pbPrev.Canvas.Font.Color := SColorMuted;
    pbPrev.Canvas.Brush.Style := bsClear;
    if cboTipo.ItemIndex = 0 then
      Msg := 'Preview de Camera ao Vivo inicia ao selecionar no Deck'
    else
      Msg := 'Sem miniatura disponivel';
    DrawText(pbPrev.Canvas.Handle, PChar(Msg), -1, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
  end;
end;

procedure TDlgNovaCaptura.ConfirmarClick(Sender: TObject);
var
  TipoIdx, SelIdx: Integer;
begin
  TipoIdx := cboTipo.ItemIndex;
  SelIdx := lstFontes.ItemIndex;
  if SelIdx < 0 then
  begin
    WebAlerta('Selecione uma fonte de captura na lista.');
    Exit;
  end;

  if TipoIdx = 0 then
  begin
    SelSubTipo := 'CAMERA';
    if Trim(CamList[SelIdx].DevicePath) <> '' then
      SelSpec := 'CAMERA://' + CamList[SelIdx].DevicePath
    else
      SelSpec := 'CAMERA://' + CamList[SelIdx].FriendlyName;
  end
  else if TipoIdx = 1 then
  begin
    SelSubTipo := 'TELA';
    SelSpec := MonList[SelIdx].DevicePath;
  end
  else
  begin
    SelSubTipo := 'JANELA';
    SelSpec := WndList[SelIdx].DevicePath;
  end;

  SelTitulo := Trim(edtTitulo.Text);
  if SelTitulo = '' then
    SelTitulo := Copy(lstFontes.Items[SelIdx], 1, 90);
  Frm.ModalResult := mrOk;
end;

procedure TDlgNovaCaptura.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Frm.ModalResult := mrCancel;
end;

function ExecutarDialogoNovaCaptura(out ASubTipo, ADispositivoId, ATitulo: string): Boolean;
var
  D: TDlgNovaCaptura;
  Hdr, PnlLeft, PnlRight: TWebPanel;
begin
  Result := False;
  ASubTipo := '';
  ADispositivoId := '';
  ATitulo := '';

  D := TDlgNovaCaptura.Create;
  try
    D.Frm := CreateStudioForm('Nova Fonte de Captura ao Vivo (Camera / Tela / Janela)', 760, 480, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      PnlLeft := CreateStudioPanel(D.Frm, D.Frm, 14, 64, 370, 356, wprDarkPreview);
      PnlRight := CreateStudioPanel(D.Frm, D.Frm, 396, 64, 350, 356, wprDarkPreview);

      CreateStudioLabel(D.Frm, PnlLeft, 14, 12, 220, 'TIPO DE FONTE DE CAPTURA', SColorSky, 8, True);
      D.cboTipo := CreateStudioCombo(D.Frm, PnlLeft, 14, 32, 340);
      D.cboTipo.Items.Add('Camera / Webcam / Placa HDMI (DirectShow)');
      D.cboTipo.Items.Add('Tela / Monitor (GDI Capture)');
      D.cboTipo.Items.Add('Janela de Aplicativo (OBS / Zoom / Browser)');
      D.cboTipo.ItemIndex := 0;
      D.cboTipo.OnChange := D.RecarregarLista;

      CreateStudioLabel(D.Frm, PnlLeft, 14, 72, 240, 'DISPOSITIVOS / FONTES DETECTADAS', SColorMuted, 8, True);
      D.lstFontes := CreateDarkListBox(D.Frm, PnlLeft, 14, 92, 340, 212);
      D.lstFontes.OnClick := D.SelecionarItem;

      CreateStudioBtn(D.Frm, PnlLeft, 14, 314, 160, 30, 'Atualizar Lista', wbsDarkSlate, D.RecarregarLista);

      CreateStudioLabel(D.Frm, PnlRight, 14, 12, 200, 'PREVIEW INSTANTANEO', SColorSky, 8, True);
      D.pbPrev := TPaintBox.Create(D.Frm);
      D.pbPrev.Parent := PnlRight;
      D.pbPrev.SetBounds(14, 34, 322, 182);
      D.pbPrev.OnPaint := D.PaintPreview;

      CreateStudioLabel(D.Frm, PnlRight, 14, 228, 220, 'TITULO NO DECK DO ESTUDIO', SColorMuted, 8, True);
      D.edtTitulo := CreateStudioEdit(D.Frm, PnlRight, 14, 248, 322, '', 'Ex: Camera Pulpito');

      D.lblSpec := CreateStudioLabel(D.Frm, PnlRight, 14, 290, 322, '-', SColorMuted, 8, False);

      CreateStudioBtn(D.Frm, D.Frm, 466, 432, 126, 36, 'Cancelar', wbsDarkSlate).ModalResult := mrCancel;
      CreateStudioBtn(D.Frm, D.Frm, 602, 432, 144, 36, 'Adicionar Input', wbsSuccess, D.ConfirmarClick);

      D.RecarregarLista(nil);
      if D.Frm.ShowModal = mrOk then
      begin
        ASubTipo := D.SelSubTipo;
        ADispositivoId := D.SelSpec;
        ATitulo := D.SelTitulo;
        Result := True;
      end;
    finally
      FreeAndNil(D.PreviewBmp);
      D.Frm.Free;
    end;
  finally
    D.Free;
  end;
end;

{==============================================================================
  2. MODAL: ENGINE DE TITULOS GC (LOWER-THIRDS / TIMER / TICKER / DATASOURCES)
 ==============================================================================}
type
  TDlgTitulosGC = class
  public
    Frm: TForm;
    lstTemplates: TListBox;
    TemplateIds: TStringList;
    cboCanal: TWebComboBox;
    cboTipo: TWebComboBox;
    cboAnim: TWebComboBox;
    edtHeadline: TWebEdit;
    edtSubhead: TWebEdit;
    edtBadge: TWebEdit;
    edtAutoHide: TWebEdit;
    cboDsTipo: TWebComboBox;
    edtDsRef: TWebEdit;
    edtJsonTit: TWebEdit;
    edtJsonSub: TWebEdit;
    chkAutoRefresh: TWebToggle;
    edtRefreshSec: TWebEdit;
    edtTimerMin: TWebEdit;
    pbPreview: TPaintBox;
    tmrPrev: TTimer;
    TimerPreviewSec: Integer;
    TimerPrevRunning: Boolean;
    TickerPrevPx: Double;
    CurrentBindingId: Integer;
    LastAutoRefreshTick: DWORD;
    CurrentPayload: TGtTitlePayload;
    procedure TemplateClick(Sender: TObject);
    procedure FieldsChange(Sender: TObject);
    procedure BuscarDataSourceClick(Sender: TObject);
    procedure PuxarAtivoClick(Sender: TObject);
    procedure CarregarBindingDoTemplate(AIdTpl: Integer);
    procedure SalvarBindingClick(Sender: TObject);
    procedure ExcluirBindingClick(Sender: TObject);
    procedure TimerStartClick(Sender: TObject);
    procedure TimerResetClick(Sender: TObject);
    procedure PaintPreview(Sender: TObject);
    procedure TimerTick(Sender: TObject);
    procedure EnviarLiveClick(Sender: TObject);
    procedure DesligarCanalClick(Sender: TObject);
    procedure SyncPayloadFromUI;
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

procedure TDlgTitulosGC.SyncPayloadFromUI;
begin
  CurrentPayload.Kind := TGtTitleKind(Max(0, cboTipo.ItemIndex));
  CurrentPayload.AnimStyle := TGtAnimStyle(Max(0, cboAnim.ItemIndex));
  CurrentPayload.Headline := edtHeadline.Text;
  CurrentPayload.Subhead := edtSubhead.Text;
  CurrentPayload.Badge := edtBadge.Text;
  CurrentPayload.AutoHideSec := StrToIntDef(edtAutoHide.Text, 0);
  CurrentPayload.TimerTargetSec := TimerPreviewSec;
  CurrentPayload.TimerRunning := TimerPrevRunning;
end;

procedure TDlgTitulosGC.CarregarBindingDoTemplate(AIdTpl: Integer);
var
  qr: TIB_Query;
  Idx: Integer;
begin
  CurrentBindingId := 0;
  if (AIdTpl <= 0) or (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text :=
      'SELECT FIRST 1 ID_BINDING, FONTE_TIPO, CAMINHO_OU_URL, CAMPO_TITULO, ' +
      '       CAMPO_SUBTITULO, INTERVALO_MS, ATIVO ' +
      'FROM TITULOS_DATA_BINDING WHERE ID_TEMPLATE = :IDT ORDER BY ID_BINDING DESC';
    qr.ParamByName('IDT').AsInteger := AIdTpl;
    try
      qr.Open;
      if not qr.Eof then
      begin
        CurrentBindingId := qr.FieldByName('ID_BINDING').AsInteger;
        Idx := cboDsTipo.Items.IndexOf(UpperCase(Trim(qr.FieldByName('FONTE_TIPO').AsString)));
        if Idx >= 0 then cboDsTipo.ItemIndex := Idx;
        edtDsRef.Text := qr.FieldByName('CAMINHO_OU_URL').AsString;
        edtJsonTit.Text := qr.FieldByName('CAMPO_TITULO').AsString;
        edtJsonSub.Text := qr.FieldByName('CAMPO_SUBTITULO').AsString;
        edtRefreshSec.Text := IntToStr(EnsureRange(qr.FieldByName('INTERVALO_MS').AsInteger div 1000, 2, 3600));
        chkAutoRefresh.Checked := UpperCase(Trim(qr.FieldByName('ATIVO').AsString)) = 'S';
      end
      else
        chkAutoRefresh.Checked := False;
      qr.Close;
    except
    end;
  finally
    qr.Free;
  end;
end;

procedure TDlgTitulosGC.SalvarBindingClick(Sender: TObject);
var
  qr: TIB_Query;
  IdTpl, IntMs: Integer;
begin
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  if lstTemplates.ItemIndex >= 0 then
    IdTpl := StrToIntDef(TemplateIds[lstTemplates.ItemIndex], CurrentPayload.TemplateId)
  else
    IdTpl := CurrentPayload.TemplateId;
  if IdTpl <= 0 then IdTpl := 1;
  IntMs := EnsureRange(StrToIntDef(edtRefreshSec.Text, 5), 2, 3600) * 1000;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    try
      if CurrentBindingId <= 0 then
      begin
        CurrentBindingId := dmDados.ObterProximoID('GEN_TITULOS_DATA_BINDING_ID');
        qr.SQL.Text :=
          'INSERT INTO TITULOS_DATA_BINDING (ID_BINDING, ID_TEMPLATE, FONTE_TIPO, CAMINHO_OU_URL, ' +
          '  CAMPO_CHAVE, CAMPO_TITULO, CAMPO_SUBTITULO, INTERVALO_MS, ATIVO, ULTIMO_VALOR) ' +
          'VALUES (:IDB, :IDT, :FT, :URL, '''', :CT, :CS, :INTV, :AT, :UV)';
      end
      else
      begin
        qr.SQL.Text :=
          'UPDATE TITULOS_DATA_BINDING SET ID_TEMPLATE = :IDT, FONTE_TIPO = :FT, CAMINHO_OU_URL = :URL, ' +
          '  CAMPO_TITULO = :CT, CAMPO_SUBTITULO = :CS, INTERVALO_MS = :INTV, ATIVO = :AT, ULTIMO_VALOR = :UV ' +
          'WHERE ID_BINDING = :IDB';
      end;
      qr.ParamByName('IDB').AsInteger := CurrentBindingId;
      qr.ParamByName('IDT').AsInteger := IdTpl;
      qr.ParamByName('FT').AsString := Copy(UpperCase(Trim(cboDsTipo.Text)), 1, 20);
      qr.ParamByName('URL').AsString := Copy(Trim(edtDsRef.Text), 1, 500);
      qr.ParamByName('CT').AsString := Copy(Trim(edtJsonTit.Text), 1, 80);
      qr.ParamByName('CS').AsString := Copy(Trim(edtJsonSub.Text), 1, 80);
      qr.ParamByName('INTV').AsInteger := IntMs;
      if chkAutoRefresh.Checked then qr.ParamByName('AT').AsString := 'S' else qr.ParamByName('AT').AsString := 'N';
      qr.ParamByName('UV').AsString := Copy(Trim(edtHeadline.Text), 1, 500);
      qr.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
      WebSucesso('Vinculo DataSource salvo com sucesso.');
    except
      on E: Exception do
        WebErro('Erro ao salvar DataBinding GT: ' + E.Message);
    end;
  finally
    qr.Free;
  end;
end;

procedure TDlgTitulosGC.ExcluirBindingClick(Sender: TObject);
var
  qr: TIB_Query;
begin
  if (CurrentBindingId <= 0) or (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    try
      qr.SQL.Text := 'DELETE FROM TITULOS_DATA_BINDING WHERE ID_BINDING = :IDB';
      qr.ParamByName('IDB').AsInteger := CurrentBindingId;
      qr.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
      CurrentBindingId := 0;
      chkAutoRefresh.Checked := False;
      WebSucesso('Vinculo DataSource removido.');
    except
    end;
  finally
    qr.Free;
  end;
end;

procedure TDlgTitulosGC.TemplateClick(Sender: TObject);
var
  IdTpl: Integer;
begin
  if lstTemplates.ItemIndex < 0 then Exit;
  IdTpl := StrToIntDef(TemplateIds[lstTemplates.ItemIndex], 0);
  if (IdTpl > 0) and CarregarTemplatePorId(IdTpl, CurrentPayload) then
  begin
    cboTipo.ItemIndex := Ord(CurrentPayload.Kind);
    cboAnim.ItemIndex := Ord(CurrentPayload.AnimStyle);
    if Trim(edtHeadline.Text) = '' then edtHeadline.Text := CurrentPayload.Headline;
    CarregarBindingDoTemplate(IdTpl);
    pbPreview.Invalidate;
  end;
end;

procedure TDlgTitulosGC.FieldsChange(Sender: TObject);
begin
  SyncPayloadFromUI;
  pbPreview.Invalidate;
end;

procedure TDlgTitulosGC.BuscarDataSourceClick(Sender: TObject);
var
  DsTipo, H, S, B: string;
  Silent: Boolean;
begin
  Silent := (Sender = nil);
  DsTipo := UpperCase(Trim(cboDsTipo.Text));
  H := '';
  S := '';
  B := '';
  if DsTipo = 'MANUAL' then Exit;

  if (DsTipo = 'BIBLIA') or (DsTipo = 'WMB_PARAGRAFOS') or (DsTipo = 'HINOS') or (DsTipo = 'DESTAQUES') then
  begin
    if ResolverDataSourceBibliaOuWmb(DsTipo, edtDsRef.Text, H, S, B) then
    begin
      edtHeadline.Text := H;
      edtSubhead.Text := S;
      if B <> '' then edtBadge.Text := B;
      SyncPayloadFromUI;
      pbPreview.Invalidate;
    end
    else if not Silent then
      WebAlerta('Nenhum registro encontrado no banco para a busca "' + edtDsRef.Text + '".');
  end
  else if DsTipo = 'TEXTO_TXT' then
  begin
    if ResolverDataSourceTextoTxt(edtDsRef.Text, 0, H, S) then
    begin
      edtHeadline.Text := H;
      edtSubhead.Text := S;
      SyncPayloadFromUI;
      pbPreview.Invalidate;
    end
    else if not Silent then
      WebAlerta('Nao foi possivel ler o arquivo TXT: ' + edtDsRef.Text);
  end
  else if (DsTipo = 'JSON_URL') or (DsTipo = 'RSS_URL') then
  begin
    if ResolverDataSourceUrlJsonOuRss(edtDsRef.Text, edtJsonTit.Text, edtJsonSub.Text, H, S) then
    begin
      edtHeadline.Text := H;
      edtSubhead.Text := S;
      SyncPayloadFromUI;
      pbPreview.Invalidate;
    end
    else if not Silent then
      WebAlerta('Falha ao consultar URL DataSource: ' + edtDsRef.Text);
  end;
end;

procedure TDlgTitulosGC.PuxarAtivoClick(Sender: TObject);
begin
  if SameText(Trim(cboDsTipo.Text), 'MANUAL') then
    cboDsTipo.ItemIndex := 3; // HINOS / Ativo
  edtDsRef.Text := '@ATIVO';
  BuscarDataSourceClick(Sender);
end;

procedure TDlgTitulosGC.TimerStartClick(Sender: TObject);
begin
  if TimerPreviewSec <= 0 then
    TimerPreviewSec := Max(10, StrToIntDef(edtTimerMin.Text, 5) * 60);
  TimerPrevRunning := not TimerPrevRunning;
  SyncPayloadFromUI;
  pbPreview.Invalidate;
end;

procedure TDlgTitulosGC.TimerResetClick(Sender: TObject);
begin
  TimerPrevRunning := False;
  TimerPreviewSec := Max(0, StrToIntDef(edtTimerMin.Text, 5) * 60);
  SyncPayloadFromUI;
  pbPreview.Invalidate;
end;

procedure TDlgTitulosGC.TimerTick(Sender: TObject);
var
  Canal: Integer;
  IntMs: DWORD;
begin
  if CurrentPayload.Kind = gtkTicker then
  begin
    TickerPrevPx := TickerPrevPx + 3.0;
    pbPreview.Invalidate;
  end
  else if (CurrentPayload.Kind = gtkTimer) and TimerPrevRunning then
  begin
    if TimerPreviewSec > 0 then Dec(TimerPreviewSec);
    pbPreview.Invalidate;
  end;

  if (chkAutoRefresh <> nil) and chkAutoRefresh.Checked and
     (not SameText(Trim(cboDsTipo.Text), 'MANUAL')) then
  begin
    IntMs := DWORD(EnsureRange(StrToIntDef(edtRefreshSec.Text, 5), 2, 3600) * 1000);
    if DWORD(GetTickCount - LastAutoRefreshTick) >= IntMs then
    begin
      LastAutoRefreshTick := GetTickCount;
      BuscarDataSourceClick(nil);
      Canal := cboCanal.ItemIndex + 1;
      if (Canal >= 1) and (Canal <= 4) and (FormExibicao <> nil) and
         FormExibicao.OverlayCanalAtivo(Canal) then
        FormExibicao.ExibirTituloOverlayGT(Canal, CurrentPayload);
    end;
  end;
end;

procedure TDlgTitulosGC.PaintPreview(Sender: TObject);
var
  R, BoxR: TRect;
begin
  R := pbPreview.ClientRect;
  pbPreview.Canvas.Brush.Color := SColorBg;
  pbPreview.Canvas.FillRect(R);

  // Moldura de palco 16:9 simulada
  pbPreview.Canvas.Pen.Color := RGB(51, 65, 85);
  pbPreview.Canvas.Brush.Color := RGB(15, 23, 42);
  pbPreview.Canvas.Rectangle(R);

  BoxR := Rect(14, (R.Bottom div 2) - 56, R.Right - 14, (R.Bottom div 2) + 56);
  SyncPayloadFromUI;
  RenderGtTitleToCanvas(pbPreview.Canvas, BoxR, CurrentPayload, TickerPrevPx, TimerPreviewSec);
end;

procedure TDlgTitulosGC.EnviarLiveClick(Sender: TObject);
var
  Canal: Integer;
begin
  SyncPayloadFromUI;
  Canal := cboCanal.ItemIndex + 1;
  if (Canal < 1) or (Canal > 4) then Canal := 3;
  if ProjectionManagerAtivo then
  begin
    if (FormExibicao <> nil) and FormExibicao.OverlayCanalAtivo(Canal) and
       SameText(FormExibicao.TituloOverlayCanal(Canal), CurrentPayload.Headline) then
      FormExibicao.ExibirTituloOverlayGT(Canal, CurrentPayload)
    else
      ProjectionManager.AlternarTituloOverlayGT(Canal, CurrentPayload);
  end
  else if FormExibicao <> nil then
    FormExibicao.ExibirTituloOverlayGT(Canal, CurrentPayload)
  else
  begin
    WebErro('Janela de exibicao nao inicializada.');
    Exit;
  end;
  WebSucesso(Format('Titulo GC enviado ao ar no Canal Overlay %d.', [Canal]));
end;

procedure TDlgTitulosGC.DesligarCanalClick(Sender: TObject);
var
  Canal: Integer;
begin
  Canal := cboCanal.ItemIndex + 1;
  if (Canal < 1) or (Canal > 4) then Canal := 3;
  if ProjectionManagerAtivo then
    ProjectionManager.DesativarOverlay(Canal)
  else if FormExibicao <> nil then
    FormExibicao.DesativarOverlayCanal(Canal);
end;

procedure TDlgTitulosGC.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Frm.ModalResult := mrCancel;
end;

procedure ExecutarDialogoTitulosGC;
var
  D: TDlgTitulosGC;
  Hdr, PnlLeft, PnlMid, PnlRight: TWebPanel;
begin
  D := TDlgTitulosGC.Create;
  try
    D.TemplateIds := TStringList.Create;
    D.CurrentPayload := DefaultGtTitlePayload(gtkLowerThird);
    D.CurrentPayload.Headline := 'Palavra da Noite - Tabernaculo da Fe';
    D.CurrentPayload.Subhead := 'Culto de Adoracao e Edificacao Crista';
    D.CurrentPayload.Badge := 'AO VIVO';
    D.TimerPreviewSec := 300;
    D.TimerPrevRunning := False;
    D.TickerPrevPx := 0.0;
    D.CurrentBindingId := 0;
    D.LastAutoRefreshTick := GetTickCount;

    D.Frm := CreateStudioForm('Editor de Titulos Dinamicos GT & DataSources (Overlay GC)', 980, 602, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      PnlLeft  := CreateStudioPanel(D.Frm, D.Frm, 14, 64, 240, 484, wprDarkPreview);
      PnlMid   := CreateStudioPanel(D.Frm, D.Frm, 264, 64, 372, 484, wprDarkPreview);
      PnlRight := CreateStudioPanel(D.Frm, D.Frm, 646, 64, 320, 484, wprDarkPreview);

      CreateStudioLabel(D.Frm, PnlLeft, 12, 12, 210, 'TEMPLATES DO BANCO (GT)', SColorSky, 8, True);
      D.lstTemplates := CreateDarkListBox(D.Frm, PnlLeft, 12, 32, 216, 260);
      CarregarTemplatesTitulos(D.lstTemplates.Items, D.TemplateIds);
      D.lstTemplates.OnClick := D.TemplateClick;

      CreateStudioLabel(D.Frm, PnlLeft, 12, 302, 210, 'CANAL DE OVERLAY', SColorMuted, 8, True);
      D.cboCanal := CreateStudioCombo(D.Frm, PnlLeft, 12, 322, 216);
      D.cboCanal.Items.Add('Overlay 1 (PIP Inf. Dir)');
      D.cboCanal.Items.Add('Overlay 2 (PIP Sup. Dir)');
      D.cboCanal.Items.Add('Overlay 3 (Lower-Third Padrao)');
      D.cboCanal.Items.Add('Overlay 4 (PIP Sup. Esq)');
      D.cboCanal.ItemIndex := 2;

      CreateStudioLabel(D.Frm, PnlLeft, 12, 360, 104, 'ESTILO GT', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlLeft, 122, 360, 104, 'ANIMACAO', SColorMuted, 8, True);
      D.cboTipo := CreateStudioCombo(D.Frm, PnlLeft, 12, 380, 104);
      D.cboTipo.Items.CommaText := 'LowerThird,Versiculo,WMB,Hino,Timer,Ticker,Aviso';
      D.cboTipo.ItemIndex := 0;
      D.cboTipo.OnChange := D.FieldsChange;

      D.cboAnim := CreateStudioCombo(D.Frm, PnlLeft, 122, 380, 106);
      D.cboAnim.Items.CommaText := 'SemAnim,Fade,SlideLeft,SlideUp,RevealBar';
      D.cboAnim.ItemIndex := 2;
      D.cboAnim.OnChange := D.FieldsChange;

      // Coluna Central: Textos + DataSources + Timer
      CreateStudioLabel(D.Frm, PnlMid, 12, 12, 340, 'TEXTO PRINCIPAL (HEADLINE)', SColorSky, 8, True);
      D.edtHeadline := CreateStudioEdit(D.Frm, PnlMid, 12, 32, 348, D.CurrentPayload.Headline);
      D.edtHeadline.OnChange := D.FieldsChange;

      CreateStudioLabel(D.Frm, PnlMid, 12, 68, 340, 'SUBTITULO / REFERENCIA (SUBHEAD)', SColorMuted, 8, True);
      D.edtSubhead := CreateStudioEdit(D.Frm, PnlMid, 12, 88, 348, D.CurrentPayload.Subhead);
      D.edtSubhead.OnChange := D.FieldsChange;

      CreateStudioLabel(D.Frm, PnlMid, 12, 124, 170, 'TAG / BADGE', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlMid, 194, 124, 160, 'AUTO-HIDE (SEG, 0=MANUAL)', SColorMuted, 8, True);
      D.edtBadge := CreateStudioEdit(D.Frm, PnlMid, 12, 144, 170, D.CurrentPayload.Badge);
      D.edtBadge.OnChange := D.FieldsChange;
      D.edtAutoHide := CreateStudioEdit(D.Frm, PnlMid, 194, 144, 166, '0');

      CreateStudioLabel(D.Frm, PnlMid, 12, 186, 340, 'DATASOURCE DINAMICO (DB / TXT / JSON / RSS)', SColorEmerald, 8, True);
      D.cboDsTipo := CreateStudioCombo(D.Frm, PnlMid, 12, 206, 130);
      D.cboDsTipo.Items.CommaText := 'MANUAL,BIBLIA,WMB_PARAGRAFOS,HINOS,DESTAQUES,TEXTO_TXT,JSON_URL,RSS_URL';
      D.cboDsTipo.ItemIndex := 1;
      D.edtDsRef := CreateStudioEdit(D.Frm, PnlMid, 148, 206, 212, 'Salmos 23', 'Busca, caminho .txt ou URL');

      CreateStudioLabel(D.Frm, PnlMid, 12, 244, 170, 'CAMPO JSON TITULO', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlMid, 192, 244, 168, 'CAMPO JSON SUBTITULO', SColorMuted, 8, True);
      D.edtJsonTit := CreateStudioEdit(D.Frm, PnlMid, 12, 264, 170, 'title');
      D.edtJsonSub := CreateStudioEdit(D.Frm, PnlMid, 192, 264, 168, 'subtitle');

      CreateStudioBtn(D.Frm, PnlMid, 12, 300, 214, 30, 'Buscar DataSource', wbsPrimary, D.BuscarDataSourceClick);
      CreateStudioBtn(D.Frm, PnlMid, 232, 300, 128, 30, '1-Clique: Ativo', wbsSuccess, D.PuxarAtivoClick);

      D.chkAutoRefresh := CreateStudioToggle(D.Frm, PnlMid, 12, 338, 126, 'Auto-Sync (s):', False);
      D.edtRefreshSec := CreateStudioEdit(D.Frm, PnlMid, 140, 336, 44, '5');
      CreateStudioBtn(D.Frm, PnlMid, 190, 336, 98, 28, 'Salvar Bind', wbsDarkSlate, D.SalvarBindingClick);
      CreateStudioBtn(D.Frm, PnlMid, 294, 336, 66, 28, 'Excluir', wbsDarkDanger, D.ExcluirBindingClick);

      CreateStudioLabel(D.Frm, PnlMid, 12, 378, 340, 'CRONOMETRO / TIMER REGRESSIVO', SColorAmber, 8, True);
      CreateStudioLabel(D.Frm, PnlMid, 12, 400, 70, 'Minutos:', SColorMuted, 8, False);
      D.edtTimerMin := CreateStudioEdit(D.Frm, PnlMid, 72, 396, 60, '5');
      CreateStudioBtn(D.Frm, PnlMid, 140, 394, 114, 30, 'Iniciar/Pausar', wbsWarning, D.TimerStartClick);
      CreateStudioBtn(D.Frm, PnlMid, 260, 394, 100, 30, 'Zerar', wbsDarkSlate, D.TimerResetClick);

      // Coluna Direita: Preview + Botoes ao Vivo
      CreateStudioLabel(D.Frm, PnlRight, 12, 12, 290, 'PREVIEW GDI+ 32BPP ALPHA', SColorSky, 8, True);
      D.pbPreview := TPaintBox.Create(D.Frm);
      D.pbPreview.Parent := PnlRight;
      D.pbPreview.SetBounds(12, 34, 296, 326);
      D.pbPreview.OnPaint := D.PaintPreview;

      CreateStudioBtn(D.Frm, PnlRight, 12, 378, 296, 38, 'Enviar para Overlay (Live)', wbsSuccess, D.EnviarLiveClick);
      CreateStudioBtn(D.Frm, PnlRight, 12, 424, 296, 36, 'Desligar Canal Overlay', wbsDarkDanger, D.DesligarCanalClick);
      CreateStudioBtn(D.Frm, D.Frm, 846, 556, 120, 34, 'Fechar', wbsDarkSlate).ModalResult := mrCancel;

      D.tmrPrev := TTimer.Create(D.Frm);
      D.tmrPrev.Interval := 1000;
      D.tmrPrev.OnTimer := D.TimerTick;
      D.tmrPrev.Enabled := True;

      D.Frm.ShowModal;
    finally
      D.TemplateIds.Free;
      D.Frm.Free;
    end;
  finally
    D.Free;
  end;
end;

{==============================================================================
  3. MODAL: STREAMING RTMP/SRT & GRAVACAO MP4/MKV
 ==============================================================================}
type
  TDlgStreamRec = class
  public
    Frm: TForm;
    MonitorIdx: Integer;
    Perfis: TStreamProfileArray;
    lstPerfis: TListBox;
    edtNome, edtUrl, edtKey, edtKbps, edtAudioKbps, edtFps: TWebEdit;
    edtLarg, edtAlt, edtFolder: TWebEdit;
    cboProto, cboPreset, cboHw, cboFmt, cboAudioDev: TWebComboBox;
    chkDualRec: TWebToggle;
    lblHwInfo, lblStatus, lblMetrics: TWebLabel;
    btnStart, btnStop: TWebButton;
    tmrStats: TTimer;
    procedure RecarregarPerfis;
    procedure SelectPerfil(Sender: TObject);
    procedure NovoPerfilClick(Sender: TObject);
    procedure SalvarPerfilClick(Sender: TObject);
    procedure ExcluirPerfilClick(Sender: TObject);
    procedure DetectarHwClick(Sender: TObject);
    procedure BrowsePastaClick(Sender: TObject);
    procedure IniciarClick(Sender: TObject);
    procedure PararClick(Sender: TObject);
    procedure OnStatsTimer(Sender: TObject);
    procedure FormToPerfil(var P: TStreamProfileInfo);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

procedure TDlgStreamRec.RecarregarPerfis;
var
  I: Integer;
begin
  StreamRecorderEngine.ListarPerfisDoBanco(Perfis);
  lstPerfis.Items.Clear;
  for I := 0 to High(Perfis) do
    lstPerfis.Items.Add(Format('%s [%s]', [Perfis[I].Nome, Perfis[I].Protocolo]));
  if lstPerfis.Items.Count > 0 then
  begin
    lstPerfis.ItemIndex := 0;
    SelectPerfil(nil);
  end;
end;

procedure TDlgStreamRec.SelectPerfil(Sender: TObject);
var
  I, Idx: Integer;
begin
  I := lstPerfis.ItemIndex;
  if (I < 0) or (I > High(Perfis)) then Exit;
  edtNome.Text := Perfis[I].Nome;
  Idx := cboProto.Items.IndexOf(UpperCase(Trim(Perfis[I].Protocolo)));
  if Idx >= 0 then cboProto.ItemIndex := Idx else cboProto.ItemIndex := 0;
  edtUrl.Text := Perfis[I].ServerUrl;
  edtKey.Text := Perfis[I].StreamKey;
  edtKbps.Text := IntToStr(Perfis[I].VideoKbps);
  edtAudioKbps.Text := IntToStr(Perfis[I].AudioKbps);
  edtFps.Text := IntToStr(Perfis[I].Fps);
  edtLarg.Text := IntToStr(Perfis[I].Largura);
  edtAlt.Text := IntToStr(Perfis[I].Altura);
  Idx := cboPreset.Items.IndexOf(Perfis[I].PresetEncoder);
  if Idx >= 0 then cboPreset.ItemIndex := Idx else cboPreset.ItemIndex := 2;
  edtFolder.Text := Perfis[I].RecordFolder;
  Idx := cboFmt.Items.IndexOf(LowerCase(Perfis[I].RecordFormat));
  if Idx >= 0 then cboFmt.ItemIndex := Idx else cboFmt.ItemIndex := 0;
  Idx := cboHw.Items.IndexOf(LowerCase(Trim(Perfis[I].HwEncoder)));
  if Idx >= 0 then cboHw.ItemIndex := Idx;
end;

procedure TDlgStreamRec.FormToPerfil(var P: TStreamProfileInfo);
var
  Sel: Integer;
begin
  FillChar(P, SizeOf(P), 0);
  Sel := lstPerfis.ItemIndex;
  if (Sel >= 0) and (Sel <= High(Perfis)) then
    P.IdPerfil := Perfis[Sel].IdPerfil;
  P.Nome := Trim(edtNome.Text);
  if P.Nome = '' then P.Nome := 'Perfil Broadcast';
  P.Protocolo := Trim(cboProto.Text);
  if P.Protocolo = '' then P.Protocolo := 'FILE';
  P.ServerUrl := Trim(edtUrl.Text);
  P.StreamKey := Trim(edtKey.Text);
  P.VideoKbps := StrToIntDef(edtKbps.Text, 4500);
  P.AudioKbps := StrToIntDef(edtAudioKbps.Text, 160);
  P.Fps := StrToIntDef(edtFps.Text, 30);
  P.Largura := StrToIntDef(edtLarg.Text, 1920);
  P.Altura := StrToIntDef(edtAlt.Text, 1080);
  P.PresetEncoder := Trim(cboPreset.Text);
  P.HwEncoder := Trim(cboHw.Text);
  P.RecordFolder := Trim(edtFolder.Text);
  P.RecordFormat := Trim(cboFmt.Text);
  P.Ativo := True;
end;

procedure TDlgStreamRec.NovoPerfilClick(Sender: TObject);
begin
  lstPerfis.ItemIndex := -1;
  edtNome.Text := 'Novo Perfil Culto';
  cboProto.ItemIndex := 0;
  edtUrl.Text := '';
  edtKey.Text := '';
  edtKbps.Text := '4500';
  edtAudioKbps.Text := '160';
  edtFps.Text := '30';
  edtLarg.Text := '1920';
  edtAlt.Text := '1080';
  edtFolder.Text := G_VMixCfg.RecordFolder;
end;

procedure TDlgStreamRec.SalvarPerfilClick(Sender: TObject);
var
  P: TStreamProfileInfo;
  AudSel: string;
begin
  FormToPerfil(P);
  G_VMixCfg.StreamHwEncoder := Trim(cboHw.Text);
  AudSel := Trim(cboAudioDev.Text);
  if SameText(AudSel, '(Silencio / anullsrc)') then
    G_VMixCfg.StreamAudioDevice := 'NONE'
  else
    G_VMixCfg.StreamAudioDevice := AudSel;
  G_VMixCfg.RecordFolder := P.RecordFolder;
  G_VMixCfg.RecordFormat := P.RecordFormat;
  dmDados.SalvarConfigVMixIni;

  if StreamRecorderEngine.SalvarPerfilNoBanco(P) then
  begin
    RecarregarPerfis;
    WebSucesso('Perfil de Streaming/Gravacao salvo com sucesso.');
  end
  else
    WebErro('Falha ao gravar perfil no banco Firebird.');
end;

procedure TDlgStreamRec.ExcluirPerfilClick(Sender: TObject);
var
  Sel: Integer;
begin
  Sel := lstPerfis.ItemIndex;
  if (Sel < 0) or (Sel > High(Perfis)) then Exit;
  if WebConfirmarExclusao('Excluir Perfil', 'Deseja excluir "' + Perfis[Sel].Nome + '"?') then
  begin
    StreamRecorderEngine.ExcluirPerfilNoBanco(Perfis[Sel].IdPerfil);
    RecarregarPerfis;
  end;
end;

procedure TDlgStreamRec.DetectarHwClick(Sender: TObject);
var
  Enc: string;
begin
  Enc := StreamRecorderEngine.DetectarHardwareEncoders;
  lblHwInfo.Caption := 'FFmpeg Encoders: ' + Enc;
end;

procedure TDlgStreamRec.BrowsePastaClick(Sender: TObject);
var
  Dir: string;
begin
  Dir := edtFolder.Text;
  if SelectDirectory('Selecione a pasta de gravacao MP4/MKV:', '', Dir) then
    edtFolder.Text := Dir;
end;

procedure TDlgStreamRec.IniciarClick(Sender: TObject);
var
  P: TStreamProfileInfo;
  AudioDev: string;
  T: TStreamTelemetry;
begin
  FormToPerfil(P);
  G_VMixCfg.StreamHwEncoder := Trim(cboHw.Text);
  AudioDev := Trim(cboAudioDev.Text);
  if SameText(AudioDev, '(Silencio / anullsrc)') then
  begin
    AudioDev := '';
    G_VMixCfg.StreamAudioDevice := 'NONE';
  end
  else
    G_VMixCfg.StreamAudioDevice := AudioDev;
  if dmDados <> nil then
    dmDados.SalvarConfigVMixIni;

  if StreamRecorderEngine.IniciarGravacaoOuStream(P, MonitorIdx, AudioDev, chkDualRec.Checked) then
  begin
    OnStatsTimer(nil);
    WebSucesso('Captura FFmpeg iniciada em segundo plano (' + P.Protocolo + ').');
  end
  else
  begin
    T := StreamRecorderEngine.ObterTelemetria;
    WebErro('Nao foi possivel iniciar FFmpeg: ' + T.LastError);
  end;
end;

procedure TDlgStreamRec.PararClick(Sender: TObject);
begin
  StreamRecorderEngine.Parar;
  OnStatsTimer(nil);
end;

procedure TDlgStreamRec.OnStatsTimer(Sender: TObject);
var
  T: TStreamTelemetry;
begin
  T := StreamRecorderEngine.ObterTelemetria;
  if T.Active then
  begin
    lblStatus.Font.Color := SColorRose;
    lblStatus.Caption := Format('AO VIVO [%s] - %s', [T.Mode, T.OutputTarget]);
    btnStart.Enabled := False;
    btnStop.Enabled := True;
  end
  else
  begin
    lblStatus.Font.Color := SColorMuted;
    if T.LastError <> '' then
      lblStatus.Caption := 'PARADO - ' + T.LastError
    else
      lblStatus.Caption := 'PARADO / AGUARDANDO INICIO';
    btnStart.Enabled := True;
    btnStop.Enabled := False;
  end;
  lblMetrics.Caption := Format('FPS: %.1f  |  Bitrate: %.0f kbps  |  Tempo: %ds  |  Drop: %d',
    [T.Fps, T.BitrateKbps, T.ElapsedSec, T.DroppedFrames]);
end;

procedure TDlgStreamRec.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Frm.ModalResult := mrCancel;
end;

procedure ExecutarDialogoStreamRec(AMonitorIdx: Integer);
var
  D: TDlgStreamRec;
  Hdr, PnlLeft, PnlRight, PnlTel: TWebPanel;
  CapDevs: TWasapiDeviceArray;
  MicDevs: TCaptureDeviceArray;
  I, Idx: Integer;
begin
  D := TDlgStreamRec.Create;
  try
    D.MonitorIdx := AMonitorIdx;
    D.Frm := CreateStudioForm('Streaming RTMP / RTMPS / SRT & Gravacao MP4 / MKV (FFmpeg)', 920, 580, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      PnlLeft  := CreateStudioPanel(D.Frm, D.Frm, 14, 64, 240, 412, wprDarkPreview);
      PnlRight := CreateStudioPanel(D.Frm, D.Frm, 264, 64, 642, 412, wprDarkPreview);
      PnlTel   := CreateStudioPanel(D.Frm, D.Frm, 14, 486, 892, 82, wprCockpitHeader);

      CreateStudioLabel(D.Frm, PnlLeft, 12, 12, 210, 'PERFIS SALVOS', SColorSky, 8, True);
      D.lstPerfis := CreateDarkListBox(D.Frm, PnlLeft, 12, 32, 216, 290);
      D.lstPerfis.OnClick := D.SelectPerfil;

      CreateStudioBtn(D.Frm, PnlLeft, 12, 330, 104, 30, '+ Novo', wbsDarkSlate, D.NovoPerfilClick);
      CreateStudioBtn(D.Frm, PnlLeft, 122, 330, 106, 30, 'Excluir', wbsDarkDanger, D.ExcluirPerfilClick);
      CreateStudioBtn(D.Frm, PnlLeft, 12, 368, 216, 32, 'Salvar Perfil no Banco', wbsPrimary, D.SalvarPerfilClick);

      // Campos de Config do Perfil
      CreateStudioLabel(D.Frm, PnlRight, 14, 12, 260, 'NOME DO PERFIL', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlRight, 290, 12, 140, 'PROTOCOLO / SAIDA', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlRight, 444, 12, 180, 'ENCODER HARDWARE', SColorMuted, 8, True);
      D.edtNome := CreateStudioEdit(D.Frm, PnlRight, 14, 30, 266, '');
      D.cboProto := CreateStudioCombo(D.Frm, PnlRight, 290, 30, 140);
      D.cboProto.Items.CommaText := 'FILE,RTMP,RTMPS,SRT';
      D.cboHw := CreateStudioCombo(D.Frm, PnlRight, 444, 30, 184);
      D.cboHw.Items.CommaText := 'auto,libx264,h264_nvenc,h264_qsv,h264_amf';
      Idx := D.cboHw.Items.IndexOf(LowerCase(Trim(G_VMixCfg.StreamHwEncoder)));
      if Idx >= 0 then D.cboHw.ItemIndex := Idx else D.cboHw.ItemIndex := 0;

      CreateStudioLabel(D.Frm, PnlRight, 14, 68, 360, 'SERVIDOR URL (RTMP/RTMPS/SRT)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlRight, 388, 68, 240, 'CHAVE DE TRANSMISSAO (STREAM KEY)', SColorMuted, 8, True);
      D.edtUrl := CreateStudioEdit(D.Frm, PnlRight, 14, 86, 362, '');
      D.edtKey := CreateStudioEdit(D.Frm, PnlRight, 388, 86, 240, '', 'Oculta', True);

      CreateStudioLabel(D.Frm, PnlRight, 14, 124, 90, 'VIDEO KBPS', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlRight, 114, 124, 90, 'AUDIO KBPS', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlRight, 214, 124, 70, 'FPS', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlRight, 294, 124, 80, 'LARGURA', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlRight, 384, 124, 80, 'ALTURA', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlRight, 474, 124, 150, 'PRESET ENCODER', SColorMuted, 8, True);

      D.edtKbps := CreateStudioEdit(D.Frm, PnlRight, 14, 142, 90, '4500');
      D.edtAudioKbps := CreateStudioEdit(D.Frm, PnlRight, 114, 142, 90, '160');
      D.edtFps := CreateStudioEdit(D.Frm, PnlRight, 214, 142, 70, '30');
      D.edtLarg := CreateStudioEdit(D.Frm, PnlRight, 294, 142, 80, '1920');
      D.edtAlt := CreateStudioEdit(D.Frm, PnlRight, 384, 142, 80, '1080');
      D.cboPreset := CreateStudioCombo(D.Frm, PnlRight, 474, 142, 154);
      D.cboPreset.Items.CommaText := 'ultrafast,superfast,veryfast,fast,medium';
      D.cboPreset.ItemIndex := 2;

      CreateStudioLabel(D.Frm, PnlRight, 14, 182, 410, 'PASTA DE GRAVACAO LOCAL', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlRight, 504, 182, 120, 'FORMATO', SColorMuted, 8, True);
      D.edtFolder := CreateStudioEdit(D.Frm, PnlRight, 14, 200, 412, G_VMixCfg.RecordFolder);
      CreateStudioBtn(D.Frm, PnlRight, 432, 200, 64, 30, '...', wbsDarkSlate, D.BrowsePastaClick);
      D.cboFmt := CreateStudioCombo(D.Frm, PnlRight, 504, 200, 124);
      D.cboFmt.Items.CommaText := 'mp4,mkv';
      D.cboFmt.ItemIndex := 0;

      CreateStudioLabel(D.Frm, PnlRight, 14, 240, 360, 'DISPOSITIVO DE AUDIO DSHOW (CAPTURA AO VIVO)', SColorMuted, 8, True);
      D.cboAudioDev := CreateStudioCombo(D.Frm, PnlRight, 14, 258, 360);
      D.cboAudioDev.Items.Add('(Silencio / anullsrc)');
      ListarMicrofonesDirectShow(MicDevs);
      for I := 0 to High(MicDevs) do
        if D.cboAudioDev.Items.IndexOf(MicDevs[I].FriendlyName) < 0 then
          D.cboAudioDev.Items.Add(MicDevs[I].FriendlyName);
      AudioMixerEngine.ListarDispositivos(True, CapDevs);
      for I := 0 to High(CapDevs) do
        if D.cboAudioDev.Items.IndexOf(CapDevs[I].FriendlyName) < 0 then
          D.cboAudioDev.Items.Add(CapDevs[I].FriendlyName);
      if SameText(Trim(G_VMixCfg.StreamAudioDevice), 'NONE') then
        D.cboAudioDev.ItemIndex := 0
      else
      begin
        Idx := D.cboAudioDev.Items.IndexOf(Trim(G_VMixCfg.StreamAudioDevice));
        if Idx >= 0 then
          D.cboAudioDev.ItemIndex := Idx
        else if D.cboAudioDev.Items.Count > 1 then
          D.cboAudioDev.ItemIndex := 1
        else
          D.cboAudioDev.ItemIndex := 0;
      end;

      D.chkDualRec := CreateStudioToggle(D.Frm, PnlRight, 388, 260, 240, 'Gravar MP4 Local Simultaneo (tee)', True);

      D.lblHwInfo := CreateStudioLabel(D.Frm, PnlRight, 14, 306, 460, 'Clique para sondar aceleradores NVENC / QSV / AMF', SColorMuted, 8, False);
      CreateStudioBtn(D.Frm, PnlRight, 478, 300, 150, 30, 'Detectar GPU Encoders', wbsDarkSlate, D.DetectarHwClick);

      CreateStudioLabel(D.Frm, PnlRight, 14, 344, 600,
        Format('Monitor de Destino Capturado: Display %d (via FFmpeg gdigrab)', [AMonitorIdx + 1]), SColorSky, 8, True);

      // Telemetria Inferior
      D.lblStatus := CreateStudioLabel(D.Frm, PnlTel, 14, 10, 560, 'PARADO', SColorMuted, 9, True);
      D.lblMetrics := CreateStudioLabel(D.Frm, PnlTel, 14, 38, 560, 'FPS: 0.0  |  Bitrate: 0 kbps  |  Tempo: 0s  |  Drop: 0', SColorText, 9, False);

      D.btnStart := CreateStudioBtn(D.Frm, PnlTel, 586, 16, 130, 44, 'INICIAR', wbsSuccess, D.IniciarClick);
      D.btnStop  := CreateStudioBtn(D.Frm, PnlTel, 722, 16, 86, 44, 'PARAR', wbsDanger, D.PararClick);
      CreateStudioBtn(D.Frm, PnlTel, 814, 16, 68, 44, 'Fechar', wbsDarkSlate).ModalResult := mrCancel;

      D.RecarregarPerfis;
      D.OnStatsTimer(nil);

      D.tmrStats := TTimer.Create(D.Frm);
      D.tmrStats.Interval := 500;
      D.tmrStats.OnTimer := D.OnStatsTimer;
      D.tmrStats.Enabled := True;

      D.Frm.ShowModal;
    finally
      D.Frm.Free;
    end;
  finally
    D.Free;
  end;
end;

{==============================================================================
  4. MODAL: MULTIVIEW COMPOSITOR (10 CAMADAS + CHROMA + CROP)
 ==============================================================================}
type
  TDlgMultiView = class
  public
    Frm: TForm;
    Preset: TMultiViewPreset;
    ActivePresetId: Integer;
    PresetMvIds: TStringList;
    MatIds: array of Integer;
    MatTitulos: array of string;
    MatCaminhos: array of string;
    MatTipos: array of string;
    cboPresetMv: TWebComboBox;
    edtPresetNomeMv: TWebEdit;
    cboSlot: TWebComboBox;
    chkVisivel, chkChroma: TWebToggle;
    cboInput, cboChromaCor: TWebComboBox;
    edtX, edtY, edtW, edtH, edtCropL, edtCropT, edtTol: TWebEdit;
    pbSchema: TPaintBox;
    FLoadingUI: Boolean;
    procedure RecarregarListaPresetsMv(ASelectId: Integer = 0);
    procedure PresetMvChanged(Sender: TObject);
    procedure NovoPresetClick(Sender: TObject);
    procedure ExcluirPresetClick(Sender: TObject);
    procedure CarregarMaterias;
    procedure SlotToUI;
    procedure UIToSlot(Sender: TObject);
    procedure SlotChanged(Sender: TObject);
    procedure QuickDualClick(Sender: TObject);
    procedure QuickPipClick(Sender: TObject);
    procedure QuickQuadClick(Sender: TObject);
    procedure QuickResetClick(Sender: TObject);
    procedure PaintSchema(Sender: TObject);
    procedure SalvarClick(Sender: TObject);
    procedure AtivarLiveClick(Sender: TObject);
    procedure DesativarLiveClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

procedure TDlgMultiView.CarregarMaterias;
var
  qr: TIB_Query;
  N: Integer;
begin
  cboInput.Items.Clear;
  cboInput.Items.Add('(Sem fonte atribuida)');
  SetLength(MatIds, 0);
  SetLength(MatTitulos, 0);
  SetLength(MatCaminhos, 0);
  SetLength(MatTipos, 0);

  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'SELECT ID_MATERIA, TITULO, TIPO, CAMINHO_ARQUIVO FROM MATERIAS ORDER BY ORDEM, ID_MATERIA';
    qr.Open;
    N := 0;
    while not qr.Eof do
    begin
      SetLength(MatIds, N + 1);
      SetLength(MatTitulos, N + 1);
      SetLength(MatCaminhos, N + 1);
      SetLength(MatTipos, N + 1);
      MatIds[N] := qr.FieldByName('ID_MATERIA').AsInteger;
      MatTitulos[N] := qr.FieldByName('TITULO').AsString;
      MatTipos[N] := qr.FieldByName('TIPO').AsString;
      MatCaminhos[N] := qr.FieldByName('CAMINHO_ARQUIVO').AsString;
      cboInput.Items.Add(Format('#%d - %s', [MatIds[N], MatTitulos[N]]));
      Inc(N);
      qr.Next;
    end;
    qr.Close;
  finally
    qr.Free;
  end;
end;

procedure TDlgMultiView.SlotToUI;
var
  Idx, I, FoundCombo: Integer;
begin
  Idx := EnsureRange(cboSlot.ItemIndex, 0, VMIX_MULTIVIEW_MAX_LAYERS - 1);
  FLoadingUI := True;
  try
    chkVisivel.Checked := Preset[Idx].Enabled;
    FoundCombo := 0;
    for I := 0 to High(MatIds) do
      if MatIds[I] = Preset[Idx].InputId then
      begin
        FoundCombo := I + 1;
        Break;
      end;
    cboInput.ItemIndex := FoundCombo;

    edtX.Text := Format('%.2f', [Preset[Idx].PosX]);
    edtY.Text := Format('%.2f', [Preset[Idx].PosY]);
    edtW.Text := Format('%.2f', [Preset[Idx].Width]);
    edtH.Text := Format('%.2f', [Preset[Idx].Height]);
    edtCropL.Text := Format('%.2f', [Preset[Idx].CropL]);
    edtCropT.Text := Format('%.2f', [Preset[Idx].CropT]);
    chkChroma.Checked := Preset[Idx].ChromaActive;
    edtTol.Text := IntToStr(Preset[Idx].ChromaTolerance);
    if Preset[Idx].ChromaColor = TColor(RGB(0, 64, 192)) then
      cboChromaCor.ItemIndex := 1
    else if Preset[Idx].ChromaColor = TColor(RGB(0, 0, 0)) then
      cboChromaCor.ItemIndex := 2
    else
      cboChromaCor.ItemIndex := 0;
  finally
    FLoadingUI := False;
  end;
  pbSchema.Invalidate;
end;

procedure TDlgMultiView.UIToSlot(Sender: TObject);
var
  Idx, MatPos: Integer;
begin
  if FLoadingUI then Exit;
  Idx := EnsureRange(cboSlot.ItemIndex, 0, VMIX_MULTIVIEW_MAX_LAYERS - 1);
  Preset[Idx].Enabled := chkVisivel.Checked;
  MatPos := cboInput.ItemIndex - 1;
  if (MatPos >= 0) and (MatPos <= High(MatIds)) then
    Preset[Idx].InputId := MatIds[MatPos]
  else
    Preset[Idx].InputId := 0;

  Preset[Idx].PosX := EnsureRange(SafeStrToFloatDef(edtX.Text, Preset[Idx].PosX), 0.0, 0.95);
  Preset[Idx].PosY := EnsureRange(SafeStrToFloatDef(edtY.Text, Preset[Idx].PosY), 0.0, 0.95);
  Preset[Idx].Width := EnsureRange(SafeStrToFloatDef(edtW.Text, Preset[Idx].Width), 0.05, 1.0);
  Preset[Idx].Height := EnsureRange(SafeStrToFloatDef(edtH.Text, Preset[Idx].Height), 0.05, 1.0);
  Preset[Idx].CropL := EnsureRange(SafeStrToFloatDef(edtCropL.Text, 0.0), 0.0, 0.45);
  Preset[Idx].CropT := EnsureRange(SafeStrToFloatDef(edtCropT.Text, 0.0), 0.0, 0.45);
  Preset[Idx].ChromaActive := chkChroma.Checked;
  Preset[Idx].ChromaTolerance := EnsureRange(StrToIntDef(edtTol.Text, 48), 5, 220);
  case cboChromaCor.ItemIndex of
    1: Preset[Idx].ChromaColor := RGB(0, 64, 192);
    2: Preset[Idx].ChromaColor := RGB(0, 0, 0);
  else
    Preset[Idx].ChromaColor := RGB(0, 177, 64);
  end;
  pbSchema.Invalidate;
end;

procedure TDlgMultiView.SlotChanged(Sender: TObject);
begin
  SlotToUI;
end;

procedure TDlgMultiView.QuickDualClick(Sender: TObject);
begin
  InitDefaultMultiViewPreset(Preset);
  Preset[0].Enabled := True; Preset[0].PosX := 0.02; Preset[0].PosY := 0.10; Preset[0].Width := 0.47; Preset[0].Height := 0.80;
  Preset[1].Enabled := True; Preset[1].PosX := 0.51; Preset[1].PosY := 0.10; Preset[1].Width := 0.47; Preset[1].Height := 0.80;
  SlotToUI;
end;

procedure TDlgMultiView.QuickPipClick(Sender: TObject);
begin
  InitDefaultMultiViewPreset(Preset);
  Preset[0].Enabled := True; Preset[0].PosX := 0.00; Preset[0].PosY := 0.00; Preset[0].Width := 1.00; Preset[0].Height := 1.00;
  Preset[1].Enabled := True; Preset[1].PosX := 0.68; Preset[1].PosY := 0.64; Preset[1].Width := 0.29; Preset[1].Height := 0.30;
  SlotToUI;
end;

procedure TDlgMultiView.QuickQuadClick(Sender: TObject);
begin
  InitDefaultMultiViewPreset(Preset);
  Preset[0].Enabled := True; Preset[0].PosX := 0.01; Preset[0].PosY := 0.02; Preset[0].Width := 0.48; Preset[0].Height := 0.47;
  Preset[1].Enabled := True; Preset[1].PosX := 0.51; Preset[1].PosY := 0.02; Preset[1].Width := 0.48; Preset[1].Height := 0.47;
  Preset[2].Enabled := True; Preset[2].PosX := 0.01; Preset[2].PosY := 0.51; Preset[2].Width := 0.48; Preset[2].Height := 0.47;
  Preset[3].Enabled := True; Preset[3].PosX := 0.51; Preset[3].PosY := 0.51; Preset[3].Width := 0.48; Preset[3].Height := 0.47;
  SlotToUI;
end;

procedure TDlgMultiView.QuickResetClick(Sender: TObject);
begin
  InitDefaultMultiViewPreset(Preset);
  SlotToUI;
end;

procedure TDlgMultiView.PaintSchema(Sender: TObject);
var
  Bmp: TBitmap;
  DummyBmps: array[0..VMIX_MULTIVIEW_MAX_LAYERS - 1] of TBitmap;
  Legs: array[0..VMIX_MULTIVIEW_MAX_LAYERS - 1] of string;
  I, J: Integer;
begin
  for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
    DummyBmps[I] := nil;
  Bmp := TBitmap.Create;
  try
    Bmp.Width := Max(32, pbSchema.Width);
    Bmp.Height := Max(32, pbSchema.Height);
    for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
    begin
      Legs[I] := Format('Camada %d', [I + 1]);
      for J := 0 to High(MatIds) do
        if MatIds[J] = Preset[I].InputId then
        begin
          Legs[I] := Format('L%d: %s', [I + 1, Copy(MatTitulos[J], 1, 22)]);
          if Preset[I].Enabled and (FormMaterias <> nil) then
          begin
            DummyBmps[I] := TBitmap.Create;
            if not FormMaterias.CopiarAmostraEntradaParaBitmap(MatIds[J], MatCaminhos[J], MatTipos[J], DummyBmps[I]) then
              FreeAndNil(DummyBmps[I]);
          end;
          Break;
        end;
    end;
    TMultiViewCompositor.RenderizarParaBitmap(Bmp, Preset, DummyBmps, Legs);
    pbSchema.Canvas.Draw(0, 0, Bmp);
  finally
    for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
      FreeAndNil(DummyBmps[I]);
    Bmp.Free;
  end;
end;

function ExtrairNomePresetMultiView(const AItemText: string): string;
var
  P: Integer;
begin
  P := Pos(' - ', AItemText);
  if P > 0 then
    Result := Trim(Copy(AItemText, P + 3, MaxInt))
  else
    Result := Trim(AItemText);
end;

procedure TDlgMultiView.RecarregarListaPresetsMv(ASelectId: Integer);
var
  AlvoId, I, FoundIdx: Integer;
begin
  if (cboPresetMv = nil) or (PresetMvIds = nil) then Exit;
  AlvoId := ASelectId;
  if AlvoId <= 0 then
    AlvoId := Max(1, ActivePresetId);

  FLoadingUI := True;
  try
    TMultiViewCompositor.ListarPresetsNoBanco(cboPresetMv.Items, PresetMvIds);
    if cboPresetMv.Items.Count = 0 then
    begin
      cboPresetMv.Items.Add('#1 - MultiView Padrao');
      PresetMvIds.Add('1');
    end;
    FoundIdx := 0;
    for I := 0 to PresetMvIds.Count - 1 do
      if StrToIntDef(PresetMvIds[I], 0) = AlvoId then
      begin
        FoundIdx := I;
        Break;
      end;
    cboPresetMv.ItemIndex := FoundIdx;
    ActivePresetId := StrToIntDef(PresetMvIds[FoundIdx], 1);
    if edtPresetNomeMv <> nil then
      edtPresetNomeMv.Text := ExtrairNomePresetMultiView(cboPresetMv.Items[FoundIdx]);
  finally
    FLoadingUI := False;
  end;
end;

procedure TDlgMultiView.PresetMvChanged(Sender: TObject);
var
  Idx: Integer;
begin
  if FLoadingUI or (cboPresetMv = nil) or (PresetMvIds = nil) then Exit;
  Idx := cboPresetMv.ItemIndex;
  if (Idx < 0) or (Idx >= PresetMvIds.Count) then Exit;
  ActivePresetId := StrToIntDef(PresetMvIds[Idx], 1);
  if edtPresetNomeMv <> nil then
    edtPresetNomeMv.Text := ExtrairNomePresetMultiView(cboPresetMv.Items[Idx]);
  TMultiViewCompositor.CarregarPresetDoBanco(ActivePresetId, Preset);
  SlotToUI;
end;

procedure TDlgMultiView.NovoPresetClick(Sender: TObject);
var
  I, MaxId: Integer;
  Nome: string;
begin
  MaxId := 1;
  if PresetMvIds <> nil then
    for I := 0 to PresetMvIds.Count - 1 do
      MaxId := Max(MaxId, StrToIntDef(PresetMvIds[I], 1));
  ActivePresetId := MaxId + 1;
  Nome := Format('MultiView %d', [ActivePresetId]);
  if edtPresetNomeMv <> nil then
    edtPresetNomeMv.Text := Nome;
  InitDefaultMultiViewPreset(Preset);
  TMultiViewCompositor.SalvarPresetNoBanco(ActivePresetId, Nome, Preset);
  RecarregarListaPresetsMv(ActivePresetId);
  SlotToUI;
end;

procedure TDlgMultiView.ExcluirPresetClick(Sender: TObject);
begin
  if ActivePresetId <= 1 then
  begin
    WebAlerta('O preset #1 (MultiView Padrao) nao pode ser excluido.');
    Exit;
  end;
  TMultiViewCompositor.ExcluirPresetNoBanco(ActivePresetId);
  ActivePresetId := 1;
  TMultiViewCompositor.CarregarPresetDoBanco(1, Preset);
  RecarregarListaPresetsMv(1);
  SlotToUI;
end;

procedure TDlgMultiView.SalvarClick(Sender: TObject);
var
  Nome: string;
begin
  UIToSlot(nil);
  if ActivePresetId <= 0 then ActivePresetId := 1;
  Nome := '';
  if edtPresetNomeMv <> nil then
    Nome := Trim(edtPresetNomeMv.Text);
  if Nome = '' then
    Nome := Format('MultiView %d', [ActivePresetId]);
  TMultiViewCompositor.SalvarPresetNoBanco(ActivePresetId, Nome, Preset);
  RecarregarListaPresetsMv(ActivePresetId);
  WebSucesso(Format('Preset #%d (%s) com 10 camadas MultiView salvo no banco.', [ActivePresetId, Nome]));
end;

procedure TDlgMultiView.AtivarLiveClick(Sender: TObject);
var
  Fontes: array[0..VMIX_MULTIVIEW_MAX_LAYERS - 1] of string;
  Legs: array[0..VMIX_MULTIVIEW_MAX_LAYERS - 1] of string;
  I, J: Integer;
begin
  if FormExibicao = nil then Exit;
  UIToSlot(nil);

  for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
  begin
    Fontes[I] := '';
    Legs[I] := Format('Camada %d', [I + 1]);
    if not Preset[I].Enabled then Continue;

    for J := 0 to High(MatIds) do
      if MatIds[J] = Preset[I].InputId then
      begin
        Legs[I] := MatTitulos[J];
        Fontes[I] := MatCaminhos[J];
        Break;
      end;
  end;

  FormExibicao.AtivarMultiViewTelaoLive(Preset, Fontes, Legs);
end;

procedure TDlgMultiView.DesativarLiveClick(Sender: TObject);
begin
  if FormExibicao <> nil then
    FormExibicao.DesativarMultiViewTelao;
end;

procedure TDlgMultiView.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Frm.ModalResult := mrCancel;
end;

procedure ExecutarDialogoMultiView;
var
  D: TDlgMultiView;
  Hdr, PnlLeft, PnlRight: TWebPanel;
  I: Integer;
begin
  D := TDlgMultiView.Create;
  D.PresetMvIds := TStringList.Create;
  D.ActivePresetId := 1;
  try
    TMultiViewCompositor.CarregarPresetDoBanco(1, D.Preset);
    D.Frm := CreateStudioForm('MultiView Studio (Compositor Ate 10 Camadas / PIP / Chroma Key)', 940, 560, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      PnlLeft  := CreateStudioPanel(D.Frm, D.Frm, 14, 64, 340, 442, wprDarkPreview);
      PnlRight := CreateStudioPanel(D.Frm, D.Frm, 364, 64, 562, 442, wprDarkPreview);

      CreateStudioLabel(D.Frm, PnlLeft, 12, 12, 310, 'SELECIONAR CAMADA (SLOT 1 A 10)', SColorSky, 8, True);
      D.cboSlot := CreateStudioCombo(D.Frm, PnlLeft, 12, 32, 316);
      for I := 1 to VMIX_MULTIVIEW_MAX_LAYERS do
        D.cboSlot.Items.Add(Format('Camada %d (Z=%d)', [I, I]));
      D.cboSlot.ItemIndex := 0;
      D.cboSlot.OnChange := D.SlotChanged;

      D.chkVisivel := CreateStudioToggle(D.Frm, PnlLeft, 12, 72, 316, 'Camada Ativa no Compositor', True);
      D.chkVisivel.OnClick := D.UIToSlot;

      CreateStudioLabel(D.Frm, PnlLeft, 12, 106, 310, 'FONTE DE ENTRADA (DECK MATERIAS)', SColorMuted, 8, True);
      D.cboInput := CreateStudioCombo(D.Frm, PnlLeft, 12, 124, 316);
      D.CarregarMaterias;
      D.cboInput.OnChange := D.UIToSlot;

      CreateStudioLabel(D.Frm, PnlLeft, 12, 164, 72, 'POS X', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlLeft, 92, 164, 72, 'POS Y', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlLeft, 172, 164, 72, 'LARGURA', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlLeft, 252, 164, 72, 'ALTURA', SColorMuted, 8, True);
      D.edtX := CreateStudioEdit(D.Frm, PnlLeft, 12, 182, 72, '0.00');
      D.edtY := CreateStudioEdit(D.Frm, PnlLeft, 92, 182, 72, '0.00');
      D.edtW := CreateStudioEdit(D.Frm, PnlLeft, 172, 182, 72, '1.00');
      D.edtH := CreateStudioEdit(D.Frm, PnlLeft, 252, 182, 72, '1.00');

      CreateStudioLabel(D.Frm, PnlLeft, 12, 222, 100, 'CROP ESQ (0..0.4)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlLeft, 120, 222, 100, 'CROP TOPO', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, PnlLeft, 228, 222, 96, 'TOLERANCIA KEY', SColorMuted, 8, True);
      D.edtCropL := CreateStudioEdit(D.Frm, PnlLeft, 12, 240, 100, '0.00');
      D.edtCropT := CreateStudioEdit(D.Frm, PnlLeft, 120, 240, 100, '0.00');
      D.edtTol   := CreateStudioEdit(D.Frm, PnlLeft, 228, 240, 96, '48');

      D.chkChroma := CreateStudioToggle(D.Frm, PnlLeft, 12, 282, 170, 'Chroma Key (Fundo Transparente)', False);
      D.chkChroma.OnClick := D.UIToSlot;
      D.cboChromaCor := CreateStudioCombo(D.Frm, PnlLeft, 188, 278, 140);
      D.cboChromaCor.Items.CommaText := 'Verde Studio,Azul Studio,Preto';
      D.cboChromaCor.ItemIndex := 0;
      D.cboChromaCor.OnChange := D.UIToSlot;

      CreateStudioLabel(D.Frm, PnlLeft, 12, 322, 310, 'TEMPLATES RAPIDOS DE GRADE', SColorEmerald, 8, True);
      CreateStudioBtn(D.Frm, PnlLeft, 12, 342, 74, 30, 'Dual', wbsDarkSlate, D.QuickDualClick);
      CreateStudioBtn(D.Frm, PnlLeft, 92, 342, 74, 30, 'PIP', wbsDarkSlate, D.QuickPipClick);
      CreateStudioBtn(D.Frm, PnlLeft, 172, 342, 74, 30, 'Quad 4x', wbsDarkSlate, D.QuickQuadClick);
      CreateStudioBtn(D.Frm, PnlLeft, 252, 342, 76, 30, 'Reset', wbsDarkSlate, D.QuickResetClick);

      CreateStudioBtn(D.Frm, PnlLeft, 12, 392, 316, 34, 'Salvar Preset MultiView no Banco', wbsPrimary, D.SalvarClick);

      CreateStudioLabel(D.Frm, PnlRight, 14, 10, 320, 'PRESET MULTIVIEW (SALVO NO BANCO)', SColorSky, 8, True);
      D.cboPresetMv := CreateStudioCombo(D.Frm, PnlRight, 14, 28, 200);
      D.edtPresetNomeMv := CreateStudioEdit(D.Frm, PnlRight, 220, 28, 170, 'MultiView Padrao');
      CreateStudioBtn(D.Frm, PnlRight, 396, 28, 72, 26, '+ Novo', wbsDarkSlate, D.NovoPresetClick);
      CreateStudioBtn(D.Frm, PnlRight, 474, 28, 74, 26, 'Excluir', wbsDarkDanger, D.ExcluirPresetClick);
      D.RecarregarListaPresetsMv(1);
      D.cboPresetMv.OnChange := D.PresetMvChanged;

      CreateStudioLabel(D.Frm, PnlRight, 14, 60, 300, 'MAPA COMPOSITOR 16:9', SColorSky, 8, True);
      D.pbSchema := TPaintBox.Create(D.Frm);
      D.pbSchema.Parent := PnlRight;
      D.pbSchema.SetBounds(14, 78, 534, 266);
      D.pbSchema.OnPaint := D.PaintSchema;

      CreateStudioBtn(D.Frm, PnlRight, 14, 356, 260, 40, 'ATIVAR MULTIVIEW NO TELAO', wbsSuccess, D.AtivarLiveClick);
      CreateStudioBtn(D.Frm, PnlRight, 286, 356, 262, 40, 'Desativar MultiView Telao', wbsDarkDanger, D.DesativarLiveClick);
      CreateStudioBtn(D.Frm, D.Frm, 806, 514, 120, 34, 'Fechar', wbsDarkSlate).ModalResult := mrCancel;

      TMultiViewCompositor.CarregarPresetDoBanco(D.ActivePresetId, D.Preset);
      D.SlotToUI;
      D.Frm.ShowModal;
    finally
      D.Frm.Free;
    end;
  finally
    D.PresetMvIds.Free;
    D.Free;
  end;
end;

{==============================================================================
  5. MODAL: PRESETS DE CULTO (SALVAR & RESTAURAR DECK COMPLETO)
 ==============================================================================}
type
  TDlgPresetsCulto = class
  public
    Frm: TForm;
    lstPresets: TListBox;
    PresetIds: TStringList;
    edtNome, edtDesc: TWebEdit;
    OnRecarregarDeck: TNotifyEvent;
    procedure RecarregarLista;
    procedure SalvarAtualClick(Sender: TObject);
    procedure CarregarPresetClick(Sender: TObject);
    procedure ExcluirPresetClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

procedure TDlgPresetsCulto.RecarregarLista;
var
  qr: TIB_Query;
begin
  lstPresets.Items.Clear;
  PresetIds.Clear;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'SELECT ID_PRESET, NOME, DESCRICAO FROM CULTOS_PRESETS WHERE ATIVO = ''S'' ORDER BY ID_PRESET DESC';
    qr.Open;
    while not qr.Eof do
    begin
      PresetIds.Add(IntToStr(qr.FieldByName('ID_PRESET').AsInteger));
      lstPresets.Items.Add(qr.FieldByName('NOME').AsString + '  (' + qr.FieldByName('DESCRICAO').AsString + ')');
      qr.Next;
    end;
    qr.Close;
  finally
    qr.Free;
  end;
end;

function TemColunaTabelaVMix(const ATabela, AColuna: string): Boolean;
var
  qr: TIB_Query;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text :=
      'SELECT COUNT(*) FROM RDB$RELATION_FIELDS ' +
      'WHERE RDB$RELATION_NAME = :TAB AND RDB$FIELD_NAME = :COL';
    qr.ParamByName('TAB').AsString := UpperCase(Trim(ATabela));
    qr.ParamByName('COL').AsString := UpperCase(Trim(AColuna));
    try
      qr.Open;
      Result := qr.Fields[0].AsInteger > 0;
      qr.Close;
    except
      Result := False;
    end;
  finally
    qr.Free;
  end;
end;

procedure TDlgPresetsCulto.SalvarAtualClick(Sender: TObject);
var
  qrSrc, qrIns: TIB_Query;
  IdPreset, IdItem, OrdemIdx: Integer;
  NomeP, DescP: string;
  HasFullCols: Boolean;
begin
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  NomeP := Trim(edtNome.Text);
  if NomeP = '' then NomeP := 'Culto ' + FormatDateTime('dd/mm/yyyy hh:nn', Now);
  DescP := Trim(edtDesc.Text);
  if DescP = '' then DescP := 'Snapshot automatico do Deck de Materias';
  HasFullCols := TemColunaTabelaVMix('CULTOS_PRESETS_ITENS', 'LOOP_ATIVO');

  IdPreset := dmDados.ObterProximoID('GEN_CULTOS_PRESETS_ID');
  qrSrc := TIB_Query.Create(nil);
  qrIns := TIB_Query.Create(nil);
  try
    qrSrc.IB_Connection := dmDados.cnMestre;
    qrSrc.IB_Transaction := dmDados.IB_Transaction1;
    qrIns.IB_Connection := dmDados.cnMestre;
    qrIns.IB_Transaction := dmDados.IB_Transaction1;

    qrIns.SQL.Text :=
      'INSERT INTO CULTOS_PRESETS (ID_PRESET, NOME, DESCRICAO, ULTIMO_USO, ATIVO) ' +
      'VALUES (:IDP, :NM, :DS, CURRENT_TIMESTAMP, ''S'')';
    qrIns.ParamByName('IDP').AsInteger := IdPreset;
    qrIns.ParamByName('NM').AsString := Copy(NomeP, 1, 100);
    qrIns.ParamByName('DS').AsString := Copy(DescP, 1, 250);
    qrIns.ExecSQL;

    qrSrc.SQL.Text := 'SELECT * FROM MATERIAS ORDER BY ORDEM, ID_MATERIA';
    qrSrc.Open;
    OrdemIdx := 1;
    if HasFullCols then
      qrIns.SQL.Text :=
        'INSERT INTO CULTOS_PRESETS_ITENS (ID_ITEM, ID_PRESET, ID_MATERIA, TITULO, TIPO, ' +
        '  FONTE_SUBTIPO, CAMINHO_ARQUIVO, ORDEM, OVERLAY_CANAL, CHROMA_ATIVO, CHROMA_COR, ' +
        '  CHROMA_TOLERANCIA, AFV_ATIVO, BUS_DESTINO, GANHO_DB, VOLUME, AUDIO_ATIVO, ' +
        '  LOOP_ATIVO, MARK_IN_SEG, MARK_OUT_SEG, VELOCIDADE, AUTO_NEXT, DISPOSITIVO_ID) ' +
        'VALUES (:IDI, :IDP, :IDM, :TIT, :TP, :SUB, :CAM, :ORD, :OVL, :CA, :CC, ' +
        '  :CTOL, :AFV, :BUS, :GAN, :VOL, :AUD, :LP, :MI, :MO, :VEL, :AN, :DEV)'
    else
      qrIns.SQL.Text :=
        'INSERT INTO CULTOS_PRESETS_ITENS (ID_ITEM, ID_PRESET, ID_MATERIA, TITULO, TIPO, ' +
        '  FONTE_SUBTIPO, CAMINHO_ARQUIVO, ORDEM, OVERLAY_CANAL, CHROMA_ATIVO, CHROMA_COR, ' +
        '  AFV_ATIVO, BUS_DESTINO, GANHO_DB) ' +
        'VALUES (:IDI, :IDP, :IDM, :TIT, :TP, :SUB, :CAM, :ORD, :OVL, :CA, :CC, :AFV, :BUS, :GAN)';
    while not qrSrc.Eof do
    begin
      IdItem := dmDados.ObterProximoID('GEN_CULTOS_PRESETS_ITENS_ID');
      qrIns.ParamByName('IDI').AsInteger := IdItem;
      qrIns.ParamByName('IDP').AsInteger := IdPreset;
      qrIns.ParamByName('IDM').AsInteger := qrSrc.FieldByName('ID_MATERIA').AsInteger;
      qrIns.ParamByName('TIT').AsString := Copy(qrSrc.FieldByName('TITULO').AsString, 1, 120);
      qrIns.ParamByName('TP').AsString := Copy(qrSrc.FieldByName('TIPO').AsString, 1, 20);
      if qrSrc.FindField('FONTE_SUBTIPO') <> nil then
        qrIns.ParamByName('SUB').AsString := Copy(qrSrc.FieldByName('FONTE_SUBTIPO').AsString, 1, 20)
      else
        qrIns.ParamByName('SUB').AsString := 'VIDEO';
      qrIns.ParamByName('CAM').AsString := Copy(qrSrc.FieldByName('CAMINHO_ARQUIVO').AsString, 1, 300);
      qrIns.ParamByName('ORD').AsInteger := OrdemIdx;
      if qrSrc.FindField('OVERLAY_CANAL') <> nil then
        qrIns.ParamByName('OVL').AsInteger := qrSrc.FieldByName('OVERLAY_CANAL').AsInteger
      else
        qrIns.ParamByName('OVL').AsInteger := 0;
      if qrSrc.FindField('CHROMA_ATIVO') <> nil then
        qrIns.ParamByName('CA').AsString := Copy(qrSrc.FieldByName('CHROMA_ATIVO').AsString, 1, 1)
      else
        qrIns.ParamByName('CA').AsString := 'N';
      if qrSrc.FindField('CHROMA_COR') <> nil then
        qrIns.ParamByName('CC').AsInteger := qrSrc.FieldByName('CHROMA_COR').AsInteger
      else
        qrIns.ParamByName('CC').AsInteger := 4239616;
      if qrSrc.FindField('AFV_ATIVO') <> nil then
        qrIns.ParamByName('AFV').AsString := Copy(qrSrc.FieldByName('AFV_ATIVO').AsString, 1, 1)
      else
        qrIns.ParamByName('AFV').AsString := 'S';
      if qrSrc.FindField('BUS_DESTINO') <> nil then
        qrIns.ParamByName('BUS').AsString := Copy(qrSrc.FieldByName('BUS_DESTINO').AsString, 1, 15)
      else
        qrIns.ParamByName('BUS').AsString := 'M';
      if qrSrc.FindField('GANHO_DB') <> nil then
        qrIns.ParamByName('GAN').AsFloat := qrSrc.FieldByName('GANHO_DB').AsFloat
      else
        qrIns.ParamByName('GAN').AsFloat := 0.0;

      if HasFullCols then
      begin
        if qrSrc.FindField('CHROMA_TOLERANCIA') <> nil then
          qrIns.ParamByName('CTOL').AsInteger := qrSrc.FieldByName('CHROMA_TOLERANCIA').AsInteger
        else
          qrIns.ParamByName('CTOL').AsInteger := 48;
        if qrSrc.FindField('VOLUME') <> nil then
          qrIns.ParamByName('VOL').AsInteger := qrSrc.FieldByName('VOLUME').AsInteger
        else
          qrIns.ParamByName('VOL').AsInteger := 100;
        if qrSrc.FindField('AUDIO_ATIVO') <> nil then
          qrIns.ParamByName('AUD').AsString := Copy(qrSrc.FieldByName('AUDIO_ATIVO').AsString, 1, 1)
        else
          qrIns.ParamByName('AUD').AsString := 'S';
        if qrSrc.FindField('LOOP_ATIVO') <> nil then
          qrIns.ParamByName('LP').AsString := Copy(qrSrc.FieldByName('LOOP_ATIVO').AsString, 1, 1)
        else
          qrIns.ParamByName('LP').AsString := 'N';
        if qrSrc.FindField('MARK_IN_SEG') <> nil then
          qrIns.ParamByName('MI').AsInteger := qrSrc.FieldByName('MARK_IN_SEG').AsInteger
        else
          qrIns.ParamByName('MI').AsInteger := 0;
        if qrSrc.FindField('MARK_OUT_SEG') <> nil then
          qrIns.ParamByName('MO').AsInteger := qrSrc.FieldByName('MARK_OUT_SEG').AsInteger
        else
          qrIns.ParamByName('MO').AsInteger := 0;
        if qrSrc.FindField('VELOCIDADE') <> nil then
          qrIns.ParamByName('VEL').AsInteger := qrSrc.FieldByName('VELOCIDADE').AsInteger
        else
          qrIns.ParamByName('VEL').AsInteger := 100;
        if qrSrc.FindField('AUTO_NEXT') <> nil then
          qrIns.ParamByName('AN').AsString := Copy(qrSrc.FieldByName('AUTO_NEXT').AsString, 1, 1)
        else
          qrIns.ParamByName('AN').AsString := 'N';
        if qrSrc.FindField('DISPOSITIVO_ID') <> nil then
          qrIns.ParamByName('DEV').AsString := Copy(qrSrc.FieldByName('DISPOSITIVO_ID').AsString, 1, 200)
        else
          qrIns.ParamByName('DEV').AsString := '';
      end;

      qrIns.ExecSQL;
      Inc(OrdemIdx);
      qrSrc.Next;
    end;
    qrSrc.Close;
    dmDados.IB_Transaction1.CommitRetaining;
    RecarregarLista;
    WebSucesso(Format('Preset "%s" salvo com %d entrada(s).', [NomeP, OrdemIdx - 1]));
  finally
    qrSrc.Free;
    qrIns.Free;
  end;
end;

procedure TDlgPresetsCulto.CarregarPresetClick(Sender: TObject);
var
  IdPreset, NovoId: Integer;
  qrItens, qrExec: TIB_Query;
  HasFullCols: Boolean;
begin
  if lstPresets.ItemIndex < 0 then Exit;
  IdPreset := StrToIntDef(PresetIds[lstPresets.ItemIndex], 0);
  if IdPreset <= 0 then Exit;

  if not WebConfirmar('Restaurar Preset de Culto',
    'Substituir o Deck atual de Materias pelos itens salvos neste preset?') then Exit;

  HasFullCols := TemColunaTabelaVMix('CULTOS_PRESETS_ITENS', 'LOOP_ATIVO');
  qrItens := TIB_Query.Create(nil);
  qrExec := TIB_Query.Create(nil);
  try
    qrItens.IB_Connection := dmDados.cnMestre;
    qrItens.IB_Transaction := dmDados.IB_Transaction1;
    qrExec.IB_Connection := dmDados.cnMestre;
    qrExec.IB_Transaction := dmDados.IB_Transaction1;

    dmDados.qrMaterias.Close;
    qrExec.SQL.Text := 'DELETE FROM MATERIAS';
    qrExec.ExecSQL;

    qrItens.SQL.Text := 'SELECT * FROM CULTOS_PRESETS_ITENS WHERE ID_PRESET = :IDP ORDER BY ORDEM, ID_ITEM';
    qrItens.ParamByName('IDP').AsInteger := IdPreset;
    qrItens.Open;

    if HasFullCols then
      qrExec.SQL.Text :=
        'INSERT INTO MATERIAS (ID_MATERIA, TITULO, TIPO, FONTE_SUBTIPO, CAMINHO_ARQUIVO, ORDEM, ' +
        '  DATA_CADASTRO, VOLUME, AUDIO_ATIVO, LOOP_ATIVO, MARK_IN_SEG, MARK_OUT_SEG, VELOCIDADE, ' +
        '  AUTO_NEXT, DISPOSITIVO_ID, OVERLAY_CANAL, CHROMA_ATIVO, CHROMA_COR, CHROMA_TOLERANCIA, ' +
        '  AFV_ATIVO, BUS_DESTINO, GANHO_DB) ' +
        'VALUES (:IDM, :TIT, :TP, :SUB, :CAM, :ORD, CURRENT_TIMESTAMP, :VOL, :AUD, :LP, :MI, :MO, :VEL, ' +
        '  :AN, :DEV, :OVL, :CA, :CC, :CTOL, :AFV, :BUS, :GAN)'
    else
      qrExec.SQL.Text :=
        'INSERT INTO MATERIAS (ID_MATERIA, TITULO, TIPO, FONTE_SUBTIPO, CAMINHO_ARQUIVO, ORDEM, ' +
        '  DATA_CADASTRO, VOLUME, AUDIO_ATIVO, VELOCIDADE, OVERLAY_CANAL, CHROMA_ATIVO, CHROMA_COR, ' +
        '  AFV_ATIVO, BUS_DESTINO, GANHO_DB) ' +
        'VALUES (:IDM, :TIT, :TP, :SUB, :CAM, :ORD, CURRENT_TIMESTAMP, 100, ''S'', 100, :OVL, :CA, :CC, :AFV, :BUS, :GAN)';

    while not qrItens.Eof do
    begin
      NovoId := dmDados.ObterProximoID('GEN_MATERIAS_ID');
      qrExec.ParamByName('IDM').AsInteger := NovoId;
      qrExec.ParamByName('TIT').AsString := qrItens.FieldByName('TITULO').AsString;
      qrExec.ParamByName('TP').AsString := qrItens.FieldByName('TIPO').AsString;
      qrExec.ParamByName('SUB').AsString := qrItens.FieldByName('FONTE_SUBTIPO').AsString;
      qrExec.ParamByName('CAM').AsString := qrItens.FieldByName('CAMINHO_ARQUIVO').AsString;
      qrExec.ParamByName('ORD').AsInteger := qrItens.FieldByName('ORDEM').AsInteger;
      qrExec.ParamByName('OVL').AsInteger := qrItens.FieldByName('OVERLAY_CANAL').AsInteger;
      qrExec.ParamByName('CA').AsString := qrItens.FieldByName('CHROMA_ATIVO').AsString;
      qrExec.ParamByName('CC').AsInteger := qrItens.FieldByName('CHROMA_COR').AsInteger;
      qrExec.ParamByName('AFV').AsString := qrItens.FieldByName('AFV_ATIVO').AsString;
      qrExec.ParamByName('BUS').AsString := qrItens.FieldByName('BUS_DESTINO').AsString;
      qrExec.ParamByName('GAN').AsFloat := qrItens.FieldByName('GANHO_DB').AsFloat;

      if HasFullCols then
      begin
        if qrItens.FindField('VOLUME') <> nil then
          qrExec.ParamByName('VOL').AsInteger := EnsureRange(qrItens.FieldByName('VOLUME').AsInteger, 0, 100)
        else
          qrExec.ParamByName('VOL').AsInteger := 100;
        if (qrItens.FindField('AUDIO_ATIVO') <> nil) and (Trim(qrItens.FieldByName('AUDIO_ATIVO').AsString) <> '') then
          qrExec.ParamByName('AUD').AsString := Copy(qrItens.FieldByName('AUDIO_ATIVO').AsString, 1, 1)
        else
          qrExec.ParamByName('AUD').AsString := 'S';
        if (qrItens.FindField('LOOP_ATIVO') <> nil) and (Trim(qrItens.FieldByName('LOOP_ATIVO').AsString) <> '') then
          qrExec.ParamByName('LP').AsString := Copy(qrItens.FieldByName('LOOP_ATIVO').AsString, 1, 1)
        else
          qrExec.ParamByName('LP').AsString := 'N';
        if qrItens.FindField('MARK_IN_SEG') <> nil then
          qrExec.ParamByName('MI').AsInteger := qrItens.FieldByName('MARK_IN_SEG').AsInteger
        else
          qrExec.ParamByName('MI').AsInteger := 0;
        if qrItens.FindField('MARK_OUT_SEG') <> nil then
          qrExec.ParamByName('MO').AsInteger := qrItens.FieldByName('MARK_OUT_SEG').AsInteger
        else
          qrExec.ParamByName('MO').AsInteger := 0;
        if (qrItens.FindField('VELOCIDADE') <> nil) and (qrItens.FieldByName('VELOCIDADE').AsInteger > 0) then
          qrExec.ParamByName('VEL').AsInteger := qrItens.FieldByName('VELOCIDADE').AsInteger
        else
          qrExec.ParamByName('VEL').AsInteger := 100;
        if (qrItens.FindField('AUTO_NEXT') <> nil) and (Trim(qrItens.FieldByName('AUTO_NEXT').AsString) <> '') then
          qrExec.ParamByName('AN').AsString := Copy(qrItens.FieldByName('AUTO_NEXT').AsString, 1, 1)
        else
          qrExec.ParamByName('AN').AsString := 'N';
        if qrItens.FindField('DISPOSITIVO_ID') <> nil then
          qrExec.ParamByName('DEV').AsString := qrItens.FieldByName('DISPOSITIVO_ID').AsString
        else
          qrExec.ParamByName('DEV').AsString := '';
        if qrItens.FindField('CHROMA_TOLERANCIA') <> nil then
          qrExec.ParamByName('CTOL').AsInteger := EnsureRange(qrItens.FieldByName('CHROMA_TOLERANCIA').AsInteger, 1, 120)
        else
          qrExec.ParamByName('CTOL').AsInteger := 48;
      end;

      qrExec.ExecSQL;
      qrItens.Next;
    end;
    qrItens.Close;

    qrExec.SQL.Text := 'UPDATE CULTOS_PRESETS SET ULTIMO_USO = CURRENT_TIMESTAMP WHERE ID_PRESET = :IDP';
    qrExec.ParamByName('IDP').AsInteger := IdPreset;
    qrExec.ExecSQL;
    dmDados.IB_Transaction1.CommitRetaining;
    dmDados.qrMaterias.Open;
    if Assigned(OnRecarregarDeck) then
      OnRecarregarDeck(nil);
    WebSucesso('Preset de Culto restaurado para o Deck com sucesso.');
    Frm.ModalResult := mrOk;
  finally
    qrItens.Free;
    qrExec.Free;
  end;
end;

procedure TDlgPresetsCulto.ExcluirPresetClick(Sender: TObject);
var
  IdPreset: Integer;
  qr: TIB_Query;
begin
  if lstPresets.ItemIndex < 0 then Exit;
  IdPreset := StrToIntDef(PresetIds[lstPresets.ItemIndex], 0);
  if IdPreset <= 0 then Exit;
  if not WebConfirmarExclusao('Excluir Preset', 'Excluir este preset de culto?') then Exit;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'DELETE FROM CULTOS_PRESETS_ITENS WHERE ID_PRESET = :IDP';
    qr.ParamByName('IDP').AsInteger := IdPreset;
    qr.ExecSQL;
    qr.SQL.Text := 'DELETE FROM CULTOS_PRESETS WHERE ID_PRESET = :IDP';
    qr.ParamByName('IDP').AsInteger := IdPreset;
    qr.ExecSQL;
    dmDados.IB_Transaction1.CommitRetaining;
    RecarregarLista;
  finally
    qr.Free;
  end;
end;

procedure TDlgPresetsCulto.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Frm.ModalResult := mrCancel;
end;

procedure ExecutarDialogoPresetsCulto(const AOnRecarregarDeck: TNotifyEvent);
var
  D: TDlgPresetsCulto;
  Hdr, PnlTop, PnlList: TWebPanel;
begin
  D := TDlgPresetsCulto.Create;
  try
    D.PresetIds := TStringList.Create;
    D.OnRecarregarDeck := AOnRecarregarDeck;
    D.Frm := CreateStudioForm('Presets de Culto & Cenas (Salvar / Carregar Show)', 680, 480, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      PnlTop  := CreateStudioPanel(D.Frm, D.Frm, 14, 64, 652, 108, wprDarkPreview);
      PnlList := CreateStudioPanel(D.Frm, D.Frm, 14, 182, 652, 246, wprDarkPreview);

      CreateStudioLabel(D.Frm, PnlTop, 14, 10, 260, 'SALVAR DECK ATUAL COMO NOVO PRESET', SColorSky, 8, True);
      D.edtNome := CreateStudioEdit(D.Frm, PnlTop, 14, 30, 240, '', 'Ex: Culto Domingo Noite');
      D.edtDesc := CreateStudioEdit(D.Frm, PnlTop, 264, 30, 374, '', 'Descricao opcional');
      CreateStudioBtn(D.Frm, PnlTop, 14, 68, 240, 32, 'Salvar Snapshot do Deck Atual', wbsSuccess, D.SalvarAtualClick);

      CreateStudioLabel(D.Frm, PnlList, 14, 12, 300, 'PRESETS SALVOS NO BANCO FIREBIRD', SColorMuted, 8, True);
      D.lstPresets := CreateDarkListBox(D.Frm, PnlList, 14, 32, 624, 162);
      CreateStudioBtn(D.Frm, PnlList, 14, 204, 230, 32, 'Carregar Preset no Deck', wbsPrimary, D.CarregarPresetClick);
      CreateStudioBtn(D.Frm, PnlList, 254, 204, 140, 32, 'Excluir Preset', wbsDarkDanger, D.ExcluirPresetClick);

      CreateStudioBtn(D.Frm, D.Frm, 546, 436, 120, 34, 'Fechar', wbsDarkSlate).ModalResult := mrCancel;
      D.RecarregarLista;
      D.Frm.ShowModal;
    finally
      D.PresetIds.Free;
      D.Frm.Free;
    end;
  finally
    D.Free;
  end;
end;

{==============================================================================
  6. MODAL: PTZ VISCA / WEB CONTROLLER REMOTO / NDI-OMT / ATALHOS & MIDI
 ==============================================================================}
type
  TDlgPtzControle = class
  public
    Frm: TForm;
    NotifyHwnd: HWND;
    TabPtz, TabWeb, TabMidi: TWebPanel;
    // PTZ
    Cameras: TPtzCameraArray;
    cboCam: TWebComboBox;
    edtCamNome, edtCamHost, edtCamPort, edtCamUser, edtCamPass, edtSpeed, edtPresetNome: TWebEdit;
    cboCamProto, cboPresetSlot: TWebComboBox;
    lblPtzStatus: TWebLabel;
    // Web & NDI
    lblWebStatus, lblWebUrl, lblNdiStatus: TWebLabel;
    edtWebPort: TWebEdit;
    lstOmt: TListBox;
    // MIDI & Shortcuts
    FSelectedAtalhoId: Integer;
    cboMidiDev, cboAtalhoOrig, cboAtalhoMod, cboAtalhoAcao: TWebComboBox;
    edtTeclaCod, edtMidiCanal, edtMidiNota, edtAtalhoParam, edtAtalhoDesc: TWebEdit;
    chkGlobalHotkeys: TWebToggle;
    lstAtalhos: TListBox;
    AtalhosArr: TAtalhoArray;

    procedure SwitchTab(Idx: Integer);
    procedure TabBtn0(Sender: TObject);
    procedure TabBtn1(Sender: TObject);
    procedure TabBtn2(Sender: TObject);
    procedure CarregarCameras;
    procedure CamChanged(Sender: TObject);
    procedure CarregarPresetsDaCamAtual;
    procedure PresetSlotChanged(Sender: TObject);
    procedure SalvarCamClick(Sender: TObject);
    procedure PtzCmd(Cmd: TPtzCommand);
    procedure PtzDpadDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure PtzDpadUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure PtzUpClick(Sender: TObject);
    procedure PtzDownClick(Sender: TObject);
    procedure PtzLeftClick(Sender: TObject);
    procedure PtzRightClick(Sender: TObject);
    procedure PtzStopClick(Sender: TObject);
    procedure PtzZoomInClick(Sender: TObject);
    procedure PtzZoomOutClick(Sender: TObject);
    procedure PtzHomeClick(Sender: TObject);
    procedure PtzRecallClick(Sender: TObject);
    procedure PtzSavePresetClick(Sender: TObject);
    procedure RefreshWebNdiStatus;
    procedure WebToggleClick(Sender: TObject);
    procedure NdiToggleClick(Sender: TObject);
    procedure NdiDiscoverClick(Sender: TObject);
    procedure RecarregarAtalhos;
    procedure AbrirMidiClick(Sender: TObject);
    procedure FecharMidiClick(Sender: TObject);
    procedure GlobalHotkeysClick(Sender: TObject);
    procedure lstAtalhosClick(Sender: TObject);
    procedure OrigemAtalhoChange(Sender: TObject);
    procedure NovoAtalhoClick(Sender: TObject);
    procedure SalvarAtalhoClick(Sender: TObject);
    procedure ExcluirAtalhoClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

procedure TDlgPtzControle.SwitchTab(Idx: Integer);
begin
  TabPtz.Visible := (Idx = 0);
  TabWeb.Visible := (Idx = 1);
  TabMidi.Visible := (Idx = 2);
end;

procedure TDlgPtzControle.TabBtn0(Sender: TObject); begin SwitchTab(0); end;
procedure TDlgPtzControle.TabBtn1(Sender: TObject); begin SwitchTab(1); RefreshWebNdiStatus; end;
procedure TDlgPtzControle.TabBtn2(Sender: TObject); begin SwitchTab(2); RecarregarAtalhos; end;

procedure TDlgPtzControle.CarregarCameras;
var
  I: Integer;
begin
  PtzController.ListarCamerasDoBanco(Cameras);
  cboCam.Items.Clear;
  for I := 0 to High(Cameras) do
    cboCam.Items.Add(Format('%s (%s)', [Cameras[I].Nome, Cameras[I].HostIp]));
  if cboCam.Items.Count > 0 then
  begin
    cboCam.ItemIndex := 0;
    CamChanged(nil);
  end
  else
  begin
    edtCamNome.Text := 'Camera 1 Pulpito';
    edtCamHost.Text := G_VMixCfg.PtzHost;
    edtCamPort.Text := IntToStr(G_VMixCfg.PtzPort);
  end;
end;

procedure TDlgPtzControle.CamChanged(Sender: TObject);
var
  I: Integer;
begin
  I := cboCam.ItemIndex;
  if (I < 0) or (I > High(Cameras)) then Exit;
  edtCamNome.Text := Cameras[I].Nome;
  if SameText(Cameras[I].Protocolo, 'HTTP_CGI') then cboCamProto.ItemIndex := 1 else cboCamProto.ItemIndex := 0;
  edtCamHost.Text := Cameras[I].HostIp;
  edtCamPort.Text := IntToStr(Cameras[I].Porta);
  edtCamUser.Text := Cameras[I].Usuario;
  edtCamPass.Text := Cameras[I].Senha;
  CarregarPresetsDaCamAtual;
end;

procedure TDlgPtzControle.CarregarPresetsDaCamAtual;
var
  I, CamId, PrevIdx: Integer;
begin
  if (cboPresetSlot = nil) then Exit;
  CamId := 0;
  I := cboCam.ItemIndex;
  if (I >= 0) and (I <= High(Cameras)) then
    CamId := Cameras[I].IdCamera;
  PrevIdx := EnsureRange(cboPresetSlot.ItemIndex, 0, 8);
  PtzController.ListarPresetsCamera(CamId, cboPresetSlot.Items);
  if PrevIdx < cboPresetSlot.Items.Count then
    cboPresetSlot.ItemIndex := PrevIdx
  else if cboPresetSlot.Items.Count > 0 then
    cboPresetSlot.ItemIndex := 0;
  PresetSlotChanged(nil);
end;

procedure TDlgPtzControle.PresetSlotChanged(Sender: TObject);
var
  S: string;
  P: Integer;
begin
  if (cboPresetSlot = nil) or (edtPresetNome = nil) or (cboPresetSlot.ItemIndex < 0) then Exit;
  S := cboPresetSlot.Items[cboPresetSlot.ItemIndex];
  P := Pos(' - ', S);
  if P > 0 then
    edtPresetNome.Text := Trim(Copy(S, P + 3, MaxInt))
  else
    edtPresetNome.Text := Trim(S);
end;

procedure TDlgPtzControle.SalvarCamClick(Sender: TObject);
var
  C: TPtzCameraCfg;
  Sel: Integer;
begin
  FillChar(C, SizeOf(C), 0);
  Sel := cboCam.ItemIndex;
  if (Sel >= 0) and (Sel <= High(Cameras)) then
    C.IdCamera := Cameras[Sel].IdCamera;
  C.Nome := Trim(edtCamNome.Text);
  if C.Nome = '' then C.Nome := 'Camera PTZ';
  C.Protocolo := Trim(cboCamProto.Text);
  C.HostIp := Trim(edtCamHost.Text);
  C.Porta := StrToIntDef(edtCamPort.Text, 52381);
  C.Usuario := Trim(edtCamUser.Text);
  C.Senha := edtCamPass.Text;
  C.Ativo := True;
  if PtzController.SalvarCameraNoBanco(C) then
  begin
    CarregarCameras;
    WebSucesso('Camera PTZ salva com sucesso.');
  end
  else
    WebErro('Falha ao salvar camera PTZ.');
end;

procedure TDlgPtzControle.PtzCmd(Cmd: TPtzCommand);
var
  C: TPtzCameraCfg;
  Erro: string;
  Spd, Slot: Byte;
begin
  FillChar(C, SizeOf(C), 0);
  C.Protocolo := Trim(cboCamProto.Text);
  C.HostIp := Trim(edtCamHost.Text);
  C.Porta := StrToIntDef(edtCamPort.Text, 52381);
  C.Usuario := Trim(edtCamUser.Text);
  C.Senha := edtCamPass.Text;
  Spd := EnsureRange(StrToIntDef(edtSpeed.Text, 7), 1, 18);
  Slot := EnsureRange(cboPresetSlot.ItemIndex + 1, 1, 9);
  if PtzController.EnviarComando(C, Cmd, Spd, Slot, Erro) then
  begin
    lblPtzStatus.Font.Color := SColorEmerald;
    lblPtzStatus.Caption := 'Comando PTZ enviado com sucesso.';
  end
  else
  begin
    lblPtzStatus.Font.Color := SColorRose;
    lblPtzStatus.Caption := 'Erro PTZ: ' + Erro;
  end;
end;

procedure TDlgPtzControle.PtzDpadDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and (Sender is TComponent) and (TComponent(Sender).Tag > 0) then
    PtzCmd(TPtzCommand(TComponent(Sender).Tag));
end;

procedure TDlgPtzControle.PtzDpadUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    PtzCmd(ptzStop);
end;

procedure TDlgPtzControle.PtzUpClick(Sender: TObject); begin PtzCmd(ptzTiltUp); end;
procedure TDlgPtzControle.PtzDownClick(Sender: TObject); begin PtzCmd(ptzTiltDown); end;
procedure TDlgPtzControle.PtzLeftClick(Sender: TObject); begin PtzCmd(ptzPanLeft); end;
procedure TDlgPtzControle.PtzRightClick(Sender: TObject); begin PtzCmd(ptzPanRight); end;
procedure TDlgPtzControle.PtzStopClick(Sender: TObject); begin PtzCmd(ptzStop); end;
procedure TDlgPtzControle.PtzZoomInClick(Sender: TObject); begin PtzCmd(ptzZoomIn); end;
procedure TDlgPtzControle.PtzZoomOutClick(Sender: TObject); begin PtzCmd(ptzZoomOut); end;
procedure TDlgPtzControle.PtzHomeClick(Sender: TObject); begin PtzCmd(ptzHome); end;
procedure TDlgPtzControle.PtzRecallClick(Sender: TObject); begin PtzCmd(ptzPresetRecall); end;

procedure TDlgPtzControle.PtzSavePresetClick(Sender: TObject);
var
  Sel, Slot: Integer;
begin
  PtzCmd(ptzPresetSave);
  Sel := cboCam.ItemIndex;
  Slot := EnsureRange(cboPresetSlot.ItemIndex + 1, 1, 9);
  if (Sel >= 0) and (Sel <= High(Cameras)) then
  begin
    PtzController.SalvarPresetNoBanco(Cameras[Sel].IdCamera, Slot, edtPresetNome.Text);
    CarregarPresetsDaCamAtual;
  end;
end;

procedure TDlgPtzControle.RefreshWebNdiStatus;
var
  Ip: string;
begin
  Ip := ObterIPLocalLAN;
  if WebControllerServer.Running then
  begin
    lblWebStatus.Font.Color := SColorEmerald;
    lblWebStatus.Caption := Format('WEB CONTROLLER ATIVO NA PORTA %d', [WebControllerServer.Port]);
    lblWebUrl.Caption := Format('Acesse pelo celular/tablet: http://%s:%d/', [Ip, WebControllerServer.Port]);
  end
  else
  begin
    lblWebStatus.Font.Color := SColorMuted;
    lblWebStatus.Caption := 'WEB CONTROLLER PARADO';
    lblWebUrl.Caption := Format('URL prevista: http://%s:%s/  (Configure o PIN em Configuracoes)', [Ip, edtWebPort.Text]);
  end;

  if NdiOmtBridge.Active then
  begin
    lblNdiStatus.Font.Color := SColorEmerald;
    lblNdiStatus.Caption := 'NDI/OMT BRIDGE PUBLICANDO: ' + NdiOmtBridge.LastStatus;
  end
  else
  begin
    lblNdiStatus.Font.Color := SColorMuted;
    lblNdiStatus.Caption := 'NDI/OMT PARADO (' + NdiOmtBridge.LastStatus + ')';
  end;
end;

procedure TDlgPtzControle.WebToggleClick(Sender: TObject);
var
  Porta: Integer;
  Erro: string;
  TargetHwnd: HWND;
begin
  if WebControllerServer.Running then
    WebControllerServer.Parar
  else
  begin
    if Trim(G_VMixCfg.WebCtrlPinHash) = '' then
    begin
      WebAlerta('Defina um PIN de seguranca no botao "Config Studio / Stream / Web PIN" antes de ativar o controle remoto.');
      Exit;
    end;
    Porta := EnsureRange(StrToIntDef(edtWebPort.Text, 8088), 1024, 65535);
    if NotifyHwnd <> 0 then
      TargetHwnd := NotifyHwnd
    else
      TargetHwnd := Application.MainForm.Handle;
    if not WebControllerServer.Iniciar(Porta, TargetHwnd, Erro) then
      WebErro('Falha ao iniciar servidor HTTP Web Controller: ' + Erro);
  end;
  RefreshWebNdiStatus;
end;

procedure TDlgPtzControle.NdiToggleClick(Sender: TObject);
var
  Msg: string;
begin
  if NdiOmtBridge.Active then
    NdiOmtBridge.PararPublicacao
  else
    NdiOmtBridge.IniciarPublicacao(Msg);
  RefreshWebNdiStatus;
end;

procedure TDlgPtzControle.NdiDiscoverClick(Sender: TObject);
var
  SL: TStringList;
  I: Integer;
begin
  SL := TStringList.Create;
  try
    lstOmt.Items.Clear;
    if NdiOmtBridge.ConsultarFontesRede(SL) then
    begin
      for I := 0 to SL.Count - 1 do
        lstOmt.Items.Add(SL[I]);
    end;
    if lstOmt.Items.Count = 0 then
      lstOmt.Items.Add('(Nenhuma fonte OMT encontrada na porta ' + IntToStr(G_VMixCfg.OmtPort) + ')');
  finally
    SL.Free;
  end;
end;

function ModIdxParaMask(AIdx: Integer): Byte;
begin
  case AIdx of
    1: Result := 1; { Alt }
    2: Result := 2; { Ctrl }
    3: Result := 4; { Shift }
    4: Result := 3; { Ctrl+Alt }
    5: Result := 6; { Ctrl+Shift }
    6: Result := 5; { Alt+Shift }
  else
    Result := 0;
  end;
end;

function ModMaskParaIdx(AMask: Byte): Integer;
begin
  case AMask of
    1: Result := 1;
    2: Result := 2;
    4: Result := 3;
    3: Result := 4;
    6: Result := 5;
    5: Result := 6;
  else
    Result := 0;
  end;
end;

function ModMaskParaTexto(AMask: Byte): string;
begin
  Result := '';
  if (AMask and 2) <> 0 then Result := Result + 'Ctrl+';
  if (AMask and 4) <> 0 then Result := Result + 'Shift+';
  if (AMask and 1) <> 0 then Result := Result + 'Alt+';
  if Result = '' then
    Result := 'SemMod'
  else
    Delete(Result, Length(Result), 1);
end;

procedure TDlgPtzControle.RecarregarAtalhos;
var
  I: Integer;
begin
  ShortcutsMidiManager.RecarregarDoBanco;
  AtalhosArr := ShortcutsMidiManager.ObterAtalhos;
  FSelectedAtalhoId := 0;
  lstAtalhos.Items.Clear;
  for I := 0 to High(AtalhosArr) do
  begin
    if SameText(AtalhosArr[I].Origem, 'MIDI') then
      lstAtalhos.Items.Add(Format('[MIDI] Ch=%d Nota=%d -> %s(%s) | %s',
        [AtalhosArr[I].CanalMidi, AtalhosArr[I].NotaMidi,
         AtalhosArr[I].Acao, AtalhosArr[I].Parametro, AtalhosArr[I].Descricao]))
    else
      lstAtalhos.Items.Add(Format('[TECLADO] %s + VK=%d -> %s(%s) | %s',
        [ModMaskParaTexto(AtalhosArr[I].Modificador), AtalhosArr[I].CodigoTecla,
         AtalhosArr[I].Acao, AtalhosArr[I].Parametro, AtalhosArr[I].Descricao]));
  end;
  if chkGlobalHotkeys <> nil then
    chkGlobalHotkeys.Checked := ShortcutsMidiManager.HotKeysAtivos;
end;

procedure TDlgPtzControle.OrigemAtalhoChange(Sender: TObject);
var
  EhMidi: Boolean;
begin
  EhMidi := SameText(Trim(cboAtalhoOrig.Text), 'MIDI');
  cboAtalhoMod.Enabled := not EhMidi;
  edtTeclaCod.Enabled := not EhMidi;
  edtMidiCanal.Enabled := EhMidi;
  edtMidiNota.Enabled := EhMidi;
end;

procedure TDlgPtzControle.NovoAtalhoClick(Sender: TObject);
begin
  FSelectedAtalhoId := 0;
  lstAtalhos.ItemIndex := -1;
  cboAtalhoOrig.ItemIndex := 0;
  cboAtalhoMod.ItemIndex := 5; { Ctrl+Shift }
  edtTeclaCod.Text := '116';
  edtMidiCanal.Text := '1';
  edtMidiNota.Text := '60';
  cboAtalhoAcao.ItemIndex := 0;
  edtAtalhoParam.Text := '';
  edtAtalhoDesc.Text := 'Atalho Personalizado';
  OrigemAtalhoChange(Self);
end;

procedure TDlgPtzControle.lstAtalhosClick(Sender: TObject);
var
  Sel, Idx: Integer;
begin
  Sel := lstAtalhos.ItemIndex;
  if (Sel < 0) or (Sel > High(AtalhosArr)) then Exit;

  FSelectedAtalhoId := AtalhosArr[Sel].IdAtalho;
  if SameText(AtalhosArr[Sel].Origem, 'MIDI') then
    cboAtalhoOrig.ItemIndex := 1
  else
    cboAtalhoOrig.ItemIndex := 0;

  cboAtalhoMod.ItemIndex := ModMaskParaIdx(AtalhosArr[Sel].Modificador);
  edtTeclaCod.Text := IntToStr(AtalhosArr[Sel].CodigoTecla);
  edtMidiCanal.Text := IntToStr(Max(0, AtalhosArr[Sel].CanalMidi));
  edtMidiNota.Text := IntToStr(AtalhosArr[Sel].NotaMidi);

  Idx := cboAtalhoAcao.Items.IndexOf(AtalhosArr[Sel].Acao);
  if Idx >= 0 then
    cboAtalhoAcao.ItemIndex := Idx;

  edtAtalhoParam.Text := AtalhosArr[Sel].Parametro;
  edtAtalhoDesc.Text := AtalhosArr[Sel].Descricao;
  OrigemAtalhoChange(Self);
end;

procedure TDlgPtzControle.AbrirMidiClick(Sender: TObject);
var
  Erro: string;
begin
  if cboMidiDev.ItemIndex < 0 then Exit;
  if ShortcutsMidiManager.AbrirMidiDevice(cboMidiDev.ItemIndex, Erro) then
    WebSucesso('Controladora MIDI aberta e escutando eventos Note-On.')
  else
    WebErro('Falha ao abrir MIDI: ' + Erro);
end;

procedure TDlgPtzControle.FecharMidiClick(Sender: TObject);
begin
  ShortcutsMidiManager.FecharMidiDevice;
end;

procedure TDlgPtzControle.GlobalHotkeysClick(Sender: TObject);
var
  Qtd: Integer;
begin
  Qtd := ShortcutsMidiManager.AtivarGlobalHotKeys(chkGlobalHotkeys.Checked);
  if chkGlobalHotkeys.Checked then
    WebSucesso(Format('%d atalho(s) global(is) registrado(s) no Windows.', [Qtd]));
end;

procedure TDlgPtzControle.SalvarAtalhoClick(Sender: TObject);
var
  R: TAtalhoRegistro;
begin
  FillChar(R, SizeOf(R), 0);
  R.IdAtalho := FSelectedAtalhoId;
  R.Origem := UpperCase(Trim(cboAtalhoOrig.Text));
  if SameText(R.Origem, 'MIDI') then
  begin
    R.CanalMidi := EnsureRange(StrToIntDef(edtMidiCanal.Text, 0), 0, 16);
    R.NotaMidi := EnsureRange(StrToIntDef(edtMidiNota.Text, 60), 0, 127);
    R.Parametro := Trim(edtAtalhoParam.Text);
  end
  else
  begin
    R.CodigoTecla := Word(EnsureRange(StrToIntDef(edtTeclaCod.Text, 116), 1, 255));
    R.Modificador := ModIdxParaMask(cboAtalhoMod.ItemIndex);
    R.Parametro := Trim(edtAtalhoParam.Text);
  end;
  R.Acao := UpperCase(Trim(cboAtalhoAcao.Text));
  R.Descricao := Trim(edtAtalhoDesc.Text);
  R.Ativo := True;
  if ShortcutsMidiManager.AdicionarOuAtualizarAtalho(R) then
    RecarregarAtalhos;
end;

procedure TDlgPtzControle.ExcluirAtalhoClick(Sender: TObject);
var
  Sel: Integer;
begin
  Sel := lstAtalhos.ItemIndex;
  if (Sel < 0) or (Sel > High(AtalhosArr)) then Exit;
  if ShortcutsMidiManager.ExcluirAtalho(AtalhosArr[Sel].IdAtalho) then
    RecarregarAtalhos;
end;

procedure TDlgPtzControle.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Frm.ModalResult := mrCancel;
end;

procedure ExecutarDialogoPtzEControle(const ANotifyHwnd: HWND = 0);
var
  D: TDlgPtzControle;
  Hdr, PnlNav: TWebPanel;
begin
  D := TDlgPtzControle.Create;
  try
    D.NotifyHwnd := ANotifyHwnd;
    D.Frm := CreateStudioForm('Central PTZ VISCA, Web Controller, NDI/OMT & MIDI', 860, 560, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      PnlNav := CreateStudioPanel(D.Frm, D.Frm, 14, 58, 832, 42, wprPlain, SColorBg);
      CreateStudioBtn(D.Frm, PnlNav, 0, 4, 210, 34, '1. Cameras PTZ (VISCA)', wbsPrimary, D.TabBtn0);
      CreateStudioBtn(D.Frm, PnlNav, 218, 4, 240, 34, '2. Web Controller & NDI/OMT', wbsDarkSlate, D.TabBtn1);
      CreateStudioBtn(D.Frm, PnlNav, 466, 4, 220, 34, '3. Atalhos & Mesa MIDI', wbsDarkSlate, D.TabBtn2);

      // TAB 1: PTZ
      D.TabPtz := CreateStudioPanel(D.Frm, D.Frm, 14, 108, 832, 400, wprDarkPreview);
      CreateStudioLabel(D.Frm, D.TabPtz, 16, 14, 260, 'CAMERA SELECIONADA', SColorSky, 8, True);
      D.cboCam := CreateStudioCombo(D.Frm, D.TabPtz, 16, 34, 380);
      D.cboCam.OnChange := D.CamChanged;

      CreateStudioLabel(D.Frm, D.TabPtz, 16, 74, 180, 'NOME CAMERA', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabPtz, 206, 74, 120, 'PROTOCOLO', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabPtz, 336, 74, 60, 'PORTA', SColorMuted, 8, True);
      D.edtCamNome := CreateStudioEdit(D.Frm, D.TabPtz, 16, 92, 180, 'Camera 1');
      D.cboCamProto := CreateStudioCombo(D.Frm, D.TabPtz, 206, 92, 120);
      D.cboCamProto.Items.CommaText := 'VISCA_UDP,HTTP_CGI';
      D.cboCamProto.ItemIndex := 0;
      D.edtCamPort := CreateStudioEdit(D.Frm, D.TabPtz, 336, 92, 60, '52381');

      CreateStudioLabel(D.Frm, D.TabPtz, 16, 132, 380, 'IP / HOST DA CAMERA PTZ', SColorMuted, 8, True);
      D.edtCamHost := CreateStudioEdit(D.Frm, D.TabPtz, 16, 150, 380, '', 'Ex: 192.168.1.88');

      CreateStudioLabel(D.Frm, D.TabPtz, 16, 190, 180, 'USUARIO (CGI)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabPtz, 206, 190, 190, 'SENHA (CGI)', SColorMuted, 8, True);
      D.edtCamUser := CreateStudioEdit(D.Frm, D.TabPtz, 16, 208, 180, '');
      D.edtCamPass := CreateStudioEdit(D.Frm, D.TabPtz, 206, 208, 190, '', '', True);
      CreateStudioBtn(D.Frm, D.TabPtz, 16, 250, 380, 34, 'Salvar Camera PTZ no Banco', wbsPrimary, D.SalvarCamClick);

      D.lblPtzStatus := CreateStudioLabel(D.Frm, D.TabPtz, 16, 300, 380, 'Pronto para envio VISCA/HTTP.', SColorMuted, 9, True);

      // D-Pad PTZ direita
      CreateStudioLabel(D.Frm, D.TabPtz, 440, 14, 240, 'MESA DIRECIONAL PTZ & ZOOM', SColorSky, 8, True);
      with CreateStudioBtn(D.Frm, D.TabPtz, 530, 46, 86, 40, 'CIMA', wbsDarkSlate, nil) do
      begin Tag := Ord(ptzTiltUp); OnMouseDown := D.PtzDpadDown; OnMouseUp := D.PtzDpadUp; end;
      with CreateStudioBtn(D.Frm, D.TabPtz, 438, 94, 86, 40, 'ESQ', wbsDarkSlate, nil) do
      begin Tag := Ord(ptzPanLeft); OnMouseDown := D.PtzDpadDown; OnMouseUp := D.PtzDpadUp; end;
      CreateStudioBtn(D.Frm, D.TabPtz, 530, 94, 86, 40, 'STOP', wbsDanger, D.PtzStopClick);
      with CreateStudioBtn(D.Frm, D.TabPtz, 622, 94, 86, 40, 'DIR', wbsDarkSlate, nil) do
      begin Tag := Ord(ptzPanRight); OnMouseDown := D.PtzDpadDown; OnMouseUp := D.PtzDpadUp; end;
      with CreateStudioBtn(D.Frm, D.TabPtz, 530, 142, 86, 40, 'BAIXO', wbsDarkSlate, nil) do
      begin Tag := Ord(ptzTiltDown); OnMouseDown := D.PtzDpadDown; OnMouseUp := D.PtzDpadUp; end;
      with CreateStudioBtn(D.Frm, D.TabPtz, 722, 46, 92, 40, 'ZOOM +', wbsPrimary, nil) do
      begin Tag := Ord(ptzZoomIn); OnMouseDown := D.PtzDpadDown; OnMouseUp := D.PtzDpadUp; end;
      CreateStudioBtn(D.Frm, D.TabPtz, 722, 94, 92, 40, 'HOME', wbsDarkSlate, D.PtzHomeClick);
      with CreateStudioBtn(D.Frm, D.TabPtz, 722, 142, 92, 40, 'ZOOM -', wbsPrimary, nil) do
      begin Tag := Ord(ptzZoomOut); OnMouseDown := D.PtzDpadDown; OnMouseUp := D.PtzDpadUp; end;

      CreateStudioLabel(D.Frm, D.TabPtz, 440, 200, 100, 'VELOCIDADE (1..18)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabPtz, 550, 200, 100, 'PRESET SLOT', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabPtz, 660, 200, 150, 'ROTULO PRESET', SColorMuted, 8, True);
      D.edtSpeed := CreateStudioEdit(D.Frm, D.TabPtz, 440, 218, 96, '7');
      D.cboPresetSlot := CreateStudioCombo(D.Frm, D.TabPtz, 550, 218, 98);
      D.cboPresetSlot.OnChange := D.PresetSlotChanged;
      D.edtPresetNome := CreateStudioEdit(D.Frm, D.TabPtz, 660, 218, 154, 'Pulpito Central');
      D.CarregarPresetsDaCamAtual;

      CreateStudioBtn(D.Frm, D.TabPtz, 440, 258, 180, 38, 'Chamar Preset', wbsSuccess, D.PtzRecallClick);
      CreateStudioBtn(D.Frm, D.TabPtz, 632, 258, 182, 38, 'Gravar Posicao no Preset', wbsWarning, D.PtzSavePresetClick);

      // TAB 2: WEB CONTROLLER & NDI/OMT
      D.TabWeb := CreateStudioPanel(D.Frm, D.Frm, 14, 108, 832, 400, wprDarkPreview);
      D.TabWeb.Visible := False;
      CreateStudioLabel(D.Frm, D.TabWeb, 16, 14, 380, 'WEB CONTROLLER HTTP REMOTO (MOBILE / TABLET)', SColorSky, 8, True);
      D.lblWebStatus := CreateStudioLabel(D.Frm, D.TabWeb, 16, 40, 560, '-', SColorMuted, 10, True);
      D.lblWebUrl := CreateStudioLabel(D.Frm, D.TabWeb, 16, 66, 790, '-', SColorText, 9, False);
      CreateStudioLabel(D.Frm, D.TabWeb, 16, 100, 90, 'PORTA HTTP:', SColorMuted, 8, True);
      D.edtWebPort := CreateStudioEdit(D.Frm, D.TabWeb, 110, 94, 86, IntToStr(G_VMixCfg.WebCtrlPort));
      CreateStudioBtn(D.Frm, D.TabWeb, 208, 92, 240, 34, 'Ligar / Desligar Web Controller', wbsSuccess, D.WebToggleClick);

      CreateStudioLabel(D.Frm, D.TabWeb, 16, 156, 380, 'PUBLICACAO & DESCOBERTA NDI / OMT EM REDE', SColorEmerald, 8, True);
      D.lblNdiStatus := CreateStudioLabel(D.Frm, D.TabWeb, 16, 180, 790, '-', SColorMuted, 9, True);
      CreateStudioBtn(D.Frm, D.TabWeb, 16, 208, 220, 34, 'Alternar Publicacao NDI/OMT', wbsPrimary, D.NdiToggleClick);
      CreateStudioBtn(D.Frm, D.TabWeb, 246, 208, 220, 34, 'Descobrir Fontes OMT na LAN', wbsDarkSlate, D.NdiDiscoverClick);
      D.lstOmt := CreateDarkListBox(D.Frm, D.TabWeb, 16, 254, 796, 130);

      // TAB 3: ATALHOS & MIDI
      D.TabMidi := CreateStudioPanel(D.Frm, D.Frm, 14, 108, 832, 400, wprDarkPreview);
      D.TabMidi.Visible := False;
      CreateStudioLabel(D.Frm, D.TabMidi, 16, 14, 240, 'DISPOSITIVO MIDI DETECTADO', SColorSky, 8, True);
      D.cboMidiDev := CreateStudioCombo(D.Frm, D.TabMidi, 16, 34, 300);
      ShortcutsMidiManager.ListarDispositivosMidi(D.cboMidiDev.Items);
      if D.cboMidiDev.Items.Count > 0 then D.cboMidiDev.ItemIndex := 0;
      CreateStudioBtn(D.Frm, D.TabMidi, 326, 32, 130, 32, 'Abrir MIDI', wbsSuccess, D.AbrirMidiClick);
      CreateStudioBtn(D.Frm, D.TabMidi, 464, 32, 130, 32, 'Fechar MIDI', wbsDarkDanger, D.FecharMidiClick);
      D.chkGlobalHotkeys := CreateStudioToggle(D.Frm, D.TabMidi, 610, 36, 206, 'Atalhos Globais Windows', False);
      D.chkGlobalHotkeys.OnClick := D.GlobalHotkeysClick;

      D.lstAtalhos := CreateDarkListBox(D.Frm, D.TabMidi, 16, 74, 796, 152);
      D.lstAtalhos.OnClick := D.lstAtalhosClick;

      CreateStudioLabel(D.Frm, D.TabMidi, 16, 234, 92, 'ORIGEM', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabMidi, 116, 234, 140, 'MODIFICADOR', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabMidi, 264, 234, 80, 'TECLA VK', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabMidi, 352, 234, 72, 'CH MIDI', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabMidi, 432, 234, 76, 'NOTA MIDI', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabMidi, 516, 234, 296, 'ACAO DO ESTUDIO', SColorMuted, 8, True);

      D.cboAtalhoOrig := CreateStudioCombo(D.Frm, D.TabMidi, 16, 252, 92);
      D.cboAtalhoOrig.Items.CommaText := 'TECLADO,MIDI';
      D.cboAtalhoOrig.ItemIndex := 0;
      D.cboAtalhoOrig.OnChange := D.OrigemAtalhoChange;

      D.cboAtalhoMod := CreateStudioCombo(D.Frm, D.TabMidi, 116, 252, 140);
      D.cboAtalhoMod.Items.CommaText := 'Nenhum,Alt,Ctrl,Shift,Ctrl+Alt,Ctrl+Shift,Alt+Shift';
      D.cboAtalhoMod.ItemIndex := 5;

      D.edtTeclaCod := CreateStudioEdit(D.Frm, D.TabMidi, 264, 252, 80, '116');
      D.edtMidiCanal := CreateStudioEdit(D.Frm, D.TabMidi, 352, 252, 72, '1');
      D.edtMidiNota := CreateStudioEdit(D.Frm, D.TabMidi, 432, 252, 76, '60');

      D.cboAtalhoAcao := CreateStudioCombo(D.Frm, D.TabMidi, 516, 252, 296);
      D.cboAtalhoAcao.Items.CommaText := 'TAKE_FADE,CUT,FTB,OVERLAY_TOGGLE,REC_TOGGLE,SELECT_PREVIEW,HINO_NEXT,HINO_PREV,HINO_OVERLAY_GC';
      D.cboAtalhoAcao.ItemIndex := 0;

      CreateStudioLabel(D.Frm, D.TabMidi, 16, 288, 210, 'PARAMETRO (CANAL / ID)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabMidi, 234, 288, 442, 'DESCRICAO DO ATALHO', SColorMuted, 8, True);
      D.edtAtalhoParam := CreateStudioEdit(D.Frm, D.TabMidi, 16, 306, 210, '');
      D.edtAtalhoDesc := CreateStudioEdit(D.Frm, D.TabMidi, 234, 306, 442, 'Atalho Personalizado');
      CreateStudioBtn(D.Frm, D.TabMidi, 684, 304, 128, 30, 'Novo / Limpar', wbsDarkSlate, D.NovoAtalhoClick);

      CreateStudioBtn(D.Frm, D.TabMidi, 16, 350, 240, 34, 'Salvar / Atualizar Atalho', wbsPrimary, D.SalvarAtalhoClick);
      CreateStudioBtn(D.Frm, D.TabMidi, 266, 350, 180, 34, 'Excluir Selecionado', wbsDarkDanger, D.ExcluirAtalhoClick);

      CreateStudioBtn(D.Frm, D.Frm, 726, 514, 120, 34, 'Fechar', wbsDarkSlate).ModalResult := mrCancel;

      D.CarregarCameras;
      D.RefreshWebNdiStatus;
      D.RecarregarAtalhos;
      D.OrigemAtalhoChange(D.Frm);
      D.Frm.ShowModal;
    finally
      D.Frm.Free;
    end;
  finally
    D.Free;
  end;
end;

{==============================================================================
  7. MODAL: CONFIGURACOES AVANCADAS STUDIO vMIX (INI & SEGURANCA WEB PIN)
 ==============================================================================}
type
  TDlgConfigStudio = class
  public
    Frm: TForm;
    edtFFmpeg, edtFFprobe, edtStinger, edtStingerMs: TWebEdit;
    edtDuckThresh, edtDuckRed, edtRecFolder: TWebEdit;
    edtNdiBridge, edtNdiName, edtOmtPort: TWebEdit;
    edtWebPort, edtWebPin, edtPtzHost, edtPtzPort: TWebEdit;
    edtReplayFolder, edtClockMin: TWebEdit;
    edtTransDurMs, edtNetCacheMaxMB, edtNetCacheFileMB: TWebEdit;
    chkHwDecode, chkDucking, chkNdiEn, chkWebEn: TWebToggle;
    chkShowTBar, chkAudioDock, chkSoloPfl, chkNetCacheEn: TWebToggle;
    cboHwEnc, cboTransPadrao: TWebComboBox;
    procedure BrowseFFmpeg(Sender: TObject);
    procedure BrowseStinger(Sender: TObject);
    procedure BrowseFolder(Sender: TObject);
    procedure SalvarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

procedure TDlgConfigStudio.BrowseFFmpeg(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(Frm);
  try
    Dlg.Filter := 'Executavel FFmpeg|ffmpeg.exe|Todos|*.*';
    if Dlg.Execute then
    begin
      edtFFmpeg.Text := Dlg.FileName;
      if FileExists(ExtractFilePath(Dlg.FileName) + 'ffprobe.exe') then
        edtFFprobe.Text := ExtractFilePath(Dlg.FileName) + 'ffprobe.exe';
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TDlgConfigStudio.BrowseStinger(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(Frm);
  try
    Dlg.Filter := 'Videos Stinger|*.mp4;*.mov;*.webm;*.png|Todos|*.*';
    if Dlg.Execute then
      edtStinger.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TDlgConfigStudio.BrowseFolder(Sender: TObject);
var
  Dir: string;
begin
  Dir := edtRecFolder.Text;
  if SelectDirectory('Pasta para gravacoes:', '', Dir) then
    edtRecFolder.Text := Dir;
end;

procedure TDlgConfigStudio.SalvarClick(Sender: TObject);
var
  OldWebEn: Boolean;
  OldWebPort: Integer;
  WebErr: string;
  NotifyW: HWND;
  Ini: TIniFile;
begin
  OldWebEn := G_VMixCfg.WebCtrlEnabled;
  OldWebPort := G_VMixCfg.WebCtrlPort;

  G_VMixCfg.FFmpegPath := Trim(edtFFmpeg.Text);
  G_VMixCfg.FFprobePath := Trim(edtFFprobe.Text);
  G_VMixCfg.HwDecodePreferred := chkHwDecode.Checked;
  G_VMixCfg.StingerPath := Trim(edtStinger.Text);
  G_VMixCfg.StingerCutMs := EnsureRange(StrToIntDef(edtStingerMs.Text, 280), 50, 3000);

  G_VMixCfg.DuckingEnabled := chkDucking.Checked;
  G_VMixCfg.DuckingThresholdDb := SafeStrToFloatDef(edtDuckThresh.Text, -28.0);
  G_VMixCfg.DuckingReductionDb := SafeStrToFloatDef(edtDuckRed.Text, -10.0);

  G_VMixCfg.StreamHwEncoder := Trim(cboHwEnc.Text);
  G_VMixCfg.RecordFolder := Trim(edtRecFolder.Text);

  G_VMixCfg.NdiOmtEnabled := chkNdiEn.Checked;
  G_VMixCfg.NdiBridgeExePath := Trim(edtNdiBridge.Text);
  G_VMixCfg.NdiPublishName := Trim(edtNdiName.Text);
  G_VMixCfg.OmtPort := EnsureRange(StrToIntDef(edtOmtPort.Text, 6400), 1024, 65535);

  G_VMixCfg.WebCtrlEnabled := chkWebEn.Checked;
  G_VMixCfg.WebCtrlPort := EnsureRange(StrToIntDef(edtWebPort.Text, 8088), 1024, 65535);
  if Trim(edtWebPin.Text) <> '' then
    dmDados.DefinirPinWebController(Trim(edtWebPin.Text));

  G_VMixCfg.PtzHost := Trim(edtPtzHost.Text);
  G_VMixCfg.PtzPort := EnsureRange(StrToIntDef(edtPtzPort.Text, 52381), 1, 65535);
  G_VMixCfg.ShowTBar := chkShowTBar.Checked;
  G_VMixCfg.AudioDockVisible := chkAudioDock.Checked;
  G_VMixCfg.SoloPflMode := chkSoloPfl.Checked;
  G_VMixCfg.ReplayFolder := Trim(edtReplayFolder.Text);
  G_VMixCfg.ProductionClockMin := EnsureRange(StrToIntDef(edtClockMin.Text, 90), 5, 600);

  dmDados.SalvarConfigVMixIni;

  Ini := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini');
  try
    if cboTransPadrao <> nil then
      Ini.WriteString('TRANSICAO', 'TransicaoPadrao', Trim(cboTransPadrao.Text));
    if edtTransDurMs <> nil then
      Ini.WriteInteger('TRANSICAO', 'TransicaoDuracaoMs',
        EnsureRange(StrToIntDef(edtTransDurMs.Text, 300), 0, 5000));
    if chkNetCacheEn <> nil then
      Ini.WriteBool('MEDIA_ENGINE', 'NetCacheEnabled', chkNetCacheEn.Checked);
    if edtNetCacheMaxMB <> nil then
      Ini.WriteInteger('MEDIA_ENGINE', 'NetCacheMaxMB',
        EnsureRange(StrToIntDef(edtNetCacheMaxMB.Text, 4096), 256, 65536));
    if edtNetCacheFileMB <> nil then
      Ini.WriteInteger('MEDIA_ENGINE', 'NetCacheMaxFileMB',
        EnsureRange(StrToIntDef(edtNetCacheFileMB.Text, 1536), 32, 8192));
  finally
    Ini.Free;
  end;

  AudioMixerEngine.SetDucking(G_VMixCfg.DuckingEnabled,
    G_VMixCfg.DuckingThresholdDb, G_VMixCfg.DuckingReductionDb);

  if ((OldWebEn <> G_VMixCfg.WebCtrlEnabled) or (OldWebPort <> G_VMixCfg.WebCtrlPort)) and
     WebControllerAtivo then
  begin
    NotifyW := 0;
    if (Application <> nil) and (Application.MainForm <> nil) then
      NotifyW := Application.MainForm.Handle;
    WebControllerServer.Iniciar(G_VMixCfg.WebCtrlPort, NotifyW, WebErr);
  end;

  WebSucesso('Configuracoes vMix Studio salvas com criptografia em LetrasConfig.ini.');
  Frm.ModalResult := mrOk;
end;

procedure TDlgConfigStudio.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Frm.ModalResult := mrCancel;
end;

procedure ExecutarDialogoConfigAvancadaVMix;
var
  D: TDlgConfigStudio;
  Hdr, PnlBody: TWebPanel;
  Idx, TransDur, CacheMaxMB, CacheFileMB: Integer;
  TransStyleStr: string;
  CacheEn: Boolean;
  Ini: TIniFile;
begin
  TransStyleStr := 'Fade';
  CacheEn := NetMediaCache.Enabled;
  CacheMaxMB := NetMediaCache.MaxCacheMB;
  CacheFileMB := NetMediaCache.MaxFileMB;
  Ini := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini');
  try
    TransStyleStr := Ini.ReadString('TRANSICAO', 'TransicaoPadrao', 'Fade');
    TransDur := Ini.ReadInteger('TRANSICAO', 'TransicaoDuracaoMs', 300);
    CacheEn := Ini.ReadBool('MEDIA_ENGINE', 'NetCacheEnabled', CacheEn);
    CacheMaxMB := Ini.ReadInteger('MEDIA_ENGINE', 'NetCacheMaxMB', CacheMaxMB);
    CacheFileMB := Ini.ReadInteger('MEDIA_ENGINE', 'NetCacheMaxFileMB', CacheFileMB);
  finally
    Ini.Free;
  end;

  D := TDlgConfigStudio.Create;
  try
    D.Frm := CreateStudioForm('Configuracoes Studio Pro (FFmpeg, Audio Ducking, NDI/OMT, Web PIN & vMix Pro)', 840, 688, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      PnlBody := CreateStudioPanel(D.Frm, D.Frm, 14, 64, 812, 566, wprDarkPreview);

      CreateStudioLabel(D.Frm, PnlBody, 16, 12, 300, 'MEDIA ENGINE & TRANSICAO STINGER', SColorSky, 8, True);
      CreateStudioLabel(D.Frm, PnlBody, 16, 34, 340, 'CAMINHO FFMPEG.EXE', SColorMuted, 8, True);
      D.edtFFmpeg := CreateStudioEdit(D.Frm, PnlBody, 16, 52, 326, dmDados.ResolverCaminhoFFmpeg);
      CreateStudioBtn(D.Frm, PnlBody, 348, 52, 42, 30, '...', wbsDarkSlate, D.BrowseFFmpeg);

      CreateStudioLabel(D.Frm, PnlBody, 412, 34, 340, 'CAMINHO FFPROBE.EXE', SColorMuted, 8, True);
      D.edtFFprobe := CreateStudioEdit(D.Frm, PnlBody, 412, 52, 384, dmDados.ResolverCaminhoFFprobe);

      CreateStudioLabel(D.Frm, PnlBody, 16, 92, 260, 'ARQUIVO VIDEO STINGER', SColorMuted, 8, True);
      D.edtStinger := CreateStudioEdit(D.Frm, PnlBody, 16, 110, 260, G_VMixCfg.StingerPath);
      CreateStudioBtn(D.Frm, PnlBody, 282, 110, 42, 30, '...', wbsDarkSlate, D.BrowseStinger);
      CreateStudioLabel(D.Frm, PnlBody, 336, 92, 90, 'CUT MS', SColorMuted, 8, True);
      D.edtStingerMs := CreateStudioEdit(D.Frm, PnlBody, 336, 110, 56, IntToStr(G_VMixCfg.StingerCutMs));
      D.chkHwDecode := CreateStudioToggle(D.Frm, PnlBody, 412, 114, 384, 'Preferir Aceleracao Hardware GPU (DXVA2/NVDEC)', G_VMixCfg.HwDecodePreferred);

      CreateStudioLabel(D.Frm, PnlBody, 16, 156, 380, 'AUDIO DUCKING (WASAPI MIC -> VIDEO) & GRAVACAO', SColorEmerald, 8, True);
      D.chkDucking := CreateStudioToggle(D.Frm, PnlBody, 16, 180, 240, 'Ativar Auto-Ducking Mic', G_VMixCfg.DuckingEnabled);
      CreateStudioLabel(D.Frm, PnlBody, 266, 162, 110, 'THRESHOLD (dB)', SColorMuted, 8, True);
      D.edtDuckThresh := CreateStudioEdit(D.Frm, PnlBody, 266, 180, 100, FormatFloat('0.0', G_VMixCfg.DuckingThresholdDb));
      CreateStudioLabel(D.Frm, PnlBody, 376, 162, 110, 'ATENUACAO (dB)', SColorMuted, 8, True);
      D.edtDuckRed := CreateStudioEdit(D.Frm, PnlBody, 376, 180, 100, FormatFloat('0.0', G_VMixCfg.DuckingReductionDb));
      CreateStudioLabel(D.Frm, PnlBody, 490, 162, 150, 'HW ENCODER STREAM', SColorMuted, 8, True);
      D.cboHwEnc := CreateStudioCombo(D.Frm, PnlBody, 490, 180, 306);
      D.cboHwEnc.Items.CommaText := 'auto,libx264,h264_nvenc,h264_qsv,h264_amf';
      Idx := D.cboHwEnc.Items.IndexOf(LowerCase(Trim(G_VMixCfg.StreamHwEncoder)));
      if Idx >= 0 then D.cboHwEnc.ItemIndex := Idx else D.cboHwEnc.ItemIndex := 0;

      CreateStudioLabel(D.Frm, PnlBody, 16, 222, 340, 'PASTA PADRAO DE GRAVACAO', SColorMuted, 8, True);
      D.edtRecFolder := CreateStudioEdit(D.Frm, PnlBody, 16, 240, 730, G_VMixCfg.RecordFolder);
      CreateStudioBtn(D.Frm, PnlBody, 754, 240, 42, 30, '...', wbsDarkSlate, D.BrowseFolder);

      CreateStudioLabel(D.Frm, PnlBody, 16, 286, 380, 'REDE NDI / OMT SIDECAR BRIDGE', SColorSky, 8, True);
      D.chkNdiEn := CreateStudioToggle(D.Frm, PnlBody, 16, 308, 220, 'Habilitar Ponte NDI/OMT', G_VMixCfg.NdiOmtEnabled);
      CreateStudioLabel(D.Frm, PnlBody, 246, 290, 260, 'EXECUTAVEL SIDECAR (LetrasNdiBridge.exe)', SColorMuted, 8, True);
      D.edtNdiBridge := CreateStudioEdit(D.Frm, PnlBody, 246, 308, 270, G_VMixCfg.NdiBridgeExePath);
      CreateStudioLabel(D.Frm, PnlBody, 526, 290, 170, 'NOME PUBLICACAO', SColorMuted, 8, True);
      D.edtNdiName := CreateStudioEdit(D.Frm, PnlBody, 526, 308, 176, G_VMixCfg.NdiPublishName);
      CreateStudioLabel(D.Frm, PnlBody, 712, 290, 80, 'PORTA OMT', SColorMuted, 8, True);
      D.edtOmtPort := CreateStudioEdit(D.Frm, PnlBody, 712, 308, 84, IntToStr(G_VMixCfg.OmtPort));

      CreateStudioLabel(D.Frm, PnlBody, 16, 356, 380, 'WEB CONTROLLER HTTP & CAMERA PTZ PADRAO', SColorAmber, 8, True);
      D.chkWebEn := CreateStudioToggle(D.Frm, PnlBody, 16, 378, 190, 'Iniciar Web ao Abrir', G_VMixCfg.WebCtrlEnabled);
      CreateStudioLabel(D.Frm, PnlBody, 214, 360, 80, 'PORTA WEB', SColorMuted, 8, True);
      D.edtWebPort := CreateStudioEdit(D.Frm, PnlBody, 214, 378, 80, IntToStr(G_VMixCfg.WebCtrlPort));
      CreateStudioLabel(D.Frm, PnlBody, 306, 360, 210, 'NOVO PIN WEB (VAZIO = MANTER)', SColorMuted, 8, True);
      D.edtWebPin := CreateStudioEdit(D.Frm, PnlBody, 306, 378, 210, '', 'Digite novo PIN numerico', True);
      CreateStudioLabel(D.Frm, PnlBody, 526, 360, 180, 'IP PTZ PADRAO', SColorMuted, 8, True);
      D.edtPtzHost := CreateStudioEdit(D.Frm, PnlBody, 526, 378, 180, G_VMixCfg.PtzHost);
      CreateStudioLabel(D.Frm, PnlBody, 712, 360, 80, 'PORTA PTZ', SColorMuted, 8, True);
      D.edtPtzPort := CreateStudioEdit(D.Frm, PnlBody, 712, 378, 84, IntToStr(G_VMixCfg.PtzPort));

      CreateStudioLabel(D.Frm, PnlBody, 16, 420, 500, 'CONTROLES vMIX PRO (T-BAR, DOCK MIXER, SOLO PFL & REPLAY)', SColorSky, 8, True);
      D.chkShowTBar := CreateStudioToggle(D.Frm, PnlBody, 16, 442, 160, 'Exibir T-Bar Central', G_VMixCfg.ShowTBar);
      D.chkAudioDock := CreateStudioToggle(D.Frm, PnlBody, 184, 442, 180, 'Audio Mixer Acoplado', G_VMixCfg.AudioDockVisible);
      D.chkSoloPfl := CreateStudioToggle(D.Frm, PnlBody, 372, 442, 170, 'Solo PFL (Fone)', G_VMixCfg.SoloPflMode);
      CreateStudioLabel(D.Frm, PnlBody, 550, 424, 160, 'PASTA INSTANT REPLAY', SColorMuted, 8, True);
      D.edtReplayFolder := CreateStudioEdit(D.Frm, PnlBody, 550, 442, 174, G_VMixCfg.ReplayFolder);
      CreateStudioLabel(D.Frm, PnlBody, 732, 424, 68, 'CULTO MIN', SColorMuted, 8, True);
      D.edtClockMin := CreateStudioEdit(D.Frm, PnlBody, 732, 442, 64, IntToStr(G_VMixCfg.ProductionClockMin));

      CreateStudioLabel(D.Frm, PnlBody, 16, 484, 520, 'TRANSICAO PADRAO & CACHE LOCAL DE MIDIA DE REDE (NAS/SMB)', SColorEmerald, 8, True);
      CreateStudioLabel(D.Frm, PnlBody, 16, 502, 130, 'TRANSICAO PADRAO', SColorMuted, 8, True);
      D.cboTransPadrao := CreateStudioCombo(D.Frm, PnlBody, 16, 520, 130);
      D.cboTransPadrao.Items.CommaText := 'Fade,Cut,Wipe,Slide,Zoom,Stinger,Forma';
      Idx := D.cboTransPadrao.Items.IndexOf(TransStyleStr);
      if Idx >= 0 then D.cboTransPadrao.ItemIndex := Idx else D.cboTransPadrao.ItemIndex := 0;
      CreateStudioLabel(D.Frm, PnlBody, 156, 502, 84, 'DURACAO (MS)', SColorMuted, 8, True);
      D.edtTransDurMs := CreateStudioEdit(D.Frm, PnlBody, 156, 520, 84, IntToStr(TransDur));

      D.chkNetCacheEn := CreateStudioToggle(D.Frm, PnlBody, 254, 522, 230, 'Ativar Cache SSD p/ Rede (UNC)', CacheEn);
      CreateStudioLabel(D.Frm, PnlBody, 496, 502, 140, 'LIMITE CACHE (MB)', SColorMuted, 8, True);
      D.edtNetCacheMaxMB := CreateStudioEdit(D.Frm, PnlBody, 496, 520, 140, IntToStr(CacheMaxMB));
      CreateStudioLabel(D.Frm, PnlBody, 648, 502, 148, 'MAX POR ARQUIVO (MB)', SColorMuted, 8, True);
      D.edtNetCacheFileMB := CreateStudioEdit(D.Frm, PnlBody, 648, 520, 148, IntToStr(CacheFileMB));

      CreateStudioBtn(D.Frm, D.Frm, 540, 640, 130, 36, 'Cancelar', wbsDarkSlate).ModalResult := mrCancel;
      CreateStudioBtn(D.Frm, D.Frm, 680, 640, 146, 36, 'Salvar Configuracoes', wbsSuccess, D.SalvarClick);

      D.Frm.ShowModal;
    finally
      D.Frm.Free;
    end;
  finally
    D.Free;
  end;
end;

{==============================================================================
  8. MODAL: CONFIGURACOES DE INPUT vMIX PRO (POSICAO, COR, KEYING, AUDIO, TRIGGERS)
 ==============================================================================}
type
  TDlgInputSettings = class
  public
    Frm: TForm;
    InputId: Integer;
    InputTitulo, InputTipo, InputCaminho: string;
    Profile: TInputProProfile;
    BusMask: Integer;
    AfvAtivo: Boolean;
    GainDb: Double;
    SampleBmp: TBitmap;
    btnTabPos, btnTabCor, btnTabKey, btnTabAud, btnTabTrg, btnTabWeb: TWebButton;
    TabPos, TabCor, TabKey, TabAud, TabTrg, TabWeb: TWebPanel;
    pbPreview: TPaintBox;
    // Posicao & Crop
    chkPosEn, chkMirror: TWebToggle;
    edtPanX, edtPanY, edtZoomX, edtZoomY, edtRot: TWebEdit;
    edtCropL, edtCropT, edtCropR, edtCropB: TWebEdit;
    // Cor & Gamma
    chkCorEn: TWebToggle;
    edtBright, edtContrast, edtSat, edtGamma, edtGainR, edtGainG, edtGainB: TWebEdit;
    // Keying (Chroma & Luma)
    chkChroma, chkLuma: TWebToggle;
    cboChromaCor: TWebComboBox;
    edtChromaTol, edtChromaSpill, edtLumaMin, edtLumaMax: TWebEdit;
    CustomChromaCol: TColor;
    // Audio & DSP
    edtGainDb, edtDelayMs, edtGateDb, edtCompRatio, edtEqL, edtEqM, edtEqH: TWebEdit;
    chkBusM, chkBusA, chkBusB, chkBusC, chkBusD, chkAfv, chkGate, chkComp: TWebToggle;
    // Triggers
    cboTrigIn, cboTrigTransOut, cboTrigOut: TWebComboBox;
    edtTrigDelay, edtTrigTarget: TWebEdit;
    // Web Browser (vMix Pro)
    edtWebUrl, edtWebW, edtWebH, edtWebZoom, edtWebReloadSec, edtWebCss: TWebEdit;
    chkWebAudio, chkWebMouse, chkWebKeyboard, chkWebTransp: TWebToggle;
    procedure SwitchTab(Idx: Integer);
    procedure TabPosClick(Sender: TObject);
    procedure TabCorClick(Sender: TObject);
    procedure TabKeyClick(Sender: TObject);
    procedure TabAudClick(Sender: TObject);
    procedure TabTrgClick(Sender: TObject);
    procedure TabWebClick(Sender: TObject);
    procedure LimparCacheWebClick(Sender: TObject);
    procedure PickChromaColorClick(Sender: TObject);
    procedure ResetTabClick(Sender: TObject);
    procedure FieldsToProfile;
    procedure ProfileToFields;
    procedure PreviewChange(Sender: TObject);
    procedure PaintPreview(Sender: TObject);
    procedure SalvarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

procedure TDlgInputSettings.SwitchTab(Idx: Integer);
begin
  TabPos.Visible := (Idx = 0);
  TabCor.Visible := (Idx = 1);
  TabKey.Visible := (Idx = 2);
  TabAud.Visible := (Idx = 3);
  TabTrg.Visible := (Idx = 4);
  if TabWeb <> nil then TabWeb.Visible := (Idx = 5);
  if Idx = 0 then btnTabPos.ButtonStyle := wbsPrimary else btnTabPos.ButtonStyle := wbsDarkSlate;
  if Idx = 1 then btnTabCor.ButtonStyle := wbsPrimary else btnTabCor.ButtonStyle := wbsDarkSlate;
  if Idx = 2 then btnTabKey.ButtonStyle := wbsPrimary else btnTabKey.ButtonStyle := wbsDarkSlate;
  if Idx = 3 then btnTabAud.ButtonStyle := wbsPrimary else btnTabAud.ButtonStyle := wbsDarkSlate;
  if Idx = 4 then btnTabTrg.ButtonStyle := wbsPrimary else btnTabTrg.ButtonStyle := wbsDarkSlate;
  if btnTabWeb <> nil then
  begin
    if Idx = 5 then btnTabWeb.ButtonStyle := wbsPrimary else btnTabWeb.ButtonStyle := wbsDarkSlate;
  end;
end;

procedure TDlgInputSettings.TabPosClick(Sender: TObject); begin SwitchTab(0); end;
procedure TDlgInputSettings.TabCorClick(Sender: TObject); begin SwitchTab(1); end;
procedure TDlgInputSettings.TabKeyClick(Sender: TObject); begin SwitchTab(2); end;
procedure TDlgInputSettings.TabAudClick(Sender: TObject); begin SwitchTab(3); end;
procedure TDlgInputSettings.TabTrgClick(Sender: TObject); begin SwitchTab(4); end;
procedure TDlgInputSettings.TabWebClick(Sender: TObject); begin SwitchTab(5); end;

procedure TDlgInputSettings.LimparCacheWebClick(Sender: TObject);
begin
  LimparCacheWebView2;
  WebSucesso('Cache e cookies do navegador WebView2 limpos com sucesso.', 'Cache Web Browser');
end;

procedure TDlgInputSettings.ProfileToFields;
begin
  chkPosEn.Checked  := Profile.Position.Enabled;
  chkMirror.Checked := Profile.Position.MirrorH;
  edtPanX.Text   := FormatFloat('0.00', Profile.Position.PanX);
  edtPanY.Text   := FormatFloat('0.00', Profile.Position.PanY);
  edtZoomX.Text  := FormatFloat('0.00', Profile.Position.ZoomX);
  edtZoomY.Text  := FormatFloat('0.00', Profile.Position.ZoomY);
  edtRot.Text    := FormatFloat('0.0', Profile.Position.RotateDeg);
  edtCropL.Text  := FormatFloat('0.00', Profile.Position.CropL);
  edtCropT.Text  := FormatFloat('0.00', Profile.Position.CropT);
  edtCropR.Text  := FormatFloat('0.00', Profile.Position.CropR);
  edtCropB.Text  := FormatFloat('0.00', Profile.Position.CropB);

  chkCorEn.Checked := Profile.Color.Enabled;
  edtBright.Text   := FormatFloat('0.00', Profile.Color.Brightness);
  edtContrast.Text := FormatFloat('0.00', Profile.Color.Contrast);
  edtSat.Text      := FormatFloat('0.00', Profile.Color.Saturation);
  edtGamma.Text    := FormatFloat('0.00', Profile.Color.Gamma);
  edtGainR.Text    := FormatFloat('0.00', Profile.Color.RedGain);
  edtGainG.Text    := FormatFloat('0.00', Profile.Color.GreenGain);
  edtGainB.Text    := FormatFloat('0.00', Profile.Color.BlueGain);

  chkChroma.Checked := Profile.Keying.ChromaActive;
  chkLuma.Checked   := Profile.Keying.LumaKeyActive;
  CustomChromaCol   := Profile.Keying.ChromaColor;
  if CustomChromaCol = TColor(RGB(0, 64, 192)) then cboChromaCor.ItemIndex := 1
  else if CustomChromaCol = TColor(RGB(0, 0, 0)) then cboChromaCor.ItemIndex := 2
  else if CustomChromaCol = TColor(RGB(0, 177, 64)) then cboChromaCor.ItemIndex := 0
  else cboChromaCor.ItemIndex := 3;
  edtChromaTol.Text   := IntToStr(Profile.Keying.ChromaTolerance);
  edtChromaSpill.Text := IntToStr(Profile.Keying.ChromaSpill);
  edtLumaMin.Text     := IntToStr(Profile.Keying.LumaMin);
  edtLumaMax.Text     := IntToStr(Profile.Keying.LumaMax);

  edtGainDb.Text    := FormatFloat('0.0', GainDb);
  chkBusM.Checked   := (BusMask and VMIX_BUS_BIT_MASTER) <> 0;
  chkBusA.Checked   := (BusMask and VMIX_BUS_BIT_A) <> 0;
  chkBusB.Checked   := (BusMask and VMIX_BUS_BIT_B) <> 0;
  chkBusC.Checked   := (BusMask and VMIX_BUS_BIT_C) <> 0;
  chkBusD.Checked   := (BusMask and VMIX_BUS_BIT_D) <> 0;
  chkAfv.Checked    := AfvAtivo;
  chkGate.Checked   := Profile.NoiseGateEnabled;
  edtGateDb.Text    := FormatFloat('0.0', Profile.NoiseGateDb);
  chkComp.Checked   := Profile.CompressorEnabled;
  edtCompRatio.Text := FormatFloat('0.0', Profile.CompressorRatio);
  edtDelayMs.Text   := IntToStr(Profile.AudioDelayMs);
  edtEqL.Text       := FormatFloat('0.0', Profile.EqLowDb);
  edtEqM.Text       := FormatFloat('0.0', Profile.EqMidDb);
  edtEqH.Text       := FormatFloat('0.0', Profile.EqHighDb);

  if cboTrigIn.Items.IndexOf(Profile.Trigger.OnTransitionIn) >= 0 then
    cboTrigIn.ItemIndex := cboTrigIn.Items.IndexOf(Profile.Trigger.OnTransitionIn)
  else
    cboTrigIn.ItemIndex := 0;
  if (cboTrigTransOut <> nil) then
  begin
    if cboTrigTransOut.Items.IndexOf(Profile.Trigger.OnTransitionOut) >= 0 then
      cboTrigTransOut.ItemIndex := cboTrigTransOut.Items.IndexOf(Profile.Trigger.OnTransitionOut)
    else
      cboTrigTransOut.ItemIndex := 0;
  end;
  if cboTrigOut.Items.IndexOf(Profile.Trigger.OnCompletion) >= 0 then
    cboTrigOut.ItemIndex := cboTrigOut.Items.IndexOf(Profile.Trigger.OnCompletion)
  else
    cboTrigOut.ItemIndex := 0;
  edtTrigDelay.Text  := IntToStr(Profile.Trigger.DelayMs);
  edtTrigTarget.Text := IntToStr(Profile.Trigger.TargetInputId);

  if edtWebUrl <> nil then
  begin
    edtWebUrl.Text        := ExtractWebBrowserUrl(InputCaminho);
    edtWebW.Text          := IntToStr(Profile.Browser.Width);
    edtWebH.Text          := IntToStr(Profile.Browser.Height);
    edtWebZoom.Text       := IntToStr(Profile.Browser.ZoomPct);
    edtWebReloadSec.Text  := IntToStr(Profile.Browser.AutoReloadSec);
    edtWebCss.Text        := Profile.Browser.CustomCSS;
    chkWebAudio.Checked   := Profile.Browser.AudioEnabled;
    chkWebMouse.Checked   := Profile.Browser.MouseEnabled;
    chkWebKeyboard.Checked := Profile.Browser.KeyboardEnabled;
    chkWebTransp.Checked  := Profile.Browser.TransparentBg;
  end;
end;

procedure TDlgInputSettings.FieldsToProfile;
begin
  Profile.Position.Enabled   := chkPosEn.Checked;
  Profile.Position.MirrorH   := chkMirror.Checked;
  Profile.Position.PanX      := EnsureRange(SafeStrToFloatDef(edtPanX.Text, 0.0), -1.0, 1.0);
  Profile.Position.PanY      := EnsureRange(SafeStrToFloatDef(edtPanY.Text, 0.0), -1.0, 1.0);
  Profile.Position.ZoomX     := EnsureRange(SafeStrToFloatDef(edtZoomX.Text, 1.0), 0.10, 4.00);
  Profile.Position.ZoomY     := EnsureRange(SafeStrToFloatDef(edtZoomY.Text, 1.0), 0.10, 4.00);
  Profile.Position.RotateDeg := EnsureRange(SafeStrToFloatDef(edtRot.Text, 0.0), -180.0, 180.0);
  Profile.Position.CropL     := EnsureRange(SafeStrToFloatDef(edtCropL.Text, 0.0), 0.0, 0.49);
  Profile.Position.CropT     := EnsureRange(SafeStrToFloatDef(edtCropT.Text, 0.0), 0.0, 0.49);
  Profile.Position.CropR     := EnsureRange(SafeStrToFloatDef(edtCropR.Text, 0.0), 0.0, 0.49);
  Profile.Position.CropB     := EnsureRange(SafeStrToFloatDef(edtCropB.Text, 0.0), 0.0, 0.49);

  Profile.Color.Enabled    := chkCorEn.Checked;
  Profile.Color.Brightness := EnsureRange(SafeStrToFloatDef(edtBright.Text, 0.0), -0.50, 0.50);
  Profile.Color.Contrast   := EnsureRange(SafeStrToFloatDef(edtContrast.Text, 1.0), 0.50, 2.00);
  Profile.Color.Saturation := EnsureRange(SafeStrToFloatDef(edtSat.Text, 1.0), 0.00, 2.00);
  Profile.Color.Gamma      := EnsureRange(SafeStrToFloatDef(edtGamma.Text, 1.0), 0.40, 2.40);
  Profile.Color.RedGain    := EnsureRange(SafeStrToFloatDef(edtGainR.Text, 1.0), 0.50, 1.50);
  Profile.Color.GreenGain  := EnsureRange(SafeStrToFloatDef(edtGainG.Text, 1.0), 0.50, 1.50);
  Profile.Color.BlueGain   := EnsureRange(SafeStrToFloatDef(edtGainB.Text, 1.0), 0.50, 1.50);

  Profile.Keying.ChromaActive    := chkChroma.Checked;
  Profile.Keying.LumaKeyActive   := chkLuma.Checked;
  case cboChromaCor.ItemIndex of
    0: Profile.Keying.ChromaColor := RGB(0, 177, 64);
    1: Profile.Keying.ChromaColor := RGB(0, 64, 192);
    2: Profile.Keying.ChromaColor := RGB(0, 0, 0);
  else
    Profile.Keying.ChromaColor := CustomChromaCol;
  end;
  Profile.Keying.ChromaTolerance := EnsureRange(StrToIntDef(edtChromaTol.Text, 48), 2, 220);
  Profile.Keying.ChromaSpill     := EnsureRange(StrToIntDef(edtChromaSpill.Text, 15), 0, 100);
  Profile.Keying.LumaMin         := EnsureRange(StrToIntDef(edtLumaMin.Text, 12), 0, 255);
  Profile.Keying.LumaMax         := EnsureRange(StrToIntDef(edtLumaMax.Text, 255), 0, 255);

  GainDb := EnsureRange(SafeStrToFloatDef(edtGainDb.Text, 0.0), -48.0, 12.0);
  BusMask := 0;
  if chkBusM.Checked then BusMask := BusMask or VMIX_BUS_BIT_MASTER;
  if chkBusA.Checked then BusMask := BusMask or VMIX_BUS_BIT_A;
  if chkBusB.Checked then BusMask := BusMask or VMIX_BUS_BIT_B;
  if chkBusC.Checked then BusMask := BusMask or VMIX_BUS_BIT_C;
  if chkBusD.Checked then BusMask := BusMask or VMIX_BUS_BIT_D;
  if BusMask = 0 then BusMask := VMIX_BUS_BIT_MASTER;
  AfvAtivo := chkAfv.Checked;
  Profile.NoiseGateEnabled  := chkGate.Checked;
  Profile.NoiseGateDb       := EnsureRange(SafeStrToFloatDef(edtGateDb.Text, -48.0), -80.0, -6.0);
  Profile.CompressorEnabled := chkComp.Checked;
  Profile.CompressorRatio   := EnsureRange(SafeStrToFloatDef(edtCompRatio.Text, 2.5), 1.0, 20.0);
  Profile.AudioDelayMs      := EnsureRange(StrToIntDef(edtDelayMs.Text, 0), 0, 1000);
  Profile.EqLowDb           := EnsureRange(SafeStrToFloatDef(edtEqL.Text, 0.0), -18.0, 18.0);
  Profile.EqMidDb           := EnsureRange(SafeStrToFloatDef(edtEqM.Text, 0.0), -18.0, 18.0);
  Profile.EqHighDb          := EnsureRange(SafeStrToFloatDef(edtEqH.Text, 0.0), -18.0, 18.0);

  Profile.Trigger.OnTransitionIn  := Trim(cboTrigIn.Text);
  if cboTrigTransOut <> nil then
    Profile.Trigger.OnTransitionOut := Trim(cboTrigTransOut.Text);
  Profile.Trigger.OnCompletion    := Trim(cboTrigOut.Text);
  Profile.Trigger.DelayMs        := EnsureRange(StrToIntDef(edtTrigDelay.Text, 0), 0, 60000);
  Profile.Trigger.TargetInputId  := StrToIntDef(edtTrigTarget.Text, 0);

  if edtWebUrl <> nil then
  begin
    Profile.Browser.Width           := EnsureRange(StrToIntDef(edtWebW.Text, 1920), 0, 7680);
    Profile.Browser.Height          := EnsureRange(StrToIntDef(edtWebH.Text, 1080), 0, 4320);
    Profile.Browser.ZoomPct         := EnsureRange(StrToIntDef(edtWebZoom.Text, 100), 25, 300);
    Profile.Browser.AutoReloadSec   := EnsureRange(StrToIntDef(edtWebReloadSec.Text, 0), 0, 86400);
    Profile.Browser.CustomCSS       := Trim(edtWebCss.Text);
    Profile.Browser.AudioEnabled    := chkWebAudio.Checked;
    Profile.Browser.MouseEnabled    := chkWebMouse.Checked;
    Profile.Browser.KeyboardEnabled := chkWebKeyboard.Checked;
    Profile.Browser.TransparentBg   := chkWebTransp.Checked;
  end;
end;

procedure TDlgInputSettings.PickChromaColorClick(Sender: TObject);
var
  Dlg: TColorDialog;
begin
  Dlg := TColorDialog.Create(Frm);
  try
    Dlg.Color := CustomChromaCol;
    if Dlg.Execute then
    begin
      CustomChromaCol := Dlg.Color;
      cboChromaCor.ItemIndex := 3;
      PreviewChange(nil);
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TDlgInputSettings.ResetTabClick(Sender: TObject);
var
  Def: TInputProProfile;
begin
  Def := DefaultInputProProfile(InputId);
  Profile := Def;
  GainDb := 0.0;
  BusMask := VMIX_BUS_BIT_MASTER or VMIX_BUS_BIT_A;
  AfvAtivo := True;
  ProfileToFields;
  if pbPreview <> nil then pbPreview.Invalidate;
end;

procedure TDlgInputSettings.PreviewChange(Sender: TObject);
begin
  FieldsToProfile;
  if pbPreview <> nil then pbPreview.Invalidate;
end;

procedure TDlgInputSettings.PaintPreview(Sender: TObject);
var
  C: TCanvas;
  R: TRect;
  Bmp: TBitmap;
begin
  C := pbPreview.Canvas;
  R := pbPreview.ClientRect;
  C.Brush.Color := SColorBg;
  C.FillRect(R);

  Bmp := TBitmap.Create;
  try
    Bmp.PixelFormat := pf32bit;
    Bmp.Width := Max(64, R.Right);
    Bmp.Height := Max(48, R.Bottom);
    if (SampleBmp <> nil) and (not SampleBmp.Empty) then
    begin
      SetStretchBltMode(Bmp.Canvas.Handle, HALFTONE);
      Bmp.Canvas.StretchDraw(Rect(0, 0, Bmp.Width, Bmp.Height), SampleBmp);
    end
    else
    begin
      // Padrao SMPTE/Studio para testar Cor/Keying/Crop ao vivo
      Bmp.Canvas.Brush.Color := RGB(230, 230, 230); Bmp.Canvas.FillRect(Rect(0, 0, Bmp.Width div 4, Bmp.Height));
      Bmp.Canvas.Brush.Color := RGB(234, 179, 8);   Bmp.Canvas.FillRect(Rect(Bmp.Width div 4, 0, Bmp.Width div 2, Bmp.Height));
      Bmp.Canvas.Brush.Color := RGB(0, 177, 64);    Bmp.Canvas.FillRect(Rect(Bmp.Width div 2, 0, (Bmp.Width * 3) div 4, Bmp.Height));
      Bmp.Canvas.Brush.Color := RGB(37, 99, 235);   Bmp.Canvas.FillRect(Rect((Bmp.Width * 3) div 4, 0, Bmp.Width, Bmp.Height));
    end;
    AplicarProcessamentoInputBitmap(Bmp, Profile.Color, Profile.Position, Profile.Keying);
    C.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
  C.Pen.Color := SColorSky;
  C.Brush.Style := bsClear;
  C.Rectangle(R);
end;

procedure TDlgInputSettings.SalvarClick(Sender: TObject);
var
  qr: TIB_Query;
  NovoSpecWeb: string;
begin
  FieldsToProfile;
  SaveInputProProfile(Profile);

  NovoSpecWeb := '';
  if IsWebBrowserSpec(InputCaminho) and (edtWebUrl <> nil) and (Trim(edtWebUrl.Text) <> '') then
    NovoSpecWeb := BuildWebBrowserSpec(edtWebUrl.Text);

  if (dmDados <> nil) and dmDados.cnMestre.Connected and (InputId > 0) then
  begin
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := dmDados.IB_Transaction1;
      if NovoSpecWeb <> '' then
      begin
        qr.SQL.Text :=
          'UPDATE MATERIAS SET ' +
          '  CAMINHO_ARQUIVO = :CAM, DISPOSITIVO_ID = :DID, ' +
          '  CHROMA_ATIVO = :CA, CHROMA_COR = :CC, CHROMA_TOLERANCIA = :CT, ' +
          '  CROP_LEFT = :CL, CROP_TOP = :CTOP, CROP_RIGHT = :CR, CROP_BOTTOM = :CB, ' +
          '  BUS_DESTINO = :BD, GANHO_DB = :GD, AFV_ATIVO = :AFV ' +
          'WHERE ID_MATERIA = :ID';
        qr.ParamByName('CAM').AsString := Copy(NovoSpecWeb, 1, 300);
        qr.ParamByName('DID').AsString := Copy(NovoSpecWeb, 1, 300);
      end
      else
        qr.SQL.Text :=
          'UPDATE MATERIAS SET ' +
          '  CHROMA_ATIVO = :CA, CHROMA_COR = :CC, CHROMA_TOLERANCIA = :CT, ' +
          '  CROP_LEFT = :CL, CROP_TOP = :CTOP, CROP_RIGHT = :CR, CROP_BOTTOM = :CB, ' +
          '  BUS_DESTINO = :BD, GANHO_DB = :GD, AFV_ATIVO = :AFV ' +
          'WHERE ID_MATERIA = :ID';
      if Profile.Keying.ChromaActive then qr.ParamByName('CA').AsString := 'S' else qr.ParamByName('CA').AsString := 'N';
      qr.ParamByName('CC').AsInteger := Integer(Profile.Keying.ChromaColor);
      qr.ParamByName('CT').AsInteger := Profile.Keying.ChromaTolerance;
      qr.ParamByName('CL').AsFloat   := Profile.Position.CropL * 100.0;
      qr.ParamByName('CTOP').AsFloat := Profile.Position.CropT * 100.0;
      qr.ParamByName('CR').AsFloat   := Profile.Position.CropR * 100.0;
      qr.ParamByName('CB').AsFloat   := Profile.Position.CropB * 100.0;
      qr.ParamByName('BD').AsString  := BusMaskToText(BusMask);
      qr.ParamByName('GD').AsFloat   := GainDb;
      if AfvAtivo then qr.ParamByName('AFV').AsString := 'S' else qr.ParamByName('AFV').AsString := 'N';
      qr.ParamByName('ID').AsInteger := InputId;
      try
        qr.ExecSQL;
        dmDados.IB_Transaction1.CommitRetaining;
      except
      end;
    finally
      qr.Free;
    end;
  end;

  if FormExibicao <> nil then
    FormExibicao.AplicarInputProProfile(Profile);

  Frm.ModalResult := mrOk;
end;

procedure TDlgInputSettings.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Frm.ModalResult := mrCancel;
end;

function ExecutarDialogoInputSettingsVMix(AIdMateria: Integer; const ATitulo, ATipo, ACaminho: string;
  out AChanged: Boolean): Boolean;
var
  D: TDlgInputSettings;
  Hdr, PnlBody, PnlPrev: TWebPanel;
  qr: TIB_Query;
begin
  AChanged := False;
  D := TDlgInputSettings.Create;
  try
    D.InputId := AIdMateria;
    D.InputTitulo := ATitulo;
    D.InputTipo := ATipo;
    D.InputCaminho := ACaminho;
    D.Profile := LoadInputProProfile(AIdMateria);
    D.BusMask := VMIX_BUS_BIT_MASTER or VMIX_BUS_BIT_A;
    D.AfvAtivo := True;
    D.GainDb := 0.0;

    if (dmDados <> nil) and dmDados.cnMestre.Connected and (AIdMateria > 0) then
    begin
      qr := TIB_Query.Create(nil);
      try
        qr.IB_Connection := dmDados.cnMestre;
        qr.IB_Transaction := dmDados.IB_Transaction1;
        qr.SQL.Text := 'SELECT CHROMA_ATIVO, CHROMA_COR, CHROMA_TOLERANCIA, BUS_DESTINO, GANHO_DB, AFV_ATIVO ' +
                       'FROM MATERIAS WHERE ID_MATERIA = :ID';
        qr.ParamByName('ID').AsInteger := AIdMateria;
        try
          qr.Open;
          if not qr.Eof then
          begin
            if qr.FindField('CHROMA_ATIVO') <> nil then
              D.Profile.Keying.ChromaActive := UpperCase(Trim(qr.FieldByName('CHROMA_ATIVO').AsString)) = 'S';
            if (qr.FindField('CHROMA_COR') <> nil) and (qr.FieldByName('CHROMA_COR').AsInteger <> 0) then
              D.Profile.Keying.ChromaColor := TColor(qr.FieldByName('CHROMA_COR').AsInteger);
            if (qr.FindField('CHROMA_TOLERANCIA') <> nil) and (qr.FieldByName('CHROMA_TOLERANCIA').AsInteger > 0) then
              D.Profile.Keying.ChromaTolerance := qr.FieldByName('CHROMA_TOLERANCIA').AsInteger;
            if qr.FindField('BUS_DESTINO') <> nil then
              D.BusMask := ParseBusMaskText(qr.FieldByName('BUS_DESTINO').AsString);
            if qr.FindField('GANHO_DB') <> nil then
              D.GainDb := qr.FieldByName('GANHO_DB').AsFloat;
            if qr.FindField('AFV_ATIVO') <> nil then
              D.AfvAtivo := UpperCase(Trim(qr.FieldByName('AFV_ATIVO').AsString)) <> 'N';
          end;
          qr.Close;
        except
        end;
      finally
        qr.Free;
      end;
    end;

    D.SampleBmp := TBitmap.Create;
    try
      if (FormMaterias <> nil) and FormMaterias.CopiarAmostraEntradaParaBitmap(AIdMateria, ACaminho, ATipo, D.SampleBmp) then
      begin
        // Quadro real (imagem, miniatura ou captura ao vivo do Program) carregado com sucesso
      end
      else if (FormExibicao <> nil) and FormExibicao.Visible then
        FormExibicao.CopiarQuadroAtualProgram(D.SampleBmp, 280, 160);
    except
    end;

    D.Frm := CreateStudioForm('Input Settings vMix Pro — ' + Copy(ATitulo, 1, 50), 920, 560, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      D.btnTabPos := CreateStudioBtn(D.Frm, D.Frm, 14, 62, 134, 34, 'Posicao / Crop', wbsPrimary, D.TabPosClick);
      D.btnTabCor := CreateStudioBtn(D.Frm, D.Frm, 154, 62, 134, 34, 'Cor / Gamma', wbsDarkSlate, D.TabCorClick);
      D.btnTabKey := CreateStudioBtn(D.Frm, D.Frm, 294, 62, 144, 34, 'Chroma / Luma Key', wbsDarkSlate, D.TabKeyClick);
      D.btnTabAud := CreateStudioBtn(D.Frm, D.Frm, 444, 62, 144, 34, 'Audio / DSP / Bus', wbsDarkSlate, D.TabAudClick);
      D.btnTabTrg := CreateStudioBtn(D.Frm, D.Frm, 594, 62, 114, 34, 'Triggers', wbsDarkSlate, D.TabTrgClick);
      D.btnTabWeb := CreateStudioBtn(D.Frm, D.Frm, 714, 62, 134, 34, 'Web Browser', wbsDarkSlate, D.TabWebClick);
      D.btnTabWeb.Visible := IsWebBrowserSpec(ACaminho);

      PnlBody := CreateStudioPanel(D.Frm, D.Frm, 14, 102, 600, 398, wprDarkPreview);
      PnlPrev := CreateStudioPanel(D.Frm, D.Frm, 624, 102, 282, 398, wprDarkPreview);
      CreateStudioLabel(D.Frm, PnlPrev, 12, 12, 250, 'PREVIEW PROCESSAMENTO (REALTIME)', SColorSky, 8, True);
      D.pbPreview := TPaintBox.Create(D.Frm);
      D.pbPreview.Parent := PnlPrev;
      D.pbPreview.SetBounds(12, 36, 258, 160);
      D.pbPreview.OnPaint := D.PaintPreview;
      CreateStudioLabel(D.Frm, PnlPrev, 12, 210, 258, 'Tipo: ' + ATipo, SColorText, 9, True);
      CreateStudioLabel(D.Frm, PnlPrev, 12, 232, 258, 'ID #' + IntToStr(AIdMateria) + '  |  ' + Copy(ATitulo, 1, 34), SColorMuted, 8, False);
      CreateStudioBtn(D.Frm, PnlPrev, 12, 268, 258, 34, 'Atualizar Preview Agora', wbsPrimary, D.PreviewChange);
      CreateStudioBtn(D.Frm, PnlPrev, 12, 310, 258, 34, 'Restaurar Padroes Studio', wbsDarkSlate, D.ResetTabClick);

      // TAB 0: Posicao / Crop
      D.TabPos := CreateStudioPanel(D.Frm, PnlBody, 0, 0, 600, 398, wprDarkPreview);
      CreateStudioLabel(D.Frm, D.TabPos, 16, 12, 320, 'TRANSFORMACAO ESPACIAL & CLIPPING CROP', SColorSky, 8, True);
      D.chkPosEn  := CreateStudioToggle(D.Frm, D.TabPos, 16, 38, 240, 'Ativar Posicao / Zoom / Crop', False);
      D.chkMirror := CreateStudioToggle(D.Frm, D.TabPos, 280, 38, 220, 'Espelhar Horizontal (Mirror)', False);
      CreateStudioLabel(D.Frm, D.TabPos, 16, 76, 120, 'PAN X (-1..1)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabPos, 152, 76, 120, 'PAN Y (-1..1)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabPos, 288, 76, 120, 'ZOOM X (0.1..4)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabPos, 424, 76, 120, 'ZOOM Y (0.1..4)', SColorMuted, 8, True);
      D.edtPanX  := CreateStudioEdit(D.Frm, D.TabPos, 16, 94, 120, '0.00');
      D.edtPanY  := CreateStudioEdit(D.Frm, D.TabPos, 152, 94, 120, '0.00');
      D.edtZoomX := CreateStudioEdit(D.Frm, D.TabPos, 288, 94, 120, '1.00');
      D.edtZoomY := CreateStudioEdit(D.Frm, D.TabPos, 424, 94, 120, '1.00');

      CreateStudioLabel(D.Frm, D.TabPos, 16, 140, 140, 'ROTACAO (GRAUS)', SColorMuted, 8, True);
      D.edtRot := CreateStudioEdit(D.Frm, D.TabPos, 16, 158, 120, '0.0');

      CreateStudioLabel(D.Frm, D.TabPos, 16, 204, 300, 'CROP NORMALIZADO (0.00 A 0.49 POR BORDA)', SColorEmerald, 8, True);
      CreateStudioLabel(D.Frm, D.TabPos, 16, 228, 120, 'ESQUERDA (L)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabPos, 152, 228, 120, 'TOPO (T)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabPos, 288, 228, 120, 'DIREITA (R)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabPos, 424, 228, 120, 'BASE (B)', SColorMuted, 8, True);
      D.edtCropL := CreateStudioEdit(D.Frm, D.TabPos, 16, 246, 120, '0.00');
      D.edtCropT := CreateStudioEdit(D.Frm, D.TabPos, 152, 246, 120, '0.00');
      D.edtCropR := CreateStudioEdit(D.Frm, D.TabPos, 288, 246, 120, '0.00');
      D.edtCropB := CreateStudioEdit(D.Frm, D.TabPos, 424, 246, 120, '0.00');

      // TAB 1: Cor / Gamma (vMix Shader 9 Lift/Gamma/Gain/Sat)
      D.TabCor := CreateStudioPanel(D.Frm, PnlBody, 0, 0, 600, 398, wprDarkPreview);
      D.TabCor.Visible := False;
      CreateStudioLabel(D.Frm, D.TabCor, 16, 12, 420, 'CORRECAO DE COR (LIFT / CONTRASTE / SATURACAO / GAMMA)', SColorSky, 8, True);
      D.chkCorEn := CreateStudioToggle(D.Frm, D.TabCor, 16, 38, 260, 'Ativar Processamento de Cor', False);
      CreateStudioLabel(D.Frm, D.TabCor, 16, 78, 130, 'LIFT / BRILHO (-0.5..0.5)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabCor, 160, 78, 130, 'CONTRASTE (0.5..2.0)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabCor, 304, 78, 130, 'SATURACAO (0.0..2.0)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabCor, 448, 78, 130, 'GAMMA (0.4..2.4)', SColorMuted, 8, True);
      D.edtBright   := CreateStudioEdit(D.Frm, D.TabCor, 16, 96, 130, '0.00');
      D.edtContrast := CreateStudioEdit(D.Frm, D.TabCor, 160, 96, 130, '1.00');
      D.edtSat      := CreateStudioEdit(D.Frm, D.TabCor, 304, 96, 130, '1.00');
      D.edtGamma    := CreateStudioEdit(D.Frm, D.TabCor, 448, 96, 130, '1.00');

      CreateStudioLabel(D.Frm, D.TabCor, 16, 146, 360, 'GANHO POR CANAL RGB (0.50 A 1.50)', SColorEmerald, 8, True);
      CreateStudioLabel(D.Frm, D.TabCor, 16, 170, 150, 'GANHO VERMELHO (R)', SColorRose, 8, True);
      CreateStudioLabel(D.Frm, D.TabCor, 200, 170, 150, 'GANHO VERDE (G)', SColorEmerald, 8, True);
      CreateStudioLabel(D.Frm, D.TabCor, 384, 170, 150, 'GANHO AZUL (B)', SColorSky, 8, True);
      D.edtGainR := CreateStudioEdit(D.Frm, D.TabCor, 16, 188, 160, '1.00');
      D.edtGainG := CreateStudioEdit(D.Frm, D.TabCor, 200, 188, 160, '1.00');
      D.edtGainB := CreateStudioEdit(D.Frm, D.TabCor, 384, 188, 160, '1.00');

      // TAB 2: Chroma & Luma Key
      D.TabKey := CreateStudioPanel(D.Frm, PnlBody, 0, 0, 600, 398, wprDarkPreview);
      D.TabKey.Visible := False;
      CreateStudioLabel(D.Frm, D.TabKey, 16, 12, 340, 'CHROMA KEY + SUPRESSAO SPILL + LUMA KEY', SColorEmerald, 8, True);
      D.chkChroma := CreateStudioToggle(D.Frm, D.TabKey, 16, 38, 220, 'Ativar Chroma Key', False);
      CreateStudioLabel(D.Frm, D.TabKey, 16, 76, 180, 'COR CHAVE', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabKey, 274, 76, 120, 'TOLERANCIA', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabKey, 410, 76, 130, 'SPILL REDUCE (%)', SColorMuted, 8, True);
      D.cboChromaCor := CreateStudioCombo(D.Frm, D.TabKey, 16, 94, 160);
      D.cboChromaCor.Items.CommaText := 'Verde Studio,Azul Studio,Preto,Personalizada';
      CreateStudioBtn(D.Frm, D.TabKey, 184, 94, 80, 30, 'Cor...', wbsDarkSlate, D.PickChromaColorClick);
      D.edtChromaTol   := CreateStudioEdit(D.Frm, D.TabKey, 274, 94, 120, '48');
      D.edtChromaSpill := CreateStudioEdit(D.Frm, D.TabKey, 410, 94, 130, '15');

      CreateStudioLabel(D.Frm, D.TabKey, 16, 150, 300, 'LUMA KEY (CHAVE DE LUMINANCIA 0..255)', SColorAmber, 8, True);
      D.chkLuma := CreateStudioToggle(D.Frm, D.TabKey, 16, 174, 240, 'Ativar Luma Key', False);
      CreateStudioLabel(D.Frm, D.TabKey, 16, 210, 150, 'LUMA MIN (0..255)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabKey, 200, 210, 150, 'LUMA MAX (0..255)', SColorMuted, 8, True);
      D.edtLumaMin := CreateStudioEdit(D.Frm, D.TabKey, 16, 228, 150, '12');
      D.edtLumaMax := CreateStudioEdit(D.Frm, D.TabKey, 200, 228, 150, '255');

      // TAB 3: Audio / DSP / Routing
      D.TabAud := CreateStudioPanel(D.Frm, PnlBody, 0, 0, 600, 398, wprDarkPreview);
      D.TabAud.Visible := False;
      CreateStudioLabel(D.Frm, D.TabAud, 16, 12, 420, 'ROTEAMENTO DE BUSES (M / A / B / C / D) & DSP DE AUDIO', SColorSky, 8, True);
      D.chkBusM := CreateStudioToggle(D.Frm, D.TabAud, 16, 40, 110, 'Master (M)', True);
      D.chkBusA := CreateStudioToggle(D.Frm, D.TabAud, 132, 40, 100, 'Bus A', True);
      D.chkBusB := CreateStudioToggle(D.Frm, D.TabAud, 236, 40, 100, 'Bus B', False);
      D.chkBusC := CreateStudioToggle(D.Frm, D.TabAud, 340, 40, 100, 'Bus C', False);
      D.chkBusD := CreateStudioToggle(D.Frm, D.TabAud, 444, 40, 100, 'Bus D', False);
      D.chkAfv  := CreateStudioToggle(D.Frm, D.TabAud, 16, 74, 280, 'Audio Follows Video (AFV no Corte)', True);

      CreateStudioLabel(D.Frm, D.TabAud, 16, 114, 150, 'GANHO INPUT (dB)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabAud, 180, 114, 150, 'AUDIO DELAY (ms)', SColorMuted, 8, True);
      D.edtGainDb  := CreateStudioEdit(D.Frm, D.TabAud, 16, 132, 148, '0.0');
      D.edtDelayMs := CreateStudioEdit(D.Frm, D.TabAud, 180, 132, 148, '0');

      D.chkGate := CreateStudioToggle(D.Frm, D.TabAud, 16, 180, 190, 'Noise Gate Threshold (dB)', False);
      D.edtGateDb := CreateStudioEdit(D.Frm, D.TabAud, 212, 176, 110, '-48.0');
      D.chkComp := CreateStudioToggle(D.Frm, D.TabAud, 16, 218, 190, 'Compressor Ratio (x:1)', False);
      D.edtCompRatio := CreateStudioEdit(D.Frm, D.TabAud, 212, 214, 110, '2.5');

      CreateStudioLabel(D.Frm, D.TabAud, 16, 260, 400, 'EQUALIZACAO 3 BANDAS (dB: -18 A +18)', SColorEmerald, 8, True);
      CreateStudioLabel(D.Frm, D.TabAud, 16, 282, 120, 'GRAVES (LOW)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabAud, 152, 282, 120, 'MEDIOS (MID)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabAud, 288, 282, 120, 'AGUDOS (HIGH)', SColorMuted, 8, True);
      D.edtEqL := CreateStudioEdit(D.Frm, D.TabAud, 16, 300, 120, '0.0');
      D.edtEqM := CreateStudioEdit(D.Frm, D.TabAud, 152, 300, 120, '0.0');
      D.edtEqH := CreateStudioEdit(D.Frm, D.TabAud, 288, 300, 120, '0.0');

      // TAB 4: Triggers
      D.TabTrg := CreateStudioPanel(D.Frm, PnlBody, 0, 0, 600, 398, wprDarkPreview);
      D.TabTrg.Visible := False;
      CreateStudioLabel(D.Frm, D.TabTrg, 16, 12, 460, 'AUTOMACAO POR TRIGGERS (ENTRADA / SAIDA / FIM DA MIDIA)', SColorAmber, 8, True);
      CreateStudioLabel(D.Frm, D.TabTrg, 16, 42, 340, 'ON TRANSITION IN (AO ENTRAR NO PROGRAM)', SColorMuted, 8, True);
      D.cboTrigIn := CreateStudioCombo(D.Frm, D.TabTrg, 16, 60, 420);
      D.cboTrigIn.Items.CommaText := 'None,OverlayInput1,OverlayInput2,OverlayInput3,OverlayInput4,OverlayOffAll,AudioOn,AudioOff';

      CreateStudioLabel(D.Frm, D.TabTrg, 16, 102, 340, 'ON TRANSITION OUT (AO SAIR DO PROGRAM)', SColorMuted, 8, True);
      D.cboTrigTransOut := CreateStudioCombo(D.Frm, D.TabTrg, 16, 120, 420);
      D.cboTrigTransOut.Items.CommaText := 'None,OverlayOffAll,OverlayOff1,OverlayOff2,OverlayOff3,OverlayOff4,AudioOff';

      CreateStudioLabel(D.Frm, D.TabTrg, 16, 162, 340, 'ON COMPLETION (AO TERMINAR A MIDIA)', SColorMuted, 8, True);
      D.cboTrigOut := CreateStudioCombo(D.Frm, D.TabTrg, 16, 180, 420);
      D.cboTrigOut.Items.CommaText := 'None,NextInput,FadeToInput,CutToInput,OverlayOffAll,FTB';

      CreateStudioLabel(D.Frm, D.TabTrg, 16, 226, 170, 'DELAY DISPARO (ms)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabTrg, 200, 226, 220, 'ID INPUT ALVO (OPCIONAL)', SColorMuted, 8, True);
      D.edtTrigDelay  := CreateStudioEdit(D.Frm, D.TabTrg, 16, 244, 170, '0');
      D.edtTrigTarget := CreateStudioEdit(D.Frm, D.TabTrg, 200, 244, 236, '0');

      // TAB 5: Web Browser (vMix Pro 29 - Chromium WebView2)
      D.TabWeb := CreateStudioPanel(D.Frm, PnlBody, 0, 0, 600, 398, wprDarkPreview);
      D.TabWeb.Visible := False;
      CreateStudioLabel(D.Frm, D.TabWeb, 16, 12, 560, 'CONFIGURACAO WEB BROWSER (CHROMIUM / YOUTUBE / CUSTOM CSS)', SColorSky, 8, True);
      CreateStudioLabel(D.Frm, D.TabWeb, 16, 38, 300, 'URL DO NAVEGADOR (HTTP / HTTPS)', SColorMuted, 8, True);
      D.edtWebUrl := CreateStudioEdit(D.Frm, D.TabWeb, 16, 56, 560, '');

      CreateStudioLabel(D.Frm, D.TabWeb, 16, 98, 124, 'LARGURA (PX, 0=AUTO)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabWeb, 154, 98, 124, 'ALTURA (PX, 0=AUTO)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabWeb, 292, 98, 124, 'ZOOM (%) 25..300', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabWeb, 430, 98, 146, 'AUTO-RELOAD (SEG, 0=OFF)', SColorMuted, 8, True);
      D.edtWebW         := CreateStudioEdit(D.Frm, D.TabWeb, 16, 116, 124, '1920');
      D.edtWebH         := CreateStudioEdit(D.Frm, D.TabWeb, 154, 116, 124, '1080');
      D.edtWebZoom      := CreateStudioEdit(D.Frm, D.TabWeb, 292, 116, 124, '100');
      D.edtWebReloadSec := CreateStudioEdit(D.Frm, D.TabWeb, 430, 116, 146, '0');

      D.chkWebAudio    := CreateStudioToggle(D.Frm, D.TabWeb, 16, 162, 260, 'Capturar Audio da Pagina', True);
      D.chkWebMouse    := CreateStudioToggle(D.Frm, D.TabWeb, 292, 162, 280, 'Permitir Clique / Mouse na Pagina', True);
      D.chkWebKeyboard := CreateStudioToggle(D.Frm, D.TabWeb, 16, 198, 260, 'Teclado Habilitado (Desativa Atalhos)', False);
      D.chkWebTransp   := CreateStudioToggle(D.Frm, D.TabWeb, 292, 198, 280, 'Fundo Transparente (Overlays HTML)', False);

      CreateStudioLabel(D.Frm, D.TabWeb, 16, 240, 560, 'CUSTOM CSS (INJETADO AUTOMATICAMENTE AO CARREGAR A PAGINA)', SColorEmerald, 8, True);
      D.edtWebCss := CreateStudioEdit(D.Frm, D.TabWeb, 16, 258, 560, '');
      CreateStudioBtn(D.Frm, D.TabWeb, 16, 304, 240, 32, 'Limpar Cache e Cookies WebView2', wbsDarkDanger, D.LimparCacheWebClick);

      D.ProfileToFields;
      if IsWebBrowserSpec(ACaminho) then
        D.SwitchTab(5)
      else
        D.SwitchTab(0);

      CreateStudioBtn(D.Frm, D.Frm, 640, 512, 124, 36, 'Cancelar', wbsDarkSlate).ModalResult := mrCancel;
      CreateStudioBtn(D.Frm, D.Frm, 772, 512, 134, 36, 'Salvar & Aplicar', wbsSuccess, D.SalvarClick);

      Result := D.Frm.ShowModal = mrOk;
      AChanged := Result;
    finally
      D.Frm.Free;
    end;
  finally
    FreeAndNil(D.SampleBmp);
    D.Free;
  end;
end;

{==============================================================================
  9. MODAL: + ADD INPUT STUDIO (CATEGORIAS vMIX: VIDEO, IMAGEM, CAM, TELA, NDI, COR)
 ==============================================================================}
type
  TDlgAddInput = class
  public
    Frm: TForm;
    lstCat: TListBox;
    lstSources: TListBox;
    edtTitulo, edtSpec: TWebEdit;
    cboCor: TWebComboBox;
    btnBrowse: TWebButton;
    pnlWebOpts: TWebPanel;
    edtWebW, edtWebH, edtWebZoom, edtWebCss: TWebEdit;
    chkWebAudio, chkWebMouse, chkWebKeyboard, chkWebTransp: TWebToggle;
    CamList: TCaptureDeviceArray;
    MonList: TCaptureDeviceArray;
    WndList: TCaptureDeviceArray;
    OutSubTipo, OutSpec, OutTitulo: string;
    procedure CatClick(Sender: TObject);
    procedure SourceClick(Sender: TObject);
    procedure BrowseClick(Sender: TObject);
    procedure ConfirmClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

procedure TDlgAddInput.CatClick(Sender: TObject);
var
  Idx, I: Integer;
begin
  Idx := lstCat.ItemIndex;
  lstSources.Items.Clear;
  btnBrowse.Enabled := Idx in [0, 1, 7];
  btnBrowse.Visible := (Idx <> 8);
  cboCor.Visible := (Idx = 6);
  if pnlWebOpts <> nil then
    pnlWebOpts.Visible := (Idx = 8);
  if Idx = 8 then
    lstSources.Height := 102
  else
    lstSources.Height := 190;

  case Idx of
    0: lstSources.Items.Add('Selecione um arquivo MP4, MKV, MOV, WMV ou AVI...');
    1: lstSources.Items.Add('Selecione uma imagem PNG, JPG ou BMP...');
    2:
      begin
        ListarCamerasDirectShow(CamList);
        for I := 0 to High(CamList) do
          lstSources.Items.Add(CamList[I].FriendlyName);
        if lstSources.Items.Count = 0 then lstSources.Items.Add('(Nenhuma camera UVC encontrada)');
      end;
    3:
      begin
        ListarMonitoresDisponiveis(MonList);
        for I := 0 to High(MonList) do
          lstSources.Items.Add(MonList[I].FriendlyName);
        ListarJanelasVisiveis(WndList, Application.Handle);
        for I := 0 to High(WndList) do
          lstSources.Items.Add('[Janela] ' + WndList[I].FriendlyName);
      end;
    4: lstSources.Items.Add('Titulo GT Lower-Third / GC ao Vivo (Overlay Canal 3)');
    5:
      begin
        lstSources.Items.Add('ndi://127.0.0.1:5961/LetrasStream');
        lstSources.Items.Add('omt://127.0.0.1:' + IntToStr(G_VMixCfg.OmtPort) + '/' + G_VMixCfg.NdiPublishName);
      end;
    6:
      begin
        lstSources.Items.Add('Gerador SMPTE / Cor Studio 1080p');
        cboCor.ItemIndex := 0;
        edtTitulo.Text := 'Colour / Pattern Studio';
        edtSpec.Text := 'COLOUR://SMPTE';
      end;
    7: lstSources.Items.Add('Selecione um arquivo WAV ou MP3...');
    8:
      begin
        lstSources.Items.Add('YouTube — https://www.youtube.com');
        lstSources.Items.Add('YouTube Ao Vivo — https://www.youtube.com/live');
        lstSources.Items.Add('Biblia Online — https://www.bibliaonline.com.br');
        lstSources.Items.Add('Relogio / Cronometro Web — https://time.is');
        lstSources.Items.Add('Google — https://www.google.com');
        lstSources.Items.Add('URL Personalizada (digite abaixo)');
      end;
  end;

  if lstSources.Items.Count > 0 then
  begin
    lstSources.ItemIndex := 0;
    SourceClick(nil);
  end;
end;

procedure TDlgAddInput.SourceClick(Sender: TObject);
var
  Idx, SIdx: Integer;
begin
  Idx := lstCat.ItemIndex;
  SIdx := lstSources.ItemIndex;
  if SIdx < 0 then Exit;

  if (Idx = 2) and (SIdx <= High(CamList)) then
  begin
    edtTitulo.Text := CamList[SIdx].FriendlyName;
    if Trim(CamList[SIdx].DevicePath) <> '' then
      edtSpec.Text := 'CAMERA://' + CamList[SIdx].DevicePath
    else
      edtSpec.Text := 'CAMERA://' + CamList[SIdx].FriendlyName;
  end
  else if Idx = 3 then
  begin
    if SIdx <= High(MonList) then
    begin
      edtTitulo.Text := MonList[SIdx].FriendlyName;
      edtSpec.Text := Format('TELA://%d', [MonList[SIdx].MonitorIndex]);
    end
    else if (SIdx - Length(MonList)) <= High(WndList) then
    begin
      edtTitulo.Text := WndList[SIdx - Length(MonList)].FriendlyName;
      edtSpec.Text := Format('JANELA://%d', [WndList[SIdx - Length(MonList)].WindowHwnd]);
    end;
  end
  else if Idx = 5 then
  begin
    edtSpec.Text := lstSources.Items[SIdx];
    edtTitulo.Text := 'NDI/OMT Feed (' + lstSources.Items[SIdx] + ')';
  end
  else if Idx = 4 then
  begin
    edtTitulo.Text := 'Titulo GT Studio';
    edtSpec.Text := 'GT://LOWER_THIRD';
  end
  else if Idx = 8 then
  begin
    case SIdx of
      0: begin edtTitulo.Text := 'Web: YouTube'; edtSpec.Text := 'https://www.youtube.com'; end;
      1: begin edtTitulo.Text := 'Web: YouTube Live'; edtSpec.Text := 'https://www.youtube.com/live'; end;
      2: begin edtTitulo.Text := 'Web: Biblia Online'; edtSpec.Text := 'https://www.bibliaonline.com.br'; end;
      3: begin edtTitulo.Text := 'Web: Relogio Time.is'; edtSpec.Text := 'https://time.is'; end;
      4: begin edtTitulo.Text := 'Web: Google'; edtSpec.Text := 'https://www.google.com'; end;
    else
      edtTitulo.Text := 'Web Browser';
      edtSpec.Text := 'https://www.youtube.com';
    end;
  end;
end;

procedure TDlgAddInput.BrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(Frm);
  try
    case lstCat.ItemIndex of
      0: Dlg.Filter := 'Videos|*.mp4;*.mkv;*.mov;*.wmv;*.avi;*.webm|Todos|*.*';
      1: Dlg.Filter := 'Imagens|*.png;*.jpg;*.jpeg;*.bmp|Todos|*.*';
      7: Dlg.Filter := 'Audio|*.mp3;*.wav;*.aac;*.m4a|Todos|*.*';
    else
      Dlg.Filter := 'Todos|*.*';
    end;
    if Dlg.Execute then
    begin
      edtSpec.Text := Dlg.FileName;
      if Trim(edtTitulo.Text) = '' then
        edtTitulo.Text := ChangeFileExt(ExtractFileName(Dlg.FileName), '');
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TDlgAddInput.ConfirmClick(Sender: TObject);
var
  AssetsDir, PatFile: string;
  Bmp: TBitmap;
  W, H, X, CorIdx: Integer;
begin
  OutSpec := Trim(edtSpec.Text);
  OutTitulo := Trim(edtTitulo.Text);
  case lstCat.ItemIndex of
    0: OutSubTipo := 'VIDEO';
    1: OutSubTipo := 'IMAGEM';
    2: OutSubTipo := 'CAMERA';
    3:
      if Pos('JANELA://', UpperCase(OutSpec)) = 1 then OutSubTipo := 'JANELA'
      else OutSubTipo := 'TELA';
    4: OutSubTipo := 'TITULO_GT';
    5: OutSubTipo := 'NDI_OMT';
    6:
      begin
        OutSubTipo := 'IMAGEM';
        AssetsDir := ExtractFilePath(ParamStr(0)) + 'ASSETS\';
        ForceDirectories(AssetsDir);
        CorIdx := Max(0, cboCor.ItemIndex);
        PatFile := Format('%sCOLOUR_STUDIO_%d.bmp', [AssetsDir, CorIdx]);
        Bmp := TBitmap.Create;
        try
          Bmp.PixelFormat := pf24bit;
          W := 1920; H := 1080;
          Bmp.Width := W; Bmp.Height := H;
          if CorIdx = 0 then
          begin
            for X := 0 to 6 do
            begin
              case X of
                0: Bmp.Canvas.Brush.Color := RGB(235, 235, 235);
                1: Bmp.Canvas.Brush.Color := RGB(235, 235, 16);
                2: Bmp.Canvas.Brush.Color := RGB(16, 235, 235);
                3: Bmp.Canvas.Brush.Color := RGB(16, 235, 16);
                4: Bmp.Canvas.Brush.Color := RGB(235, 16, 235);
                5: Bmp.Canvas.Brush.Color := RGB(235, 16, 16);
              else Bmp.Canvas.Brush.Color := RGB(16, 16, 235);
              end;
              Bmp.Canvas.FillRect(Rect((W * X) div 7, 0, (W * (X + 1)) div 7, H));
            end;
          end
          else if CorIdx = 1 then
          begin
            Bmp.Canvas.Brush.Color := RGB(15, 23, 42);
            Bmp.Canvas.FillRect(Rect(0, 0, W, H));
          end
          else if CorIdx = 2 then
          begin
            Bmp.Canvas.Brush.Color := RGB(0, 177, 64);
            Bmp.Canvas.FillRect(Rect(0, 0, W, H));
          end
          else
          begin
            Bmp.Canvas.Brush.Color := clBlack;
            Bmp.Canvas.FillRect(Rect(0, 0, W, H));
          end;
          Bmp.SaveToFile(PatFile);
          OutSpec := PatFile;
        finally
          Bmp.Free;
        end;
      end;
    7: OutSubTipo := 'AUDIO';
    8: OutSubTipo := 'WEB_BROWSER';
  else
    OutSubTipo := 'VIDEO';
  end;

  if lstCat.ItemIndex = 8 then
  begin
    if OutSpec = '' then
    begin
      WebErro('Informe a URL do site (ex: www.youtube.com).');
      Exit;
    end;
    OutSpec := BuildWebBrowserSpec(OutSpec);
    if OutTitulo = '' then
      OutTitulo := 'Web: ' + ExtractWebBrowserHostLabel(OutSpec);
    G_LastAddInputBrowserCfg := DefaultInputProProfile(0).Browser;
    if edtWebW <> nil then
      G_LastAddInputBrowserCfg.Width := EnsureRange(StrToIntDef(edtWebW.Text, 1920), 0, 7680);
    if edtWebH <> nil then
      G_LastAddInputBrowserCfg.Height := EnsureRange(StrToIntDef(edtWebH.Text, 1080), 0, 4320);
    if edtWebZoom <> nil then
      G_LastAddInputBrowserCfg.ZoomPct := EnsureRange(StrToIntDef(edtWebZoom.Text, 100), 25, 300);
    if edtWebCss <> nil then
      G_LastAddInputBrowserCfg.CustomCSS := Trim(edtWebCss.Text);
    if chkWebAudio <> nil then
      G_LastAddInputBrowserCfg.AudioEnabled := chkWebAudio.Checked;
    if chkWebMouse <> nil then
      G_LastAddInputBrowserCfg.MouseEnabled := chkWebMouse.Checked;
    if chkWebKeyboard <> nil then
      G_LastAddInputBrowserCfg.KeyboardEnabled := chkWebKeyboard.Checked;
    if chkWebTransp <> nil then
      G_LastAddInputBrowserCfg.TransparentBg := chkWebTransp.Checked;
    G_LastAddInputHasBrowser := True;
  end
  else
  begin
    G_LastAddInputHasBrowser := False;
    if (OutSpec = '') and (lstCat.ItemIndex in [0, 1, 7]) then
    begin
      WebErro('Selecione o arquivo ou dispositivo da nova entrada.');
      Exit;
    end;
    if OutTitulo = '' then OutTitulo := OutSubTipo + ' Input';
  end;
  Frm.ModalResult := mrOk;
end;

procedure TDlgAddInput.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then Frm.ModalResult := mrCancel;
end;

function ExecutarDialogoAddInputVMix(out ASubTipo, ASpec, ATitulo: string): Boolean;
var
  D: TDlgAddInput;
  Hdr, PnlLeft, PnlRight: TWebPanel;
begin
  ASubTipo := ''; ASpec := ''; ATitulo := '';
  G_LastAddInputHasBrowser := False;
  D := TDlgAddInput.Create;
  try
    D.Frm := CreateStudioForm('Add Input — Nova Entrada vMix Pro Studio', 820, 540, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      PnlLeft  := CreateStudioPanel(D.Frm, D.Frm, 14, 62, 220, 420, wprDarkPreview);
      PnlRight := CreateStudioPanel(D.Frm, D.Frm, 244, 62, 562, 420, wprDarkPreview);

      CreateStudioLabel(D.Frm, PnlLeft, 12, 10, 196, 'CATEGORIA DE ENTRADA', SColorSky, 8, True);
      D.lstCat := CreateDarkListBox(D.Frm, PnlLeft, 10, 30, 200, 380);
      D.lstCat.Items.CommaText :=
        '"Video / Midia","Imagem / Foto","Camera (DirectShow)","Captura Tela / Janela","Titulo GT / GC","NDI / OMT Stream","Colour / SMPTE Bars","Audio (MP3 / WAV)","Web Browser (Site / YouTube)"';
      D.lstCat.OnClick := D.CatClick;

      CreateStudioLabel(D.Frm, PnlRight, 14, 10, 400, 'FONTES / DISPOSITIVOS DISPONIVEIS', SColorSky, 8, True);
      D.lstSources := CreateDarkListBox(D.Frm, PnlRight, 14, 30, 534, 190);
      D.lstSources.OnClick := D.SourceClick;

      D.pnlWebOpts := CreateStudioPanel(D.Frm, PnlRight, 14, 138, 534, 162, wprDarkPreview);
      D.pnlWebOpts.Visible := False;
      CreateStudioLabel(D.Frm, D.pnlWebOpts, 8, 6, 90, 'LARGURA (PX)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.pnlWebOpts, 114, 6, 90, 'ALTURA (PX)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.pnlWebOpts, 220, 6, 90, 'ZOOM (%)', SColorMuted, 8, True);
      D.edtWebW    := CreateStudioEdit(D.Frm, D.pnlWebOpts, 8, 24, 96, '1920');
      D.edtWebH    := CreateStudioEdit(D.Frm, D.pnlWebOpts, 114, 24, 96, '1080');
      D.edtWebZoom := CreateStudioEdit(D.Frm, D.pnlWebOpts, 220, 24, 86, '100');
      D.chkWebAudio    := CreateStudioToggle(D.Frm, D.pnlWebOpts, 322, 10, 204, 'Capturar Audio Web', True);
      D.chkWebMouse    := CreateStudioToggle(D.Frm, D.pnlWebOpts, 322, 36, 204, 'Mouse Habilitado', True);
      D.chkWebKeyboard := CreateStudioToggle(D.Frm, D.pnlWebOpts, 8, 66, 250, 'Teclado Habilitado', False);
      D.chkWebTransp   := CreateStudioToggle(D.Frm, D.pnlWebOpts, 274, 66, 250, 'Fundo Transparente', False);
      CreateStudioLabel(D.Frm, D.pnlWebOpts, 8, 100, 360, 'CUSTOM CSS (OPCIONAL)', SColorEmerald, 8, True);
      D.edtWebCss := CreateStudioEdit(D.Frm, D.pnlWebOpts, 8, 118, 518, '');

      D.btnBrowse := CreateStudioBtn(D.Frm, PnlRight, 14, 228, 170, 32, 'Procurar Arquivo...', wbsPrimary, D.BrowseClick);
      D.cboCor := CreateStudioCombo(D.Frm, PnlRight, 194, 228, 220);
      D.cboCor.Items.CommaText := 'Barras SMPTE Coloridas,Azul Studio Escuro,Verde Chroma,Preto Absoluto';
      D.cboCor.Visible := False;

      CreateStudioLabel(D.Frm, PnlRight, 14, 308, 300, 'NOME DO INPUT NO GRID', SColorMuted, 8, True);
      D.edtTitulo := CreateStudioEdit(D.Frm, PnlRight, 14, 326, 534, '');
      CreateStudioLabel(D.Frm, PnlRight, 14, 362, 300, 'CAMINHO / URI / URL DO NAVEGADOR', SColorMuted, 8, True);
      D.edtSpec := CreateStudioEdit(D.Frm, PnlRight, 14, 380, 534, '');

      D.lstCat.ItemIndex := 0;
      D.CatClick(nil);

      CreateStudioBtn(D.Frm, D.Frm, 540, 494, 124, 34, 'Cancelar', wbsDarkSlate).ModalResult := mrCancel;
      CreateStudioBtn(D.Frm, D.Frm, 672, 494, 134, 34, 'Adicionar Entrada', wbsSuccess, D.ConfirmClick);

      Result := D.Frm.ShowModal = mrOk;
      if Result then
      begin
        ASubTipo := D.OutSubTipo;
        ASpec := D.OutSpec;
        ATitulo := D.OutTitulo;
      end
      else
        G_LastAddInputHasBrowser := False;
    finally
      D.Frm.Free;
    end;
  finally
    D.Free;
  end;
end;

{==============================================================================
  10. MODAL: INSTANT REPLAY CONTROLLER (CLIPS -5s/-10s/-20s & SLOW-MO)
 ==============================================================================}
type
  TDlgReplayStudio = class
  public
    Frm: TForm;
    SourcePath, SelectedPlayFile: string;
    SelectedSpeedPct: Integer;
    lstClips: TListBox;
    edtSrc, edtFolder: TWebEdit;
    cboSpeed: TWebComboBox;
    lblStatus: TWebLabel;
    FClipProc: THandle;
    FClipOutFile: string;
    FClipStartTick: Cardinal;
    tmrClip: TTimer;
    destructor Destroy; override;
    procedure CancelarProcessoClip;
    procedure OnClipTimer(Sender: TObject);
    procedure RefreshClips;
    procedure MakeClip(SecBack: Integer);
    procedure Clip5Click(Sender: TObject);
    procedure Clip10Click(Sender: TObject);
    procedure Clip20Click(Sender: TObject);
    procedure PlaySelectedClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

destructor TDlgReplayStudio.Destroy;
begin
  CancelarProcessoClip;
  inherited Destroy;
end;

procedure TDlgReplayStudio.CancelarProcessoClip;
var
  Code: DWORD;
begin
  if tmrClip <> nil then
    tmrClip.Enabled := False;
  if FClipProc <> 0 then
  begin
    if GetExitCodeProcess(FClipProc, Code) and (Code = STILL_ACTIVE) then
      TerminateProcess(FClipProc, 1);
    CloseHandle(FClipProc);
    FClipProc := 0;
  end;
end;

procedure TDlgReplayStudio.OnClipTimer(Sender: TObject);
var
  ExitCode: DWORD;
begin
  if FClipProc = 0 then
  begin
    if tmrClip <> nil then tmrClip.Enabled := False;
    Exit;
  end;

  if not GetExitCodeProcess(FClipProc, ExitCode) then
  begin
    CancelarProcessoClip;
    Exit;
  end;

  if ExitCode = STILL_ACTIVE then
  begin
    if (GetTickCount - FClipStartTick) > 12000 then
    begin
      CancelarProcessoClip;
      lblStatus.Font.Color := SColorRose;
      lblStatus.Caption := 'Tempo limite excedido ao extrair clip Replay.';
    end;
    Exit;
  end;

  CloseHandle(FClipProc);
  FClipProc := 0;
  if tmrClip <> nil then
    tmrClip.Enabled := False;

  if (ExitCode = 0) and FileExists(FClipOutFile) then
  begin
    lblStatus.Font.Color := SColorEmerald;
    lblStatus.Caption := 'Clip Replay salvo: ' + ExtractFileName(FClipOutFile);
    RefreshClips;
  end
  else
  begin
    lblStatus.Font.Color := SColorRose;
    lblStatus.Caption := 'FFmpeg nao conseguiu extrair clip Replay desta fonte.';
  end;
end;

procedure TDlgReplayStudio.RefreshClips;
var
  SR: TSearchRec;
  Dir: string;
begin
  lstClips.Items.Clear;
  Dir := IncludeTrailingPathDelimiter(Trim(edtFolder.Text));
  if Dir = '\' then Exit;
  if FindFirst(Dir + '*.mp4', faAnyFile, SR) = 0 then
  begin
    try
      repeat
        if (SR.Attr and faDirectory) = 0 then
          lstClips.Items.Add(SR.Name);
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
  if lstClips.Items.Count > 0 then
    lstClips.ItemIndex := lstClips.Items.Count - 1;
end;

procedure TDlgReplayStudio.MakeClip(SecBack: Integer);
var
  Src, SrcLocal, Dir, OutFile, FfmpegExe, Cmd, StartStr: string;
  SI: TStartupInfo;
  PI: TProcessInformation;
  PosAtual, StartSec: Double;
  UsarLiveTail: Boolean;
begin
  if FClipProc <> 0 then
  begin
    lblStatus.Font.Color := SColorAmber;
    lblStatus.Caption := 'Aguarde: extraindo evento Replay anterior em segundo plano...';
    Exit;
  end;

  Src := Trim(edtSrc.Text);
  if ((Src = '') or (not FileExists(Src))) and (StreamRecorderEngine.LastRecordingFile <> '') and
     FileExists(StreamRecorderEngine.LastRecordingFile) then
  begin
    Src := StreamRecorderEngine.LastRecordingFile;
    edtSrc.Text := Src;
  end;

  SrcLocal := NetMediaCache.ResolverCaminhoEfetivoRapido(Src);
  if (SrcLocal = '') or (not FileExists(SrcLocal)) then
  begin
    lblStatus.Font.Color := SColorRose;
    lblStatus.Caption := 'Tenha um video no Program ou gravacao ativa (Record) para recortar Replay.';
    Exit;
  end;

  Dir := IncludeTrailingPathDelimiter(Trim(edtFolder.Text));
  ForceDirectories(Dir);
  OutFile := Dir + Format('Replay_%s_%ds.mp4', [FormatDateTime('hhnnss', Now), SecBack]);
  FfmpegExe := dmDados.ResolverCaminhoFFmpeg;

  { Se a fonte for a gravacao circular/fragmentada ao vivo em andamento, recorta da borda ao vivo (-sseof);
    se for um video em reproducao no Program, recorta exatamente os ultimos N segundos ate a posicao atual! (INST-15 / REC-05) }
  UsarLiveTail := StreamRecorderEngine.EstaAtivo and
    SameText(SrcLocal, StreamRecorderEngine.LastRecordingFile);

  PosAtual := 0.0;
  if (not UsarLiveTail) and (FormExibicao <> nil) and FormExibicao.VideoAberto then
    PosAtual := FormExibicao.ObterPosicaoSegundos;

  if (not UsarLiveTail) and (PosAtual > 0.5) then
  begin
    StartSec := Max(0.0, PosAtual - SecBack);
    StartStr := StringReplace(FormatFloat('0.00', StartSec), ',', '.', [rfReplaceAll]);
    Cmd := Format('"%s" -y -ss %s -i "%s" -t %d -c copy "%s"',
      [FfmpegExe, StartStr, SrcLocal, SecBack, OutFile]);
  end
  else
    Cmd := Format('"%s" -y -sseof -%d -i "%s" -c copy "%s"',
      [FfmpegExe, SecBack, SrcLocal, OutFile]);

  FillChar(SI, SizeOf(SI), 0);
  SI.cb := SizeOf(SI);
  SI.dwFlags := STARTF_USESHOWWINDOW;
  SI.wShowWindow := SW_HIDE;
  FillChar(PI, SizeOf(PI), 0);
  UniqueString(Cmd);
  if CreateProcess(nil, PChar(Cmd), nil, nil, False, CREATE_NO_WINDOW, nil, nil, SI, PI) then
  begin
    CloseHandle(PI.hThread);
    FClipProc := PI.hProcess;
    FClipOutFile := OutFile;
    FClipStartTick := GetTickCount;
    lblStatus.Font.Color := SColorSky;
    lblStatus.Caption := Format('Recortando Replay -%ds em segundo plano...', [SecBack]);
    if tmrClip = nil then
    begin
      tmrClip := TTimer.Create(Frm);
      tmrClip.Interval := 120;
      tmrClip.OnTimer := OnClipTimer;
    end;
    tmrClip.Enabled := True;
    Exit;
  end;

  lblStatus.Font.Color := SColorRose;
  lblStatus.Caption := 'Nao foi possivel iniciar FFmpeg para extrair Replay.';
end;

procedure TDlgReplayStudio.Clip5Click(Sender: TObject); begin MakeClip(5); end;
procedure TDlgReplayStudio.Clip10Click(Sender: TObject); begin MakeClip(10); end;
procedure TDlgReplayStudio.Clip20Click(Sender: TObject); begin MakeClip(20); end;

procedure TDlgReplayStudio.PlaySelectedClick(Sender: TObject);
var
  Dir: string;
begin
  if lstClips.ItemIndex < 0 then
  begin
    WebErro('Selecione um evento Replay na lista.');
    Exit;
  end;
  Dir := IncludeTrailingPathDelimiter(Trim(edtFolder.Text));
  SelectedPlayFile := Dir + lstClips.Items[lstClips.ItemIndex];
  case cboSpeed.ItemIndex of
    0: SelectedSpeedPct := 25;
    1: SelectedSpeedPct := 50;
    2: SelectedSpeedPct := 75;
  else SelectedSpeedPct := 100;
  end;
  Frm.ModalResult := mrOk;
end;

procedure TDlgReplayStudio.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then Frm.ModalResult := mrCancel;
end;

function ExecutarDialogoReplayVMix(const ACaminhoAtual: string; out APlayFile: string;
  out ASpeedPct: Integer): Boolean;
var
  D: TDlgReplayStudio;
  Hdr, PnlBody: TWebPanel;
begin
  APlayFile := '';
  ASpeedPct := G_VMixCfg.ReplayDefaultSpeedPct;
  D := TDlgReplayStudio.Create;
  try
    D.SourcePath := ACaminhoAtual;
    if ((Trim(D.SourcePath) = '') or (Pos('://', D.SourcePath) > 0) or (not FileExists(D.SourcePath))) and
       (StreamRecorderEngine.LastRecordingFile <> '') then
      D.SourcePath := StreamRecorderEngine.LastRecordingFile;
    D.Frm := CreateStudioForm('Instant Replay vMix Pro — Banco de Eventos & Slow-Motion', 760, 480, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      PnlBody := CreateStudioPanel(D.Frm, D.Frm, 14, 62, 732, 360, wprDarkPreview);
      CreateStudioLabel(D.Frm, PnlBody, 14, 12, 500, 'ARQUIVO DE ORIGEM / GRAVACAO ATIVA', SColorSky, 8, True);
      D.edtSrc := CreateStudioEdit(D.Frm, PnlBody, 14, 30, 480, D.SourcePath);
      CreateStudioLabel(D.Frm, PnlBody, 504, 12, 210, 'PASTA DE CLIPS REPLAY', SColorMuted, 8, True);
      D.edtFolder := CreateStudioEdit(D.Frm, PnlBody, 504, 30, 214, G_VMixCfg.ReplayFolder);

      CreateStudioLabel(D.Frm, PnlBody, 14, 74, 420, 'MARCAR EVENTO INSTANTANEO (-5s / -10s / -20s)', SColorAmber, 8, True);
      CreateStudioBtn(D.Frm, PnlBody, 14, 94, 140, 34, 'Marcar -5 seg', wbsPrimary, D.Clip5Click);
      CreateStudioBtn(D.Frm, PnlBody, 162, 94, 140, 34, 'Marcar -10 seg', wbsPrimary, D.Clip10Click);
      CreateStudioBtn(D.Frm, PnlBody, 310, 94, 140, 34, 'Marcar -20 seg', wbsWarning, D.Clip20Click);

      CreateStudioLabel(D.Frm, PnlBody, 466, 74, 240, 'VELOCIDADE REPLAY (SLOW-MO)', SColorMuted, 8, True);
      D.cboSpeed := CreateStudioCombo(D.Frm, PnlBody, 466, 94, 252);
      D.cboSpeed.Items.CommaText := '25% (Ultra Lento),50% (Broadcast Pro),75% (Suave),100% (Normal)';
      D.cboSpeed.ItemIndex := 1;

      CreateStudioLabel(D.Frm, PnlBody, 14, 140, 420, 'BANCO DE EVENTOS GRAVADOS (.MP4)', SColorEmerald, 8, True);
      D.lstClips := CreateDarkListBox(D.Frm, PnlBody, 14, 160, 704, 162);
      D.lblStatus := CreateStudioLabel(D.Frm, PnlBody, 14, 330, 704, 'Pronto para capturar ou reproduzir Replay.', SColorMuted, 8, True);
      D.RefreshClips;

      CreateStudioBtn(D.Frm, D.Frm, 444, 434, 130, 34, 'Fechar', wbsDarkSlate).ModalResult := mrCancel;
      CreateStudioBtn(D.Frm, D.Frm, 584, 434, 162, 34, 'Enviar Replay ao Ar', wbsSuccess, D.PlaySelectedClick);

      Result := D.Frm.ShowModal = mrOk;
      if Result then
      begin
        APlayFile := D.SelectedPlayFile;
        ASpeedPct := D.SelectedSpeedPct;
      end;
    finally
      D.Frm.Free;
    end;
  finally
    D.Free;
  end;
end;

{==============================================================================
  11. MODAL: OVERLAY CHANNELS 1..4 MANAGER (PIP & LOWER-THIRD vMIX PRO)
 ==============================================================================}
type
  TDlgOverlayStudio = class
  public
    Frm: TForm;
    lblCh: array[1..4] of TWebLabel;
    procedure RefreshRows;
    procedure Off1(Sender: TObject);
    procedure Off2(Sender: TObject);
    procedure Off3(Sender: TObject);
    procedure Off4(Sender: TObject);
    procedure ClearAllClick(Sender: TObject);
    procedure OpenGtClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

procedure TDlgOverlayStudio.RefreshRows;
var
  I: Integer;
begin
  for I := 1 to 4 do
  begin
    if (FormExibicao <> nil) and FormExibicao.OverlayCanalAtivo(I) then
    begin
      lblCh[I].Font.Color := SColorEmerald;
      lblCh[I].Caption := Format('NO AR — %s', [FormExibicao.TituloOverlayCanal(I)]);
    end
    else
    begin
      lblCh[I].Font.Color := SColorMuted;
      lblCh[I].Caption := 'Inativo / Disponivel';
    end;
  end;
end;

procedure TDlgOverlayStudio.Off1(Sender: TObject); begin if FormExibicao <> nil then FormExibicao.DesativarOverlayCanal(1); RefreshRows; end;
procedure TDlgOverlayStudio.Off2(Sender: TObject); begin if FormExibicao <> nil then FormExibicao.DesativarOverlayCanal(2); RefreshRows; end;
procedure TDlgOverlayStudio.Off3(Sender: TObject); begin if FormExibicao <> nil then FormExibicao.DesativarOverlayCanal(3); RefreshRows; end;
procedure TDlgOverlayStudio.Off4(Sender: TObject); begin if FormExibicao <> nil then FormExibicao.DesativarOverlayCanal(4); RefreshRows; end;
procedure TDlgOverlayStudio.ClearAllClick(Sender: TObject); begin if FormExibicao <> nil then FormExibicao.DesativarTodosOverlays; RefreshRows; end;
procedure TDlgOverlayStudio.OpenGtClick(Sender: TObject); begin ExecutarDialogoTitulosGC; RefreshRows; end;
procedure TDlgOverlayStudio.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState); begin if Key = VK_ESCAPE then Frm.ModalResult := mrCancel; end;

procedure ExecutarDialogoOverlayConfig(const ANotifyHwnd: HWND = 0);
const
  CH_DESC: array[1..4] of string = (
    'Overlay 1 — PIP Canto Inferior Direito',
    'Overlay 2 — PIP Canto Superior Direito',
    'Overlay 3 — Lower-Third / GC Broadcast',
    'Overlay 4 — PIP Canto Superior Esquerdo'
  );
var
  D: TDlgOverlayStudio;
  Hdr, PnlBody: TWebPanel;
  I, Y: Integer;
  OffEvt: TNotifyEvent;
begin
  D := TDlgOverlayStudio.Create;
  try
    D.Frm := CreateStudioForm('Gerenciador de Canais de Overlay (1..4) — PIP & GC', 720, 420, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      PnlBody := CreateStudioPanel(D.Frm, D.Frm, 14, 62, 692, 296, wprDarkPreview);
      for I := 1 to 4 do
      begin
        Y := 14 + (I - 1) * 68;
        CreateStudioLabel(D.Frm, PnlBody, 16, Y, 380, CH_DESC[I], SColorSky, 9, True);
        D.lblCh[I] := CreateStudioLabel(D.Frm, PnlBody, 16, Y + 22, 470, '-', SColorMuted, 8, False);
        case I of
          1: OffEvt := D.Off1;
          2: OffEvt := D.Off2;
          3: OffEvt := D.Off3;
        else OffEvt := D.Off4;
        end;
        CreateStudioBtn(D.Frm, PnlBody, 530, Y + 6, 146, 34, 'Desligar Canal ' + IntToStr(I), wbsDarkDanger, OffEvt);
      end;
      D.RefreshRows;

      CreateStudioBtn(D.Frm, D.Frm, 14, 372, 210, 34, 'Abrir Titulos GT / GC', wbsPrimary, D.OpenGtClick);
      CreateStudioBtn(D.Frm, D.Frm, 234, 372, 220, 34, 'DESLIGAR TODOS OVERLAYS', wbsDanger, D.ClearAllClick);
      CreateStudioBtn(D.Frm, D.Frm, 586, 372, 120, 34, 'Fechar', wbsDarkSlate).ModalResult := mrCancel;

      D.Frm.ShowModal;
    finally
      D.Frm.Free;
    end;
  finally
    D.Free;
  end;
end;

{==============================================================================
  12. MODAL: RELOGIOS DE PRODUCAO & DIAGNOSTICO HARDWARE (CLOCKS / STATS)
 ==============================================================================}
type
  TDlgClocksStats = class
  public
    Frm: TForm;
    RemainSec: Integer;
    Running: Boolean;
    lblClockNow, lblTimerRem: TWebLabel;
    tmr: TTimer;
    procedure OnTick(Sender: TObject);
    procedure StartPauseClick(Sender: TObject);
    procedure ResetClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

procedure TDlgClocksStats.OnTick(Sender: TObject);
var
  R, M, S: Integer;
begin
  lblClockNow.Caption := FormatDateTime('hh:nn:ss', Now);
  if Running and (RemainSec > 0) then
    Dec(RemainSec);
  R := RemainSec;
  M := R div 60;
  S := R mod 60;
  lblTimerRem.Caption := Format('%.2d:%.2d', [M, S]);
  if RemainSec <= 60 then
    lblTimerRem.Font.Color := SColorRose
  else if RemainSec <= 300 then
    lblTimerRem.Font.Color := SColorAmber
  else
    lblTimerRem.Font.Color := SColorEmerald;
end;

procedure TDlgClocksStats.StartPauseClick(Sender: TObject); begin Running := not Running; end;
procedure TDlgClocksStats.ResetClick(Sender: TObject); begin RemainSec := Max(60, G_VMixCfg.ProductionClockMin * 60); Running := False; OnTick(nil); end;
procedure TDlgClocksStats.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState); begin if Key = VK_ESCAPE then Frm.ModalResult := mrCancel; end;

procedure ExecutarDialogoClocksStats(const ACpuPct, ARenderMs, AFps: Double;
  const AAudioInfo, AStreamInfo: string);
var
  D: TDlgClocksStats;
  Hdr, PnlBody: TWebPanel;
begin
  D := TDlgClocksStats.Create;
  try
    D.RemainSec := Max(60, G_VMixCfg.ProductionClockMin * 60);
    D.Running := True;
    D.Frm := CreateStudioForm('Relogios de Producao & Estatisticas do Motor vMix Pro', 680, 420, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      PnlBody := CreateStudioPanel(D.Frm, D.Frm, 14, 62, 652, 296, wprDarkPreview);
      CreateStudioLabel(D.Frm, PnlBody, 16, 14, 280, 'HORA LOCAL DO ESTUDIO', SColorSky, 8, True);
      D.lblClockNow := CreateStudioLabel(D.Frm, PnlBody, 16, 36, 280, FormatDateTime('hh:nn:ss', Now), SColorText, 24, True);
      D.lblClockNow.Height := 42;

      CreateStudioLabel(D.Frm, PnlBody, 330, 14, 300, 'CRONOMETRO DE CULTO / PRODUCAO', SColorAmber, 8, True);
      D.lblTimerRem := CreateStudioLabel(D.Frm, PnlBody, 330, 36, 280, Format('%.2d:00', [G_VMixCfg.ProductionClockMin]), SColorEmerald, 24, True);
      D.lblTimerRem.Height := 42;

      CreateStudioBtn(D.Frm, PnlBody, 330, 88, 146, 30, 'Iniciar / Pausar', wbsPrimary, D.StartPauseClick);
      CreateStudioBtn(D.Frm, PnlBody, 484, 88, 146, 30, 'Reiniciar Tempo', wbsDarkSlate, D.ResetClick);

      CreateStudioLabel(D.Frm, PnlBody, 16, 138, 600, 'TELEMETRIA EM TEMPO REAL (GPU / AUDIO / STREAM / HARDWARE)', SColorSky, 8, True);
      CreateStudioLabel(D.Frm, PnlBody, 16, 166, 610,
        Format('Render Engine GPU: %.2f ms/frame  |  Estagio FPS: %.1f fps  |  CPU: %.1f%%',
        [ARenderMs, AFps, ACpuPct]), SColorText, 9, True);
      CreateStudioLabel(D.Frm, PnlBody, 16, 194, 610, 'Audio WASAPI: ' + AAudioInfo, SColorEmerald, 9, False);
      CreateStudioLabel(D.Frm, PnlBody, 16, 220, 610, 'Stream / Rec: ' + AStreamInfo, SColorAmber, 9, False);
      CreateStudioLabel(D.Frm, PnlBody, 16, 246, 610,
        Format('Web Controller: http://%s:%d  |  NDI/OMT Publish: %s',
        [ObterIPLocalLAN, G_VMixCfg.WebCtrlPort, G_VMixCfg.NdiPublishName]), SColorMuted, 8, False);

      D.tmr := TTimer.Create(D.Frm);
      D.tmr.Interval := 1000;
      D.tmr.OnTimer := D.OnTick;
      D.tmr.Enabled := True;

      CreateStudioBtn(D.Frm, D.Frm, 546, 372, 120, 34, 'Fechar', wbsDarkSlate).ModalResult := mrCancel;
      D.Frm.ShowModal;
    finally
      D.Frm.Free;
    end;
  finally
    D.Free;
  end;
end;

end.
