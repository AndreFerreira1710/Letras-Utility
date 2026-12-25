program InstaladorLetrasUtility;

{ Instalador do Letras Utility em um executavel so. Este projeto gera a parte das telas; os
  arquivos do sistema e do Firebird sao juntados depois, pelo EmpacotaArquivos.
  Para gerar o instalador pronto: build_release.ps1 -Instalador }

uses
  Windows,
  SysUtils,
  Forms,
  uCriptografia in '..\uCriptografia.pas',
  uInstPacote in 'uInstPacote.pas',
  uInstVisual in 'uInstVisual.pas',
  uInstSistema in 'uInstSistema.pas',
  uInstBanco in 'uInstBanco.pas',
  uInstDownload in 'uInstDownload.pas',
  uInstMotor in 'uInstMotor.pas',
  uInstForm in 'uInstForm.pas';

{ Icone, versao, manifesto (administrador), logo e fonte. O build_release.ps1 gera este arquivo a
  partir do Recursos.rc; o nome e outro para a IDE do Delphi nao gravar o dela por cima }
{$R Recursos.res}

const
  TITULO = 'Instala'#231#227'o do Letras Utility';

procedure Avisa(const ATexto: string);
begin
  MessageBox(0, PChar(ATexto), TITULO, MB_OK or MB_ICONWARNING);
end;

var
  F: TFormInstalador;
begin
  CreateMutex(nil, False, 'LetrasUtility_Instalador');
  if GetLastError = ERROR_ALREADY_EXISTS then
  begin
    Avisa('O instalador j'#225' est'#225' aberto.');
    Exit;
  end;
  { O titulo do programa e posto pela propria janela: aqui o Delphi so aceita um texto simples, e com
    constante ou acento ele se recusa a abrir o projeto ("Call to Application.CreateForm is missing") }
  Application.Initialize;
  { Na barra de tarefas aparece so a janela do instalador. Esconder a do Application nao basta:
    a VCL a mostra de novo junto com o primeiro formulario }
  SetWindowLong(Application.Handle, GWL_EXSTYLE, GetWindowLong(Application.Handle, GWL_EXSTYLE) or WS_EX_TOOLWINDOW);
  try
    F := TFormInstalador.Cria(nil, ParamStr(0));
  except
    on E: Exception do
    begin
      Avisa(E.Message);
      Exit;
    end;
  end;
  try
    F.Abre(tlVerifica);
    F.ShowModal;
  finally
    F.Free;
  end;
end.
