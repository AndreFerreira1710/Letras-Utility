unit uDocumentosIgrejaJson;

{==============================================================================
  Letras Utility - Parser e Serializador JSON Nativo para Delphi 7
  Suporte completo a objetos, arrays, strings UTF-8 / \uXXXX -> ANSI WIN1252,
  numeros, booleanos e serializacao ASCII segura (\uXXXX).
 ==============================================================================}

interface

uses
  Windows, SysUtils, Classes, Math;

type
  TDocJsonKind = (djkNull, djkBool, djkNumber, djkString, djkArray, djkObject);

  TDocJsonVal = class
  private
    FKind: TDocJsonKind;
    FStrVal: string;
    FNumVal: Double;
    FBoolVal: Boolean;
    FItems: TList;
    FNames: TStringList;
    function GetCount: Integer;
    function GetItem(Index: Integer): TDocJsonVal;
    function GetName(Index: Integer): string;
  public
    constructor Create(AKind: TDocJsonKind = djkNull);
    destructor Destroy; override;

    procedure AddItem(AVal: TDocJsonVal);
    procedure SetField(const AName: string; AVal: TDocJsonVal);
    function Field(const AName: string): TDocJsonVal;
    function HasField(const AName: string): Boolean;

    function AsStr(const ADef: string = ''): string;
    function AsInt(ADef: Integer = 0): Integer;
    function AsFloat(ADef: Double = 0): Double;
    function AsBool(ADef: Boolean = False): Boolean;

    function GetStr(const AName: string; const ADef: string = ''): string;
    function GetInt(const AName: string; ADef: Integer = 0): Integer;
    function GetFloat(const AName: string; ADef: Double = 0): Double;
    function GetBool(const AName: string; ADef: Boolean = False): Boolean;

    function ToJson: string;

    property Kind: TDocJsonKind read FKind write FKind;
    property StrVal: string read FStrVal write FStrVal;
    property NumVal: Double read FNumVal write FNumVal;
    property BoolVal: Boolean read FBoolVal write FBoolVal;
    property Count: Integer read GetCount;
    property Items[Index: Integer]: TDocJsonVal read GetItem; default;
    property Names[Index: Integer]: string read GetName;
  end;

function ParseDocJson(const AUtf8OrAnsiJson: string): TDocJsonVal;
function DocJsonEscape(const S: string): string;
function DocJsonFloat(const V: Double; ADecimals: Integer = 2): string;
function DocUtf8ToAnsiSafe(const S: string): string;
function DocAnsiToUtf8Safe(const S: string): string;

implementation

const
  MB_ERR_INVALID_CHARS = $00000008;

function DocUtf8ToAnsiSafe(const S: string): string;
var
  WideLen, AnsiLen: Integer;
  WBuf: WideString;
  HasHigh: Boolean;
  I: Integer;
begin
  Result := S;
  if S = '' then Exit;
  HasHigh := False;
  for I := 1 to Length(S) do
  begin
    if Ord(S[I]) >= 128 then
    begin
      HasHigh := True;
      Break;
    end;
  end;
  if not HasHigh then Exit;

  // Tenta decodificar estritamente como UTF-8; se nao for UTF-8 valido, mantem ANSI original
  WideLen := MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, PChar(S), Length(S), nil, 0);
  if WideLen <= 0 then Exit;

  SetLength(WBuf, WideLen);
  MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, PChar(S), Length(S), PWideChar(WBuf), WideLen);

  AnsiLen := WideCharToMultiByte(1252, 0, PWideChar(WBuf), WideLen, nil, 0, nil, nil);
  if AnsiLen <= 0 then Exit;

  SetLength(Result, AnsiLen);
  WideCharToMultiByte(1252, 0, PWideChar(WBuf), WideLen, PChar(Result), AnsiLen, nil, nil);
end;

function DocAnsiToUtf8Safe(const S: string): string;
var
  WideLen, UtfLen: Integer;
  WBuf: WideString;
