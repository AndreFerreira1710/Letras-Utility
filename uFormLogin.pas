unit uFormLogin;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, uWebButton, uWebLabel, uWebPanel, uWebInput;

type
  TFormLogin = class(TForm)
    pnlTop: TWebPanel;
    imgLogo: TImage;
    lblTitulo: TWebLabel;
    lblSubtitulo: TWebLabel;
    lblIgreja: TWebLabel;
    pnlCorpo: TWebPanel;
    lblBoasVindas: TWebLabel;
    lblDescLogin: TWebLabel;
    lblUsuario: TWebLabel;
    lblSenha: TWebLabel;
    edtUsuario: TWebEdit;
    edtSenha: TWebEdit;
    btnEntrar: TWebButton;
    btnSair: TWebButton;
    lblAviso: TWebLabel;
    procedure FormShow(Sender: TObject);
    procedure btnEntrarClick(Sender: TObject);
    procedure btnSairClick(Sender: TObject);
  private
    FTentativasFalhas: Integer;
    FBloqueadoAte: TDateTime;
  public
    { Public declarations }
  end;

var
  FormLogin: TFormLogin;

implementation

uses udmDados, uFormPrincipal;

{$R *.dfm}

procedure TFormLogin.FormShow(Sender: TObject);
var
  LogoPath: string;
begin
  FTentativasFalhas := 0;
  FBloqueadoAte := 0;
  edtSenha.PasswordChar := '*';
  lblAviso.Caption := '';
  LogoPath := ExtractFilePath(ParamStr(0)) + 'logo.bmp';
  if (not FileExists(LogoPath)) and FileExists('logo.bmp') then
    LogoPath := 'logo.bmp';
  if FileExists(LogoPath) then
  begin
    try
      imgLogo.Picture.LoadFromFile(LogoPath);
    except
    end;
  end;

  edtSenha.Text := '';
  if edtUsuario.Text <> '' then
    edtSenha.SetFocus
  else
    edtUsuario.SetFocus;
end;

procedure TFormLogin.btnEntrarClick(Sender: TObject);
var
  SegundosRestantes: Integer;
begin
  lblAviso.Caption := '';

  if (FBloqueadoAte > 0) and (Now < FBloqueadoAte) then
  begin
    SegundosRestantes := Round((FBloqueadoAte - Now) * 86400);
    if SegundosRestantes <= 0 then SegundosRestantes := 1;
    lblAviso.Caption := Format('Excesso de tentativas. Aguarde %d segundo(s).', [SegundosRestantes]);
    Exit;
  end;

  if Trim(edtUsuario.Text) = '' then
  begin
    lblAviso.Caption := 'Por favor, informe o usu'#225'rio.';
    edtUsuario.SetFocus;
    Exit;
  end;

  if Trim(edtSenha.Text) = '' then
  begin
    lblAviso.Caption := 'Por favor, informe a senha.';
    edtSenha.SetFocus;
    Exit;
  end;

  if dmDados.AutenticarOperador(edtUsuario.Text, edtSenha.Text) then
  begin
    FTentativasFalhas := 0;
    ModalResult := mrOk;
  end
  else
  begin
    Inc(FTentativasFalhas);
    if FTentativasFalhas >= 5 then
    begin
      // Bloqueio temporario de 60 segundos por seguranca
      FBloqueadoAte := Now + (60.0 / 86400.0);
      lblAviso.Caption := 'Muitas tentativas falhas. Bloqueado por 60 segundos.';
    end
    else if FTentativasFalhas >= 3 then
    begin
      // Delay progressivo de 1.5s contra varredura automatizada
      Sleep(1500);
      lblAviso.Caption := Format('Usu'#225'rio ou senha inv'#225'lidos! (%d/5 tentativas)', [FTentativasFalhas]);
    end
    else
    begin
      lblAviso.Caption := 'Usu'#225'rio ou senha inv'#225'lidos!';
    end;

    edtSenha.SelectAll;
    edtSenha.SetFocus;
  end;
end;

procedure TFormLogin.btnSairClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
