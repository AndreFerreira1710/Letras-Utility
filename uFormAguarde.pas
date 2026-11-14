unit uFormAguarde;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, ExtCtrls,
  Math, uWebButton, uWebIcons;

type
  TFormAguarde = class(TForm)
  private
    FTimer: TTimer;
    FTitulo: string;
    FSubtitulo: string;
    FStep: Integer;
    FMarqueePos: Integer;
    procedure OnTimerTick(Sender: TObject);
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure AplicarRegiaoArredondada;
  protected
    procedure Paint; override;
    procedure CreateParams(var Params: TCreateParams); override;
  public
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
    destructor Destroy; override;
    procedure ConfigurarTexto(const ATitulo, ASubtitulo: string);
    procedure AvancarAnimacao;
    property Titulo: string read FTitulo;
    property Subtitulo: string read FSubtitulo;
  end;

var
  FormAguarde: TFormAguarde = nil;

procedure ExibirAguarde(AExibir: Boolean;
  const ATitulo: string = 'Processando opera'#231#227'o...';
  const ASubtitulo: string = 'Por favor, aguarde um instante enquanto o sistema conclui a tarefa.');

procedure AtualizarAguarde(const ATitulo: string; const ASubtitulo: string = '');

implementation


procedure ExibirAguarde(AExibir: Boolean; const ATitulo, ASubtitulo: string);
var
  RefForm: TCustomForm;
begin
  if AExibir then
  begin
    if FormAguarde = nil then
      FormAguarde := TFormAguarde.CreateNew(Application);

    FormAguarde.ConfigurarTexto(ATitulo, ASubtitulo);

    RefForm := Screen.ActiveCustomForm;
    if (RefForm <> nil) and (RefForm <> FormAguarde) and RefForm.Visible then
    begin
      FormAguarde.Left := RefForm.Left + ((RefForm.Width - FormAguarde.Width) div 2);
      FormAguarde.Top  := RefForm.Top + ((RefForm.Height - FormAguarde.Height) div 2);
    end
    else
    begin
      FormAguarde.Left := (Screen.Width - FormAguarde.Width) div 2;
      FormAguarde.Top  := (Screen.Height - FormAguarde.Height) div 2;
    end;

    Screen.Cursor := crHourGlass;
    FormAguarde.FTimer.Enabled := True;
    if not FormAguarde.Visible then
      FormAguarde.Show;
    FormAguarde.BringToFront;
    FormAguarde.Repaint;
    Application.ProcessMessages;
  end
  else
  begin
    Screen.Cursor := crDefault;
    if FormAguarde <> nil then
    begin
      FormAguarde.FTimer.Enabled := False;
      FormAguarde.Hide;
      Application.ProcessMessages;
    end;
  end;
end;

procedure AtualizarAguarde(const ATitulo: string; const ASubtitulo: string = '');
begin
  if (FormAguarde <> nil) and FormAguarde.Visible then
  begin
    FormAguarde.ConfigurarTexto(ATitulo, ASubtitulo);
    FormAguarde.AvancarAnimacao;
  end;
end;

{ TFormAguarde }

constructor TFormAguarde.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
  inherited CreateNew(AOwner, Dummy);
  BorderStyle := bsNone;
  FormStyle := fsStayOnTop;
  Position := poDesigned;
  Width := 468;
  Height := 116;
  Color := CLR_CARD_BG;
  DoubleBuffered := True;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;

  FTitulo := 'Processando...';
  FSubtitulo := 'Por favor, aguarde um instante.';
  FStep := 0;
  FMarqueePos := -40;

  AplicarRegiaoArredondada;

  FTimer := TTimer.Create(Self);
  FTimer.Interval := 30;
  FTimer.Enabled := False;
  FTimer.OnTimer := OnTimerTick;
end;

destructor TFormAguarde.Destroy;
begin
  if FormAguarde = Self then
    FormAguarde := nil;
  inherited Destroy;
end;

procedure TFormAguarde.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.WindowClass.style := Params.WindowClass.style or CS_DROPSHADOW;
end;

procedure TFormAguarde.AplicarRegiaoArredondada;
var
  Rgn: HRGN;
begin
  if HandleAllocated then
  begin
    Rgn := CreateRoundRectRgn(0, 0, Width + 1, Height + 1, 14, 14);
    SetWindowRgn(Handle, Rgn, True);
  end;
