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
    FCooldownAte: TDateTime;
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
  FCooldownAte := 0;
  edtSenha.PasswordChar := '*';
  if (dmDados <> nil) and (not dmDados.cnMestre.Connected) and (Trim(G_UltimoErroConexao) <> '') then
    lblAviso.Caption := 'Sem conex'#227'o com o banco: ' + G_UltimoErroConexao
  else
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
  AuthStatus: TAuthStatus;
  AuthMsg: string;
begin
  lblAviso.Caption := '';

  if (FBloqueadoAte > 0) and (Now < FBloqueadoAte) then
  begin
    SegundosRestantes := Round((FBloqueadoAte - Now) * 86400);
    if SegundosRestantes <= 0 then SegundosRestantes := 1;
    lblAviso.Caption := Format('Excesso de tentativas. Aguarde %d segundo(s).', [SegundosRestantes]);
    Exit;
  end;

  if (FCooldownAte > 0) and (Now < FCooldownAte) then
  begin
    lblAviso.Caption := 'Aguarde um instante antes de tentar novamente.';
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

  if dmDados.AutenticarOperadorDetalhado(edtUsuario.Text, edtSenha.Text, AuthStatus, AuthMsg) then
  begin
    FTentativasFalhas := 0;
    FBloqueadoAte := 0;
    FCooldownAte := 0;
    ModalResult := mrOk;
    Exit;
  end;

  case AuthStatus of
    asErroConexao:
      begin
        lblAviso.Caption := AuthMsg;
      end;
    asContaBloqueada:
      begin
        if G_SegundosBloqueioLogin > 0 then
          FBloqueadoAte := Now + (G_SegundosBloqueioLogin / 86400.0)
        else
          FBloqueadoAte := Now + (60.0 / 86400.0);
        lblAviso.Caption := AuthMsg;
      end;
  else
    begin
      Inc(FTentativasFalhas);
      if FTentativasFalhas >= 5 then
      begin
        // Bloqueio temporario de 60 segundos por seguranca (sem congelar a UI)
        FBloqueadoAte := Now + (60.0 / 86400.0);
        lblAviso.Caption := 'Muitas tentativas falhas. Bloqueado por 60 segundos.';
      end
      else if FTentativasFalhas >= 3 then
      begin
        // Cooldown nao bloqueante de 1.5s para preservar responsividade da interface
        FCooldownAte := Now + (1.5 / 86400.0);
        lblAviso.Caption := Format('Usu'#225'rio ou senha inv'#225'lidos! (%d/5 tentativas)', [FTentativasFalhas]);
      end
      else
      begin
        lblAviso.Caption := AuthMsg;
      end;
    end;
  end;

  edtSenha.SelectAll;
  edtSenha.SetFocus;
end;

procedure TFormLogin.btnSairClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