begin
  Result := '';
  if S = '' then Exit;
  WideLen := MultiByteToWideChar(1252, 0, PChar(S), Length(S), nil, 0);
  if WideLen <= 0 then
  begin
    Result := S;
    Exit;
  end;
  SetLength(WBuf, WideLen);
  MultiByteToWideChar(1252, 0, PChar(S), Length(S), PWideChar(WBuf), WideLen);

  UtfLen := WideCharToMultiByte(CP_UTF8, 0, PWideChar(WBuf), WideLen, nil, 0, nil, nil);
  if UtfLen <= 0 then
  begin
    Result := S;
    Exit;
  end;
  SetLength(Result, UtfLen);
  WideCharToMultiByte(CP_UTF8, 0, PWideChar(WBuf), WideLen, PChar(Result), UtfLen, nil, nil);
end;

function DocJsonEscape(const S: string): string;
var
  I, WideLen: Integer;
  W: WideString;
  Wc: WideChar;
  Buf: TStringStream;
begin
  Result := '';
  if S = '' then Exit;

  WideLen := MultiByteToWideChar(1252, 0, PChar(S), Length(S), nil, 0);
  if WideLen <= 0 then Exit;
  SetLength(W, WideLen);
  MultiByteToWideChar(1252, 0, PChar(S), Length(S), PWideChar(W), WideLen);

  Buf := TStringStream.Create('');
  try
    for I := 1 to Length(W) do
    begin
      Wc := W[I];
      case Ord(Wc) of
        Ord('\'): Buf.WriteString('\\');
        Ord('"'): Buf.WriteString('\"');
        10:       Buf.WriteString('\n');
        13:       Buf.WriteString('\r');
        9:        Buf.WriteString('\t');
        8:        Buf.WriteString('\b');
        12:       Buf.WriteString('\f');
      else
        if Ord(Wc) > 127 then
          Buf.WriteString(Format('\u%.4x', [Ord(Wc)]))
        else if Ord(Wc) >= 32 then
          Buf.WriteString(Char(Ord(Wc)));
      end;
    end;
    Result := Buf.DataString;
  finally
    Buf.Free;
  end;
end;

function DocJsonFloat(const V: Double; ADecimals: Integer = 2): string;
var
  S: string;
begin
  if IsNan(V) or IsInfinite(V) then
  begin
    Result := '0';
    Exit;
  end;
  S := Format('%.*f', [ADecimals, V]);
  Result := StringReplace(S, DecimalSeparator, '.', [rfReplaceAll]);
end;

function WideCharToAnsi1252(Wc: WideChar): string;
var
  Ch: array[0..3] of Char;
  N: Integer;
begin
  N := WideCharToMultiByte(1252, 0, @Wc, 1, @Ch[0], SizeOf(Ch), nil, nil);
  if N > 0 then
    SetString(Result, PChar(@Ch[0]), N)
  else
    Result := '?';
end;

{ TDocJsonVal }

constructor TDocJsonVal.Create(AKind: TDocJsonKind);
begin
  inherited Create;
  FKind := AKind;
  FItems := nil;
  FNames := nil;
  if FKind in [djkArray, djkObject] then
    FItems := TList.Create;
  if FKind = djkObject then
    FNames := TStringList.Create;
end;

destructor TDocJsonVal.Destroy;
var
  I: Integer;
begin
  if FItems <> nil then
  begin
    for I := 0 to FItems.Count - 1 do
      TObject(FItems[I]).Free;
    FItems.Free;
  end;
  FNames.Free;
  inherited Destroy;
end;

function TDocJsonVal.GetCount: Integer;
begin
  if FItems <> nil then
    Result := FItems.Count
  else
    Result := 0;
end;

function TDocJsonVal.GetItem(Index: Integer): TDocJsonVal;
begin
  if (FItems <> nil) and (Index >= 0) and (Index < FItems.Count) then
    Result := TDocJsonVal(FItems[Index])
  else
    Result := nil;
end;

function TDocJsonVal.GetName(Index: Integer): string;
begin
  if (FNames <> nil) and (Index >= 0) and (Index < FNames.Count) then
    Result := FNames[Index]
  else
    Result := '';
end;

procedure TDocJsonVal.AddItem(AVal: TDocJsonVal);
begin
  if FItems = nil then
    FItems := TList.Create;
  FItems.Add(AVal);
end;

procedure TDocJsonVal.SetField(const AName: string; AVal: TDocJsonVal);
var
  Idx: Integer;
begin
  if FItems = nil then FItems := TList.Create;
  if FNames = nil then FNames := TStringList.Create;
  Idx := FNames.IndexOf(AName);
  if Idx >= 0 then
  begin
    TObject(FItems[Idx]).Free;
    FItems[Idx] := AVal;
  end
  else
  begin
    FNames.Add(AName);
    FItems.Add(AVal);
  end;
end;

function TDocJsonVal.Field(const AName: string): TDocJsonVal;
var
  I: Integer;
begin
  Result := nil;
  if (FKind <> djkObject) or (FNames = nil) then Exit;
  for I := 0 to FNames.Count - 1 do
  begin
    if SameText(FNames[I], AName) then
    begin
      Result := TDocJsonVal(FItems[I]);
      Exit;
    end;
  end;
end;

function TDocJsonVal.HasField(const AName: string): Boolean;
begin
  Result := Field(AName) <> nil;
end;

function TDocJsonVal.AsStr(const ADef: string): string;
begin
  case FKind of
    djkString: Result := FStrVal;
    djkNumber:
      if Frac(FNumVal) = 0 then
        Result := IntToStr(Trunc(FNumVal))
      else
        Result := DocJsonFloat(FNumVal, 2);
    djkBool:
      if FBoolVal then Result := 'true' else Result := 'false';
  else
    Result := ADef;
  end;
end;

function TDocJsonVal.AsInt(ADef: Integer): Integer;
begin
  case FKind of
    djkNumber: Result := Round(FNumVal);
    djkString: Result := StrToIntDef(Trim(FStrVal), ADef);
    djkBool:   if FBoolVal then Result := 1 else Result := 0;
  else
    Result := ADef;
  end;
end;

function TDocJsonVal.AsFloat(ADef: Double): Double;
var
  S: string;
begin
  case FKind of
    djkNumber: Result := FNumVal;
    djkString:
      begin
        S := StringReplace(Trim(FStrVal), '.', DecimalSeparator, [rfReplaceAll]);
        S := StringReplace(S, ',', DecimalSeparator, [rfReplaceAll]);
        Result := StrToFloatDef(S, ADef);
      end;
  else
    Result := ADef;
  end;
end;

function TDocJsonVal.AsBool(ADef: Boolean): Boolean;
begin
  case FKind of
    djkBool:   Result := FBoolVal;
    djkNumber: Result := FNumVal <> 0;
    djkString: Result := SameText(Trim(FStrVal), 'true') or SameText(Trim(FStrVal), 'S') or (Trim(FStrVal) = '1');
  else
    Result := ADef;
  end;
end;

function TDocJsonVal.GetStr(const AName, ADef: string): string;
var
  F: TDocJsonVal;
begin
  F := Field(AName);
  if F <> nil then Result := F.AsStr(ADef) else Result := ADef;
end;

function TDocJsonVal.GetInt(const AName: string; ADef: Integer): Integer;
var
  F: TDocJsonVal;
begin
  F := Field(AName);
  if F <> nil then Result := F.AsInt(ADef) else Result := ADef;
end;

function TDocJsonVal.GetFloat(const AName: string; ADef: Double): Double;
var
  F: TDocJsonVal;
begin
  F := Field(AName);
  if F <> nil then Result := F.AsFloat(ADef) else Result := ADef;
end;

function TDocJsonVal.GetBool(const AName: string; ADef: Boolean): Boolean;
var
  F: TDocJsonVal;
begin
  F := Field(AName);
  if F <> nil then Result := F.AsBool(ADef) else Result := ADef;
end;

function TDocJsonVal.ToJson: string;
var
  Buf: TStringStream;
  I: Integer;
begin
  case FKind of
    djkNull:   Result := 'null';
    djkBool:   if FBoolVal then Result := 'true' else Result := 'false';
    djkNumber:
      if Frac(FNumVal) = 0 then
        Result := IntToStr(Round(FNumVal))
      else
        Result := DocJsonFloat(FNumVal, 4);
    djkString: Result := '"' + DocJsonEscape(FStrVal) + '"';
    djkArray:
      begin
        Buf := TStringStream.Create('');
        Buf.WriteString('[');
        try
          for I := 0 to Count - 1 do
          begin
            if I > 0 then Buf.WriteString(',');
            Buf.WriteString(Items[I].ToJson);
          end;
          Buf.WriteString(']');
          Result := Buf.DataString;
        finally
          Buf.Free;
        end;
      end;
    djkObject:
      begin
        Buf := TStringStream.Create('');
        Buf.WriteString('{');
        try
          for I := 0 to Count - 1 do
          begin
            if I > 0 then Buf.WriteString(',');
            Buf.WriteString('"' + DocJsonEscape(Names[I]) + '":' + Items[I].ToJson);
          end;
          Buf.WriteString('}');
          Result := Buf.DataString;
        finally
          Buf.Free;
        end;
      end;
  end;
end;

{ Recursive Descent Parser }

type
  TDocJsonParser = class
  private
    FSrc: string;
    FLen: Integer;
    FPos: Integer;
    procedure SkipWS;
    function ParseValue: TDocJsonVal;
    function ParseStringRaw: string;
    function ParseNumber: TDocJsonVal;
    function ParseArray: TDocJsonVal;
    function ParseObject: TDocJsonVal;
  public
    constructor Create(const ASrc: string);
    function Run: TDocJsonVal;
  end;

constructor TDocJsonParser.Create(const ASrc: string);
begin
  inherited Create;
  FSrc := DocUtf8ToAnsiSafe(ASrc);
  FLen := Length(FSrc);
  FPos := 1;
end;

procedure TDocJsonParser.SkipWS;
begin
  while (FPos <= FLen) and (FSrc[FPos] in [' ', #9, #10, #13]) do
    Inc(FPos);
end;

function TDocJsonParser.ParseStringRaw: string;
var
  Buf: TStringStream;
  Ch: Char;
  HexStr: string;
  Code: Integer;
begin
  Result := '';
  if (FPos > FLen) or (FSrc[FPos] <> '"') then Exit;
  Inc(FPos);
  Buf := TStringStream.Create('');
  try
    while FPos <= FLen do
    begin
      Ch := FSrc[FPos];
      Inc(FPos);
      if Ch = '"' then
        Break
      else if (Ch = '\') and (FPos <= FLen) then
      begin
        Ch := FSrc[FPos];
        Inc(FPos);
        case Ch of
          '"': Buf.WriteString('"');
          '\': Buf.WriteString('\');
          '/': Buf.WriteString('/');
          'b': Buf.WriteString(#8);
          'f': Buf.WriteString(#12);
          'n': Buf.WriteString(#10);
          'r': Buf.WriteString(#13);
          't': Buf.WriteString(#9);
          'u':
            if FPos + 3 <= FLen then
            begin
              HexStr := Copy(FSrc, FPos, 4);
              Inc(FPos, 4);
              Code := StrToIntDef('$' + HexStr, 63);
              Buf.WriteString(WideCharToAnsi1252(WideChar(Code)));
            end;
        else
          Buf.WriteString(Ch);
        end;
      end
      else
        Buf.WriteString(Ch);
    end;
    Result := Buf.DataString;
  finally
    Buf.Free;
  end;
end;

function TDocJsonParser.ParseNumber: TDocJsonVal;
var
  StartPos: Integer;
  NumStr: string;
  Val: Double;
begin
  StartPos := FPos;
  if (FPos <= FLen) and (FSrc[FPos] = '-') then Inc(FPos);
  while (FPos <= FLen) and (FSrc[FPos] in ['0'..'9', '.', 'e', 'E', '+', '-']) do
    Inc(FPos);
  NumStr := Copy(FSrc, StartPos, FPos - StartPos);
  NumStr := StringReplace(NumStr, '.', DecimalSeparator, [rfReplaceAll]);
  Val := StrToFloatDef(NumStr, 0);
  Result := TDocJsonVal.Create(djkNumber);
  Result.NumVal := Val;
end;

function TDocJsonParser.ParseArray: TDocJsonVal;
begin
  Result := TDocJsonVal.Create(djkArray);
  Inc(FPos); // skip '['
  SkipWS;
  if (FPos <= FLen) and (FSrc[FPos] = ']') then
  begin
    Inc(FPos);
    Exit;
  end;
  while FPos <= FLen do
  begin
    SkipWS;
    Result.AddItem(ParseValue);
    SkipWS;
    if (FPos <= FLen) and (FSrc[FPos] = ',') then
    begin
      Inc(FPos);
      Continue;
    end
    else if (FPos <= FLen) and (FSrc[FPos] = ']') then
    begin
      Inc(FPos);
      Break;
    end
    else
      Break;
  end;
end;

function TDocJsonParser.ParseObject: TDocJsonVal;
var
  KeyName: string;
  Val: TDocJsonVal;
begin
  Result := TDocJsonVal.Create(djkObject);
  Inc(FPos); // skip '{'
  SkipWS;
  if (FPos <= FLen) and (FSrc[FPos] = '}') then
  begin
    Inc(FPos);
    Exit;
  end;
  while FPos <= FLen do
  begin
    SkipWS;
    if (FPos > FLen) or (FSrc[FPos] <> '"') then Break;
    KeyName := ParseStringRaw;
    SkipWS;
    if (FPos <= FLen) and (FSrc[FPos] = ':') then Inc(FPos);
    SkipWS;
    Val := ParseValue;
    Result.SetField(KeyName, Val);
    SkipWS;
    if (FPos <= FLen) and (FSrc[FPos] = ',') then
    begin
      Inc(FPos);
      Continue;
    end
    else if (FPos <= FLen) and (FSrc[FPos] = '}') then
    begin
      Inc(FPos);
      Break;
    end
    else
      Break;
  end;
end;

function TDocJsonParser.ParseValue: TDocJsonVal;
var
  Ch: Char;
begin
  SkipWS;
  if FPos > FLen then
  begin
    Result := TDocJsonVal.Create(djkNull);
    Exit;
  end;
  Ch := FSrc[FPos];
  case Ch of
    '{': Result := ParseObject;
    '[': Result := ParseArray;
    '"':
      begin
        Result := TDocJsonVal.Create(djkString);
        Result.StrVal := ParseStringRaw;
      end;
    't', 'T':
      begin
        Inc(FPos, 4);
        Result := TDocJsonVal.Create(djkBool);
        Result.BoolVal := True;
      end;
    'f', 'F':
      begin
        Inc(FPos, 5);
        Result := TDocJsonVal.Create(djkBool);
        Result.BoolVal := False;
      end;
    'n', 'N':
      begin
        Inc(FPos, 4);
        Result := TDocJsonVal.Create(djkNull);
      end;
    '-', '0'..'9':
      Result := ParseNumber;
  else
    begin
      Inc(FPos);
      Result := TDocJsonVal.Create(djkNull);
    end;
  end;
end;

function TDocJsonParser.Run: TDocJsonVal;
begin
  Result := ParseValue;
end;

function ParseDocJson(const AUtf8OrAnsiJson: string): TDocJsonVal;
var
  P: TDocJsonParser;
begin
  P := TDocJsonParser.Create(AUtf8OrAnsiJson);
  try
    Result := P.Run;
  finally
    P.Free;
  end;
end;

end.
