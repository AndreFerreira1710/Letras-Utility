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
function ObterIPLocalLAN: string;

implementation

uses
  udmDados, uAudioMixer, uCaptureDevice, uGtTitler, uTransicao,
  uStreamRecorder, uNdiOmtBridge, uWebController, uShortcutsMidi,
  uPtzControl, uFormExibicao;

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
    edtTimerMin: TWebEdit;
    pbPreview: TPaintBox;
    tmrPrev: TTimer;
    TimerPreviewSec: Integer;
    TimerPrevRunning: Boolean;
    TickerPrevPx: Double;
    CurrentPayload: TGtTitlePayload;
    procedure TemplateClick(Sender: TObject);
    procedure FieldsChange(Sender: TObject);
    procedure BuscarDataSourceClick(Sender: TObject);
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
begin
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
    else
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
    else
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
    else
      WebAlerta('Falha ao consultar URL DataSource: ' + edtDsRef.Text);
  end;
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
  if FormExibicao = nil then
  begin
    WebErro('Janela de exibicao nao inicializada.');
    Exit;
  end;
  SyncPayloadFromUI;
  Canal := cboCanal.ItemIndex + 1;
  if (Canal < 1) or (Canal > 4) then Canal := 3;
  FormExibicao.ExibirTituloOverlayGT(Canal, CurrentPayload);
  WebSucesso(Format('Titulo GC enviado ao ar no Canal Overlay %d.', [Canal]));
end;

procedure TDlgTitulosGC.DesligarCanalClick(Sender: TObject);
var
  Canal: Integer;
