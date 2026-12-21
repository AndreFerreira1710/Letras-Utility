unit uWebGrid;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Grids,
  IB_Components, IB_Grid, uWebButton, uWebIcons;

type
  TWebGrid = class(IB_Grid.TIB_Grid)
  private
    FHoverRow: Longint;
    FShowEmptyState: Boolean;
    FEmptyTitle: string;
    FEmptySubtitle: string;
    FEmptyIcon: TWebIconKind;
    FAjustandoColunas: Boolean;
    FAtualizandoAtributos: Integer;
    FCampoDestaque: string;
    FCorDestaqueFundo: TColor;
    FCorDestaqueTexto: TColor;
    function NomeCampoDaColuna(ACol: Longint): string;
    procedure SetHoverRow(Value: Longint);
    procedure SetShowEmptyState(Value: Boolean);
    procedure SetEmptyTitle(const Value: string);
    procedure SetEmptySubtitle(const Value: string);
    procedure SetEmptyIcon(Value: TWebIconKind);
    function HasGridData: Boolean;
    function ObterLarguraBaseCampo(ACol: TIB_Column; AGridIdx: Integer): Integer;
    procedure AplicarPropriedadesPadrao;
    procedure AjustarAlturasELarguras;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMSize(var Message: TWMSize); message WM_SIZE;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure Loaded; override;
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure SizeChanged(OldColCount, OldRowCount: Longint); override;
    procedure ColWidthsChanged; override;
    procedure UpdateColumnAttributes; override;
    function SelectCell(ACol, ARow: Longint): Boolean; override;
    procedure DrawCell(ACol, ARow: Longint; ARect: TRect; AState: TGridDrawState); override;
  public
    constructor Create(AOwner: TComponent); override;
    property CampoDestaque: string read FCampoDestaque write FCampoDestaque;
    property CorDestaqueFundo: TColor read FCorDestaqueFundo write FCorDestaqueFundo;
    property CorDestaqueTexto: TColor read FCorDestaqueTexto write FCorDestaqueTexto;
  published
    property BorderStyle default bsNone;
    property Ctl3D default False;
    property ParentCtl3D default False;
    property DefaultRowHeight default 34;
    property RowSelect default True;
    property ListBoxStyle default True;
    property ShowEmptyState: Boolean read FShowEmptyState write SetShowEmptyState default True;
    property EmptyTitle: string read FEmptyTitle write SetEmptyTitle;
    property EmptySubtitle: string read FEmptySubtitle write SetEmptySubtitle;
    property EmptyIcon: TWebIconKind read FEmptyIcon write SetEmptyIcon default wikAuto;
  end;

procedure Register;

implementation

