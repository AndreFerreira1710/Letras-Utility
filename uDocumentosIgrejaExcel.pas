unit uDocumentosIgrejaExcel;

{==============================================================================
  Letras Utility - Servico de Leitura e Gravacao Excel COM (Documentos Igreja)
  Opera diretamente sobre a pasta DOCUMENTOS_IGREJA\:
    1. Tabela de Passes.xlsx
    2. TABELA DIACONOS OFICIAL.xls
    3. Envelopes 2026\Envelopes 2026.xlsx
    4. Envelopes 2026\Envelopes 2026 - Base para imprimir.xlsx

  Sempre cria backup automatico em DOCUMENTOS_IGREJA\BACKUPS\ antes de gravar.
 ==============================================================================}

interface

uses
  Windows, SysUtils, Classes, Variants, ComObj, ActiveX, Math,
  uDocumentosIgrejaJson;

type
  TDocIgrejaPathsConfig = record
    PastaBase: string;
    CaminhoPasses: string;
    CaminhoDiaconos: string;
    CaminhoEnvMatriz: string;
    CaminhoEnvBase: string;
    PastaBackups: string;
  end;

procedure DefinirCaminhosDocumentosIgreja(const ACfg: TDocIgrejaPathsConfig);
function ObterCaminhosDocumentosIgrejaPadrao: TDocIgrejaPathsConfig;
function ObterCaminhosDocumentosIgrejaAtuais: TDocIgrejaPathsConfig;
function ObterPastaDocumentosIgreja: string;
function ObterPastaBackupsDocumentosIgreja: string;
function ObterCaminhoExcelPasses: string;
function ObterCaminhoExcelDiaconos: string;
function ObterCaminhoExcelEnvelopesMatriz: string;
function ObterCaminhoExcelEnvelopesBase: string;
function EhCaminhoRedeUNC(const ACaminho: string): Boolean;
function ExcelComDisponivel(out AVersao: string): Boolean;
function FazerBackupArquivoExcel(const ACaminho: string; out ABackupPath: string): Boolean;

{ 1. TABELA DE PASSES }
function ImportarTabelaPassesExcel(out ATitulo, AMesRef: string; out AAnoRef: Integer;
  out AEntrada, ASaida: Double; out ARowsJson, AErro: string): Boolean;
function SalvarTabelaPassesExcel(const ATitulo, ARowsJson: string;
  AEntrada, ASaida, AValorUnit: Double; AAutoSaida: Boolean; out AErro: string): Boolean;

{ 2. TABELA DIACONOS }
function ImportarTodasEscalasDiaconosExcel(out AEscalasJson: string;
  out ATotalEscalas: Integer; out AErro: string): Boolean;
function SalvarEscalaDiaconosExcel(const ATitulo, ADiaconosJson, ALinhasJson: string;
  var ALinhaExcel: Integer; out AErro: string): Boolean;

{ 3. ENVELOPES }
function ImportarEnvelopesExcel(out AEnvelopesJson: string;
  out AQtd2026, AQtdBase, AQtdUnificado: Integer; out AErro: string): Boolean;
function SalvarEnvelopesExcel(const AEnvelopesJson: string;
  out AQtdTotal, AQtdBase: Integer; out AErro: string): Boolean;

implementation

const
  xlUp = -4162;
  xlCenter = -4108;
  xlLeft = -4131;
  xlRight = -4152;
  xlBottom = -4107;
  xlThin = 2;
  xlThick = 4;
  xlContinuous = 1;
  xlDouble = -4119;
  xlNone = -4142;
  xlLandscape = 2;
  xlPaperA4 = 9;
  xlEdgeLeft = 7;
  xlEdgeTop = 8;
  xlEdgeBottom = 9;
  xlEdgeRight = 10;

  PASSES_DIA_COLS: array[0..7] of Integer = (3, 6, 9, 12, 15, 18, 21, 24);
  PASSES_QNT_COLS: array[0..7] of Integer = (4, 7, 10, 13, 16, 19, 22, 25);

var
  G_PathsCfg: TDocIgrejaPathsConfig;

function NormalizarCaminhoConfig(const S: string): string;
begin
  Result := Trim(S);
  if (Length(Result) >= 2) and (Result[1] = '"') and (Result[Length(Result)] = '"') then
    Result := Trim(Copy(Result, 2, Length(Result) - 2));
end;

function EhCaminhoRedeUNC(const ACaminho: string): Boolean;
var
  S: string;
