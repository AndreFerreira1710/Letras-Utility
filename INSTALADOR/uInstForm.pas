unit uInstForm;

{ Janela do instalador: uma tela por etapa, conforme os layouts aprovados. As telas so preenchem
  Cfg (o que a pessoa escolheu); quem muda o computador e o TMotor, depois do clique em Instalar. }

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, ExtCtrls,
  uInstVisual, uInstPacote, uInstSistema, uInstBanco, uInstMotor;

type
  TTela = (tlVerifica, tlInicio, tlJaTem, tlUso, tlPastas, tlAcesso, tlExtras, tlConferir,
    tlAberto, tlInstalando, tlPronto, tlFalhou);

  { Trabalho demorado fora da janela; quem espera olha Pronta }
  TTarefa = class(TThread)
  private
    FFaz: TThreadMethod;
  protected
    procedure Execute; override;
  public
    Pronta: Boolean;
    Erro: string;
    constructor Create(AFaz: TThreadMethod);
  end;

  TFormInstalador = class(TForm)
  private
    FPacote: TPacote;
    FBanco: TBanco;
    FMotor: TMotor;
    FTela: TTela;
    FLateral: TLateral;
    FPag, FRod: TPagina;
    FBtnCancela, FBtnVolta, FBtnSegue: TInstBotao;
    FTimer: TTimer;
    FTarefa: TTarefa;
    FAposTarefa: TThreadMethod;
    FErroTarefa: string;
    FPrograma, FCelular: Boolean;      { o que esta aberto }
    FUltimaOlhada: DWORD;
    FRemoto: TBancoRemoto;
    FTestou, FTestando: Boolean;
    FSenha2: string;
    FVerSenha: Boolean;
    FAbrir, FVerificou, FSugeriu: Boolean;
    { Controles da tela atual }
    FCampo1, FCampo2: TInstCampo;
    FBtnTesta: TInstBotao;
    FMsg1, FMsg2, FAgora, FPercentual, FBarra: TItem;
    FIniBloco, FFimBloco, FIniTeste: Integer;
    FIcones, FTextos: array of TItem;
    procedure WMPassa(var M: TMessage); message WM_USER + 1;
    procedure Mensagem(var M: TMsg; var AFeita: Boolean);
    procedure Tecla(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure AoFechar(Sender: TObject; var CanClose: Boolean);
    procedure Tique(Sender: TObject);
    procedure Tarefa(AFaz, ADepois: TThreadMethod);
    procedure Botoes(const AVolta, ASegue: string; ACancela: Boolean = True);
    procedure Etapas;
    function TamanhoMB: Integer;
    { Telas }
    procedure TelaVerifica;
    procedure TelaInicio;
    procedure TelaJaTem;
    procedure TelaUso;
    procedure TelaPastas;
    procedure TelaAcesso;
    procedure TelaExtras;
    procedure TelaConferir;
    procedure TelaAberto;
    procedure TelaInstalando;
    procedure TelaPronto;
    procedure MontaPronto(AAperto: Integer);
    function FaltouInstalar: string;
    procedure TelaFalhou;
    { Respostas das telas }
    procedure Verifica;
    procedure Verificou;
    procedure MudaModo(Sender: TObject);
    procedure MudaUso(Sender: TObject);
    procedure MudaServidor(Sender: TObject);
    procedure ClicaTesta(Sender: TObject);
    procedure TestaRemoto;
    procedure Testou;
    procedure MostraRemoto;
    function RemotoServe: Boolean;
    procedure MudaPasta(Sender: TObject);
    procedure ClicaPasta(Sender: TObject);
    procedure MudaMonitor(Sender: TObject);
    procedure ClicaNumeros(Sender: TObject);
    procedure MudaSenha(Sender: TObject);
    procedure ClicaVerSenha(Sender: TObject);
    procedure MudaCelular(Sender: TObject);
    procedure MudaOutros(Sender: TObject);
    procedure MudaExtra(Sender: TObject);
    procedure MudaChave(Sender: TObject);
    procedure ClicaChave(Sender: TObject);
    procedure ClicaAlterar(Sender: TObject);
    procedure MudaAtalho(Sender: TObject);
    procedure MudaAbrir(Sender: TObject);
    procedure SoAdicional(Sender: TObject);
    procedure OlhaAbertos;
    procedure OlhouAbertos;
    procedure MostraAndamento;
    function PastasServem: Boolean;
    function SenhaServe: Boolean;
    procedure Comeca;
    procedure ClicaCancela(Sender: TObject);
    procedure ClicaVolta(Sender: TObject);
    procedure ClicaSegue(Sender: TObject);
    procedure Conclui;
  protected
    procedure CreateParams(var P: TCreateParams); override;
  public
    Sit: TSituacao;
    Cfg: TEscolhas;
    constructor Cria(ADono: TComponent; const APacote: string);
    destructor Destroy; override;
    procedure Abre(ATela: TTela);
    property Tela: TTela read FTela;
    property Motor: TMotor read FMotor write FMotor;
    property Pacote: TPacote read FPacote;
    property Banco: TBanco read FBanco;
    property Remoto: TBancoRemoto read FRemoto write FRemoto;
    property JaTestou: Boolean read FTestou write FTestou;
    property ProgramaAberto: Boolean read FPrograma write FPrograma;
    property CelularAberto: Boolean read FCelular write FCelular;
  end;

implementation

uses
  ActiveX, ShlObj, StdCtrls, Math;

const
  VERDE = $047857;
  VERMELHO = $B91C1C;
  CINZA = $64748B;
  SENHA_MINIMA = 4;   { a mesma do cadastro de operadores }
  URL_CHAVE = 'https://aistudio.google.com/apikey';

{ ------------------------------------------------------------------ TTarefa }

constructor TTarefa.Create(AFaz: TThreadMethod);
begin
  FFaz := AFaz;
  inherited Create(False);
end;

procedure TTarefa.Execute;
begin
  CoInitialize(nil);
  try
    FFaz;
  except
    { O resultado fica como estava antes da tarefa, e a tela trata como falha }
    on E: Exception do Erro := E.Message;
  end;
  CoUninitialize;
  Pronta := True;
end;

{ ------------------------------------------------------------------ Janela }

constructor TFormInstalador.Cria(ADono: TComponent; const APacote: string);
begin
  inherited CreateNew(ADono);
  BorderStyle := bsSingle;
  BorderIcons := [biSystemMenu, biMinimize];
  Caption := 'Instala'#231#227'o do Letras Utility';
  Application.Title := Caption;
  Icon.Handle := LoadIcon(HInstance, 'MAINICON');
  Color := clWhite;
  KeyPreview := True;
  OnKeyDown := Tecla;
  OnCloseQuery := AoFechar;
  AjustaEscala(Self);
  Position := poScreenCenter;

  FPacote := TPacote.Create(APacote);
  Cfg.PastaSistema := PastaPadrao;
  Cfg.PastaHinos := PastaPadrao + '\HINOS';
  Cfg.Celular := True;
  Cfg.Atalho := True;
  Cfg.Monitor := -1;
  FAbrir := True;

  FLateral := TLateral.Create(Self);
  FLateral.Versao := FPacote.Versao;
  FLateral.SetBounds(0, 0, Px(LATERAL), ClientHeight);
  FLateral.Parent := Self;
  FPag := TPagina.Create(Self);
  FPag.SetBounds(Px(LATERAL), 0, ClientWidth - Px(LATERAL), Px(ALTURA - RODAPE));
  FPag.Parent := Self;
  FRod := TPagina.Create(Self);
  FRod.Cor := H($F8FAFC);
  FRod.Risco(0, 0, LARGURA - LATERAL);
  FRod.SetBounds(Px(LATERAL), Px(ALTURA - RODAPE), ClientWidth - Px(LATERAL), ClientHeight - Px(ALTURA - RODAPE));
  FRod.Parent := Self;
  FBtnCancela := TInstBotao.Cria(FRod, MARGEM, 14, 108, 'Cancelar', False, ClicaCancela);
  FBtnVolta := TInstBotao.Cria(FRod, 300, 14, 108, 'Voltar', False, ClicaVolta);
  FBtnSegue := TInstBotao.Cria(FRod, 466, 14, 108, 'Continuar', True, ClicaSegue);
  FBtnCancela.Fundo := FRod.Cor;
  FBtnVolta.Fundo := FRod.Cor;
  FBtnSegue.Fundo := FRod.Cor;

  FTimer := TTimer.Create(Self);
  FTimer.Interval := 60;
  FTimer.OnTimer := Tique;
  Application.OnMessage := Mensagem;
end;

destructor TFormInstalador.Destroy;
begin
  Application.OnMessage := nil;
  FTimer.Free;
  FTarefa.Free;
  FMotor.Free;
  FBanco.Free;
  FPacote.Free;
  inherited;
end;

procedure TFormInstalador.CreateParams(var P: TCreateParams);
begin
  inherited;
  P.ExStyle := P.ExStyle or WS_EX_APPWINDOW;
end;

procedure TFormInstalador.WMPassa(var M: TMessage);
begin
  Abre(TTela(M.WParam));
end;

{ O contorno de foco aparece quando a pessoa usa o teclado e some no primeiro clique }
procedure TFormInstalador.Mensagem(var M: TMsg; var AFeita: Boolean);
var
  Antes: Boolean;
begin
  Antes := UsaTeclado;
  case M.message of
    WM_KEYDOWN: if (M.wParam = VK_TAB) or (M.wParam in [VK_LEFT..VK_DOWN]) then UsaTeclado := True;
    WM_LBUTTONDOWN, WM_NCLBUTTONDOWN: UsaTeclado := False;
  end;
  if (UsaTeclado <> Antes) and (Screen.ActiveControl <> nil) then Screen.ActiveControl.Invalidate;
end;

procedure TFormInstalador.Tecla(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    if FBtnCancela.Visible and FBtnCancela.Enabled then ClicaCancela(nil);
  end
  else if (Key = VK_RETURN) and not (ActiveControl is TInstBotao) and not (ActiveControl is TInstElo) then
  begin
    Key := 0;
    { No endereco do computador principal, Enter testa a conexao enquanto ela nao serviu }
    if (FTela = tlUso) and FBtnTesta.Visible and FBtnTesta.Enabled and not RemotoServe then ClicaTesta(nil)
    else if FBtnSegue.Visible and FBtnSegue.Enabled then ClicaSegue(nil);
  end;
end;

procedure TFormInstalador.AoFechar(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := True;
  case FTela of
    tlInstalando:
      if FMotor.Resultado = rsAndando then
      begin
        CanClose := False;
        ClicaCancela(nil);
      end;
    tlUso, tlPastas, tlAcesso, tlExtras, tlConferir, tlAberto:
      CanClose := Pergunta(Self, 'Sair da instala'#231#227'o?', 'Nada foi alterado neste computador.', 'Sair', 'Continuar aqui');
  end;
end;

procedure TFormInstalador.Tarefa(AFaz, ADepois: TThreadMethod);
begin
  FAposTarefa := ADepois;
  FTarefa := TTarefa.Create(AFaz);
end;

procedure TFormInstalador.Tique(Sender: TObject);
var
  M: TThreadMethod;
begin
  FPag.Gira;
  if (FTarefa <> nil) and FTarefa.Pronta then
  begin
    FErroTarefa := FTarefa.Erro;
    FreeAndNil(FTarefa);
    M := FAposTarefa;
    M;
  end;
  if (FTela = tlAberto) and (FTarefa = nil) and (GetTickCount - FUltimaOlhada > 1200) then
    Tarefa(OlhaAbertos, OlhouAbertos);
  if FTela = tlInstalando then MostraAndamento;
end;

function TFormInstalador.TamanhoMB: Integer;
begin
  Result := (FPacote.TamanhoDe('S') + FPacote.TamanhoDe('F')) div (1024 * 1024);
  Result := (Result + 9) div 10 * 10;
end;

procedure TFormInstalador.Botoes(const AVolta, ASegue: string; ACancela: Boolean);
var
  X, L: Integer;
begin
  FBtnCancela.Visible := ACancela;
  FBtnCancela.Enabled := True;
  FBtnCancela.Caption := 'Cancelar';
  FBtnSegue.Caption := ASegue;
  FBtnSegue.Enabled := True;
  L := FBtnSegue.LarguraIdeal;
  X := LARGURA - LATERAL - MARGEM - L;
  FBtnSegue.Poe(X, 14, L, 40);
  FBtnVolta.Visible := AVolta <> '';
  FBtnVolta.Caption := AVolta;
  FBtnVolta.Poe(X - 10 - FBtnVolta.LarguraIdeal, 14, FBtnVolta.LarguraIdeal, 40);
end;

procedure TFormInstalador.Etapas;
const
  NOVO: array[TTela] of Integer = (0, 0, 0, 1, 2, 3, 4, 5, 6, 6, 7, 6);
  ADIC: array[TTela] of Integer = (0, 0, 0, 1, 2, 2, 3, 4, 5, 5, 6, 5);
begin
  if (FTela = tlJaTem) or (Cfg.Modo = moAtualiza) then
    case FTela of
      tlPronto: FLateral.Mostra(['Vers'#227'o encontrada', 'Atualiza'#231#227'o', 'Pronto'], 3);
      tlAberto, tlInstalando, tlFalhou: FLateral.Mostra(['Vers'#227'o encontrada', 'Atualiza'#231#227'o', 'Pronto'], 1);
    else FLateral.Mostra(['Vers'#227'o encontrada', 'Atualiza'#231#227'o', 'Pronto'], 0);
    end
  else if Cfg.Modo = moAjusta then
    case FTela of
      tlAcesso: FLateral.Mostra(['Vers'#227'o encontrada', 'Acesso pela rede', 'Recursos extras', 'Mudan'#231'as'], 1);
      tlExtras: FLateral.Mostra(['Vers'#227'o encontrada', 'Acesso pela rede', 'Recursos extras', 'Mudan'#231'as'], 2);
      tlPronto: FLateral.Mostra(['Vers'#227'o encontrada', 'Acesso pela rede', 'Recursos extras', 'Mudan'#231'as'], 4);
    else FLateral.Mostra(['Vers'#227'o encontrada', 'Acesso pela rede', 'Recursos extras', 'Mudan'#231'as'], 3);
    end
  else if Cfg.Modo = moAdicional then
    FLateral.Mostra(['In'#237'cio', 'Tipo de uso', 'Pastas e tel'#227'o', 'Recursos extras', 'Conferir', 'Instala'#231#227'o'], ADIC[FTela])
  else
    FLateral.Mostra(['In'#237'cio', 'Tipo de uso', 'Pastas e tel'#227'o', 'Senha e rede', 'Recursos extras', 'Conferir', 'Instala'#231#227'o'], NOVO[FTela]);
end;

procedure TFormInstalador.Abre(ATela: TTela);
begin
  FTela := ATela;
  FCampo1 := nil;
  FCampo2 := nil;
  FMsg1 := nil;
  FMsg2 := nil;
  FPag.Limpa;
  Etapas;
  case ATela of
    tlVerifica: TelaVerifica;
    tlInicio: TelaInicio;
    tlJaTem: TelaJaTem;
    tlUso: TelaUso;
    tlPastas: TelaPastas;
    tlAcesso: TelaAcesso;
    tlExtras: TelaExtras;
    tlConferir: TelaConferir;
    tlAberto: TelaAberto;
    tlInstalando: TelaInstalando;
    tlPronto: TelaPronto;
    tlFalhou: TelaFalhou;
  end;
  if not Visible then Exit;
  if (FTela = tlAcesso) and (FCampo1 <> nil) then FCampo1.Foca
  else if FBtnSegue.CanFocus then FBtnSegue.SetFocus
  else if FBtnCancela.CanFocus then FBtnCancela.SetFocus;
end;

{ ------------------------------------------------------------------ Inicio }

procedure TFormInstalador.TelaVerifica;
begin
  FPag.Topo('Vamos instalar o Letras Utility', 'Verificando este computador, s'#243' um instante.');
  FPag.Bloco;
  FPag.Linha('', 0, 'Windows', '', CINZA, False);
  FPag.Linha('', 0, 'Espa'#231'o em disco', '', CINZA, False);
  FPag.Linha('', 0, 'Microsoft Edge WebView2', '', CINZA, False);
  FPag.Linha('', 0, 'Porta do banco de dados (' + IntToStr(PortaFirebird) + ')', '', CINZA, False);
  FPag.Linha('', 0, 'Instala'#231#227'o anterior', '', CINZA, True);
  Botoes('', 'Continuar');
  FBtnSegue.Enabled := False;
  if FTarefa = nil then Tarefa(Verifica, Verificou);
end;

{ Fora da janela: so olha, nao muda nada }
procedure TFormInstalador.Verifica;
var
  R: TRecurso;
begin
  Sit.Banco := ebOutro;
  Sit.Windows := NomeWindows(Sit.WindowsServe);
  Sit.PastaAtual := AchaInstalacao;
  Sit.VersaoAtual := '';
  Sit.Incompleta := ParouNoMeio(Sit.PastaAtual);
  if Sit.PastaAtual <> '' then Sit.VersaoAtual := VersaoArquivo(Sit.PastaAtual + '\LetrasUtility.exe');
  Sit.LivreMB := LivreEmMB(PastaPadrao);
  Sit.Tem := [];
  for R := Low(TRecurso) to High(TRecurso) do
    if TemRecurso(R, Sit.PastaAtual) then Include(Sit.Tem, R);
  if FBanco = nil then FBanco := TBanco.Create(FPacote);
  { Uma tentativa anterior de atualizar pode ter deixado a senha do banco de la }
  FBanco.Credencial(USUARIO_PADRAO, SENHA_PADRAO);
  Sit.Banco := FBanco.Estado;
end;

procedure TFormInstalador.Verificou;
begin
  { Sem os programas do Firebird que vem no pacote nada mais funciona: o arquivo chegou estragado }
  if FBanco = nil then
  begin
    Pergunta(Self, 'O instalador n'#227'o pode continuar', FErroTarefa, 'Fechar', '');
    Close;
    Exit;
  end;
  if not FVerificou then
  begin
    { Sugestoes da primeira vez; ao verificar de novo, vale o que a pessoa ja escolheu }
    FVerificou := True;
    Cfg.Extras := [rePython, reNode];
    if Sit.PastaAtual <> '' then Cfg.Modo := moAtualiza;
  end;
  { Instalacao nova que parou no meio: comeca de novo, e a pasta que ficou pela metade e guardada }
  if Sit.Incompleta then
  begin
    Cfg.DoZero := True;
    if Cfg.Modo in [moAtualiza, moAjusta] then Cfg.Modo := moPrincipal;
  end;
  Cfg.Extras := Cfg.Extras - Sit.Tem;
  if (Sit.PastaAtual <> '') and not Cfg.DoZero then Abre(tlJaTem) else Abre(tlInicio);
end;

procedure TFormInstalador.TelaInicio;
var
  Ruins: Integer;
  Nota: string;

  procedure Linha(AServe: Boolean; const A, B, ANota: string; AUltima: Boolean = False);
  begin
    if AServe then FPag.Linha(T_CHECK, VERDE, A, B, CINZA, AUltima)
    else
    begin
      FPag.Linha(T_ALERTA, VERMELHO, A, B, VERMELHO, AUltima);
      Inc(Ruins);
      if Nota <> '' then Nota := Nota + #13#10;
      Nota := Nota + ANota;
    end;
  end;

const
  BANCO: array[TEstadoBanco] of string = ('Livre', 'Firebird 2.5 j'#225' instalado', 'Firebird com outra senha', 'Em uso por outro programa');
var
  Falta, SoBanco: Boolean;
  S, Volta: string;
begin
  Ruins := 0;
  Nota := '';
  if Cfg.DoZero and not Sit.Incompleta then Volta := 'Voltar' else Volta := '';
  Falta := Sit.LivreMB < TamanhoMB + 500;
  SoBanco := Sit.WindowsServe and not Falta and (Sit.Banco in [ebOutraSenha, ebOutro]);
  if Sit.WindowsServe and not Falta and not SoBanco then
    FPag.Topo('Vamos instalar o Letras Utility', 'Este computador foi verificado e est'#225' tudo certo para come'#231'ar.')
  else if Ord(not Sit.WindowsServe) + Ord(Falta) + Ord(Sit.Banco in [ebOutraSenha, ebOutro]) = 1 then
    FPag.Topo('Este computador precisa de um ajuste', 'Resolva o item abaixo e clique em Verificar de novo.')
  else FPag.Topo('Este computador precisa de ajustes', 'Resolva os itens abaixo e clique em Verificar de novo.');
  FPag.Bloco;
  Linha(Sit.WindowsServe, 'Windows', Sit.Windows, 'O Letras Utility precisa do Windows 10 ou 11 de 64 bits.');
  if Sit.LivreMB >= 1024 then S := IntToStr(Sit.LivreMB div 1024) + ' GB' else S := IntToStr(Sit.LivreMB) + ' MB';
  Linha(not Falta, 'Espa'#231'o em disco', Format('%s livres; o sistema usa %d MB', [S, TamanhoMB]),
    'Libere espa'#231'o no disco ' + ExtractFileDrive(PastaPadrao) + ' e verifique de novo.');
  if reWebView in Sit.Tem then S := 'J'#225' instalado' else S := 'Ser'#225' instalado';
  Linha(True, 'Microsoft Edge WebView2', S, '');
  if Sit.Banco = ebOutraSenha then
    S := 'O Firebird deste computador tem uma senha diferente da que o Letras Utility usa. Se outro sistema depende dele, n'#227'o mude nada e fale com quem cuida desse sistema.'
  else
    S := 'Em geral '#233' outra vers'#227'o do Firebird. Se nenhum sistema deste computador depende dela, remova em Aplicativos instalados, no Windows. Se algum depende, n'#227'o remova e fale com quem cuida do sistema.';
  Linha(Sit.Banco in [ebLivre, ebFirebird25], 'Porta do banco de dados (' + IntToStr(PortaFirebird) + ')', BANCO[Sit.Banco], S);
  if Sit.PastaAtual = '' then S := 'Nenhuma encontrada'
  else if Sit.Incompleta then S := 'Parou no meio, ser'#225' refeita'
  else S := 'Ser'#225' guardada com outro nome';
  Linha(True, 'Instala'#231#227'o anterior', S, '', True);
  FPag.Bloco;
  if Ruins = 0 then
  begin
    FPag.Nota('Nada muda neste computador at'#233' voc'#234' clicar em Instalar, na etapa Conferir.');
    Botoes(Volta, 'Continuar');
  end
  else
  begin
    FPag.Nota(Nota, True);
    { Quem so vai usar o banco de outro computador nao precisa desta porta }
    if SoBanco then
    begin
      Inc(FPag.Y, 12);
      TInstElo.Cria(FPag, MARGEM, FPag.Y, 'Instalar s'#243' como computador adicional, usando o banco de outro computador', SoAdicional);
    end;
    Botoes(Volta, 'Verificar de novo');
  end;
end;

procedure TFormInstalador.SoAdicional(Sender: TObject);
begin
  Cfg.Modo := moAdicional;
  PostMessage(Handle, WM_USER + 1, Ord(tlUso), 0);
end;

{ ------------------------------------------------------------------ Computador que ja tem o sistema }

procedure TFormInstalador.TelaJaTem;
var
  Compara, L, X: Integer;
  S: string;

  procedure Quadro(AX: Integer; const A, B: string; ACor, AFundo, ABorda: Cardinal);
  begin
    FPag.Caixa(AX, FPag.Y, L, 71, 8, H(AFundo), H(ABorda));
    FPag.Texto(AX + 17, FPag.Y + 13, L - 34, A, Est(12, 17, 400, $475569));
    FPag.Texto(AX + 17, FPag.Y + 32, L - 34, B, Est(20, 26, 700, ACor));
  end;

begin
  { Em uma linha so: com um caminho comprido, a ultima opcao nao caberia na tela }
  FPag.Topo('Este computador j'#225' tem o Letras Utility', 'Encontrado em ' + CabeEm(Sit.PastaAtual, Est(14, 21, 400, CINZA), FPag.LC - LarguraDe('Encontrado em .', Est(14, 21, 400, CINZA)) - 2) + '.');
  FPag.Bloco;
  L := (FPag.LC - 50) div 2;
  X := MARGEM + L;
  S := Sit.VersaoAtual;
  if S = '' then S := 'Anterior';
  Quadro(MARGEM, 'Vers'#227'o instalada', S, $334155, $F8FAFC, $E2E8F0);
  FPag.Traco(X + 14, FPag.Y + 25, 22, T_SETA, H(CINZA));
  Quadro(X + 50, 'Vers'#227'o deste instalador', FPacote.Versao, $1E3A8A, $EFF6FF, $BFDBFE);
  Inc(FPag.Y, 71);
  FPag.Bloco;
  Compara := ComparaVersao(FPacote.Versao, Sit.VersaoAtual);
  { Voltar a versao deixaria o programa mais velho que o banco dele }
  if Compara < 0 then
  begin
    if Cfg.Modo = moAtualiza then Cfg.Modo := moAjusta;
    FPag.Nota('A vers'#227'o instalada '#233' mais nova que a deste instalador. Para atualizar, use o instalador mais recente.');
  end
  else if Compara = 0 then
    TInstOpcao.Cria(FPag, 'Repor o programa', 'Copia de novo os arquivos do programa. Banco, hinos, configura'#231#245'es e senhas ficam como est'#227'o, e uma c'#243'pia do banco '#233' guardada antes.',
      '', Cfg.Modo = moAtualiza, MudaModo).Tag := Ord(moAtualiza)
  else
    TInstOpcao.Cria(FPag, 'Atualizar', 'Troca s'#243' o programa. Banco, hinos, configura'#231#245'es e senhas ficam como est'#227'o, e uma c'#243'pia do banco '#233' guardada antes.',
      'Recomendado', Cfg.Modo = moAtualiza, MudaModo).Tag := Ord(moAtualiza);
  Inc(FPag.Y, 12);
  TInstOpcao.Cria(FPag, 'Mudar rede e extras', 'Libera ou fecha o acesso pela rede e instala os recursos extras que ficaram de fora.',
    '', Cfg.Modo = moAjusta, MudaModo).Tag := Ord(moAjusta);
  Inc(FPag.Y, 12);
  TInstOpcao.Cria(FPag, 'Instalar do zero', 'Guarda a pasta atual com outro nome e come'#231'a com o banco limpo.',
    '', Cfg.Modo in [moPrincipal, moAdicional], MudaModo).Tag := Ord(moPrincipal);
  if Cfg.Modo <> moAtualiza then Botoes('', 'Continuar')
  else if Compara = 0 then Botoes('', 'Repor')
  else Botoes('', 'Atualizar');
end;

procedure TFormInstalador.MudaModo(Sender: TObject);
begin
  Cfg.Modo := TModo(TInstOpcao(Sender).Tag);
  if Cfg.Modo <> moAtualiza then Botoes('', 'Continuar')
  else if ComparaVersao(FPacote.Versao, Sit.VersaoAtual) = 0 then Botoes('', 'Repor')
  else Botoes('', 'Atualizar');
end;

{ ------------------------------------------------------------------ Tipo de uso }

procedure TFormInstalador.TelaUso;
var
  O: TInstOpcao;
  Adic: Boolean;
begin
  Adic := Cfg.Modo = moAdicional;
  FPag.Topo('Como este computador vai ser usado?', 'Se for o '#250'nico computador com o sistema, deixe a primeira op'#231#227'o.');
  FPag.Bloco;
  O := TInstOpcao.Cria(FPag, 'Computador principal', 'Guarda o banco de dados: hinos, mat'#233'rias, agenda e B'#237'blia.', '', not Adic, MudaUso);
  O.Tag := Ord(moPrincipal);
  O.Enabled := Sit.Banco in [ebLivre, ebFirebird25];
  Inc(FPag.Y, 12);
  O := TInstOpcao.Cria(FPag, 'Computador adicional', 'Usa o banco do computador principal pela rede. Os dois mostram os mesmos hinos, mat'#233'rias e agenda.', '', Adic, MudaUso);
  O.Tag := Ord(moAdicional);
  FPag.Bloco;
  FIniBloco := FPag.Qtd;
  FPag.Paragrafo('Nome ou endere'#231'o do computador principal', Est(13, 18, 600, $334155));
  Inc(FPag.Y, 7);
  FBtnTesta := TInstBotao.Cria(FPag, 0, 0, 108, 'Testar conex'#227'o', False, ClicaTesta);
  FBtnTesta.Poe(MARGEM + FPag.LC - FBtnTesta.LarguraIdeal, FPag.Y, FBtnTesta.LarguraIdeal, 40);
  FCampo1 := TInstCampo.Cria(FPag, MARGEM, FPag.Y, FPag.LC - 10 - FBtnTesta.LarguraIdeal, 'Nome ou endere'#231'o do computador principal', Cfg.Servidor, 'Exemplo: 192.168.0.10', MudaServidor);
  { Tab passa pelo campo antes do botao }
  FCampo1.TabOrder := FBtnTesta.TabOrder;
  Inc(FPag.Y, 47);
  FFimBloco := FPag.Qtd - 1;
  FIniTeste := FPag.Qtd;
  Botoes('Voltar', 'Continuar');
  MostraRemoto;
end;

function TFormInstalador.RemotoServe: Boolean;
begin
  Result := FTestou and FRemoto.Achou and (FRemoto.Release = FPacote.Release);
end;

{ Situacao do teste, abaixo do endereco }
procedure TFormInstalador.MostraRemoto;
const
  LIGA_REDE = 'abra este instalador nele, escolha Mudar rede e extras e ligue Outros computadores com o Letras Utility.';
var
  Adic: Boolean;
  Y: Integer;
begin
  Adic := Cfg.Modo = moAdicional;
  FPag.Faixa(FIniBloco, FFimBloco, Adic);
  FPag.Corta(FIniTeste);
  FCampo1.Visible := Adic;
  FBtnTesta.Visible := Adic;
  FBtnTesta.Enabled := not FTestando and (Trim(Cfg.Servidor) <> '');
  FBtnSegue.Enabled := not Adic or RemotoServe;
  if not Adic then Exit;
  Y := FPag.Y;
  if FTestando then
  begin
    FPag.Giro(MARGEM, Y + 4, 17);
    FPag.Texto(MARGEM + 25, Y + 3, FPag.LC - 25, 'Procurando o banco nesse computador.', Est(13, 19, 400, $475569));
  end
  else if RemotoServe then
  begin
    FPag.Traco(MARGEM, Y + 4, 17, T_CHECK, H(VERDE), 2.6);
    FPag.Texto(MARGEM + 25, Y + 3, FPag.LC - 25, 'Conectado. O banco est'#225' na vers'#227'o ' + FRemoto.Versao + '.', Est(13, 19, 400, VERDE));
  end
  else if FTestou then
  begin
    Inc(FPag.Y, 7);
    if FRemoto.Achou and (FRemoto.Release > FPacote.Release) then
      FPag.Nota('Conectado, mas o computador principal j'#225' est'#225' na vers'#227'o ' + FRemoto.Versao + '. Use o instalador dessa vers'#227'o neste computador tamb'#233'm.', True)
    else if FRemoto.Achou then
      FPag.Nota('Conectado, mas o banco ainda est'#225' na vers'#227'o ' + FRemoto.Versao + '. No computador principal, atualize com este mesmo instalador e abra o Letras Utility uma vez. Depois teste de novo.', True)
    else if FRemoto.Respondeu then
      FPag.Nota('O computador respondeu, mas n'#227'o encontrei nele o banco do Letras Utility. Veja se ele '#233' mesmo o principal. Se for, ' + LIGA_REDE, True)
    else
      FPag.Nota('O computador n'#227'o respondeu. Veja se o endere'#231'o est'#225' certo e se o computador principal est'#225' ligado e na mesma rede. Se estiver, ' + LIGA_REDE, True);
  end;
  FPag.Y := Y;
end;

procedure TFormInstalador.MudaUso(Sender: TObject);
begin
  Cfg.Modo := TModo(TInstOpcao(Sender).Tag);
  Etapas;
  MostraRemoto;
end;

procedure TFormInstalador.MudaServidor(Sender: TObject);
begin
  Cfg.Servidor := Trim(FCampo1.Texto);
  FTestou := False;
  MostraRemoto;
end;

procedure TFormInstalador.ClicaTesta(Sender: TObject);
begin
  if FTarefa <> nil then Exit;
  FTestando := True;
  FTestou := False;
  FCampo1.Edit.ReadOnly := True;
  MostraRemoto;
  Tarefa(TestaRemoto, Testou);
end;

procedure TFormInstalador.TestaRemoto;
begin
  FRemoto.Achou := False;
  FRemoto.Respondeu := False;
  FRemoto := FBanco.Procura(Cfg.Servidor);
end;

procedure TFormInstalador.Testou;
begin
  FTestando := False;
  FTestou := True;
  Cfg.BancoRemoto := FRemoto.Caminho;
  if FTela <> tlUso then Exit;
  FCampo1.Edit.ReadOnly := False;
  MostraRemoto;
  if RemotoServe then FBtnSegue.SetFocus;
end;

{ ------------------------------------------------------------------ Pastas e telao }

procedure TFormInstalador.TelaPastas;
var
  I, N, X, L, Col, Primario: Integer;
  S: string;
  R: TRect;
  B: TInstBotao;

  function Pasta(const ARotulo, AValor: string): TInstCampo;
  begin
    FPag.Paragrafo(ARotulo, Est(13, 18, 600, $334155));
    Inc(FPag.Y, 6);
    Result := TInstCampo.Cria(FPag, MARGEM, FPag.Y, FPag.LC - 118, ARotulo, AValor, '', MudaPasta);
    B := TInstBotao.Cria(FPag, MARGEM + FPag.LC - 108, FPag.Y, 108, 'Alterar', False, ClicaPasta);
    Inc(FPag.Y, 40);
  end;

begin
  FPag.Vao := 18;
  FPag.Topo('Pastas e tel'#227'o', 'A pasta dos hinos e o tel'#227'o podem ser mudados depois, em Configura'#231#245'es.');
  FPag.Bloco;
  FCampo1 := Pasta('Pasta do sistema', Cfg.PastaSistema);
  B.Tag := 1;
  FMsg1 := FPag.Texto(MARGEM, FPag.Y + 6, FPag.LC, ' ', Est(12, 17, 400, VERMELHO));
  Inc(FPag.Y, 12);
  FPag.Bloco;
  FCampo2 := Pasta('Pasta dos hinos em PowerPoint', Cfg.PastaHinos);
  B.Tag := 2;
  Inc(FPag.Y, 6);
  FMsg2 := FPag.Paragrafo('J'#225' tem os hinos em outra pasta? Aponte para ela. Os arquivos continuam onde est'#227'o.', Est(12, 17, 400, CINZA));
  FPag.Bloco;
  FPag.Paragrafo('Em qual monitor aparece o tel'#227'o?', Est(13, 18, 600, $334155));
  Inc(FPag.Y, 8);
  N := Screen.MonitorCount;
  Primario := 0;
  for I := 0 to N - 1 do
    if Screen.Monitors[I].Primary then Primario := I;
  if (Cfg.Monitor < 0) or (Cfg.Monitor >= N) then
  begin
    Cfg.Monitor := Primario;
    for I := N - 1 downto 0 do
      if I <> Primario then Cfg.Monitor := I;
  end;
  { Com cinco monitores ou mais, tres por linha }
  Col := 2;
  if N > 4 then Col := 3;
  L := (FPag.LC - 12 * (Col - 1)) div Col;
  for I := 0 to N - 1 do
  begin
    X := MARGEM + (I mod Col) * (L + 12);
    if (I > 0) and (I mod Col = 0) then Inc(FPag.Y, 70);
    R := Screen.Monitors[I].BoundsRect;
    S := Format('%d '#215' %d', [R.Right - R.Left, R.Bottom - R.Top]);
    if Col = 2 then
      if I = Primario then S := S + ' (Principal)'
      else if N = 2 then S := S + ' (Tel'#227'o)';
    TInstMonitor.CriaMonitor(FPag, X, FPag.Y, L, I + 1, S, I = Cfg.Monitor, MudaMonitor);
  end;
  Inc(FPag.Y, 72);
  if N > 1 then TInstElo.Cria(FPag, MARGEM, FPag.Y, 'Mostrar o n'#250'mero em cada monitor', ClicaNumeros)
  else FPag.Paragrafo('S'#243' h'#225' um monitor ligado agora. Quando ligar o tel'#227'o, escolha o monitor dele em Configura'#231#245'es.', Est(12, 17, 400, CINZA));
  Botoes('Voltar', 'Continuar');
end;

procedure TFormInstalador.MudaPasta(Sender: TObject);
var
  Acompanha: Boolean;
begin
  if Sender = FCampo1 then
  begin
    { A pasta dos hinos segue a do sistema enquanto a pessoa nao escolher outra }
    Acompanha := SameText(Cfg.PastaHinos, Cfg.PastaSistema + '\HINOS');
    Cfg.PastaSistema := ExcludeTrailingPathDelimiter(Trim(FCampo1.Texto));
    FMsg1.Muda(' ');
    if Acompanha then FCampo2.Texto := Cfg.PastaSistema + '\HINOS';
  end
  else if Sender = FCampo2 then
  begin
    Cfg.PastaHinos := ExcludeTrailingPathDelimiter(Trim(FCampo2.Texto));
    FMsg2.Est := Est(12, 17, 400, CINZA);
    FMsg2.Muda('J'#225' tem os hinos em outra pasta? Aponte para ela. Os arquivos continuam onde est'#227'o.');
  end;
end;

function AoAbrirPastas(AJanela: HWND; AMsg: UINT; AParam, ADado: LPARAM): Integer; stdcall;
begin
  if AMsg = BFFM_INITIALIZED then SendMessage(AJanela, BFFM_SETSELECTION, 1, ADado);
  Result := 0;
end;

function EscolhePasta(AForm: TForm; const ATitulo, AInicial: string; out APasta: string): Boolean;
var
  B: TBrowseInfo;
  L: PItemIDList;
  P: array[0..MAX_PATH] of Char;
  M: IMalloc;
begin
  FillChar(B, SizeOf(B), 0);
  B.hwndOwner := AForm.Handle;
  B.lpszTitle := PChar(ATitulo);
  B.pszDisplayName := P;
  B.ulFlags := BIF_RETURNONLYFSDIRS or $0040 or $0010;   { com caixa de texto e botao de nova pasta }
  B.lpfn := @AoAbrirPastas;
  B.lParam := Integer(PChar(AInicial));
  L := SHBrowseForFolder(B);
  Result := (L <> nil) and SHGetPathFromIDList(L, P);
  if Result then APasta := P;
  if (L <> nil) and Succeeded(SHGetMalloc(M)) then M.Free(L);
end;

procedure TFormInstalador.ClicaPasta(Sender: TObject);
var
  S: string;
begin
  if TInstBotao(Sender).Tag = 1 then
  begin
    if not EscolhePasta(Self, 'Onde instalar o Letras Utility?', Cfg.PastaSistema, S) then Exit;
    { Escolher "D:\Programas" instala em uma pasta propria dentro dela }
    if not SameText(ExtractFileName(S), 'LetrasUtility') then S := IncludeTrailingPathDelimiter(S) + 'LetrasUtility';
    FCampo1.Texto := S;
  end
  else if EscolhePasta(Self, 'Onde ficam os hinos em PowerPoint?', Cfg.PastaHinos, S) then FCampo2.Texto := S;
end;

procedure TFormInstalador.MudaMonitor(Sender: TObject);
begin
  Cfg.Monitor := TInstMonitor(Sender).Tag - 1;
end;

procedure TFormInstalador.ClicaNumeros(Sender: TObject);
begin
  MostraNumeros(Self);
end;

function PastaValida(const APasta: string): Boolean;
var
  I: Integer;
begin
  Result := (Length(APasta) > 3) and (Length(APasta) < 160) and ((Copy(APasta, 2, 2) = ':\') or (Copy(APasta, 1, 2) = '\\'));
  for I := 3 to Length(APasta) do
    if APasta[I] in ['/', ':', '*', '?', '"', '<', '>', '|'] then Result := False;
end;

{ So os arquivos soltos: a pasta HINOS pode ter sido preparada antes }
function TemArquivos(const APasta: string): Boolean;
var
  R: TSearchRec;
begin
  Result := False;
  if FindFirst(APasta + '\*', faAnyFile and not faDirectory, R) <> 0 then Exit;
  repeat
    if not SameText(R.Name, 'desktop.ini') then Result := True;
  until Result or (FindNext(R) <> 0);
  FindClose(R);
end;

function TFormInstalador.PastasServem: Boolean;
var
  Guardada: Boolean;
begin
  Result := False;
  { Do zero, a pasta atual sai do caminho com outro nome }
  Guardada := Cfg.DoZero and SameText(Cfg.PastaSistema, Sit.PastaAtual);
  if not PastaValida(Cfg.PastaSistema) or (Cfg.PastaSistema[1] = '\') then
    FMsg1.Muda('Escreva o caminho completo de uma pasta deste computador, como C:\LetrasUtility.')
  else if not DirectoryExists(Copy(Cfg.PastaSistema, 1, 3)) then
    FMsg1.Muda('A unidade ' + Copy(Cfg.PastaSistema, 1, 2) + ' n'#227'o existe neste computador.')
  else if FileExists(Cfg.PastaSistema + '\DATA\LETRAS.FDB') and not Guardada then
    FMsg1.Muda('Esta pasta j'#225' tem um banco do Letras Utility. Escolha outra.')
  else if TemArquivos(Cfg.PastaSistema) and not Guardada then
    FMsg1.Muda('Esta pasta j'#225' tem outros arquivos. Escolha uma pasta nova.')
  else if LivreEmMB(Cfg.PastaSistema) < TamanhoMB + 500 then
    FMsg1.Muda('Falta espa'#231'o nesse disco: o sistema usa ' + IntToStr(TamanhoMB) + ' MB.')
  else if not PastaValida(Cfg.PastaHinos) or ((Cfg.PastaHinos[1] <> '\') and not DirectoryExists(Copy(Cfg.PastaHinos, 1, 3))) or
    ((Cfg.PastaHinos[1] = '\') and not DirectoryExists(Cfg.PastaHinos)) then
  begin
    FMsg2.Est := Est(12, 17, 400, VERMELHO);
    FMsg2.Muda('N'#227'o encontrei esta pasta. Se for de outro computador, use \\computador\pasta.');
  end
  else Result := True;
end;

{ ------------------------------------------------------------------ Senha e rede }

procedure TFormInstalador.TelaAcesso;
var
  L: Integer;
begin
  FPag.Vao := 18;
  if Cfg.Modo = moAjusta then FPag.Topo('Acesso pela rede', 'Vale para este computador, a partir de agora.')
  else
  begin
    FPag.Topo('Senha e acesso pela rede', '');
    Dec(FPag.Y, 6);
    FPag.Bloco;
    FPag.Paragrafo('Senha de administrador', Est(15, 20, 600, $0F172A));
    Inc(FPag.Y, 3);
    FPag.Paragrafo('Vale para os usu'#225'rios admin e estudio, que j'#225' v'#234'm no sistema.', Est(13, 19, 400, $475569));
    Inc(FPag.Y, 12);
    L := (FPag.LC - 12) div 2;
    FPag.Texto(MARGEM, FPag.Y, L, 'Nova senha', Est(13, 18, 600, $334155));
    FPag.Texto(MARGEM + L + 12, FPag.Y, L, 'Repita a senha', Est(13, 18, 600, $334155));
    Inc(FPag.Y, 24);
    FCampo1 := TInstCampo.Cria(FPag, MARGEM, FPag.Y, L, 'Nova senha', Cfg.Senha, '', MudaSenha);
    FCampo2 := TInstCampo.Cria(FPag, MARGEM + L + 12, FPag.Y, L, 'Repita a senha', FSenha2, '', MudaSenha);
    FCampo1.Oculto := not FVerSenha;
    FCampo2.Oculto := not FVerSenha;
    Inc(FPag.Y, 51);
    TInstCaixa.Cria(FPag, MARGEM, FPag.Y, 17, 'Mostrar a senha', FVerSenha, ClicaVerSenha);
    FMsg1 := FPag.Texto(MARGEM + 180, FPag.Y + 1, FPag.LC - 180, ' ', Est(13, 18, 500, VERMELHO), alnDir);
    Inc(FPag.Y, 20);
    FPag.Bloco;
    FPag.Risco(MARGEM, FPag.Y, FPag.LC);
    Inc(FPag.Y, 1);
  end;
  FPag.Bloco;
  FPag.Paragrafo('Quem pode usar este computador pela rede da igreja', Est(15, 20, 600, $0F172A));
  Inc(FPag.Y, 4);
  if (Cfg.Modo = moAjusta) and (BancoLocal(Sit.PastaAtual) = '') then
    TInstChave.CriaChave(FPag, 'Celular e navegador', 'Controle pelo app Android, tela do palco e modo congrega'#231#227'o.', Cfg.Celular, True, MudaCelular)
  else
  begin
    TInstChave.CriaChave(FPag, 'Celular e navegador', 'Controle pelo app Android, tela do palco e modo congrega'#231#227'o.', Cfg.Celular, False, MudaCelular);
    TInstChave.CriaChave(FPag, 'Outros computadores com o Letras Utility', 'Ligue s'#243' se algum computador adicional for usar o banco deste.', Cfg.Outros, True, MudaOutros);
  end;
  Inc(FPag.Y, 4);
  FPag.Paragrafo('O instalador libera no Firewall do Windows s'#243' o que estiver ligado aqui.', Est(12, 17, 400, CINZA));
  Botoes('Voltar', 'Continuar');
end;

procedure TFormInstalador.MudaSenha(Sender: TObject);
begin
  if (FCampo1 = nil) or (FCampo2 = nil) then Exit;
  Cfg.Senha := FCampo1.Texto;
  FSenha2 := FCampo2.Texto;
  if (FSenha2 <> '') and (Copy(Cfg.Senha, 1, Length(FSenha2)) <> FSenha2) then FMsg1.Muda('As senhas est'#227'o diferentes')
  else FMsg1.Muda(' ');
end;

function TFormInstalador.SenhaServe: Boolean;
begin
  Result := False;
  if Cfg.Senha = '' then FMsg1.Muda('Crie a senha para continuar')
  else if Length(Trim(Cfg.Senha)) < SENHA_MINIMA then FMsg1.Muda(Format('Use pelo menos %d caracteres', [SENHA_MINIMA]))
  else if Trim(Cfg.Senha) <> Cfg.Senha then FMsg1.Muda('A senha n'#227'o pode ter espa'#231'o nas pontas')
  else if Cfg.Senha <> FSenha2 then FMsg1.Muda('As senhas est'#227'o diferentes')
  else Result := True;
  if Result then Exit;
  if (Cfg.Senha <> '') and (Length(Trim(Cfg.Senha)) >= SENHA_MINIMA) and (Trim(Cfg.Senha) = Cfg.Senha) then FCampo2.Foca else FCampo1.Foca;
end;

procedure TFormInstalador.ClicaVerSenha(Sender: TObject);
begin
  FVerSenha := TInstCaixa(Sender).Marcado;
  FCampo1.Oculto := not FVerSenha;
  FCampo2.Oculto := not FVerSenha;
end;

procedure TFormInstalador.MudaCelular(Sender: TObject);
begin
  Cfg.Celular := TInstCaixa(Sender).Marcado;
  { O Node.js so serve para isso: acompanha a escolha, e a tela seguinte deixa mudar }
  if (Cfg.Modo <> moAjusta) and not (reNode in Sit.Tem) then
    if Cfg.Celular then Include(Cfg.Extras, reNode) else Exclude(Cfg.Extras, reNode);
end;

procedure TFormInstalador.MudaOutros(Sender: TObject);
begin
  Cfg.Outros := TInstCaixa(Sender).Marcado;
end;

{ ------------------------------------------------------------------ Recursos extras }

procedure TFormInstalador.TelaExtras;
const
  QUAIS: array[0..2] of TRecurso = (rePython, reNode, reFfmpeg);
  TITULOS: array[0..2] of string = ('Pesquisa nas Mensagens', 'Celular e navegador', 'Grava'#231#227'o, transmiss'#227'o e replay');
var
  I: Integer;
  S: string;
begin
  FPag.Vao := 18;
  FPag.Topo('Recursos extras', 'Dependem de programas gratuitos de outros fabricantes. O instalador baixa e instala os que voc'#234' marcar, por isso precisa de internet.');
  FPag.Bloco;
  for I := 0 to 2 do
  begin
    TInstExtra.CriaExtra(FPag, TITULOS[I], 'Usa o ' + DOWNLOADS[QUAIS[I]].Nome, QUAIS[I] in Sit.Tem, QUAIS[I] in Cfg.Extras, MudaExtra).Tag := Ord(QUAIS[I]);
    if I < 2 then Inc(FPag.Y, 10);
  end;
  FPag.Bloco;
  FPag.Risco(MARGEM, FPag.Y, FPag.LC);
  Inc(FPag.Y, 17);
  FPag.Paragrafo('Chave do Gemini para a pesquisa com IA (opcional)', Est(13, 18, 600, $334155));
  FCampo2 := nil;
  FCampo1 := TInstCampo.Cria(FPag, MARGEM, FPag.Y + 6, FPag.LC, 'Chave do Gemini', Cfg.ChaveGemini, 'Cole a chave aqui', MudaChave);
  FCampo1.Oculto := True;
  TInstElo.Cria(FPag, MARGEM + FPag.LC, FPag.Y - 18, 'Como conseguir a chave', ClicaChave, True);
  FCampo1.BringToFront;   { senao o link corta o contorno de foco do campo }
  Inc(FPag.Y, 52);
  if Cfg.Modo = moAjusta then S := 'Deixe em branco para n'#227'o mudar a chave que j'#225' est'#225' no programa.'
  else S := 'Sem ela, s'#243' a pesquisa por palavras funciona. D'#225' para informar depois.';
  FMsg1 := FPag.Paragrafo(S, Est(12, 17, 400, CINZA));
  if Cfg.Modo = moAjusta then Botoes('Voltar', 'Aplicar') else Botoes('Voltar', 'Continuar');
end;

procedure TFormInstalador.MudaExtra(Sender: TObject);
begin
  if TInstCaixa(Sender).Marcado then Include(Cfg.Extras, TRecurso(TInstCaixa(Sender).Tag))
  else Exclude(Cfg.Extras, TRecurso(TInstCaixa(Sender).Tag));
end;

procedure TFormInstalador.MudaChave(Sender: TObject);
begin
  Cfg.ChaveGemini := Trim(TInstCampo(Sender).Texto);
end;

procedure TFormInstalador.ClicaChave(Sender: TObject);
begin
  AbreComoUsuario(URL_CHAVE);
end;

{ ------------------------------------------------------------------ Conferir }

procedure TFormInstalador.TelaConferir;
var
  R: TRect;
  S: string;
  I: TRecurso;
  C: TInstCaixa;

  procedure Item(const A, B: string; ATela: TTela; AUltimo: Boolean = False);
  var
    Y: Integer;
  begin
    Y := FPag.Y;
    TInstElo.Cria(FPag, MARGEM + FPag.LC, Y + 10, 'Alterar', ClicaAlterar, True).Tag := Ord(ATela);
    Dec(FPag.LC, 60);
    FPag.Par(136, A, B, True);
    Inc(FPag.LC, 60);
    if AUltimo then Exit;
    FPag.Risco(MARGEM, FPag.Y, FPag.LC);
    Inc(FPag.Y);
  end;

  { Um caminho muito comprido empurraria o resto para fora da tela }
  function DuasLinhas(const ACaminho: string): string;
  begin
    Result := CabeEm(ACaminho, Est(14, 20, 500, 0), (FPag.LC - 60 - 150) * 17 div 10);
  end;

begin
  FPag.Vao := 16;
  FPag.Topo('Confira antes de instalar', Format('A instala'#231#227'o ocupa cerca de %d MB neste computador.', [TamanhoMB]));
  FPag.Bloco;
  if Cfg.Modo = moAdicional then
  begin
    Item('Tipo de uso', 'Computador adicional', tlUso);
    Item('Banco de dados', 'No computador ' + Cfg.Servidor, tlUso);
  end
  else Item('Tipo de uso', 'Computador principal', tlUso);
  Item('Pasta do sistema', DuasLinhas(Cfg.PastaSistema), tlPastas);
  Item('Pasta dos hinos', DuasLinhas(Cfg.PastaHinos), tlPastas);
  R := Screen.Monitors[Min(Cfg.Monitor, Screen.MonitorCount - 1)].BoundsRect;
  Item('Tel'#227'o', Format('Monitor %d (%d '#215' %d)', [Cfg.Monitor + 1, R.Right - R.Left, R.Bottom - R.Top]), tlPastas);
  if Cfg.Modo = moPrincipal then
  begin
    if Cfg.Celular and Cfg.Outros then S := 'Celular, navegador e outros computadores'
    else if Cfg.Celular then S := 'Celular e navegador'
    else if Cfg.Outros then S := 'Outros computadores com o Letras Utility'
    else S := 'Ningu'#233'm';
    Item('Acesso pela rede', S, tlAcesso);
  end;
  S := '';
  for I := rePython to reFfmpeg do
    if I in Cfg.Extras then
    begin
      if S <> '' then S := S + ', ';
      S := S + DOWNLOADS[I].Nome;
    end;
  if S = '' then S := 'Nenhum a instalar';
  Item('Recursos extras', S, tlExtras);
  if Cfg.ChaveGemini = '' then S := 'Sem chave por enquanto' else S := 'Com a chave informada';
  Item('Pesquisa com IA', S, tlExtras, True);
  FPag.Bloco;
  C := TInstCaixa.Cria(FPag, MARGEM, FPag.Y, 18, 'Criar um atalho na '#193'rea de Trabalho', Cfg.Atalho, MudaAtalho);
  C.TabStop := True;
  Botoes('Voltar', 'Instalar');
end;

procedure TFormInstalador.ClicaAlterar(Sender: TObject);
begin
  PostMessage(Handle, WM_USER + 1, TInstElo(Sender).Tag, 0);
end;

procedure TFormInstalador.MudaAtalho(Sender: TObject);
begin
  Cfg.Atalho := TInstCaixa(Sender).Marcado;
end;

{ ------------------------------------------------------------------ Programa aberto }

procedure TFormInstalador.TelaAberto;
var
  S: string;
begin
  if Cfg.Modo = moAtualiza then S := 'atualizar' else S := 'continuar';
  FPag.Topo('Feche o Letras Utility para continuar', 'Se houver um culto em andamento, espere terminar antes de ' + S + '.');
  FPag.Bloco;
  if FPrograma then FPag.Aviso('Letras Utility', 'Salve o que estiver fazendo e feche a janela.', 'Aberto');
  if FPrograma and FCelular then Inc(FPag.Y, 10);
  if FCelular then
    if FPrograma then FPag.Aviso('Acesso pelo celular e navegador', 'Fecha junto com o programa.', 'Aberto')
    else FPag.Aviso('Acesso pelo celular e navegador', 'Est'#225' terminando de fechar.', 'Aberto');
  FPag.Bloco;
  if Cfg.Modo = moAtualiza then S := 'a atualiza'#231#227'o segue sozinha' else S := 'o instalador segue sozinho';
  if FPrograma and FCelular then FPag.Nota('Assim que os dois fecharem, ' + S + '. Nada foi alterado at'#233' aqui.')
  else FPag.Nota('Assim que ele fechar, ' + S + '. Nada foi alterado at'#233' aqui.');
  Botoes('Voltar', 'Verificar de novo');
end;

procedure TFormInstalador.OlhaAbertos;
begin
  AbertosEm(Sit.PastaAtual, FPrograma, FCelular);
end;

procedure TFormInstalador.OlhouAbertos;
var
  Antes: Integer;
begin
  FUltimaOlhada := GetTickCount;
  if FTela <> tlAberto then Exit;
  if not FPrograma and not FCelular then
  begin
    Comeca;
    Exit;
  end;
  { Refaz so quando mudou, para a tela nao piscar }
  Antes := FPag.Tag;
  FPag.Tag := Ord(FPrograma) + 2 * Ord(FCelular);
  if FPag.Tag <> Antes then Abre(tlAberto);
end;

{ ------------------------------------------------------------------ Instalando }

procedure TFormInstalador.Comeca;
begin
  FreeAndNil(FMotor);
  FMotor := TMotor.Create(FPacote, FBanco, Cfg, Sit);
  Abre(tlInstalando);
  FMotor.Resume;
end;

procedure TFormInstalador.TelaInstalando;
var
  I, Passo: Integer;
begin
  FPag.Vao := 22;
  case Cfg.Modo of
    moAtualiza: FPag.Topo('Atualizando', 'Leva um ou dois minutos. Deixe o computador ligado at'#233' o fim.');
    moAjusta: FPag.Topo('Aplicando as mudan'#231'as', 'Pode levar alguns minutos. Deixe o computador ligado at'#233' o fim.');
  else FPag.Topo('Instalando', 'Pode levar alguns minutos. Deixe o computador ligado at'#233' o fim.');
  end;
  FPag.Bloco;
  FAgora := FPag.Texto(MARGEM, FPag.Y, FPag.LC - 60, ' ', Est(13, 18, 400, $334155));
  FPercentual := FPag.Texto(MARGEM + FPag.LC - 60, FPag.Y, 60, '0%', Est(13, 18, 600, $0F172A), alnDir);
  Inc(FPag.Y, 27);
  FBarra := FPag.Texto(MARGEM, FPag.Y, FPag.LC, '', Est(10, 10, 400, 0));
  FBarra.Tipo := tiBarra;
  Inc(FPag.Y, 10);
  FPag.Bloco;
  SetLength(FIcones, FMotor.Etapas.Count);
  SetLength(FTextos, FMotor.Etapas.Count);
  { Com muitos extras as linhas se aproximam para caber }
  Passo := Min(35, 251 div FMotor.Etapas.Count);
  for I := 0 to FMotor.Etapas.Count - 1 do
  begin
    FIcones[I] := FPag.Traco(MARGEM, FPag.Y + 1, 18, T_VAZIO, H($94A3B8));
    FTextos[I] := FPag.Texto(MARGEM + 30, FPag.Y, FPag.LC - 30, FMotor.Etapas[I], Est(14, 20, 400, CINZA));
    FIcones[I].Valor := Ord(maFalta);
    Inc(FPag.Y, Passo);
  end;
  Dec(FPag.Y, Passo - 20);
  FPag.Bloco;
  FIniBloco := FPag.Qtd;
  if Cfg.Modo = moAtualiza then FPag.Nota('Se cancelar agora, o programa volta para a vers'#227'o anterior.')
  else if Cfg.Modo = moAjusta then FPag.Nota('Se cancelar agora, tudo volta a ficar como estava.')
  else FPag.Nota('Se cancelar agora, o que j'#225' foi instalado '#233' desfeito.');
  FFimBloco := FPag.Qtd - 1;
  Botoes('', 'Continuar');
  FBtnSegue.Enabled := False;
  MostraAndamento;
end;

procedure TFormInstalador.MostraAndamento;
var
  I, N: Integer;
  S: string;
begin
  FMotor.Le(N, S);
  FAgora.Muda(S);
  FPercentual.Muda(IntToStr(N div 10) + '%');
  if FBarra.Valor <> N then
  begin
    FBarra.Valor := N;
    FBarra.Atualiza;
  end;
  for I := 0 to High(FIcones) do
  begin
    if FIcones[I].Valor = Ord(FMotor.Marca(I)) then Continue;
    FIcones[I].Valor := Ord(FMotor.Marca(I));
    FIcones[I].Tipo := tiTraco;
    FIcones[I].Esp := 2.6;
    case FMotor.Marca(I) of
      maFeita:
        begin
          FIcones[I].S := T_CHECK;
          FIcones[I].Cor := H(VERDE);
          FTextos[I].Est := Est(14, 20, 400, $334155);
        end;
      maAtual:
        begin
          FIcones[I].Tipo := tiGiro;
          FTextos[I].Est := Est(14, 20, 600, $0F172A);
        end;
      maAviso:
        begin
          FIcones[I].S := T_ALERTA;
          FIcones[I].Esp := 2;
          FIcones[I].Cor := H($B45309);
          FTextos[I].Est := Est(14, 20, 400, $B45309);
        end;
    end;
    FIcones[I].Atualiza;
    FTextos[I].Atualiza;
  end;
  if FMotor.Resultado = rsAndando then Exit;
  if FMotor.Resultado in [rsCancelado, rsErro] then Abre(tlFalhou)
  else if not FBtnSegue.Enabled then
  begin
    FBtnSegue.Enabled := True;
    FBtnCancela.Visible := False;
    FPag.Faixa(FIniBloco, FFimBloco, False);
    if Active then FBtnSegue.SetFocus;
  end;
end;

{ ------------------------------------------------------------------ Fim }

function TemHinos(const APasta: string): Boolean;
var
  R: TSearchRec;
begin
  Result := FindFirst(APasta + '\*.ppt*', faAnyFile, R) = 0;
  if Result then FindClose(R);
end;

procedure TFormInstalador.TelaPronto;
var
  Aperto: Integer;
begin
  { Com hinos, enderecos e avisos ao mesmo tempo pode faltar altura: aperta ate caber }
  for Aperto := 0 to 2 do
  begin
    FPag.Limpa;
    MontaPronto(Aperto);
    if FPag.Y <= ALTURA - RODAPE - 12 then Break;
  end;
  Botoes('', 'Concluir', False);
end;

procedure TFormInstalador.MontaPronto(AAperto: Integer);
var
  IP, S: string;
  I: Integer;
begin
  if AAperto = 0 then FPag.Vao := 22 else FPag.Vao := 14;
  case Cfg.Modo of
    moAtualiza:
      begin
        FPag.Vao := 24;
        FPag.Fim('Atualizado para a vers'#227'o ' + FPacote.Versao, 'Banco, hinos, configura'#231#245'es e senhas continuam como estavam.');
        FPag.Bloco;
        if FMotor.Copia <> '' then S := ExtractFileDir(FMotor.Copia) else S := 'Fica no computador principal, onde est'#225' o banco';
        FPag.Par(150, 'C'#243'pia do banco', S, False);
        FPag.Par(150, 'Primeira abertura', 'O programa ajusta o banco sozinho para a vers'#227'o nova.', True);
      end;
    moAjusta: FPag.Fim('Mudan'#231'as aplicadas', 'O resto do Letras Utility continua como estava.');
    moAdicional:
      begin
        FPag.Fim('Letras Utility instalado', 'Entre com o mesmo usu'#225'rio e senha do computador principal.');
        FPag.Bloco;
        FPag.Paragrafo('Este computador usa o banco de ' + Cfg.Servidor, Est(15, 20, 600, $0F172A));
        Inc(FPag.Y, 6);
        S := 'Hinos, mat'#233'rias e agenda s'#227'o os mesmos nos dois. Deixe o computador principal ligado enquanto usar este.';
        if FMotor.Guardada <> '' then S := S + ' A instala'#231#227'o que havia aqui ficou guardada em ' + FMotor.Guardada + '.';
        FPag.Paragrafo(S, Est(14, 21, 400, $475569));
      end;
  else
    FPag.Fim('Letras Utility instalado', 'Entre com o usu'#225'rio admin e a senha que voc'#234' criou.');
    FPag.Bloco;
    FPag.Paragrafo('Falta s'#243' cadastrar os hinos', Est(15, 20, 600, $0F172A));
    Inc(FPag.Y, 6);
    if TemHinos(Cfg.PastaHinos) then S := 'No programa, abra'
    else if Sit.Incompleta then S := 'O que sobrou da instala'#231#227'o que parou no meio est'#225' em ' + FMotor.Guardada + ' e pode ser apagado. Copie os hinos para a pasta deles. Depois, no programa, abra'
    else if FMotor.Guardada <> '' then S := 'A instala'#231#227'o anterior ficou guardada em ' + FMotor.Guardada + '. Copie os hinos de l'#225' para a pasta nova. Depois, no programa, abra'
    else S := 'Copie os arquivos para a pasta dos hinos. Depois, no programa, abra';
    FPag.Paragrafo(S + ' Configura'#231#245'es, aba Caminhos de Pastas e Telas, e clique em Sincronizar Hinos da Pasta.', Est(14, 21, 400, $475569));
  end;
  { Os enderecos so funcionam com o Node.js }
  if (Cfg.Modo in [moPrincipal, moAjusta]) and Cfg.Celular and (AAperto < 2) and
    ((reNode in Sit.Tem) or (reNode in Cfg.Extras)) and (FMotor.Avisos.IndexOfName(DOWNLOADS[reNode].Nome) < 0) then
  begin
    IP := EnderecoIP;
    if IP <> '' then
    begin
      FPag.Bloco;
      FPag.Paragrafo('Endere'#231'os para usar pela rede', Est(15, 20, 600, $0F172A));
      Inc(FPag.Y, 4);
      FPag.Par(150, 'App Android', IP + ', porta 3001', False);
      FPag.Par(150, 'Navegador', 'http://' + IP + ':3002', True);
      if AAperto = 0 then
      begin
        Inc(FPag.Y, 4);
        FPag.Paragrafo('Funcionam com o programa aberto e o acesso Mobile + Web iniciado.', Est(12, 17, 400, CINZA));
      end;
    end;
  end;
  S := FaltouInstalar;
  if S <> '' then
  begin
    FPag.Bloco;
    FPag.Nota(S + ' Para tentar de novo, abra este instalador e escolha Mudar rede e extras.', True);
  end;
  I := FMotor.Avisos.IndexOfName(AVISO_ATALHO);
  if I >= 0 then
  begin
    FPag.Bloco;
    FPag.Nota('N'#227'o consegui criar o atalho. O programa est'#225' em ' + Cfg.PastaSistema + '\LetrasUtility.exe.', True);
  end;
  FPag.Bloco;
  TInstCaixa.Cria(FPag, MARGEM, FPag.Y, 18, 'Abrir o Letras Utility agora', FAbrir, MudaAbrir);
  Inc(FPag.Y, 18);
end;

{ Extras que nao entraram e o motivo; o mesmo motivo aparece uma vez so }
function TFormInstalador.FaltouInstalar: string;
var
  I, J: Integer;
  Motivos, Nomes: TStringList;
  Nome, Motivo: string;
begin
  Result := '';
  Motivos := TStringList.Create;
  Nomes := TStringList.Create;
  try
    for I := 0 to FMotor.Avisos.Count - 1 do
    begin
      Nome := FMotor.Avisos.Names[I];
      if Nome = AVISO_ATALHO then Continue;
      Motivo := FMotor.Avisos.Values[Nome];
      J := Motivos.IndexOf(Motivo);
      if J >= 0 then Nomes[J] := Nomes[J] + ', ' + Nome
      else
      begin
        Motivos.Add(Motivo);
        Nomes.Add(Nome);
      end;
    end;
    if Nomes.Count = 1 then Result := 'Ficou sem instalar: ' + Nomes[0] + '. ' + Motivos[0]
    else if Nomes.Count > 1 then
    begin
      Result := 'Ficou sem instalar.';
      for I := 0 to Nomes.Count - 1 do Result := Result + ' ' + Nomes[I] + ': ' + Motivos[I];
    end;
  finally
    Motivos.Free;
    Nomes.Free;
  end;
end;

procedure TFormInstalador.MudaAbrir(Sender: TObject);
begin
  FAbrir := TInstCaixa(Sender).Marcado;
end;

procedure TFormInstalador.TelaFalhou;
var
  Cancelou: Boolean;
  I: Integer;
  S: string;
begin
  Cancelou := FMotor.Resultado = rsCancelado;
  case Cfg.Modo of
    moAtualiza:
      if Cancelou then FPag.Topo('Atualiza'#231#227'o cancelada', 'O Letras Utility continua na vers'#227'o que j'#225' estava.')
      else FPag.Topo('A atualiza'#231#227'o n'#227'o terminou', 'O Letras Utility continua na vers'#227'o que j'#225' estava, e pode ser usado.');
    moAjusta:
      if Cancelou then FPag.Topo('Mudan'#231'as canceladas', 'Tudo voltou a ficar como estava.')
      else FPag.Topo('As mudan'#231'as n'#227'o foram aplicadas', 'Tudo voltou a ficar como estava.');
  else
    if Cancelou then FPag.Topo('Instala'#231#227'o cancelada', 'O que j'#225' tinha sido instalado foi desfeito.')
    else FPag.Topo('A instala'#231#227'o n'#227'o terminou', 'O que j'#225' tinha sido instalado foi desfeito.');
  end;
  if not Cancelou then
  begin
    S := '';
    for I := 0 to FMotor.Etapas.Count - 1 do
      if FMotor.Marca(I) = maAtual then S := 'Parou na etapa ' + FMotor.Etapas[I] + '. ';
    FPag.Bloco;
    FPag.Nota(S + StringReplace(FMotor.Erro, #13#10, ' ', [rfReplaceAll]), True);
  end;
  if FMotor.Sobra <> '' then
  begin
    FPag.Bloco;
    FPag.Nota('A instala'#231#227'o anterior est'#225' inteira, mas ficou com outro nome: ' + FMotor.Sobra + '. Feche o que estiver usando as pastas e devolva o nome original.', True);
  end;
  Botoes('', 'Tentar de novo');
  FBtnCancela.Caption := 'Fechar';
end;

procedure TFormInstalador.Conclui;
var
  A: string;
begin
  if FAbrir then
  begin
    { Pelo atalho o programa abre na pasta certa e como a pessoa, nao como administrador }
    A := PastaDoAtalho + '\Letras Utility.lnk';
    if not Cfg.Atalho or not FileExists(A) then
    begin
      A := PastaTemp('atalho') + '\Letras Utility.lnk';
      CriaAtalho(A, Cfg.PastaSistema + '\LetrasUtility.exe', '');
    end;
    AbreComoUsuario(A);
  end;
  Close;
end;

{ ------------------------------------------------------------------ Botoes de baixo }

procedure TFormInstalador.ClicaCancela(Sender: TObject);
begin
  if FTela <> tlInstalando then
  begin
    Close;
    Exit;
  end;
  if (FMotor.Resultado <> rsAndando) or FMotor.Cancelando then Exit;
  if not Pergunta(Self, 'Cancelar agora?', 'O que j'#225' foi feito neste computador ser'#225' desfeito.', 'Cancelar e desfazer', 'Continuar') then Exit;
  if FMotor.Resultado <> rsAndando then Exit;
  FMotor.Cancela;
  FBtnCancela.Enabled := False;
end;

procedure TFormInstalador.ClicaVolta(Sender: TObject);
begin
  case FTela of
    tlInicio: Abre(tlJaTem);
    tlUso: if Cfg.DoZero and not Sit.Incompleta then Abre(tlJaTem) else Abre(tlInicio);
    tlPastas: Abre(tlUso);
    tlAcesso: if Cfg.Modo = moAjusta then Abre(tlJaTem) else Abre(tlPastas);
    tlExtras: if Cfg.Modo = moAdicional then Abre(tlPastas) else Abre(tlAcesso);
    tlConferir: Abre(tlExtras);
    tlAberto:
      case Cfg.Modo of
        moAtualiza: Abre(tlJaTem);
        moAjusta: Abre(tlExtras);
      else Abre(tlConferir);
      end;
  end;
end;

procedure TFormInstalador.ClicaSegue(Sender: TObject);

  { Antes de mexer na pasta, tudo dela precisa estar fechado }
  procedure Parte;
  begin
    if Sit.PastaAtual <> '' then
    begin
      Screen.Cursor := crHourGlass;
      try
        OlhaAbertos;
      finally
        Screen.Cursor := crDefault;
      end;
      FPag.Tag := Ord(FPrograma) + 2 * Ord(FCelular);
      if FPrograma or FCelular then
      begin
        FUltimaOlhada := GetTickCount;
        Abre(tlAberto);
        Exit;
      end;
    end;
    if not (reWebView in Sit.Tem) and (Cfg.Modo <> moAtualiza) then Include(Cfg.Extras, reWebView);
    Comeca;
  end;

begin
  case FTela of
    tlInicio:
      if FBtnSegue.Caption = 'Continuar' then Abre(tlUso) else Abre(tlVerifica);
    tlJaTem:
      begin
        { Do zero fica na mesma pasta, se a pessoa nao escolher outra }
        if (Cfg.Modo in [moPrincipal, moAdicional]) and not FSugeriu then
        begin
          FSugeriu := True;
          Cfg.PastaSistema := Sit.PastaAtual;
          Cfg.PastaHinos := Sit.PastaAtual + '\HINOS';
        end;
        Cfg.DoZero := Cfg.Modo in [moPrincipal, moAdicional];
        if Cfg.Modo in [moAtualiza, moAjusta] then
        begin
          Cfg.PastaSistema := Sit.PastaAtual;
          Cfg.Atalho := False;
        end
        else Cfg.Atalho := True;
        case Cfg.Modo of
          moAtualiza: Parte;
          moAjusta:
            begin
              Cfg.Celular := TemRegra(REGRA_CELULAR);
              Cfg.Outros := TemRegra(REGRA_BANCO);
              Cfg.Extras := [];
              Abre(tlAcesso);
            end;
        else
          { Com problema na porta do banco, a tela Inicio explica o que fazer }
          if Sit.WindowsServe and (Sit.Banco in [ebLivre, ebFirebird25]) then Abre(tlUso) else Abre(tlInicio);
        end;
      end;
    tlUso: Abre(tlPastas);
    tlPastas:
      if PastasServem then
        if Cfg.Modo = moAdicional then Abre(tlExtras) else Abre(tlAcesso);
    tlAcesso: if (Cfg.Modo = moAjusta) or SenhaServe then Abre(tlExtras);
    tlExtras:
      if (Cfg.ChaveGemini <> '') and ((Length(Cfg.ChaveGemini) < 20) or (Pos(' ', Cfg.ChaveGemini) > 0)) then
      begin
        FMsg1.Est := Est(12, 17, 400, VERMELHO);
        FMsg1.Muda('Esta chave parece incompleta. Copie de novo, ou deixe em branco.');
        FCampo1.Foca;
      end
      else if Cfg.Modo = moAjusta then Parte
      else Abre(tlConferir);
    tlConferir: Parte;
    tlAberto: if FTarefa = nil then Tarefa(OlhaAbertos, OlhouAbertos);
    tlInstalando: Abre(tlPronto);
    tlPronto: Conclui;
    tlFalhou:
      begin
        Cfg.DoZero := False;
        Abre(tlVerifica);
      end;
  end;
end;

end.
