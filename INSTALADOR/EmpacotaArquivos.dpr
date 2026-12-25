program EmpacotaArquivos;

{ Junta o instalador e os arquivos do sistema em um executavel so.
  Chamado pelo build_release.ps1 -Instalador; nao vai para a igreja. O nome dele nao pode ter
  "instalador": o Windows pediria permissao de administrador para abrir.

  Uso: EmpacotaArquivos <Instalador.exe> <pasta do projeto> <versao> <release> <saida.exe> }

{$APPTYPE CONSOLE}

uses
  Windows, SysUtils, Classes, uInstPacote in 'uInstPacote.pas';

const
  { Saem compilados/atualizados da raiz do projeto, por cima da copia que esta em INSTALACAO }
  DA_RAIZ: array[0..4] of string = ('LetrasUtility.exe', 'LetrasImgLoader.exe', 'version.json',
    'gemini_wmb_search.py', 'build_wmb_index.py');

{ O que nunca entra: credenciais, chave do Gemini e sobras de uso. O instalador cria os
  arquivos de configuracao com o que a pessoa responder nas telas. }
function Proibido(const ANome: string): Boolean;
var
  N, E: string;
  I: Integer;
begin
  N := LowerCase(ANome);
  E := ExtractFileExt(N);
  Result := (N = 'letrasconfig.ini') or (N = 'letrasrecovery.ini') or (N = 'mobile\server\.env') or
    (Pos('data\backups\', N) = 1) or (Pos('mobile_uploads\', N) = 1) or (Pos('recordings\', N) = 1) or
    (Pos('replay\', N) = 1) or (ExtractFileName(N) = '.internal_secret') or (E = '.log') or (E = '.fbk');
  for I := 0 to High(DA_RAIZ) do
    if SameText(ANome, DA_RAIZ[I]) then Result := True;
end;

procedure Lista(const ARaiz, ASub: string; ALista: TStrings);
var
  R: TSearchRec;
begin
  if FindFirst(ARaiz + ASub + '*', faAnyFile, R) = 0 then
  try
    repeat
      if (R.Name = '.') or (R.Name = '..') then Continue;
      if (R.Attr and faDirectory) <> 0 then Lista(ARaiz, ASub + R.Name + '\', ALista)
      else ALista.Add(ASub + R.Name);
    until FindNext(R) <> 0;
  finally
    FindClose(R);
  end;
end;

var
  G: TGravadorPacote;
  L: TStringList;
  Proj, Sis, Fb, Vc: string;
  I: Integer;
  T: DWORD;
begin
  try
    if ParamCount <> 5 then raise Exception.Create('Uso: EmpacotaArquivos <Instalador.exe> <projeto> <versao> <release> <saida.exe>');
    T := GetTickCount;
    Proj := IncludeTrailingPathDelimiter(ParamStr(2));
    Sis := Proj + 'INSTALACAO\LetrasUtility\';
    Fb := Proj + 'INSTALACAO\Firebird\Firebird_2_5\';
    Vc := Proj + 'INSTALADOR\vc80\';
    L := TStringList.Create;
    G := TGravadorPacote.Create(ParamStr(1), ParamStr(5), ParamStr(3), StrToInt(ParamStr(4)));
    try
      for I := 0 to High(DA_RAIZ) do G.Adiciona('S', DA_RAIZ[I], Proj + DA_RAIZ[I]);
      Lista(Sis, '', L);
      if L.Count < 100 then raise Exception.Create('Pasta INSTALACAO\LetrasUtility incompleta: ' + Sis);
      for I := 0 to L.Count - 1 do
        if not Proibido(L[I]) then G.Adiciona('S', L[I], Sis + L[I]);
      L.Clear;
      Lista(Fb, '', L);
      if L.IndexOf('bin\fbserver.exe') < 0 then raise Exception.Create('Firebird nao encontrado em ' + Fb);
      for I := 0 to L.Count - 1 do
        if not SameText(ExtractFileExt(L[I]), '.log') then G.Adiciona('F', L[I], Fb + L[I]);
      L.Clear;
      Lista(Vc, '', L);
      if L.Count <> 4 then raise Exception.Create('Esperava 4 arquivos em ' + Vc);
      for I := 0 to L.Count - 1 do G.Adiciona('V', L[I], Vc + L[I]);
      G.Fecha;
      Writeln('  ', G.Qtd, ' arquivos no pacote em ', (GetTickCount - T) div 1000, ' s');
    finally
      G.Free;
      L.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln('ERRO: ', E.Message);
      SysUtils.DeleteFile(ParamStr(5));
      Halt(1);
    end;
  end;
end.