begin
  S := Trim(ACaminho);
  Result := (Length(S) >= 3) and (S[1] = '\') and (S[2] = '\');
end;

procedure DefinirCaminhosDocumentosIgreja(const ACfg: TDocIgrejaPathsConfig);
begin
  G_PathsCfg.PastaBase        := NormalizarCaminhoConfig(ACfg.PastaBase);
  G_PathsCfg.CaminhoPasses    := NormalizarCaminhoConfig(ACfg.CaminhoPasses);
  G_PathsCfg.CaminhoDiaconos  := NormalizarCaminhoConfig(ACfg.CaminhoDiaconos);
  G_PathsCfg.CaminhoEnvMatriz := NormalizarCaminhoConfig(ACfg.CaminhoEnvMatriz);
  G_PathsCfg.CaminhoEnvBase   := NormalizarCaminhoConfig(ACfg.CaminhoEnvBase);
  G_PathsCfg.PastaBackups     := NormalizarCaminhoConfig(ACfg.PastaBackups);
end;

function ObterPastaPadraoLocal: string;
begin
  Result := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'DOCUMENTOS_IGREJA\';
end;

function ObterCaminhosDocumentosIgrejaPadrao: TDocIgrejaPathsConfig;
var
  Base: string;
begin
  Base := ObterPastaPadraoLocal;
  Result.PastaBase        := Base;
  Result.CaminhoPasses    := Base + 'Tabela de Passes.xlsx';
  Result.CaminhoDiaconos  := Base + 'TABELA DIACONOS OFICIAL.xls';
  Result.CaminhoEnvMatriz := Base + 'Envelopes 2026\Envelopes 2026.xlsx';
  Result.CaminhoEnvBase   := Base + 'Envelopes 2026\Envelopes 2026 - Base para imprimir.xlsx';
  Result.PastaBackups     := Base + 'BACKUPS\';
end;

function ObterCaminhosDocumentosIgrejaAtuais: TDocIgrejaPathsConfig;
begin
  Result := G_PathsCfg;
end;

function ObterPastaDocumentosIgreja: string;
begin
  if G_PathsCfg.PastaBase <> '' then
    Result := IncludeTrailingPathDelimiter(G_PathsCfg.PastaBase)
  else
    Result := ObterPastaPadraoLocal;
end;

function ObterPastaBackupsDocumentosIgreja: string;
begin
  if G_PathsCfg.PastaBackups <> '' then
    Result := IncludeTrailingPathDelimiter(G_PathsCfg.PastaBackups)
  else
    Result := ObterPastaPadraoLocal + 'BACKUPS\';
end;

function ObterCaminhoExcelPasses: string;
begin
  if G_PathsCfg.CaminhoPasses <> '' then
    Result := G_PathsCfg.CaminhoPasses
  else
    Result := ObterPastaDocumentosIgreja + 'Tabela de Passes.xlsx';
end;

function ObterCaminhoExcelDiaconos: string;
begin
  if G_PathsCfg.CaminhoDiaconos <> '' then
    Result := G_PathsCfg.CaminhoDiaconos
  else
    Result := ObterPastaDocumentosIgreja + 'TABELA DIACONOS OFICIAL.xls';
end;

function ObterCaminhoExcelEnvelopesMatriz: string;
begin
  if G_PathsCfg.CaminhoEnvMatriz <> '' then
    Result := G_PathsCfg.CaminhoEnvMatriz
  else
    Result := ObterPastaDocumentosIgreja + 'Envelopes 2026\Envelopes 2026.xlsx';
end;

function ObterCaminhoExcelEnvelopesBase: string;
begin
  if G_PathsCfg.CaminhoEnvBase <> '' then
    Result := G_PathsCfg.CaminhoEnvBase
  else
    Result := ObterPastaDocumentosIgreja + 'Envelopes 2026\Envelopes 2026 - Base para imprimir.xlsx';
end;

function ExcelComDisponivel(out AVersao: string): Boolean;
var
  Ex: OleVariant;
begin
  Result := False;
  AVersao := '';
  try
    Ex := CreateOleObject('Excel.Application');
    try
      AVersao := VarToStr(Ex.Version);
      Result := True;
    finally
      try Ex.Quit; except end;
      Ex := Unassigned;
    end;
  except
    Result := False;
  end;
end;

function FazerBackupArquivoExcel(const ACaminho: string; out ABackupPath: string): Boolean;
var
  DirBkp, NomeBase, Ext: string;
begin
  Result := False;
  ABackupPath := '';
  if not FileExists(ACaminho) then Exit;
  DirBkp := ObterPastaBackupsDocumentosIgreja;
  if not DirectoryExists(DirBkp) then
    ForceDirectories(DirBkp);
  Ext := ExtractFileExt(ACaminho);
  NomeBase := ChangeFileExt(ExtractFileName(ACaminho), '');
  ABackupPath := DirBkp + NomeBase + '_' + FormatDateTime('yyyymmdd_hhnnss', Now) + Ext;
  Result := CopyFile(PChar(ACaminho), PChar(ABackupPath), False);
end;

function VarCellToStr(const V: Variant; AExpectDate: Boolean = False): string;
var
  VT: TVarType;
  DVal: Double;
begin
  Result := '';
  if VarIsEmpty(V) or VarIsNull(V) then Exit;
  VT := VarType(V) and varTypeMask;
  if VT = varDate then
  begin
    try
      Result := FormatDateTime('dd/mm/yyyy', VarToDateTime(V));
    except
      Result := Trim(VarToStr(V));
    end;
    Exit;
  end;
  if AExpectDate and (VT in [varSmallint, varInteger, varSingle, varDouble, varCurrency]) then
  begin
    DVal := Double(V);
    if (DVal >= 30000) and (DVal <= 65000) then
    begin
      try
        Result := FormatDateTime('dd/mm/yyyy', TDateTime(DVal));
        Exit;
      except
      end;
    end;
  end;
  Result := Trim(VarToStr(V));
  Result := StringReplace(Result, #13#10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #13, ' ', [rfReplaceAll]);
end;

function VarCellToFloat(const V: Variant): Double;
var
  S: string;
  VT: TVarType;
begin
  Result := 0;
  if VarIsEmpty(V) or VarIsNull(V) then Exit;
  VT := VarType(V) and varTypeMask;
  if VT in [varSmallint, varInteger, varSingle, varDouble, varCurrency] then
  begin
    Result := Double(V);
    Exit;
  end;
  S := Trim(VarToStr(V));
  S := StringReplace(S, 'R$', '', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, ' ', '', [rfReplaceAll]);
  if (Pos(',', S) > 0) and (Pos('.', S) > 0) then
    S := StringReplace(S, '.', '', [rfReplaceAll]);
  S := StringReplace(S, '.', DecimalSeparator, [rfReplaceAll]);
  S := StringReplace(S, ',', DecimalSeparator, [rfReplaceAll]);
  Result := StrToFloatDef(S, 0);
end;

function HexColorToBGR(const AHex: string; out ABgr: Integer): Boolean;
var
  S: string;
  R, G, B: Integer;
begin
  Result := False;
  ABgr := 0;
  S := Trim(AHex);
  if (Length(S) > 0) and (S[1] = '#') then Delete(S, 1, 1);
  if Length(S) <> 6 then Exit;
  R := StrToIntDef('$' + Copy(S, 1, 2), -1);
  G := StrToIntDef('$' + Copy(S, 3, 2), -1);
  B := StrToIntDef('$' + Copy(S, 5, 2), -1);
  if (R < 0) or (G < 0) or (B < 0) then Exit;
  ABgr := RGB(R, G, B);
  Result := True;
end;

function TryParseBrDate(const S: string; out ADate: TDateTime): Boolean;
var
  P1, P2, D, M, Y: Integer;
  T: string;
begin
  Result := False;
  ADate := 0;
  T := Trim(S);
  P1 := Pos('/', T);
  if P1 <= 1 then Exit;
  P2 := Pos('/', Copy(T, P1 + 1, MaxInt));
  if P2 <= 1 then Exit;
  P2 := P1 + P2;
  D := StrToIntDef(Copy(T, 1, P1 - 1), 0);
  M := StrToIntDef(Copy(T, P1 + 1, P2 - P1 - 1), 0);
  Y := StrToIntDef(Copy(T, P2 + 1, 4), 0);
  if (Y < 100) and (Y > 0) then Y := 2000 + Y;
  if (D >= 1) and (D <= 31) and (M >= 1) and (M <= 12) and (Y >= 1990) and (Y <= 2100) then
  begin
    try
      ADate := EncodeDate(Y, M, D);
      Result := True;
    except
      Result := False;
    end;
  end;
end;

procedure ExtrairMesAnoDeTitulo(const ATitulo: string; out AMes: string; out AAno: Integer);
const
  MESES: array[0..11] of string = (
    'JANEIRO', 'FEVEREIRO', 'MAR'#199'O', 'ABRIL', 'MAIO', 'JUNHO',
    'JULHO', 'AGOSTO', 'SETEMBRO', 'OUTUBRO', 'NOVEMBRO', 'DEZEMBRO'
  );
  MESES_ASCII: array[0..11] of string = (
    'JANEIRO', 'FEVEREIRO', 'MARCO', 'ABRIL', 'MAIO', 'JUNHO',
    'JULHO', 'AGOSTO', 'SETEMBRO', 'OUTUBRO', 'NOVEMBRO', 'DEZEMBRO'
  );
var
  U: string;
  I, P, Val: Integer;
begin
  AMes := '';
  AAno := 0;
  U := UpperCase(ATitulo);
  for I := 0 to 11 do
  begin
    if (Pos(MESES[I], U) > 0) or (Pos(MESES_ASCII[I], U) > 0) then
    begin
      AMes := MESES[I];
      Break;
    end;
  end;
  for P := 1 to Length(U) - 3 do
  begin
    if (U[P] in ['1'..'2']) and (U[P+1] in ['0'..'9']) and
       (U[P+2] in ['0'..'9']) and (U[P+3] in ['0'..'9']) then
    begin
      Val := StrToIntDef(Copy(U, P, 4), 0);
      if (Val >= 2015) and (Val <= 2099) then
      begin
        AAno := Val;
        Break;
      end;
    end;
  end;
end;

function EhPosicaoPadraoDiacono(const AVal: string): Boolean;
var
  U: string;
begin
  U := UpperCase(Trim(AVal));
  Result := (U = 'TESOURARIA') or (U = 'ATRIO') or (U = #193'TRIO') or
            (U = 'ESTAC.') or (U = 'ESQUINA') or (U = 'SAIDA') or (U = 'SA'#205'DA') or
            (U = 'RELOGIO') or (U = 'REL'#211'GIO') or (U = 'MEIO') or
            (U = 'SOM') or (U = 'PATIO') or (U = 'P'#193'TIO') or (U = 'DIREITA');
end;

{ ============================================================================
  1. TABELA DE PASSES (Tabela de Passes.xlsx)
  ============================================================================ }

function ImportarTabelaPassesExcel(out ATitulo, AMesRef: string; out AAnoRef: Integer;
  out AEntrada, ASaida: Double; out ARowsJson, AErro: string): Boolean;
var
  Caminho: string;
  Excel, WB, WS, VArr: OleVariant;
  R, MaxR, MaxC, FirstR, FirstC, FootStart, K, DiaCol, QntCol: Integer;
  NomeVal, DiaVal, QntVal, ColAVal: string;
  Buf: TStringStream;
  FirstRow: Boolean;

  function GetCell(ARow, ACol: Integer): Variant;
  var
    Ir, Ic: Integer;
  begin
    Result := Unassigned;
    if not VarIsArray(VArr) then Exit;
    Ir := ARow - FirstR + 1;
    Ic := ACol - FirstC + 1;
    if (Ir >= VarArrayLowBound(VArr, 1)) and (Ir <= VarArrayHighBound(VArr, 1)) and
       (Ic >= VarArrayLowBound(VArr, 2)) and (Ic <= VarArrayHighBound(VArr, 2)) then
      Result := VArr[Ir, Ic];
  end;
begin
  Result := False;
  AErro := '';
  ATitulo := 'Rela'#231#227'o de Passes M'#234's: NOVEMBRO - 2026';
  AMesRef := 'NOVEMBRO';
  AAnoRef := 2026;
  AEntrada := 0;
  ASaida := 0;
  ARowsJson := '[]';

  Caminho := ObterCaminhoExcelPasses;
  if not FileExists(Caminho) then
  begin
    AErro := 'Arquivo n'#227'o encontrado: ' + Caminho;
    Exit;
  end;

  Excel := Unassigned;
  WB := Unassigned;
  try
    Excel := CreateOleObject('Excel.Application');
    Excel.Visible := False;
    Excel.DisplayAlerts := False;
    WB := Excel.Workbooks.Open(Caminho, 0, True);
    try
      WS := WB.Worksheets[1];
      FirstR := WS.UsedRange.Row;
      FirstC := WS.UsedRange.Column;
      MaxR := FirstR + WS.UsedRange.Rows.Count - 1;
      MaxC := FirstC + WS.UsedRange.Columns.Count - 1;
      VArr := WS.UsedRange.Value;

      // Titulo em G1 (ou qualquer celula da linha 1)
      for K := 1 to Min(MaxC, 27) do
      begin
        ColAVal := VarCellToStr(GetCell(1, K));
        if ColAVal <> '' then
        begin
          ATitulo := ColAVal;
          Break;
        end;
      end;
      ExtrairMesAnoDeTitulo(ATitulo, AMesRef, AAnoRef);
      if AMesRef = '' then AMesRef := 'NOVEMBRO';
      if AAnoRef = 0 then AAnoRef := StrToIntDef(FormatDateTime('yyyy', Now), 2026);

      // Localiza linha do rodape ENTRADA - R$
      FootStart := 26;
      for R := 4 to MaxR do
      begin
        ColAVal := UpperCase(VarCellToStr(GetCell(R, 1)));
        if Pos('ENTRADA', ColAVal) > 0 then
        begin
          FootStart := R;
          Break;
        end;
      end;

      // Le ENTRADA e SAIDA se preenchidos nas colunas B..G do rodape
      for K := 2 to Min(MaxC, 10) do
      begin
        if AEntrada = 0 then AEntrada := VarCellToFloat(GetCell(FootStart, K));
        if ASaida = 0 then ASaida := VarCellToFloat(GetCell(FootStart + 1, K));
      end;

      // Serializa linhas 4 .. FootStart-1 (minimo 22 linhas)
      Buf := TStringStream.Create('');
      Buf.WriteString('[');
      try
        FirstRow := True;
        for R := 4 to Max(FootStart - 1, 25) do
        begin
          if not FirstRow then Buf.WriteString(',');
          FirstRow := False;
          if R < FootStart then
            NomeVal := VarCellToStr(GetCell(R, 1))
          else
            NomeVal := '';

          Buf.WriteString('{"nome":"' + DocJsonEscape(NomeVal) + '"');
          for K := 0 to 7 do
          begin
            DiaCol := PASSES_DIA_COLS[K];
            QntCol := PASSES_QNT_COLS[K];
            if R < FootStart then
            begin
              DiaVal := VarCellToStr(GetCell(R, DiaCol));
              QntVal := VarCellToStr(GetCell(R, QntCol));
            end
            else
            begin
              DiaVal := '';
              QntVal := '';
            end;
            Buf.WriteString(Format(',"d%d":"%s","q%d":"%s"',
              [K + 1, DocJsonEscape(DiaVal), K + 1, DocJsonEscape(QntVal)]));
          end;
          Buf.WriteString(',"styles":{}}');
        end;
        Buf.WriteString(']');
        ARowsJson := Buf.DataString;
      finally
        Buf.Free;
      end;

      Result := True;
    finally
      try WB.Close(False); except end;
      WB := Unassigned;
    end;
  except
    on E: Exception do
    begin
      AErro := 'Erro ao ler Tabela de Passes.xlsx: ' + E.Message;
      Result := False;
    end;
  end;
  if not VarIsEmpty(Excel) then
  begin
    try Excel.Quit; except end;
    Excel := Unassigned;
  end;
end;

function SalvarTabelaPassesExcel(const ATitulo, ARowsJson: string;
  AEntrada, ASaida, AValorUnit: Double; AAutoSaida: Boolean; out AErro: string): Boolean;
var
  Caminho, BkpPath, ColAVal, RawVal, KeyDia, KeyQnt: string;
  Excel, WB, WS, Cell: OleVariant;
  RowsVal, RowItem, StylesObj: TDocJsonVal;
  R, K, MaxR, FootStart, NeedRows, ExistRows, ExtraRows, TargetRow, Bgr: Integer;
  TotalPasses: Double;
  SaidaFinal: Double;
  QNum: Double;

  procedure AplicarEstiloCelula(ACell: OleVariant; ASt: TDocJsonVal);
  var
    Al: string;
  begin
    if ASt = nil then Exit;
    if ASt.HasField('bold') then
      ACell.Font.Bold := ASt.GetBool('bold');
    if ASt.HasField('italic') then
      ACell.Font.Italic := ASt.GetBool('italic');
    if ASt.GetInt('fontSize', 0) > 0 then
      ACell.Font.Size := ASt.GetInt('fontSize');
    if (ASt.GetStr('color') <> '') and HexColorToBGR(ASt.GetStr('color'), Bgr) then
      ACell.Font.Color := Bgr;
    if ASt.HasField('bg') then
    begin
      if (ASt.GetStr('bg') <> '') and HexColorToBGR(ASt.GetStr('bg'), Bgr) then
        ACell.Interior.Color := Bgr
      else
        ACell.Interior.ColorIndex := xlNone;
    end;
    Al := LowerCase(ASt.GetStr('align'));
    if Al = 'left' then ACell.HorizontalAlignment := xlLeft
    else if Al = 'center' then ACell.HorizontalAlignment := xlCenter
    else if Al = 'right' then ACell.HorizontalAlignment := xlRight;
  end;
begin
  Result := False;
  AErro := '';
  Caminho := ObterCaminhoExcelPasses;
  if not FileExists(Caminho) then
  begin
    AErro := 'Arquivo Excel n'#227'o encontrado para sincroniza'#231#227'o: ' + Caminho;
    Exit;
  end;

  RowsVal := ParseDocJson(ARowsJson);
  try
    if (RowsVal = nil) or (RowsVal.Kind <> djkArray) then
    begin
      AErro := 'JSON de linhas da Tabela de Passes inv'#225'lido.';
      Exit;
    end;

    FazerBackupArquivoExcel(Caminho, BkpPath);

    Excel := Unassigned;
    WB := Unassigned;
    try
      Excel := CreateOleObject('Excel.Application');
      Excel.Visible := False;
      Excel.DisplayAlerts := False;
      Excel.ScreenUpdating := False;
      WB := Excel.Workbooks.Open(Caminho, 0, False);
      try
        if Boolean(WB.ReadOnly) then
        begin
          AErro := 'O arquivo est'#225' aberto em modo somente leitura (em uso na rede ou sem permiss'#227'o de grava'#231#227'o): ' + Caminho;
          Exit;
        end;
        WS := WB.Worksheets[1];
        WS.Range['G1'].Value := ATitulo;

        // Encontra linha de ENTRADA - R$
        MaxR := WS.UsedRange.Row + WS.UsedRange.Rows.Count - 1;
        FootStart := 26;
        for R := 4 to Max(MaxR, 30) do
        begin
          ColAVal := UpperCase(VarCellToStr(WS.Cells[R, 1].Value));
          if Pos('ENTRADA', ColAVal) > 0 then
          begin
            FootStart := R;
            Break;
          end;
        end;

        ExistRows := FootStart - 4;
        NeedRows := RowsVal.Count;
        if NeedRows > ExistRows then
        begin
          ExtraRows := NeedRows - ExistRows;
          for K := 1 to ExtraRows do
          begin
            WS.Rows[FootStart].Insert;
            WS.Rows[FootStart - 1].Copy;
            WS.Rows[FootStart].PasteSpecial(-4122); // xlPasteFormats
            Inc(FootStart);
          end;
          Excel.CutCopyMode := False;
        end;

        TotalPasses := 0;
        for R := 0 to Max(NeedRows, FootStart - 4) - 1 do
        begin
          TargetRow := 4 + R;
          if TargetRow >= FootStart then Break;

          if R < RowsVal.Count then
          begin
            RowItem := RowsVal[R];
            StylesObj := RowItem.Field('styles');

            // Col A: Nome
            Cell := WS.Cells[TargetRow, 1];
            RawVal := RowItem.GetStr('nome');
            if RawVal <> '' then
            begin
              Cell.Value := RawVal;
              Cell.Font.Color := RGB(0, 0, 0);
            end
            else
              Cell.ClearContents;
            if StylesObj <> nil then AplicarEstiloCelula(Cell, StylesObj.Field('nome'));

            // 8 Pares Dia / Qnt.
            for K := 0 to 7 do
            begin
              KeyDia := Format('d%d', [K + 1]);
              KeyQnt := Format('q%d', [K + 1]);

              Cell := WS.Cells[TargetRow, PASSES_DIA_COLS[K]];
              RawVal := RowItem.GetStr(KeyDia);
              if RawVal <> '' then
              begin
                if Copy(RawVal, 1, 1) = '=' then
                  Cell.Formula := StringReplace(StringReplace(RawVal, 'SOMA(', 'SUM(', [rfReplaceAll, rfIgnoreCase]), ';', ',', [rfReplaceAll])
                else
                  Cell.Value := RawVal;
                Cell.Font.Color := RGB(0, 0, 0);
                Cell.HorizontalAlignment := xlCenter;
              end
              else
                Cell.ClearContents;
              if StylesObj <> nil then AplicarEstiloCelula(Cell, StylesObj.Field(KeyDia));

              Cell := WS.Cells[TargetRow, PASSES_QNT_COLS[K]];
              RawVal := RowItem.GetStr(KeyQnt);
              if RawVal <> '' then
              begin
                if Copy(RawVal, 1, 1) = '=' then
                  Cell.Formula := StringReplace(StringReplace(RawVal, 'SOMA(', 'SUM(', [rfReplaceAll, rfIgnoreCase]), ';', ',', [rfReplaceAll])
                else
                begin
                  QNum := VarCellToFloat(RawVal);
                  if (QNum <> 0) or (RawVal = '0') then
                  begin
                    Cell.Value := QNum;
                    TotalPasses := TotalPasses + QNum;
                  end
                  else
                    Cell.Value := RawVal;
                end;
                Cell.Font.Color := RGB(0, 0, 0);
                Cell.HorizontalAlignment := xlCenter;
              end
              else
                Cell.ClearContents;
              if StylesObj <> nil then AplicarEstiloCelula(Cell, StylesObj.Field(KeyQnt));
            end;

            // Col AA (27): Formula TOTAL real no Excel
            WS.Cells[TargetRow, 27].Formula := Format(
              '=IF(SUM(D%d,G%d,J%d,M%d,P%d,S%d,V%d,Y%d)>0,SUM(D%d,G%d,J%d,M%d,P%d,S%d,V%d,Y%d),"")',
              [TargetRow, TargetRow, TargetRow, TargetRow, TargetRow, TargetRow, TargetRow, TargetRow,
               TargetRow, TargetRow, TargetRow, TargetRow, TargetRow, TargetRow, TargetRow, TargetRow]);
            WS.Cells[TargetRow, 27].Font.Color := RGB(0, 0, 0);
            WS.Cells[TargetRow, 27].HorizontalAlignment := xlCenter;
          end
          else
          begin
            WS.Cells[TargetRow, 1].ClearContents;
            for K := 0 to 7 do
            begin
              WS.Cells[TargetRow, PASSES_DIA_COLS[K]].ClearContents;
              WS.Cells[TargetRow, PASSES_QNT_COLS[K]].ClearContents;
            end;
            WS.Cells[TargetRow, 27].ClearContents;
          end;
        end;

        if AAutoSaida then
          SaidaFinal := TotalPasses * AValorUnit
        else
          SaidaFinal := ASaida;

        // Rodape Financeiro: preserva bordas duplas pretas em B..AA; limpa se tabela em branco
        for K := 0 to 2 do
        begin
          if (AEntrada = 0) and (SaidaFinal = 0) and (TotalPasses = 0) then
          begin
            WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].ClearContents;
          end
          else
          begin
            if not Boolean(WS.Cells[FootStart + K, 2].MergeCells) then
              WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].Merge;
            WS.Cells[FootStart + K, 2].HorizontalAlignment := xlLeft;
            WS.Cells[FootStart + K, 2].VerticalAlignment := xlBottom;
            WS.Cells[FootStart + K, 2].Font.Name := 'Calibri';
            WS.Cells[FootStart + K, 2].Font.Bold := True;
            WS.Cells[FootStart + K, 2].Font.Size := 11;
            WS.Cells[FootStart + K, 2].NumberFormat := 'R$ #,##0.00';
            WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].Borders[xlEdgeLeft].LineStyle := xlDouble;
            WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].Borders[xlEdgeLeft].Weight := xlThick;
            WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].Borders[xlEdgeLeft].Color := RGB(0, 0, 0);
            WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].Borders[xlEdgeRight].LineStyle := xlDouble;
            WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].Borders[xlEdgeRight].Weight := xlThick;
            WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].Borders[xlEdgeRight].Color := RGB(0, 0, 0);
            WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].Borders[xlEdgeTop].LineStyle := xlDouble;
            WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].Borders[xlEdgeTop].Weight := xlThick;
            WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].Borders[xlEdgeTop].Color := RGB(0, 0, 0);
            WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].Borders[xlEdgeBottom].LineStyle := xlDouble;
            WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].Borders[xlEdgeBottom].Weight := xlThick;
            WS.Range[WS.Cells[FootStart + K, 2], WS.Cells[FootStart + K, 27]].Borders[xlEdgeBottom].Color := RGB(0, 0, 0);
          end;
        end;
        if (AEntrada <> 0) or (SaidaFinal <> 0) or (TotalPasses <> 0) then
        begin
          WS.Cells[FootStart, 2].Value := AEntrada;
          WS.Cells[FootStart, 2].Font.Color := RGB(0, 0, 0);
          WS.Cells[FootStart + 1, 2].Value := SaidaFinal;
          WS.Cells[FootStart + 1, 2].Font.Color := RGB(0, 0, 0);
          WS.Cells[FootStart + 2, 2].Formula := Format('=B%d-B%d', [FootStart, FootStart + 1]);
          WS.Cells[FootStart + 2, 2].Font.Color := RGB(0, 0, 0);
        end;
        WS.PageSetup.PrintArea := Format('$A$1:$AA$%d', [FootStart + 2]);

        WB.Save;
        Result := True;
      finally
        try WB.Close(False); except end;
        WB := Unassigned;
      end;
    except
      on E: Exception do
      begin
        AErro := 'Erro ao salvar Tabela de Passes.xlsx (verifique se o arquivo n'#227'o est'#225' aberto no Excel): ' + E.Message;
        Result := False;
      end;
    end;
    if not VarIsEmpty(Excel) then
    begin
      try Excel.Quit; except end;
      Excel := Unassigned;
    end;
  finally
    RowsVal.Free;
  end;