end;

procedure TFormAguarde.ConfigurarTexto(const ATitulo, ASubtitulo: string);
begin
  if Trim(ATitulo) <> '' then
    FTitulo := ATitulo;
  if Trim(ASubtitulo) <> '' then
    FSubtitulo := ASubtitulo;
  Invalidate;
end;

procedure TFormAguarde.AvancarAnimacao;
begin
  Inc(FStep);
  if FStep >= 12 then
    FStep := 0;

  Inc(FMarqueePos, 14);
  if FMarqueePos > Width + 20 then
    FMarqueePos := -180;

  Repaint;
  Application.ProcessMessages;
end;

procedure TFormAguarde.OnTimerTick(Sender: TObject);
begin
  Inc(FStep);
  if FStep >= 12 then
    FStep := 0;

  Inc(FMarqueePos, 12);
  if FMarqueePos > Width + 20 then
    FMarqueePos := -180;

  Invalidate;
end;

procedure TFormAguarde.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TFormAguarde.Paint;
var
  R, IconBox, SpinR, BadgeRect, SubRect, TrackRect, BarRect: TRect;
  BadgeTxt: string;
  BadgeW: Integer;
begin
  R := ClientRect;

  // 1. Fundo branco puro do Card
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := CLR_CARD_BG;
  Canvas.FillRect(R);

  // 2. Box do icone animado a esquerda (3A - GDI+ Suave)
  IconBox := Rect(20, 22, 66, 68);
  DrawSmoothRoundRect(Canvas, IconBox, 12, $00FFF6EF, $00FEDBBF, 1);

  // Desenha o Spinner GDI+ suave dentro do IconBox
  SpinR := Rect(IconBox.Left + 10, IconBox.Top + 10, IconBox.Right - 10, IconBox.Bottom - 10);
  DrawArcSpinnerGdip(Canvas, SpinR, FStep * 30, 115, $00FEDBBF, CLR_PRIMARIA, 2.8);

  // 3. Badge "Aguarde" no canto superior direito
  BadgeTxt := 'Aguarde';
  Canvas.Font.Name := ObterNomeFonte;
  Canvas.Font.Size := 8;
  Canvas.Font.Style := [fsBold];
  BadgeW := Canvas.TextWidth(BadgeTxt) + 16;
  BadgeRect := Rect(Width - BadgeW - 20, 20, Width - 20, 40);
  DrawSmoothRoundRect(Canvas, BadgeRect, 8, $00FFF6EF, $00FEDBBF, 1);

  SetBkMode(Canvas.Handle, TRANSPARENT);
  Canvas.Font.Color := CLR_PRIMARIA;
  DrawText(Canvas.Handle, PChar(BadgeTxt), -1, BadgeRect, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // 4. Titulo principal em negrito (#0F172A)
  Canvas.Font.Name := ObterNomeFonte;
  Canvas.Font.Size := 10;
  Canvas.Font.Style := [fsBold];
  Canvas.Font.Color := CLR_TXT_TITULO;
  Canvas.TextOut(80, 21, FTitulo);

  // 5. Subtitulo descritivo (#64748B)
  Canvas.Font.Size := 9;
  Canvas.Font.Style := [];
  Canvas.Font.Color := CLR_TXT_MUTED;
  SubRect := Rect(80, 45, Width - 20, Height - 18);
  DrawText(Canvas.Handle, PChar(FSubtitulo), -1, SubRect, DT_LEFT or DT_TOP or DT_WORDBREAK or DT_NOPREFIX);

  // 6. Barra de Progresso Deslizante arredondada na base do Card
  TrackRect := Rect(12, Height - 10, Width - 12, Height - 4);
  DrawSmoothRoundRect(Canvas, TrackRect, 3, $00ECE4DD, clNone, 0);

  BarRect := Rect(Max(12, FMarqueePos), Height - 10, Min(Width - 12, FMarqueePos + 160), Height - 4);
  if BarRect.Right > BarRect.Left + 4 then
    DrawSmoothRoundRect(Canvas, BarRect, 3, CLR_PRIMARIA, clNone, 0);

  // 7. Borda arredondada externa do Card
  DrawSmoothRoundRect(Canvas, R, 7, clNone, $00D5C5B8, 1);
end;

end.