constructor TWebGrid.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FHoverRow := -1;
  FShowEmptyState := True;
  FEmptyIcon := wikAuto;
  DoubleBuffered := True;
  FCampoDestaque := '';
  FCorDestaqueFundo := RGB(236, 253, 245); { #ECFDF5 }
  FCorDestaqueTexto := RGB(4, 120, 87);    { #047857 }
  AplicarPropriedadesPadrao;
end;

procedure TWebGrid.SetShowEmptyState(Value: Boolean);
begin
  if FShowEmptyState <> Value then
  begin
    FShowEmptyState := Value;
    Invalidate;
  end;
end;

procedure TWebGrid.SetEmptyTitle(const Value: string);
begin
  if FEmptyTitle <> Value then
  begin
    FEmptyTitle := Value;
    Invalidate;
  end;
end;

procedure TWebGrid.SetEmptySubtitle(const Value: string);
begin
  if FEmptySubtitle <> Value then
  begin
    FEmptySubtitle := Value;
    Invalidate;
  end;
end;

procedure TWebGrid.SetEmptyIcon(Value: TWebIconKind);
begin
  if FEmptyIcon <> Value then
  begin
    FEmptyIcon := Value;
    Invalidate;
  end;
end;

function TWebGrid.HasGridData: Boolean;
begin
  Result := Assigned(DataSource) and Assigned(DataSource.Dataset) and
            DataSource.Dataset.Active and
            ((not (DataSource.Dataset is TIB_BDataset)) or
             (not TIB_BDataset(DataSource.Dataset).IsEmpty));
end;

procedure TWebGrid.SetHoverRow(Value: Longint);
var
  OldRow: Longint;
  RowR: TRect;
begin
  if Value = FHoverRow then Exit;
  OldRow := FHoverRow;
  FHoverRow := Value;
  if HandleAllocated then
  begin
    if (OldRow >= FixedRows) and (OldRow < RowCount) then
    begin
      RowR := BoxRect(0, OldRow, ColCount - 1, OldRow);
      if not IsRectEmpty(RowR) then
        InvalidateRect(Handle, @RowR, False);
    end;
    if (FHoverRow >= FixedRows) and (FHoverRow < RowCount) then
    begin
      RowR := BoxRect(0, FHoverRow, ColCount - 1, FHoverRow);
      if not IsRectEmpty(RowR) then
        InvalidateRect(Handle, @RowR, False);
    end;
  end;
end;

procedure TWebGrid.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Coord: Grids.TGridCoord;
begin
  inherited MouseMove(Shift, X, Y);
  Coord := MouseCoord(X, Y);
  if (Coord.Y >= FixedRows) and (Coord.Y < RowCount) then
    SetHoverRow(Coord.Y)
  else
    SetHoverRow(-1);
end;

procedure TWebGrid.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  SetHoverRow(-1);
end;

procedure TWebGrid.AplicarPropriedadesPadrao;
var
  FontName: string;
begin
  FontName := ObterNomeFonte;
  BorderStyle := bsNone;
  Ctl3D := False;
  ParentCtl3D := False;
  Color := CLR_CARD_BG;
  FixedColor := CLR_GRID_HEADER_BG;
  CurrentRowColor := CLR_GRID_SEL_BG;
  RowSelect := True;
  ListBoxStyle := True;
  IndicateRow := True;
  RowIndicatorColWidth := 18;
  DefaultRowHeight := 34;

  Font.Name := FontName;
  Font.Size := 9;
  Font.Color := CLR_TXT_CORPO;

  CurrentRowFont.Name := FontName;
  CurrentRowFont.Size := 9;
  CurrentRowFont.Style := [fsBold];
  CurrentRowFont.Color := CLR_GRID_SEL_TXT;

  FixedFont.Name := FontName;
  FixedFont.Size := 9;
  FixedFont.Style := [fsBold];
  FixedFont.Color := CLR_GRID_HEADER_TXT;
end;

procedure TWebGrid.Loaded;
begin
  inherited Loaded;
  AplicarPropriedadesPadrao;
  AjustarAlturasELarguras;
end;

procedure TWebGrid.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

function TWebGrid.ObterLarguraBaseCampo(ACol: TIB_Column; AGridIdx: Integer): Integer;
var
  S: string;
begin
  Result := 0;
  if Assigned(ACol) and (GridLinks.Count = 0) and
     Assigned(DataSource) and Assigned(DataSource.Dataset) then
  begin
    S := Trim(DataSource.Dataset.FieldsDisplayWidth.Values[ACol.FieldName]);
    if S = '' then
      S := Trim(DataSource.Dataset.FieldsDisplayWidth.Values[ACol.BestFieldName]);
    Result := StrToIntDef(S, 0);
  end;
  if (Result <= 0) and Assigned(ACol) then
    Result := ACol.DisplayWidth;
  if (Result <= 0) and Assigned(ACol) then
    Result := ACol.DefaultWidth;
  if Result < 36 then
    Result := 36;
end;

procedure TWebGrid.AjustarAlturasELarguras;
var
  I, StartCol, EndCol, LineW, FixedLeftW, AvailDataW: Integer;
  CompactSum, ElasticBaseSum, ElasticCount, TotalBaseSum: Integer;
  LastElasticIdx, RemW, UsedW, W, MaxIdx, Deficit: Integer;
  BaseW, TargetW: array of Integer;
  IsCompact: array of Boolean;
  Changed: Boolean;
begin
  if csLoading in ComponentState then Exit;
  if FAjustandoColunas then Exit;
  if not HandleAllocated then Exit;

  if RowCount > 0 then
    RowHeights[0] := 38;

  if (not Assigned(DataSource)) or (not Assigned(DataSource.Dataset)) or
     (not DataLink.Prepared) or (GridFieldCount <= 0) then
    Exit;

  StartCol := FixedCols - FixedDataCols;
  EndCol := StartCol + GridFieldCount - 1;
  if (StartCol < 0) or (EndCol >= ColCount) or (ClientWidth <= 100) then Exit;

  LineW := GridLineWidth;
  if LineW <= 0 then
    LineW := 1;

  FixedLeftW := 0;
  for I := 0 to StartCol - 1 do
    Inc(FixedLeftW, ColWidths[I]);

  AvailDataW := ClientWidth - (ColCount + 1) * LineW - FixedLeftW;
  if AvailDataW <= GridFieldCount * 28 then
    AvailDataW := ClientWidth - ColCount * LineW - FixedLeftW;
  if AvailDataW <= 0 then Exit;

  SetLength(BaseW, GridFieldCount);
  SetLength(TargetW, GridFieldCount);
  SetLength(IsCompact, GridFieldCount);

  CompactSum := 0;
  ElasticBaseSum := 0;
  ElasticCount := 0;
  TotalBaseSum := 0;
  LastElasticIdx := -1;

  for I := 0 to GridFieldCount - 1 do
  begin
    BaseW[I] := ObterLarguraBaseCampo(GridFields[I], I);
    IsCompact[I] := (BaseW[I] <= 90);
    Inc(TotalBaseSum, BaseW[I]);
    if IsCompact[I] then
      Inc(CompactSum, BaseW[I])
    else
    begin
      Inc(ElasticBaseSum, BaseW[I]);
      Inc(ElasticCount);
      LastElasticIdx := I;
    end;
  end;

  if TotalBaseSum <= 0 then Exit;

  if (ElasticCount > 0) and (ElasticBaseSum > 0) and
     ((AvailDataW - CompactSum) >= (ElasticCount * 64)) then
  begin
    RemW := AvailDataW - CompactSum;
    UsedW := 0;
    for I := 0 to GridFieldCount - 1 do
    begin
      if IsCompact[I] then
        TargetW[I] := BaseW[I]
      else if I = LastElasticIdx then
        TargetW[I] := RemW - UsedW
      else
      begin
        W := MulDiv(RemW, BaseW[I], ElasticBaseSum);
        if W < 48 then
          W := 48;
        TargetW[I] := W;
        Inc(UsedW, W);
      end;
    end;

    if (LastElasticIdx >= 0) and (TargetW[LastElasticIdx] < 48) then
    begin
      Deficit := 48 - TargetW[LastElasticIdx];
      MaxIdx := LastElasticIdx;
      for I := 0 to GridFieldCount - 1 do
        if (not IsCompact[I]) and (TargetW[I] > TargetW[MaxIdx]) then
          MaxIdx := I;
      if (MaxIdx <> LastElasticIdx) and ((TargetW[MaxIdx] - Deficit) >= 48) then
      begin
        Dec(TargetW[MaxIdx], Deficit);
        TargetW[LastElasticIdx] := 48;
      end;
    end;
  end
  else
  begin
    UsedW := 0;
    for I := 0 to GridFieldCount - 1 do
    begin
      if I = GridFieldCount - 1 then
      begin
        W := AvailDataW - UsedW;
        if W < 28 then
          W := 28;
        TargetW[I] := W;
      end
      else
      begin
        W := MulDiv(AvailDataW, BaseW[I], TotalBaseSum);
        if W < 28 then
          W := 28;
        TargetW[I] := W;
        Inc(UsedW, W);
      end;
    end;
  end;

  Changed := False;
  for I := 0 to GridFieldCount - 1 do
    if ColWidths[StartCol + I] <> TargetW[I] then
    begin
      Changed := True;
      Break;
    end;
  if not Changed then Exit;

  FAjustandoColunas := True;
  try
    for I := 0 to GridFieldCount - 1 do
      if ColWidths[StartCol + I] <> TargetW[I] then
        ColWidths[StartCol + I] := TargetW[I];
  finally
    FAjustandoColunas := False;
  end;
end;

procedure TWebGrid.ColWidthsChanged;
begin
  if FAjustandoColunas then
  begin
    if not (csDestroying in ComponentState) then
      Invalidate;
    Exit;
  end;
  inherited ColWidthsChanged;
end;

procedure TWebGrid.UpdateColumnAttributes;
begin
  Inc(FAtualizandoAtributos);
  try
    inherited UpdateColumnAttributes;
  finally
    Dec(FAtualizandoAtributos);
  end;
  if FAtualizandoAtributos = 0 then
    AjustarAlturasELarguras;
end;

procedure TWebGrid.SizeChanged(OldColCount, OldRowCount: Longint);
begin
  inherited SizeChanged(OldColCount, OldRowCount);
  if (not FAjustandoColunas) and (FAtualizandoAtributos = 0) then
    AjustarAlturasELarguras;
end;

procedure TWebGrid.WMSize(var Message: TWMSize);
begin
  inherited;
  if not FAjustandoColunas then
    AjustarAlturasELarguras;
  Invalidate;
end;

function TWebGrid.SelectCell(ACol, ARow: Longint): Boolean;
begin
  Result := inherited SelectCell(ACol, ARow);
  if Result then
    Invalidate;
end;

procedure TWebGrid.Paint;
var
  I, TopY, EW, EH: Integer;
  EmptyR: TRect;
  DefIcon, EffIcon: TWebIconKind;
  DefTitle, DefSub, EffTitle, EffSub: string;
  Bmp: TBitmap;
begin
  inherited Paint;

  if (not FShowEmptyState) or (csDesigning in ComponentState) or
     (csLoading in ComponentState) or HasGridData then
    Exit;

  TopY := 0;
  for I := 0 to FixedRows - 1 do
  begin
    if I < RowCount then
      Inc(TopY, RowHeights[I] + GridLineWidth);
  end;
  if TopY >= ClientHeight then Exit;

  EmptyR := Rect(0, TopY, ClientWidth, ClientHeight);
  EW := EmptyR.Right - EmptyR.Left;
  EH := EmptyR.Bottom - EmptyR.Top;
  if (EW < 40) or (EH < 40) then Exit;

  ResolveEmptyStateDefaults(Name, True, DefIcon, DefTitle, DefSub);
  if FEmptyIcon <> wikAuto then
    EffIcon := FEmptyIcon
  else
    EffIcon := DefIcon;
  if Trim(FEmptyTitle) <> '' then
    EffTitle := FEmptyTitle
  else
    EffTitle := DefTitle;
  if Trim(FEmptySubtitle) <> '' then
    EffSub := FEmptySubtitle
  else
    EffSub := DefSub;

  Bmp := TBitmap.Create;
  try
    Bmp.PixelFormat := pf32bit;
    Bmp.Width := EW;
    Bmp.Height := EH;
    DrawDuotoneEmptyState(Bmp.Canvas, Rect(0, 0, EW, EH),
      EffIcon, EffTitle, EffSub, Color, ObterNomeFonte);
    Canvas.Draw(EmptyR.Left, EmptyR.Top, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TWebGrid.DrawCell(ACol, ARow: Longint; ARect: TRect; AState: TGridDrawState);
var
  FullR, TextR, BadgeR, IconR, PillTextR: TRect;
  CellText, UpperText, FontName: string;
  Align: TAlignment;
  Flags: Cardinal;
  HasData, IsActiveRow, IsHoverRow, IsEvenRow, DrawAsBadge, HasBadgeIcon: Boolean;
  BgColor, TextColor, BorderBottomColor, BorderRightColor, BadgeBg, BadgeFg: TColor;
  BadgeIcon: TWebIconKind;
  MidY, BadgeW: Integer;
begin
  FullR := ARect;
  Inc(FullR.Right, GridLineWidth);
  Inc(FullR.Bottom, GridLineWidth);

  if not HandleAllocated then
    Exit;

  if csLoading in ComponentState then
  begin
    Canvas.Brush.Color := clWhite;
    Canvas.Brush.Style := bsSolid;
    Canvas.FillRect(FullR);
    Exit;
  end;

  FontName := ObterNomeFonte;
  CellText := Trim(GetCellDisplayText(ACol, ARow));
  Align := GetCellAlignment(ACol, ARow);

  { 1. CABECALHO DO GRID (ARow < FixedRows) - Flat SaaS Slate 100 sem chanfro 3D }
  if ARow < FixedRows then
  begin
    Canvas.Brush.Color := RGB(241, 245, 249); { #F1F5F9 Slate 100 }
    Canvas.Brush.Style := bsSolid;
    Canvas.FillRect(FullR);

    { Linha inferior mais marcada do cabecalho (#CBD5E1) }
    Canvas.Pen.Color := RGB(203, 213, 225);
    Canvas.Pen.Width := 1;
    Canvas.MoveTo(FullR.Left, FullR.Bottom - 1);
    Canvas.LineTo(FullR.Right, FullR.Bottom - 1);

    { Separador vertical sutil entre colunas (#E2E8F0) }
    Canvas.Pen.Color := RGB(226, 232, 240);
    Canvas.MoveTo(FullR.Right - 1, FullR.Top + 6);
    Canvas.LineTo(FullR.Right - 1, FullR.Bottom - 6);

    if (ACol >= FixedCols) and (CellText <> '') then
    begin
      Canvas.Font.Name := FontName;
      Canvas.Font.Size := 9;
      Canvas.Font.Style := [fsBold];
      Canvas.Font.Color := RGB(51, 65, 85); { #334155 Slate 700 }
      Canvas.Brush.Style := bsClear;

      TextR := Rect(FullR.Left + 10, FullR.Top + 2, FullR.Right - 8, FullR.Bottom - 2);
      Flags := DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX;
      if Align = taRightJustify then
        Flags := Flags or DT_RIGHT
      else if Align = taCenter then
        Flags := Flags or DT_CENTER
      else
        Flags := Flags or DT_LEFT;

      DrawText(Canvas.Handle, PChar(CellText), Length(CellText), TextR, Flags);
    end;
    Exit;
  end;

  { Verifica se a linha atual e a linha selecionada/ativa ou em hover }
  HasData := HasGridData;
  if not HasData then
  begin
    Canvas.Brush.Color := Color;
    Canvas.Brush.Style := bsSolid;
    Canvas.FillRect(FullR);
    Exit;
  end;

  IsActiveRow := (ARow = Row) and HasData;
  IsHoverRow := (not IsActiveRow) and (ARow = FHoverRow) and HasData;

  { 2. COLUNA INDICADORA LATERAL ESQUERDA (ACol < FixedCols) }
  if ACol < FixedCols then
  begin
    if IsActiveRow then
      Canvas.Brush.Color := RGB(219, 234, 254) { #DBEAFE Active Row Blue }
    else if IsHoverRow then
      Canvas.Brush.Color := RGB(239, 246, 255) { #EFF6FF Subtle Hover Blue }
    else
      Canvas.Brush.Color := RGB(248, 250, 252); { #F8FAFC }

    Canvas.Brush.Style := bsSolid;
    Canvas.FillRect(FullR);

    { Borda inferior e direita da coluna indicadora }
    Canvas.Pen.Color := RGB(226, 232, 240);
    Canvas.MoveTo(FullR.Right - 1, FullR.Top);
    Canvas.LineTo(FullR.Right - 1, FullR.Bottom);
    Canvas.Pen.Color := RGB(241, 245, 249);
    Canvas.MoveTo(FullR.Left, FullR.Bottom - 1);
    Canvas.LineTo(FullR.Right, FullR.Bottom - 1);

    if IsActiveRow then
    begin
      { Barra vertical Royal Blue (#2563EB) de 4px na borda esquerda da linha ativa }
      Canvas.Brush.Color := RGB(37, 99, 235);
      Canvas.FillRect(Rect(FullR.Left, FullR.Top, FullR.Left + 4, FullR.Bottom - 1));

      { Seta chevron moderna indicando o registro ativo }
      MidY := (FullR.Top + FullR.Bottom) div 2;
      Canvas.Pen.Color := RGB(37, 99, 235);
      Canvas.Pen.Width := 2;
      Canvas.MoveTo(FullR.Left + 8, MidY - 4);
      Canvas.LineTo(FullR.Left + 12, MidY);
      Canvas.LineTo(FullR.Left + 8, MidY + 4);
      Canvas.Pen.Width := 1;
    end
    else if IsHoverRow then
    begin
      { Indicador lateral sutil no hover (#93C5FD) }
      Canvas.Brush.Color := RGB(147, 197, 253);
      Canvas.FillRect(Rect(FullR.Left, FullR.Top + 4, FullR.Left + 3, FullR.Bottom - 5));
    end;
    Exit;
  end;

  { 3. CELULAS DE DADOS (ARow >= FixedRows e ACol >= FixedCols) }
  IsEvenRow := ((ARow - FixedRows) mod 2) = 0;

  if IsActiveRow then
  begin
    BgColor := RGB(219, 234, 254);           { #DBEAFE Soft Royal Blue uniforme }
    TextColor := RGB(30, 58, 138);           { #1E3A8A Navy Blue }
    BorderBottomColor := RGB(191, 219, 254); { #BFDBFE }
    BorderRightColor := RGB(219, 234, 254);  { Sem divisoria brusca na selecao }
  end
  else if IsHoverRow then
  begin
    BgColor := RGB(239, 246, 255);           { #EFF6FF Soft Hover Tint }
    TextColor := RGB(15, 23, 42);            { #0F172A Slate 900 }
    BorderBottomColor := RGB(219, 234, 254); { #DBEAFE }
    BorderRightColor := RGB(239, 246, 255);
  end
  else
  begin
    if IsEvenRow then
      BgColor := clWhite                     { #FFFFFF }
    else
      BgColor := RGB(248, 250, 252);         { #F8FAFC Zebra }
    TextColor := RGB(51, 65, 85);            { #334155 Slate 700 }
    BorderBottomColor := RGB(241, 245, 249); { #F1F5F9 }
    BorderRightColor := RGB(241, 245, 249);
  end;

  Canvas.Brush.Color := BgColor;
  Canvas.Brush.Style := bsSolid;
  Canvas.FillRect(FullR);

  { Linha horizontal inferior sutil }
  Canvas.Pen.Color := BorderBottomColor;
  Canvas.Pen.Width := 1;
  Canvas.MoveTo(FullR.Left, FullR.Bottom - 1);
  Canvas.LineTo(FullR.Right, FullR.Bottom - 1);

  { Linha vertical sutil }
  Canvas.Pen.Color := BorderRightColor;
  Canvas.MoveTo(FullR.Right - 1, FullR.Top);
  Canvas.LineTo(FullR.Right - 1, FullR.Bottom - 1);

  if (FixedCols = 0) and (ACol = 0) then
  begin
    if IsActiveRow then
    begin
      Canvas.Brush.Color := RGB(37, 99, 235);
      Canvas.FillRect(Rect(FullR.Left, FullR.Top, FullR.Left + 4, FullR.Bottom - 1));
    end
    else if IsHoverRow then
    begin
      Canvas.Brush.Color := RGB(147, 197, 253);
      Canvas.FillRect(Rect(FullR.Left, FullR.Top + 4, FullR.Left + 3, FullR.Bottom - 5));
    end;
  end;

  if CellText = '' then Exit;

  UpperText := UpperCase(CellText);
  DrawAsBadge := False;
  HasBadgeIcon := False;
  BadgeIcon := wikNone;
  BadgeBg := RGB(241, 245, 249);
  BadgeFg := RGB(51, 65, 85);

  { Detecta colunas de Codigo / Score % / Tipo / Status para desenhar Pill Badges estilo Web SaaS }
  if (FCampoDestaque <> '') and SameText(NomeCampoDaColuna(ACol), FCampoDestaque) then
  begin
    DrawAsBadge := True;
    BadgeBg := FCorDestaqueFundo;
    BadgeFg := FCorDestaqueTexto;
  end
  else if (ACol = FixedCols) and (Length(CellText) <= 4) then
  begin
    DrawAsBadge := True;
    if IsActiveRow then
    begin
      BadgeBg := RGB(37, 99, 235);  { #2563EB Royal Blue pill na linha ativa }
      BadgeFg := clWhite;
    end
    else
    begin
      BadgeBg := RGB(241, 245, 249); { #F1F5F9 Slate pill }
      BadgeFg := RGB(71, 85, 105);
    end;
  end
  else if (Length(CellText) >= 2) and (Length(CellText) <= 4) and
          (CellText[Length(CellText)] = '%') and
          (StrToIntDef(Copy(CellText, 1, Length(CellText) - 1), -1) >= 0) then
  begin
    DrawAsBadge := True;
    if StrToIntDef(Copy(CellText, 1, Length(CellText) - 1), 0) >= 80 then
    begin
      BadgeBg := RGB(236, 253, 245); { #ECFDF5 Emerald alta relevancia }
      BadgeFg := RGB(4, 120, 87);    { #047857 }
    end
    else if StrToIntDef(Copy(CellText, 1, Length(CellText) - 1), 0) >= 50 then
    begin
      BadgeBg := RGB(239, 246, 255); { #EFF6FF Blue relevancia media }
      BadgeFg := RGB(29, 78, 216);   { #1D4ED8 }
    end
    else
    begin
      BadgeBg := RGB(255, 251, 235); { #FFFBEB Amber relevancia baixa }
      BadgeFg := RGB(180, 83, 9);    { #B45309 }
    end;
  end
  else if (UpperText = 'VIDEO') or (UpperText = 'IMAGEM') or
          (UpperText = 'ADMIN') or (UpperText = 'OPERADOR') then
  begin
    DrawAsBadge := True;
    HasBadgeIcon := True;
    if UpperText = 'VIDEO' then
      BadgeIcon := wikFilm
    else if UpperText = 'IMAGEM' then
      BadgeIcon := wikImage
    else if UpperText = 'ADMIN' then
      BadgeIcon := wikLock
    else
      BadgeIcon := wikUser;

    if (UpperText = 'VIDEO') or (UpperText = 'ADMIN') then
    begin
      BadgeBg := RGB(238, 242, 255); { #EEF2FF Indigo Badge }
      BadgeFg := RGB(67, 56, 202);   { #4338CA }
    end
    else
    begin
      BadgeBg := RGB(236, 253, 245); { #ECFDF5 Emerald Badge }
      BadgeFg := RGB(4, 120, 87);    { #047857 }
    end;
  end;

  Canvas.Font.Name := FontName;
  Canvas.Font.Size := 9;

  if DrawAsBadge then
  begin
    Canvas.Font.Style := [fsBold];
    if HasBadgeIcon then
      BadgeW := Canvas.TextWidth(CellText) + 33
    else
      BadgeW := Canvas.TextWidth(CellText) + 18;
    if BadgeW < 38 then BadgeW := 38;
    if BadgeW > (FullR.Right - FullR.Left - 12) then
      BadgeW := FullR.Right - FullR.Left - 12;

    MidY := (FullR.Top + FullR.Bottom) div 2;
    BadgeR := Rect(FullR.Left + 8, MidY - 11, FullR.Left + 8 + BadgeW, MidY + 11);
    DrawSmoothRoundRect(Canvas, BadgeR, 6, BadgeBg, clNone, 0);

    Canvas.Font.Color := BadgeFg;
    Canvas.Brush.Style := bsClear;
    if HasBadgeIcon and ((BadgeR.Right - BadgeR.Left) >= 34) then
    begin
      IconR := Rect(BadgeR.Left + 7, MidY - 6, BadgeR.Left + 18, MidY + 5);
      DrawWebIcon(Canvas, IconR, BadgeIcon, BadgeFg, False, wisDuotone);
      PillTextR := Rect(IconR.Right + 4, BadgeR.Top, BadgeR.Right - 4, BadgeR.Bottom);
      DrawText(Canvas.Handle, PChar(CellText), Length(CellText), PillTextR,
        DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
    end
    else
      DrawText(Canvas.Handle, PChar(CellText), Length(CellText), BadgeR,
        DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  end
  else
  begin
    if IsActiveRow then
      Canvas.Font.Style := [fsBold]
    else
      Canvas.Font.Style := [];
    Canvas.Font.Color := TextColor;
    Canvas.Brush.Style := bsClear;

    TextR := Rect(FullR.Left + 10, FullR.Top + 2, FullR.Right - 8, FullR.Bottom - 2);
    Flags := DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX;
    if Align = taRightJustify then
      Flags := Flags or DT_RIGHT
    else if Align = taCenter then
      Flags := Flags or DT_CENTER
    else
      Flags := Flags or DT_LEFT;

    DrawText(Canvas.Handle, PChar(CellText), Length(CellText), TextR, Flags);
  end;
end;

function TWebGrid.NomeCampoDaColuna(ACol: Longint): string;
var
  Idx: Integer;
begin
  Result := '';
  Idx := ACol - (FixedCols - FixedDataCols);
  if (Idx >= 0) and (Idx < GridFieldCount) and Assigned(GridFields[Idx]) then
    Result := GridFields[Idx].FieldName;
end;

procedure Register;
begin
  RegisterComponents('Letras Web SaaS', [TWebGrid]);
end;

initialization
  if Classes.GetClass('TWebGrid') = nil then
    Classes.RegisterClass(TWebGrid);

end.