end;

{ ============================================================================
  2. TABELA DIACONOS (TABELA DIACONOS OFICIAL.xls)
  ============================================================================ }

function ImportarTodasEscalasDiaconosExcel(out AEscalasJson: string;
  out ATotalEscalas: Integer; out AErro: string): Boolean;
type
  TBlockRec = record
    Title: string;
    MesRef: string;
    AnoRef: Integer;
    TitleRow: Integer;
    Deacons: TStringList;
    DeaconCols: array of Integer;
    RowsJson: TStringStream;
    RowCount: Integer;
  end;
var
  Caminho, ColA, ColB, UpperA, UpperB, ValC: string;
  Excel, WB, WS, VArr: OleVariant;
  FirstR, FirstC, MaxR, MaxC, R, C, I, BIdx: Integer;
  Blocks: array of TBlockRec;
  CurIdx: Integer;
  Buf: TStringStream;

  function GetCell(ARow, ACol: Integer): Variant;
  var
    Ir, Ic: Integer;
  begin
    Result := Unassigned;
    if not VarIsArray(VArr) then Exit;
    Ir := ARow - FirstR + 1;
    Ic := ACol - FirstC + 1;
    if (Ir >= VarArrayLowBound(VArr, 1)) and (Ir <= VarArrayHighBound(VArr, 1)) and
       (Ic >= VarArrayLowBound(VArr, 2)) and (Ic <= VarArrayHighBound(VArr, 2)) then
      Result := VArr[Ir, Ic];
  end;

  function NewBlock(const ATit: string; ARow: Integer): Integer;
  begin
    Result := Length(Blocks);
    SetLength(Blocks, Result + 1);
    Blocks[Result].Title := ATit;
    ExtrairMesAnoDeTitulo(ATit, Blocks[Result].MesRef, Blocks[Result].AnoRef);
    Blocks[Result].TitleRow := ARow;
    Blocks[Result].Deacons := TStringList.Create;
    SetLength(Blocks[Result].DeaconCols, 0);
    Blocks[Result].RowsJson := TStringStream.Create('');
    Blocks[Result].RowsJson.WriteString('[');
    Blocks[Result].RowCount := 0;
  end;