begin
  if FormExibicao = nil then Exit;
  Canal := cboCanal.ItemIndex + 1;
  if (Canal < 1) or (Canal > 4) then Canal := 3;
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

    D.Frm := CreateStudioForm('Editor de Titulos Dinamicos GT & DataSources (Overlay GC)', 980, 560, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      PnlLeft  := CreateStudioPanel(D.Frm, D.Frm, 14, 64, 240, 442, wprDarkPreview);
      PnlMid   := CreateStudioPanel(D.Frm, D.Frm, 264, 64, 372, 442, wprDarkPreview);
      PnlRight := CreateStudioPanel(D.Frm, D.Frm, 646, 64, 320, 442, wprDarkPreview);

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

      CreateStudioBtn(D.Frm, PnlMid, 12, 302, 348, 32, 'Buscar / Preencher do DataSource', wbsPrimary, D.BuscarDataSourceClick);

      CreateStudioLabel(D.Frm, PnlMid, 12, 348, 340, 'CRONOMETRO / TIMER REGRESSIVO', SColorAmber, 8, True);
      CreateStudioLabel(D.Frm, PnlMid, 12, 368, 70, 'Minutos:', SColorMuted, 8, False);
      D.edtTimerMin := CreateStudioEdit(D.Frm, PnlMid, 72, 364, 60, '5');
      CreateStudioBtn(D.Frm, PnlMid, 140, 362, 114, 30, 'Iniciar/Pausar', wbsWarning, D.TimerStartClick);
      CreateStudioBtn(D.Frm, PnlMid, 260, 362, 100, 30, 'Zerar', wbsDarkSlate, D.TimerResetClick);

      // Coluna Direita: Preview + Botoes ao Vivo
      CreateStudioLabel(D.Frm, PnlRight, 12, 12, 290, 'PREVIEW GDI+ 32BPP ALPHA', SColorSky, 8, True);
      D.pbPreview := TPaintBox.Create(D.Frm);
      D.pbPreview.Parent := PnlRight;
      D.pbPreview.SetBounds(12, 34, 296, 290);
      D.pbPreview.OnPaint := D.PaintPreview;

      CreateStudioBtn(D.Frm, PnlRight, 12, 340, 296, 38, 'Enviar para Overlay (Live)', wbsSuccess, D.EnviarLiveClick);
      CreateStudioBtn(D.Frm, PnlRight, 12, 386, 296, 36, 'Desligar Canal Overlay', wbsDarkDanger, D.DesligarCanalClick);
      CreateStudioBtn(D.Frm, D.Frm, 846, 514, 120, 34, 'Fechar', wbsDarkSlate).ModalResult := mrCancel;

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
begin
  FormToPerfil(P);
  G_VMixCfg.StreamHwEncoder := Trim(cboHw.Text);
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
    AudioDev := '';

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
      AudioMixerEngine.ListarDispositivos(True, CapDevs);
      for I := 0 to High(CapDevs) do
        D.cboAudioDev.Items.Add(CapDevs[I].FriendlyName);
      D.cboAudioDev.ItemIndex := 0;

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
    MatIds: array of Integer;
    MatTitulos: array of string;
    MatCaminhos: array of string;
    MatTipos: array of string;
    cboSlot: TWebComboBox;
    chkVisivel, chkChroma: TWebToggle;
    cboInput, cboChromaCor: TWebComboBox;
    edtX, edtY, edtW, edtH, edtCropL, edtCropT, edtTol: TWebEdit;
    pbSchema: TPaintBox;
    FLoadingUI: Boolean;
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
  Bmp := TBitmap.Create;
  try
    Bmp.Width := Max(32, pbSchema.Width);
    Bmp.Height := Max(32, pbSchema.Height);
    for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
    begin
      DummyBmps[I] := nil;
      Legs[I] := Format('Camada %d', [I + 1]);
      for J := 0 to High(MatIds) do
        if MatIds[J] = Preset[I].InputId then
        begin
          Legs[I] := Format('L%d: %s', [I + 1, Copy(MatTitulos[J], 1, 22)]);
          Break;
        end;
    end;
    TMultiViewCompositor.RenderizarParaBitmap(Bmp, Preset, DummyBmps, Legs);
    pbSchema.Canvas.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TDlgMultiView.SalvarClick(Sender: TObject);
begin
  UIToSlot(nil);
  TMultiViewCompositor.SalvarPresetNoBanco(1, 'MultiView Padrao', Preset);
  WebSucesso('Configuracao de 10 camadas MultiView salva no banco.');
end;

procedure TDlgMultiView.AtivarLiveClick(Sender: TObject);
var
  LayerBmps: array[0..VMIX_MULTIVIEW_MAX_LAYERS - 1] of TBitmap;
  Legs: array[0..VMIX_MULTIVIEW_MAX_LAYERS - 1] of string;
  I, J: Integer;
  PathU: string;
  Pic: TPicture;
begin
  if FormExibicao = nil then Exit;
  UIToSlot(nil);

  for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
  begin
    LayerBmps[I] := nil;
    Legs[I] := Format('Camada %d', [I + 1]);
    if not Preset[I].Enabled then Continue;

    for J := 0 to High(MatIds) do
      if MatIds[J] = Preset[I].InputId then
      begin
        Legs[I] := MatTitulos[J];
        PathU := UpperCase(Trim(MatCaminhos[J]));
        if (Pos('TELA://', PathU) = 1) or (Pos('JANELA://', PathU) = 1) then
        begin
          LayerBmps[I] := TBitmap.Create;
          if not CapturarFonteTelaOuJanela(MatCaminhos[J], LayerBmps[I]) then
            FreeAndNil(LayerBmps[I]);
        end
        else if FileExists(MatCaminhos[J]) and (SameText(MatTipos[J], 'IMAGEM') or
                SameText(ExtractFileExt(MatCaminhos[J]), '.png') or
                SameText(ExtractFileExt(MatCaminhos[J]), '.jpg') or
                SameText(ExtractFileExt(MatCaminhos[J]), '.bmp')) then
        begin
          LayerBmps[I] := TBitmap.Create;
          Pic := TPicture.Create;
          try
            try
              Pic.LoadFromFile(MatCaminhos[J]);
              LayerBmps[I].Assign(Pic.Graphic);
            except
              FreeAndNil(LayerBmps[I]);
            end;
          finally
            Pic.Free;
          end;
        end;
        Break;
      end;
  end;

  try
    FormExibicao.AtivarMultiViewTelao(Preset, LayerBmps, Legs);
  finally
    for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
      FreeAndNil(LayerBmps[I]);
  end;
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

      CreateStudioLabel(D.Frm, PnlRight, 14, 12, 300, 'MAPA COMPOSITOR 16:9', SColorSky, 8, True);
      D.pbSchema := TPaintBox.Create(D.Frm);
      D.pbSchema.Parent := PnlRight;
      D.pbSchema.SetBounds(14, 34, 534, 300);
      D.pbSchema.OnPaint := D.PaintSchema;

      CreateStudioBtn(D.Frm, PnlRight, 14, 356, 260, 40, 'ATIVAR MULTIVIEW NO TELAO', wbsSuccess, D.AtivarLiveClick);
      CreateStudioBtn(D.Frm, PnlRight, 286, 356, 262, 40, 'Desativar MultiView Telao', wbsDarkDanger, D.DesativarLiveClick);
      CreateStudioBtn(D.Frm, D.Frm, 806, 514, 120, 34, 'Fechar', wbsDarkSlate).ModalResult := mrCancel;

      D.SlotToUI;
      D.Frm.ShowModal;
    finally
      D.Frm.Free;
    end;
  finally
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

procedure TDlgPresetsCulto.SalvarAtualClick(Sender: TObject);
var
  qrSrc, qrIns: TIB_Query;
  IdPreset, IdItem, OrdemIdx: Integer;
  NomeP, DescP: string;
begin
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  NomeP := Trim(edtNome.Text);
  if NomeP = '' then NomeP := 'Culto ' + FormatDateTime('dd/mm/yyyy hh:nn', Now);
  DescP := Trim(edtDesc.Text);
  if DescP = '' then DescP := 'Snapshot automatico do Deck de Materias';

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
begin
  if lstPresets.ItemIndex < 0 then Exit;
  IdPreset := StrToIntDef(PresetIds[lstPresets.ItemIndex], 0);
  if IdPreset <= 0 then Exit;

  if not WebConfirmar('Restaurar Preset de Culto',
    'Substituir o Deck atual de Materias pelos itens salvos neste preset?') then Exit;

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
    procedure SalvarCamClick(Sender: TObject);
    procedure PtzCmd(Cmd: TPtzCommand);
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
    PtzController.SalvarPresetNoBanco(Cameras[Sel].IdCamera, Slot, edtPresetNome.Text);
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
  edtMidiCanal.Text := IntToStr(Max(1, AtalhosArr[Sel].CanalMidi));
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
    R.CanalMidi := EnsureRange(StrToIntDef(edtMidiCanal.Text, 1), 1, 16);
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
      CreateStudioBtn(D.Frm, D.TabPtz, 530, 46, 86, 40, 'CIMA', wbsDarkSlate, D.PtzUpClick);
      CreateStudioBtn(D.Frm, D.TabPtz, 438, 94, 86, 40, 'ESQ', wbsDarkSlate, D.PtzLeftClick);
      CreateStudioBtn(D.Frm, D.TabPtz, 530, 94, 86, 40, 'STOP', wbsDanger, D.PtzStopClick);
      CreateStudioBtn(D.Frm, D.TabPtz, 622, 94, 86, 40, 'DIR', wbsDarkSlate, D.PtzRightClick);
      CreateStudioBtn(D.Frm, D.TabPtz, 530, 142, 86, 40, 'BAIXO', wbsDarkSlate, D.PtzDownClick);
      CreateStudioBtn(D.Frm, D.TabPtz, 722, 46, 92, 40, 'ZOOM +', wbsPrimary, D.PtzZoomInClick);
      CreateStudioBtn(D.Frm, D.TabPtz, 722, 94, 92, 40, 'HOME', wbsDarkSlate, D.PtzHomeClick);
      CreateStudioBtn(D.Frm, D.TabPtz, 722, 142, 92, 40, 'ZOOM -', wbsPrimary, D.PtzZoomOutClick);

      CreateStudioLabel(D.Frm, D.TabPtz, 440, 200, 100, 'VELOCIDADE (1..18)', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabPtz, 550, 200, 100, 'PRESET SLOT', SColorMuted, 8, True);
      CreateStudioLabel(D.Frm, D.TabPtz, 660, 200, 150, 'ROTULO PRESET', SColorMuted, 8, True);
      D.edtSpeed := CreateStudioEdit(D.Frm, D.TabPtz, 440, 218, 96, '7');
      D.cboPresetSlot := CreateStudioCombo(D.Frm, D.TabPtz, 550, 218, 98);
      D.cboPresetSlot.Items.CommaText := '1,2,3,4,5,6,7,8,9';
      D.cboPresetSlot.ItemIndex := 0;
      D.edtPresetNome := CreateStudioEdit(D.Frm, D.TabPtz, 660, 218, 154, 'Pulpito Central');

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
      D.cboAtalhoAcao.Items.CommaText := 'TAKE_FADE,CUT,FTB,OVERLAY_TOGGLE,REC_TOGGLE,SELECT_PREVIEW';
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
    chkHwDecode, chkDucking, chkNdiEn, chkWebEn: TWebToggle;
    cboHwEnc: TWebComboBox;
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
begin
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
  G_VMixCfg.OmtPort := EnsureRange(StrToIntDef(edtOmtPort.Text, 7800), 1024, 65535);

  G_VMixCfg.WebCtrlEnabled := chkWebEn.Checked;
  G_VMixCfg.WebCtrlPort := EnsureRange(StrToIntDef(edtWebPort.Text, 8088), 1024, 65535);
  if Trim(edtWebPin.Text) <> '' then
    dmDados.DefinirPinWebController(Trim(edtWebPin.Text));

  G_VMixCfg.PtzHost := Trim(edtPtzHost.Text);
  G_VMixCfg.PtzPort := EnsureRange(StrToIntDef(edtPtzPort.Text, 52381), 1, 65535);

  dmDados.SalvarConfigVMixIni;
  AudioMixerEngine.SetDucking(G_VMixCfg.DuckingEnabled,
    G_VMixCfg.DuckingThresholdDb, G_VMixCfg.DuckingReductionDb);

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
  Idx: Integer;
begin
  D := TDlgConfigStudio.Create;
  try
    D.Frm := CreateStudioForm('Configuracoes Studio Pro (FFmpeg, Audio Ducking, NDI/OMT & Web PIN)', 840, 560, Hdr);
    D.Frm.OnKeyDown := D.FormKeyDown;
    try
      PnlBody := CreateStudioPanel(D.Frm, D.Frm, 14, 64, 812, 440, wprDarkPreview);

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

      CreateStudioBtn(D.Frm, D.Frm, 540, 514, 130, 36, 'Cancelar', wbsDarkSlate).ModalResult := mrCancel;
      CreateStudioBtn(D.Frm, D.Frm, 680, 514, 146, 36, 'Salvar Configuracoes', wbsSuccess, D.SalvarClick);

      D.Frm.ShowModal;
    finally
      D.Frm.Free;
    end;
  finally
    D.Free;
  end;
end;

end.