begin
  Result := False;
  AErro := '';
  AEscalasJson := '[]';
  ATotalEscalas := 0;
  SetLength(Blocks, 0);
  CurIdx := -1;

  Caminho := ObterCaminhoExcelDiaconos;
  if not FileExists(Caminho) then
  begin
    AErro := 'Arquivo n'#227'o encontrado: ' + Caminho;
    Exit;
  end;

  Excel := Unassigned;
  WB := Unassigned;
  try
    try
      Excel := CreateOleObject('Excel.Application');
      Excel.Visible := False;
      Excel.DisplayAlerts := False;
      WB := Excel.Workbooks.Open(Caminho, 0, True);
      try
        WS := WB.Worksheets[1];
        FirstR := WS.UsedRange.Row;
        FirstC := WS.UsedRange.Column;
        MaxR := FirstR + WS.UsedRange.Rows.Count - 1;
        MaxC := FirstC + WS.UsedRange.Columns.Count - 1;
        VArr := WS.UsedRange.Value;

        for R := FirstR to MaxR do
        begin
          ColA := VarCellToStr(GetCell(R, 1), False);
          ColB := VarCellToStr(GetCell(R, 2), False);
          UpperA := UpperCase(ColA);
          UpperB := UpperCase(ColB);

          if (Pos('ESCALA', UpperA) > 0) or (Pos('TABELA', UpperA) > 0) or
             ((Pos('DIACONO', UpperA) > 0) and (ColB = '')) then
          begin
            CurIdx := NewBlock(ColA, R);
          end
          else if ((UpperA = 'DATA') and ((UpperB = 'CULTOS') or (UpperB = 'CULTO') or (UpperB = 'DIA') or (UpperB = 'DIAS'))) or
                  ((CurIdx >= 0) and (Length(Blocks[CurIdx].DeaconCols) = 0) and (ColA = '') and (ColB = '') and (VarCellToStr(GetCell(R, 3), False) <> '')) then
          begin
            if CurIdx < 0 then
              CurIdx := NewBlock('ESCALA DI'#193'CONOS', R);
            Blocks[CurIdx].Deacons.Clear;
            SetLength(Blocks[CurIdx].DeaconCols, 0);
            for C := 3 to Min(MaxC, 18) do
            begin
              ValC := VarCellToStr(GetCell(R, C), False);
              if ValC <> '' then
              begin
                Blocks[CurIdx].Deacons.Add(ValC);
                SetLength(Blocks[CurIdx].DeaconCols, Length(Blocks[CurIdx].DeaconCols) + 1);
                Blocks[CurIdx].DeaconCols[High(Blocks[CurIdx].DeaconCols)] := C;
              end;
            end;
          end
          else if (CurIdx >= 0) and (Length(Blocks[CurIdx].DeaconCols) > 0) then
          begin
            ColA := VarCellToStr(GetCell(R, 1), True);
            if (ColA = '') and (ColB = '') then Continue;

            // Infere ano da primeira data quando o titulo nao tem ano explicito
            if (Blocks[CurIdx].AnoRef = 0) and (Length(ColA) >= 10) and (ColA[3] = '/') and (ColA[6] = '/') then
              Blocks[CurIdx].AnoRef := StrToIntDef(Copy(ColA, 7, 4), 0);

            if Blocks[CurIdx].RowCount > 0 then
              Blocks[CurIdx].RowsJson.WriteString(',');

            if ColA = '-' then
            begin
              Blocks[CurIdx].RowsJson.WriteString('{"sep":true}');
            end
            else
            begin
              Blocks[CurIdx].RowsJson.WriteString(
                '{"data":"' + DocJsonEscape(ColA) + '","culto":"' + DocJsonEscape(ColB) + '","vals":[');
              for I := 0 to High(Blocks[CurIdx].DeaconCols) do
              begin
                if I > 0 then Blocks[CurIdx].RowsJson.WriteString(',');
                ValC := VarCellToStr(GetCell(R, Blocks[CurIdx].DeaconCols[I]), False);
                Blocks[CurIdx].RowsJson.WriteString('"' + DocJsonEscape(ValC) + '"');
              end;
              Blocks[CurIdx].RowsJson.WriteString(']}');
            end;
            Inc(Blocks[CurIdx].RowCount);
          end;
        end;
      finally
        try WB.Close(False); except end;
        WB := Unassigned;
      end;

      // Serializa todos os blocos validos
      Buf := TStringStream.Create('');
      Buf.WriteString('[');
      try
        ATotalEscalas := 0;
        for BIdx := 0 to High(Blocks) do
        begin
          if (Blocks[BIdx].Deacons.Count = 0) or (Blocks[BIdx].RowCount = 0) then Continue;
          if ATotalEscalas > 0 then Buf.WriteString(',');
          Blocks[BIdx].RowsJson.WriteString(']');
          Buf.WriteString('{"title":"' + DocJsonEscape(Blocks[BIdx].Title) +
            '","mes":"' + DocJsonEscape(Blocks[BIdx].MesRef) +
            '","ano":' + IntToStr(Blocks[BIdx].AnoRef) +
            ',"titleRow":' + IntToStr(Blocks[BIdx].TitleRow) + ',"deacons":[');
          for I := 0 to Blocks[BIdx].Deacons.Count - 1 do
          begin
            if I > 0 then Buf.WriteString(',');
            Buf.WriteString('"' + DocJsonEscape(Blocks[BIdx].Deacons[I]) + '"');
          end;
          Buf.WriteString('],"rows":' + Blocks[BIdx].RowsJson.DataString + '}');
          Inc(ATotalEscalas);
        end;
        Buf.WriteString(']');
        AEscalasJson := Buf.DataString;
      finally
        Buf.Free;
      end;

      Result := True;
    except
      on E: Exception do
      begin
        AErro := 'Erro ao ler TABELA DIACONOS OFICIAL.xls: ' + E.Message;
        Result := False;
      end;
    end;
  finally
    for BIdx := 0 to High(Blocks) do
    begin
      Blocks[BIdx].Deacons.Free;
      Blocks[BIdx].RowsJson.Free;
    end;
    if not VarIsEmpty(Excel) then
    begin
      try Excel.Quit; except end;
      Excel := Unassigned;
    end;
  end;
end;

function SalvarEscalaDiaconosExcel(const ATitulo, ADiaconosJson, ALinhasJson: string;
  var ALinhaExcel: Integer; out AErro: string): Boolean;
var
  Caminho, BkpPath, ValStr, ExistingTit: string;
  Excel, WB, WS, Rng, Cell: OleVariant;
  DeaconsArr, RowsArr, RowObj, ValsArr: TDocJsonVal;
  TotalCols, StartRow, CurRow, LastUsedRow, I, J: Integer;
  DtVal: TDateTime;
  CanOverwriteInPlace: Boolean;
begin
  Result := False;
  AErro := '';
  Caminho := ObterCaminhoExcelDiaconos;
  if not FileExists(Caminho) then
  begin
    AErro := 'Arquivo Excel n'#227'o encontrado: ' + Caminho;
    Exit;
  end;

  DeaconsArr := ParseDocJson(ADiaconosJson);
  RowsArr := ParseDocJson(ALinhasJson);
  try
    if (DeaconsArr = nil) or (DeaconsArr.Kind <> djkArray) or (DeaconsArr.Count = 0) or
       (RowsArr = nil) or (RowsArr.Kind <> djkArray) then
    begin
      AErro := 'Dados da escala de di'#225'conos inv'#225'lidos.';
      Exit;
    end;

    FazerBackupArquivoExcel(Caminho, BkpPath);
    TotalCols := 2 + DeaconsArr.Count;

    Excel := Unassigned;
    WB := Unassigned;
    try
      Excel := CreateOleObject('Excel.Application');
      Excel.Visible := False;
      Excel.DisplayAlerts := False;
      Excel.ScreenUpdating := False;
      WB := Excel.Workbooks.Open(Caminho, 0, False);
      try
        if Boolean(WB.ReadOnly) then
        begin
          AErro := 'O arquivo est'#225' aberto em modo somente leitura (em uso na rede ou sem permiss'#227'o de grava'#231#227'o): ' + Caminho;
          Exit;
        end;
        WS := WB.Worksheets[1];
        LastUsedRow := WS.Cells[WS.Rows.Count, 1].End[xlUp].Row;
        if LastUsedRow < 1 then LastUsedRow := 1;

        CanOverwriteInPlace := False;
        if ALinhaExcel > 0 then
        begin
          ExistingTit := UpperCase(VarCellToStr(WS.Cells[ALinhaExcel, 1].Value));
          if (ExistingTit = UpperCase(Trim(ATitulo))) or (Pos('ESCALA', ExistingTit) > 0) then
          begin
            // So sobrescreve in-place se for o ultimo bloco da planilha ou se couber sem invadir o bloco abaixo
            if (ALinhaExcel + 2 + RowsArr.Count >= LastUsedRow) or
               (VarCellToStr(WS.Cells[ALinhaExcel + 2 + RowsArr.Count, 1].Value) = '') then
              CanOverwriteInPlace := True;
          end;
        end;

        if CanOverwriteInPlace then
          StartRow := ALinhaExcel
        else
          StartRow := LastUsedRow + 3;

        // Linha 1: Titulo mesclado (identico ao original: Arial 12pt Bold #003366, fundo branco, h=15.75pt)
        Rng := WS.Range[WS.Cells[StartRow, 1], WS.Cells[StartRow, TotalCols]];
        if Boolean(Rng.MergeCells) then Rng.UnMerge;
        Rng.Merge;
        WS.Cells[StartRow, 1].Value := ATitulo;
        Rng.Interior.ColorIndex := xlNone;
        Rng.Font.Name := 'Arial';
        Rng.Font.Bold := True;
        Rng.Font.Size := 12;
        Rng.Font.Color := RGB(0, 51, 102); // #003366
        Rng.HorizontalAlignment := xlCenter;
        Rng.VerticalAlignment := xlCenter;
        Rng.Borders.LineStyle := xlContinuous;
        Rng.Borders.Weight := xlThin;
        Rng.Borders.Color := RGB(0, 0, 0);
        WS.Rows[StartRow].RowHeight := 15.75;

        // Linha 2: Cabecalho Amarelo (#FFFF00) + DATA/CULTOS preto + Diaconos vermelho Arial 12pt Bold (h=15.75pt)
        CurRow := StartRow + 1;
        Rng := WS.Range[WS.Cells[CurRow, 1], WS.Cells[CurRow, TotalCols]];
        Rng.Interior.Color := RGB(255, 255, 0);
        Rng.Font.Name := 'Arial';
        Rng.Font.Bold := True;
        Rng.Font.Size := 12;
        Rng.HorizontalAlignment := xlCenter;
        Rng.VerticalAlignment := xlCenter;
        Rng.Borders.LineStyle := xlContinuous;
        Rng.Borders.Weight := xlThin;
        Rng.Borders.Color := RGB(0, 0, 0);
        WS.Cells[CurRow, 1].Value := 'DATA';
        WS.Cells[CurRow, 1].Font.Color := RGB(0, 0, 0);
        WS.Cells[CurRow, 2].Value := 'CULTOS';
        WS.Cells[CurRow, 2].Font.Color := RGB(0, 0, 0);
        for I := 0 to DeaconsArr.Count - 1 do
        begin
          WS.Cells[CurRow, 3 + I].Value := DeaconsArr[I].AsStr;
          WS.Cells[CurRow, 3 + I].Font.Color := RGB(255, 0, 0);
        end;
        WS.Rows[CurRow].RowHeight := 15.75;

        // Linhas de Culto e Separadores Semanais (identico ao original)
        for I := 0 to RowsArr.Count - 1 do
        begin
          CurRow := StartRow + 2 + I;
          RowObj := RowsArr[I];
          Rng := WS.Range[WS.Cells[CurRow, 1], WS.Cells[CurRow, TotalCols]];
          Rng.Interior.ColorIndex := xlNone;
          Rng.Borders.LineStyle := xlContinuous;
          Rng.Borders.Weight := xlThin;
          Rng.Borders.Color := RGB(0, 0, 0);
          Rng.HorizontalAlignment := xlCenter;
          Rng.VerticalAlignment := xlCenter;

          if RowObj.GetBool('sep', False) then
          begin
            Rng.Font.Name := 'Arial';
            Rng.Font.Bold := True;
            Rng.Font.Size := 10;
            Rng.Font.Color := RGB(0, 0, 0);
            WS.Rows[CurRow].RowHeight := 12.75;
            for J := 1 to TotalCols do
              WS.Cells[CurRow, J].Value := '-';
          end
          else
          begin
            WS.Rows[CurRow].RowHeight := 15.75;

            // Col 1: Data (formato dd/mmm como 01/nov para nao exibir #######)
            Cell := WS.Cells[CurRow, 1];
            ValStr := RowObj.GetStr('data');
            if TryParseBrDate(ValStr, DtVal) then
            begin
              Cell.Value := DtVal;
              Cell.NumberFormat := 'dd/mmm';
            end
            else
              Cell.Value := ValStr;
            Cell.Font.Name := 'Arial';
            Cell.Font.Bold := True;
            Cell.Font.Size := 12;
            Cell.Font.Color := RGB(255, 0, 0);

            // Col 2: Culto
            Cell := WS.Cells[CurRow, 2];
            Cell.Value := RowObj.GetStr('culto');
            Cell.Font.Name := 'Arial';
            Cell.Font.Bold := True;
            Cell.Font.Size := 12;
            Cell.Font.Color := RGB(255, 0, 0);

            // Col 3..N: Posicoes dos diaconos
            ValsArr := RowObj.Field('vals');
            for J := 0 to DeaconsArr.Count - 1 do
            begin
              Cell := WS.Cells[CurRow, 3 + J];
              if (ValsArr <> nil) and (J < ValsArr.Count) then
                ValStr := ValsArr[J].AsStr
              else
                ValStr := '';
              Cell.Value := ValStr;
              Cell.Font.Name := 'Arial';
              Cell.Font.Bold := True;
              Cell.Font.Size := 9;
              if (ValStr <> '') and (not EhPosicaoPadraoDiacono(ValStr)) then
                Cell.Font.Color := RGB(255, 0, 0)  // Substituicoes (GILDO / ALBERTO) em vermelho
              else
                Cell.Font.Color := RGB(0, 32, 96); // Posicoes padrao em azul marinho #002060
            end;
          end;
        end;

        // Se sobrescreveu o ultimo bloco e encolheu linhas, limpa sobra abaixo
        if CanOverwriteInPlace and (StartRow + 1 + RowsArr.Count < LastUsedRow) and
           (ALinhaExcel + 30 >= LastUsedRow) then
        begin
          Rng := WS.Range[WS.Cells[StartRow + 2 + RowsArr.Count, 1], WS.Cells[LastUsedRow, TotalCols]];
          Rng.Clear;
        end;

        // Atualiza PrintArea para o bloco recem-salvo mantendo PageSetup fiel (A4 Paisagem, 1x1 pagina)
        try
          WS.PageSetup.PrintArea := WS.Range[WS.Cells[StartRow, 1], WS.Cells[StartRow + 1 + RowsArr.Count, TotalCols]].Address;
          WS.PageSetup.Orientation := xlLandscape;
          WS.PageSetup.PaperSize := xlPaperA4;
          WS.PageSetup.Zoom := False;
          WS.PageSetup.FitToPagesWide := 1;
          WS.PageSetup.FitToPagesTall := 1;
        except
        end;

        WB.Save;
        ALinhaExcel := StartRow;
        Result := True;
      finally
        try WB.Close(False); except end;
        WB := Unassigned;
      end;
    except
      on E: Exception do
      begin
        AErro := 'Erro ao salvar TABELA DIACONOS OFICIAL.xls (feche o Excel se estiver aberto): ' + E.Message;
        Result := False;
      end;
    end;
    if not VarIsEmpty(Excel) then
    begin
      try Excel.Quit; except end;
      Excel := Unassigned;
    end;
  finally
    DeaconsArr.Free;
    RowsArr.Free;
  end;
end;

{ ============================================================================
  3. ENVELOPES (Envelopes 2026.xlsx + Envelopes 2026 - Base para imprimir.xlsx)
  ============================================================================ }

type
  TEnvRawRec = record
    Nome: string;
    Endereco: string;
    Bairro: string;
    Telefone: string;
    Imprimir: string;
  end;
  TEnvRawArray = array of TEnvRawRec;

function LerPlanilhaEnvelopes(Excel: OleVariant; const ACaminho: string; out ARecs: TEnvRawArray): Boolean;
var
  WB, WS, VArr: OleVariant;
  FirstR, FirstC, MaxR, R, Cnt: Integer;
  Nome, Endr, Bai, Tel, Imp: string;

  function GetC(ARow, ACol: Integer): Variant;
  var
    Ir, Ic: Integer;
  begin
    Result := Unassigned;
    if not VarIsArray(VArr) then Exit;
    Ir := ARow - FirstR + 1;
    Ic := ACol - FirstC + 1;
    if (Ir >= VarArrayLowBound(VArr, 1)) and (Ir <= VarArrayHighBound(VArr, 1)) and
       (Ic >= VarArrayLowBound(VArr, 2)) and (Ic <= VarArrayHighBound(VArr, 2)) then
      Result := VArr[Ir, Ic];
  end;
begin
  Result := False;
  SetLength(ARecs, 0);
  if not FileExists(ACaminho) then Exit;
  WB := Excel.Workbooks.Open(ACaminho, 0, True);
  try
    WS := WB.Worksheets[1];
    FirstR := WS.UsedRange.Row;
    FirstC := WS.UsedRange.Column;
    MaxR := FirstR + WS.UsedRange.Rows.Count - 1;
    VArr := WS.UsedRange.Value;
    Cnt := 0;
    SetLength(ARecs, Max(0, MaxR));
    for R := 2 to MaxR do
    begin
      Nome := VarCellToStr(GetC(R, 1));
      Endr := VarCellToStr(GetC(R, 2));
      Bai  := VarCellToStr(GetC(R, 3));
      Tel  := VarCellToStr(GetC(R, 4));
      Imp  := UpperCase(VarCellToStr(GetC(R, 5)));
      if (Imp <> 'S') and (Imp <> 'N') then Imp := '';
      if (Nome = '') and (Endr = '') then Continue;
      ARecs[Cnt].Nome := Nome;
      ARecs[Cnt].Endereco := Endr;
      ARecs[Cnt].Bairro := Bai;
      ARecs[Cnt].Telefone := Tel;
      ARecs[Cnt].Imprimir := Imp;
      Inc(Cnt);
    end;
    SetLength(ARecs, Cnt);
    Result := True;
  finally
    try WB.Close(False); except end;
  end;
end;

function ImportarEnvelopesExcel(out AEnvelopesJson: string;
  out AQtd2026, AQtdBase, AQtdUnificado: Integer; out AErro: string): Boolean;
var
  Excel: OleVariant;
  Recs2026, RecsBase: TEnvRawArray;
  BaseIdxMap, Seen2026: TStringList;
  I, MatchIdx: Integer;
  Key, DiffStr, SrcStr: string;
  DiffParts: TStringList;
  Buf: TStringStream;
begin
  Result := False;
  AErro := '';
  AEnvelopesJson := '[]';
  AQtd2026 := 0;
  AQtdBase := 0;
  AQtdUnificado := 0;

  if (not FileExists(ObterCaminhoExcelEnvelopesMatriz)) and
     (not FileExists(ObterCaminhoExcelEnvelopesBase)) then
  begin
    AErro := 'Planilhas de Envelopes n'#227'o encontradas em DOCUMENTOS_IGREJA\Envelopes 2026\.';
    Exit;
  end;

  Excel := Unassigned;
  BaseIdxMap := TStringList.Create;
  Seen2026 := TStringList.Create;
  DiffParts := TStringList.Create;
  try
    BaseIdxMap.CaseSensitive := False;
    BaseIdxMap.Sorted := False;
    Seen2026.CaseSensitive := False;
    Seen2026.Sorted := True;
    Seen2026.Duplicates := dupIgnore;

    try
      Excel := CreateOleObject('Excel.Application');
      Excel.Visible := False;
      Excel.DisplayAlerts := False;
      LerPlanilhaEnvelopes(Excel, ObterCaminhoExcelEnvelopesMatriz, Recs2026);
      LerPlanilhaEnvelopes(Excel, ObterCaminhoExcelEnvelopesBase, RecsBase);
    except
      on E: Exception do
      begin
        AErro := 'Erro ao ler planilhas de Envelopes: ' + E.Message;
        Exit;
      end;
    end;

    AQtd2026 := Length(Recs2026);
    AQtdBase := Length(RecsBase);

    for I := 0 to High(RecsBase) do
    begin
      Key := AnsiLowerCase(Trim(RecsBase[I].Nome));
      if (Key <> '') and (BaseIdxMap.IndexOf(Key) < 0) then
        BaseIdxMap.AddObject(Key, TObject(I));
    end;

    Buf := TStringStream.Create('');
    Buf.WriteString('[');
    try
      for I := 0 to High(Recs2026) do
      begin
        Key := AnsiLowerCase(Trim(Recs2026[I].Nome));
        Seen2026.Add(Key);
        MatchIdx := BaseIdxMap.IndexOf(Key);
        DiffStr := 'null';
        if MatchIdx >= 0 then
        begin
          MatchIdx := Integer(BaseIdxMap.Objects[MatchIdx]);
          SrcStr := 'both';
          DiffParts.Clear;
          if Recs2026[I].Endereco <> RecsBase[MatchIdx].Endereco then
            DiffParts.Add('"end":"' + DocJsonEscape(RecsBase[MatchIdx].Endereco) + '"');
          if Recs2026[I].Bairro <> RecsBase[MatchIdx].Bairro then
            DiffParts.Add('"bairro":"' + DocJsonEscape(RecsBase[MatchIdx].Bairro) + '"');
          if Recs2026[I].Telefone <> RecsBase[MatchIdx].Telefone then
            DiffParts.Add('"tel":"' + DocJsonEscape(RecsBase[MatchIdx].Telefone) + '"');
          if Recs2026[I].Imprimir <> 'S' then
            DiffParts.Add('"imp":"S"');
          if DiffParts.Count > 0 then
            DiffStr := '{' + StringReplace(DiffParts.CommaText, '","', '","', [rfReplaceAll]) + '}';
          // Evita problema de aspas do CommaText montando manualmente:
          if DiffParts.Count > 0 then
          begin
            DiffStr := '{';
            for MatchIdx := 0 to DiffParts.Count - 1 do
            begin
              if MatchIdx > 0 then DiffStr := DiffStr + ',';
              DiffStr := DiffStr + DiffParts[MatchIdx];
            end;
            DiffStr := DiffStr + '}';
          end;
        end
        else
        begin
          SrcStr := 'only_2026';
          if Recs2026[I].Imprimir = 'S' then
            DiffStr := '{"missingInBase":true}';
        end;

        if AQtdUnificado > 0 then Buf.WriteString(',');
        Buf.WriteString(
          '{"nome":"' + DocJsonEscape(Recs2026[I].Nome) +
          '","end":"' + DocJsonEscape(Recs2026[I].Endereco) +
          '","bairro":"' + DocJsonEscape(Recs2026[I].Bairro) +
          '","tel":"' + DocJsonEscape(Recs2026[I].Telefone) +
          '","imp":"' + DocJsonEscape(Recs2026[I].Imprimir) +
          '","src":"' + SrcStr + '","diff":' + DiffStr + '}');
        Inc(AQtdUnificado);
      end;

      // Adiciona os registros presentes somente na Base para imprimir
      for I := 0 to High(RecsBase) do
      begin
        Key := AnsiLowerCase(Trim(RecsBase[I].Nome));
        if Seen2026.IndexOf(Key) < 0 then
        begin
          if AQtdUnificado > 0 then Buf.WriteString(',');
          Buf.WriteString(
            '{"nome":"' + DocJsonEscape(RecsBase[I].Nome) +
            '","end":"' + DocJsonEscape(RecsBase[I].Endereco) +
            '","bairro":"' + DocJsonEscape(RecsBase[I].Bairro) +
            '","tel":"' + DocJsonEscape(RecsBase[I].Telefone) +
            '","imp":"S","src":"only_base","diff":{"onlyInBase":true}}');
          Inc(AQtdUnificado);
        end;
      end;

      Buf.WriteString(']');
      AEnvelopesJson := Buf.DataString;
    finally
      Buf.Free;
    end;

    Result := True;
  finally
    DiffParts.Free;
    Seen2026.Free;
    BaseIdxMap.Free;
    if not VarIsEmpty(Excel) then
    begin
      try Excel.Quit; except end;
      Excel := Unassigned;
    end;
  end;
end;

procedure GravarPlanilhaEnvelopesArray(Excel: OleVariant; const ACaminho: string;
  const ALista: TEnvRawArray);
var
  WB, WS, Arr, Rng: OleVariant;
  I, TotalRows, OldMaxR: Integer;
  CreatedNew: Boolean;
  DirAlvo: string;
begin
  DirAlvo := ExtractFilePath(ACaminho);
  if (DirAlvo <> '') and (not DirectoryExists(DirAlvo)) then
    ForceDirectories(DirAlvo);
  CreatedNew := not FileExists(ACaminho);
  if CreatedNew then
    WB := Excel.Workbooks.Add
  else
    WB := Excel.Workbooks.Open(ACaminho, 0, False);
  try
    if (not CreatedNew) and Boolean(WB.ReadOnly) then
      raise Exception.Create('Arquivo aberto em modo somente leitura (em uso na rede ou sem permiss'#227'o de grava'#231#227'o): ' + ACaminho);
    WS := WB.Worksheets[1];
    OldMaxR := WS.UsedRange.Row + WS.UsedRange.Rows.Count - 1;
    TotalRows := Length(ALista) + 1;

    Arr := VarArrayCreate([1, TotalRows, 1, 5], varVariant);
    Arr[1, 1] := 'Nome';
    Arr[1, 2] := 'Endere'#231'o';
    Arr[1, 3] := 'Bairro';
    Arr[1, 4] := 'Telefone';
    Arr[1, 5] := 'Imprimir?';

    for I := 0 to High(ALista) do
    begin
      Arr[I + 2, 1] := ALista[I].Nome;
      Arr[I + 2, 2] := ALista[I].Endereco;
      Arr[I + 2, 3] := ALista[I].Bairro;
      Arr[I + 2, 4] := ALista[I].Telefone;
      Arr[I + 2, 5] := ALista[I].Imprimir;
    end;

    if OldMaxR > TotalRows then
      WS.Range[WS.Cells[TotalRows + 1, 1], WS.Cells[OldMaxR, 10]].ClearContents;

    Rng := WS.Range[WS.Cells[1, 1], WS.Cells[TotalRows, 5]];
    Rng.Value := Arr;

    // Estiliza cabecalho
    Rng := WS.Range[WS.Cells[1, 1], WS.Cells[1, 5]];
    Rng.Font.Bold := True;
    WS.Columns['A:E'].AutoFit;

    if CreatedNew then
      WB.SaveAs(ACaminho, 51) // xlOpenXMLWorkbook
    else
      WB.Save;
  finally
    try WB.Close(False); except end;
  end;
end;

function SalvarEnvelopesExcel(const AEnvelopesJson: string;
  out AQtdTotal, AQtdBase: Integer; out AErro: string): Boolean;
var
  Excel: OleVariant;
  ArrVal, Item: TDocJsonVal;
  ListaTodos, ListaBase: TEnvRawArray;
  I, CntB: Integer;
  BkpPath, CaminhoMatriz, CaminhoBase: string;
begin
  Result := False;
  AErro := '';
  AQtdTotal := 0;
  AQtdBase := 0;

  ArrVal := ParseDocJson(AEnvelopesJson);
  try
    if (ArrVal = nil) or (ArrVal.Kind <> djkArray) then
    begin
      AErro := 'Lista de envelopes inv'#225'lida para sincroniza'#231#227'o Excel.';
      Exit;
    end;

    SetLength(ListaTodos, ArrVal.Count);
    SetLength(ListaBase, ArrVal.Count);
    CntB := 0;

    for I := 0 to ArrVal.Count - 1 do
    begin
      Item := ArrVal[I];
      ListaTodos[I].Nome     := Item.GetStr('nome');
      ListaTodos[I].Endereco := Item.GetStr('end');
      ListaTodos[I].Bairro   := Item.GetStr('bairro');
      ListaTodos[I].Telefone := Item.GetStr('tel');
      ListaTodos[I].Imprimir := UpperCase(Item.GetStr('imp'));

      if ListaTodos[I].Imprimir = 'S' then
      begin
        ListaBase[CntB] := ListaTodos[I];
        Inc(CntB);
      end;
    end;
    SetLength(ListaBase, CntB);
    AQtdTotal := Length(ListaTodos);
    AQtdBase := CntB;

    CaminhoMatriz := ObterCaminhoExcelEnvelopesMatriz;
    CaminhoBase := ObterCaminhoExcelEnvelopesBase;
    FazerBackupArquivoExcel(CaminhoMatriz, BkpPath);
    FazerBackupArquivoExcel(CaminhoBase, BkpPath);

    Excel := Unassigned;
    try
      Excel := CreateOleObject('Excel.Application');
      Excel.Visible := False;
      Excel.DisplayAlerts := False;
      Excel.ScreenUpdating := False;
      GravarPlanilhaEnvelopesArray(Excel, CaminhoMatriz, ListaTodos);
      GravarPlanilhaEnvelopesArray(Excel, CaminhoBase, ListaBase);
      Result := True;
    except
      on E: Exception do
      begin
        AErro := 'Erro ao sincronizar planilhas de Envelopes (verifique se n'#227'o est'#227'o abertas no Excel): ' + E.Message;
        Result := False;
      end;
    end;
    if not VarIsEmpty(Excel) then
    begin
      try Excel.Quit; except end;
      Excel := Unassigned;
    end;
  finally
    ArrVal.Free;
  end;
end;

end.
