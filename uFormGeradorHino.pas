unit uFormGeradorHino;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, FileCtrl, uWebButton, uWebLabel, uWebPanel, uWebInput, uWebToggle;

type
  TFormGeradorHino = class(TForm)
    pnlHeader: TWebPanel;
    lblTituloForm: TWebLabel;
    lblSubTitulo: TWebLabel;
    btnBuscarLetraWeb: TWebButton;
    pnlCorpo: TWebPanel;
    pnlFormulario: TWebPanel;
    lblNome: TWebLabel;
    lblSubNome: TWebLabel;
    lblAutor: TWebLabel;
    lblSubAutor: TWebLabel;
    lblPastaDestino: TWebLabel;
    lblLetra: TWebLabel;
    lblSubLetra: TWebLabel;
    edtNome: TWebEdit;
    edtAutor: TWebEdit;
    edtPastaDestino: TWebEdit;
    btnProcurarPasta: TWebButton;
    mmoLetra: TWebMemo;
    chkFormatacaoAuto: TWebToggle;
    btnFormatarLetra: TWebButton;
    btnMarcarCoro: TWebButton;
    pnlLateral: TWebPanel;
    lblTituloInstrucoes: TWebLabel;
    lblSubInstrucoes: TWebLabel;
    pnlBoxPreview: TWebPanel;
    lblExTextoEstrofe: TWebLabel;
    lblDescEstrofe: TWebLabel;
    pnlBoxProgram: TWebPanel;
    lblExTextoCoro: TWebLabel;
    lblDescCoro: TWebLabel;
    lblTituloResumo: TWebLabel;
    lblResumoArquivo: TWebLabel;
    lblResumoSlides: TWebLabel;
    lblSubPadrao: TWebLabel;
    chkAbrirAposGerar: TWebToggle;
    pnlRodape: TWebPanel;
    btnLimpar: TWebButton;
    btnGerarPPT: TWebButton;
    btnCancelar: TWebButton;
    procedure FormShow(Sender: TObject);
    procedure edtNomeChange(Sender: TObject);
    procedure mmoLetraChange(Sender: TObject);
    procedure btnProcurarPastaClick(Sender: TObject);
    procedure chkFormatacaoAutoClick(Sender: TObject);
    procedure btnFormatarLetraClick(Sender: TObject);
    procedure btnMarcarCoroClick(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure btnGerarPPTClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnBuscarLetraWebClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FFormatando: Boolean;
    FPastaInicial: string;
    FHinoIndexado: Boolean;
    FUltimoArquivoGerado: string;
    procedure AtualizarResumo;
    procedure FormatarLetraAutomaticamente;
    procedure ContarEstrofesECoros(out ATotalBlocos, ATotalCoros: Integer);
  public
    property PastaInicial: string read FPastaInicial write FPastaInicial;
    property HinoIndexado: Boolean read FHinoIndexado;
    property UltimoArquivoGerado: string read FUltimoArquivoGerado;
  end;

var
  FormGeradorHino: TFormGeradorHino;

implementation

uses udmDados, uWebDialog, uFormBuscaLetraWeb, uHinoSlideEngine, uFormApresentadorHino, uHistoricoCultoService;

{$R *.dfm}

procedure TFormGeradorHino.FormShow(Sender: TObject);
begin
  FHinoIndexado := False;
  FUltimoArquivoGerado := '';

  if Trim(edtPastaDestino.Text) = '' then
  begin
    if Trim(FPastaInicial) <> '' then
      edtPastaDestino.Text := FPastaInicial
    else if Trim(udmDados.G_CaminhoHinos) <> '' then
      edtPastaDestino.Text := udmDados.G_CaminhoHinos
    else
      edtPastaDestino.Text := ExtractFilePath(ParamStr(0)) + 'HINOS';
  end;

  AtualizarResumo;
  edtNome.SetFocus;
end;

procedure TFormGeradorHino.ContarEstrofesECoros(out ATotalBlocos, ATotalCoros: Integer);
var
  I: Integer;
  Linha, BlocoAtual: string;
begin
  ATotalBlocos := 0;
  ATotalCoros := 0;
  BlocoAtual := '';

  for I := 0 to mmoLetra.Lines.Count - 1 do
  begin
    Linha := Trim(mmoLetra.Lines[I]);
    if Linha <> '' then
    begin
      if BlocoAtual <> '' then
        BlocoAtual := BlocoAtual + #13#10 + Linha
      else
        BlocoAtual := Linha;
    end
    else if BlocoAtual <> '' then
    begin
      Inc(ATotalBlocos);
      if (BlocoAtual[1] = '*') and (BlocoAtual[Length(BlocoAtual)] = '*') then
        Inc(ATotalCoros);
      BlocoAtual := '';
    end;
  end;

  if BlocoAtual <> '' then
  begin
    Inc(ATotalBlocos);
    if (BlocoAtual[1] = '*') and (BlocoAtual[Length(BlocoAtual)] = '*') then
      Inc(ATotalCoros);
  end;
end;

procedure TFormGeradorHino.AtualizarResumo;
var
  Num, TitLimpo, NomeArq: string;
  TotalBlocos, TotalCoros, TotalSlides: Integer;
begin
  dmDados.ExtrairDadosNomeHino(edtNome.Text, Num, TitLimpo, NomeArq);
  lblResumoArquivo.Caption := 'Arquivo: ' + NomeArq;

  ContarEstrofesECoros(TotalBlocos, TotalCoros);
  TotalSlides := TotalBlocos + 2;
  lblResumoSlides.Caption := Format('Slides: %d no total (1 Capa + %d Letra + 1 Final)',
    [TotalSlides, TotalBlocos]);
end;

procedure TFormGeradorHino.edtNomeChange(Sender: TObject);
begin
  AtualizarResumo;
end;

procedure TFormGeradorHino.mmoLetraChange(Sender: TObject);
begin
  if not FFormatando then
    AtualizarResumo;
end;

procedure TFormGeradorHino.btnProcurarPastaClick(Sender: TObject);
var
  DirEscolhido: string;
begin
  DirEscolhido := Trim(edtPastaDestino.Text);
  if (DirEscolhido = '') or not DirectoryExists(DirEscolhido) then
    DirEscolhido := udmDados.G_CaminhoHinos;

  if SelectDirectory('Selecione a pasta onde deseja salvar o arquivo PowerPoint (.pptx):', '', DirEscolhido) then
    edtPastaDestino.Text := DirEscolhido;
end;

procedure TFormGeradorHino.FormatarLetraAutomaticamente;
var
  LinhasOriginais, LinhasLimpas, Resultado: TStringList;
  I: Integer;
  L, TextoUnico, Palavra, LinhaMontada: string;
  Palavras: TStringList;
  DentroDeCoro, BlocoEhCoro: Boolean;
  Linha1, Linha2: string;
begin
  if Trim(mmoLetra.Text) = '' then Exit;

  FFormatando := True;
  LinhasOriginais := TStringList.Create;
  LinhasLimpas := TStringList.Create;
  Resultado := TStringList.Create;
  Palavras := TStringList.Create;
  try
    LinhasOriginais.Text := mmoLetra.Text;

    for I := 0 to LinhasOriginais.Count - 1 do
    begin
      L := Trim(LinhasOriginais[I]);
      if L <> '' then
        LinhasLimpas.Add(L);
    end;

    { Caso o usuario tenha colado tudo em uma unica linha corrida (igual ao site sc-slide-generator),
      quebra de 4 em 4 palavras por linha }
    if (LinhasLimpas.Count = 1) and (Length(LinhasLimpas[0]) > 50) then
    begin
      TextoUnico := LinhasLimpas[0];
      LinhasLimpas.Clear;
      Palavra := '';
      for I := 1 to Length(TextoUnico) do
      begin
        if TextoUnico[I] = ' ' then
        begin
          if Palavra <> '' then
          begin
            Palavras.Add(Palavra);
            Palavra := '';
          end;
        end
        else
          Palavra := Palavra + TextoUnico[I];
      end;
      if Palavra <> '' then
        Palavras.Add(Palavra);

      LinhaMontada := '';
      for I := 0 to Palavras.Count - 1 do
      begin
        if LinhaMontada = '' then
          LinhaMontada := Palavras[I]
        else
          LinhaMontada := LinhaMontada + ' ' + Palavras[I];

        if ((I + 1) mod 4 = 0) or (I = Palavras.Count - 1) then
        begin
          LinhasLimpas.Add(LinhaMontada);
          LinhaMontada := '';
        end;
      end;
    end;

    { Agrupa de 2 em 2 linhas por slide, preservando marcacao *...* de coro }
    DentroDeCoro := False;
    I := 0;
    while I < LinhasLimpas.Count do
    begin
      Linha1 := LinhasLimpas[I];
      BlocoEhCoro := DentroDeCoro;

      if (Linha1 <> '') and (Linha1[1] = '*') then
      begin
        DentroDeCoro := True;
        BlocoEhCoro := True;
        Delete(Linha1, 1, 1);
        Linha1 := Trim(Linha1);
      end;
      if (Linha1 <> '') and (Linha1[Length(Linha1)] = '*') then
      begin
        DentroDeCoro := False;
        BlocoEhCoro := True;
        Delete(Linha1, Length(Linha1), 1);
        Linha1 := Trim(Linha1);
      end;

      Linha2 := '';
      if (I + 1) < LinhasLimpas.Count then
      begin
        Linha2 := LinhasLimpas[I + 1];
        if (Linha2 <> '') and (Linha2[1] = '*') and not BlocoEhCoro then
        begin
          { A proxima linha inicia um coro novo, entao fechamos o slide atual com 1 linha }
          Linha2 := '';
          Dec(I);
        end
        else
        begin
          if (Linha2 <> '') and (Linha2[1] = '*') then
          begin
            DentroDeCoro := True;
            BlocoEhCoro := True;
            Delete(Linha2, 1, 1);
            Linha2 := Trim(Linha2);
          end;
          if (Linha2 <> '') and (Linha2[Length(Linha2)] = '*') then
          begin
            DentroDeCoro := False;
            BlocoEhCoro := True;
            Delete(Linha2, Length(Linha2), 1);
            Linha2 := Trim(Linha2);
          end;
        end;
      end;

      if Resultado.Count > 0 then
        Resultado.Add('');

      if BlocoEhCoro then
      begin
        if Linha2 <> '' then
        begin
          Resultado.Add('*' + Linha1);
          Resultado.Add(Linha2 + '*');
        end
        else
          Resultado.Add('*' + Linha1 + '*');
      end
      else
      begin
        Resultado.Add(Linha1);
        if Linha2 <> '' then
          Resultado.Add(Linha2);
      end;

      Inc(I, 2);
    end;

    mmoLetra.Lines.Assign(Resultado);
  finally
    Palavras.Free;
    Resultado.Free;
    LinhasLimpas.Free;
    LinhasOriginais.Free;
    FFormatando := False;
  end;

  AtualizarResumo;
end;

procedure TFormGeradorHino.chkFormatacaoAutoClick(Sender: TObject);
begin
  if chkFormatacaoAuto.Checked then
    FormatarLetraAutomaticamente;
end;

procedure TFormGeradorHino.btnFormatarLetraClick(Sender: TObject);
begin
  FormatarLetraAutomaticamente;
end;

procedure TFormGeradorHino.btnMarcarCoroClick(Sender: TObject);
var
  SelTexto, Limpo: string;
begin
  if mmoLetra.SelLength > 0 then
  begin
    SelTexto := Trim(mmoLetra.SelText);
    if SelTexto = '' then Exit;
    Limpo := StringReplace(SelTexto, '*', '', [rfReplaceAll]);
    mmoLetra.SelText := '*' + Limpo + '*';
    AtualizarResumo;
  end
  else
  begin
    WebAlerta('Selecione no campo de letra as linhas do Coro/Refr'#227'o que deseja destacar em amarelo e clique em "* Marcar Coro *".',
      'Marcar Coro / Refr'#227'o', wdkInfo);
    mmoLetra.SetFocus;
  end;
end;

procedure TFormGeradorHino.btnLimparClick(Sender: TObject);
begin
  edtNome.Text := '';
  edtAutor.Text := '';
  mmoLetra.Clear;
  chkFormatacaoAuto.Checked := False;
  AtualizarResumo;
  edtNome.SetFocus;
end;

procedure TFormGeradorHino.btnGerarPPTClick(Sender: TObject);
var
  CaminhoGerado, Erro, RaizHinos, NumGer, TitGer, HinarioGer: string;
  QtdIndexados, IdHinoGer, PosTraco: Integer;
  OkIndex: Boolean;
  CfgPres: THinoConfigGeral;
begin
  if Trim(edtNome.Text) = '' then
  begin
    WebAlerta('Por favor, informe o N'#250'mero e Nome do hino (Ex: 100 - Cegueira '#224' vista).',
      'Campo Obrigat'#243'rio');
    edtNome.SetFocus;
    Exit;
  end;

  if Trim(mmoLetra.Text) = '' then
  begin
    WebAlerta('Por favor, digite ou cole a letra do hino para gerar os slides.',
      'Campo Obrigat'#243'rio');
    mmoLetra.SetFocus;
    Exit;
  end;

  if Trim(edtPastaDestino.Text) = '' then
  begin
    WebAlerta('Por favor, selecione a pasta de destino onde o arquivo PowerPoint ser'#225' salvo.',
      'Campo Obrigat'#243'rio');
    edtPastaDestino.SetFocus;
    Exit;
  end;

  if chkFormatacaoAuto.Checked then
    FormatarLetraAutomaticamente;

  btnGerarPPT.Enabled := False;
  try
    if not dmDados.GerarPowerPointHino(edtNome.Text, edtAutor.Text, mmoLetra.Text,
      edtPastaDestino.Text, CaminhoGerado, Erro) then
    begin
      WebErro('N'#227'o foi poss'#237'vel gerar a apresenta'#231#227'o PowerPoint:' + #13#10 + Erro,
        'Erro ao Gerar PowerPoint');
      Exit;
    end;
  finally
    btnGerarPPT.Enabled := True;
  end;

  FUltimoArquivoGerado := CaminhoGerado;
  IdHinoGer := 0;
  dmDados.LocalizarHinoPorCaminho(CaminhoGerado, IdHinoGer);
  RegistrarHistoricoCulto('HINO', 'GEROU_PPT_HINO', Trim(edtNome.Text),
    'Autor: ' + Trim(edtAutor.Text) + ' | Arquivo: ' + ExtractFileName(CaminhoGerado),
    mmoLetra.Text, IdHinoGer, CaminhoGerado);

  if WebConfirmar('Apresenta'#231#227'o PowerPoint Gerada!',
       'Apresenta'#231#227'o (.pptx) gerada com sucesso em:' + #13#10 + CaminhoGerado + #13#10#13#10 +
       'Deseja indexar os hinos no banco de dados agora (incluindo este novo hino)?',
       'Sim, Indexar Agora', 'N'#227'o, Depois') then
  begin
    OkIndex := True;
    RaizHinos := ExcludeTrailingPathDelimiter(Trim(udmDados.G_CaminhoHinos));
    if (RaizHinos <> '') and DirectoryExists(RaizHinos) then
      OkIndex := dmDados.ReindexarHinos(QtdIndexados, Erro);

    { Garante que o novo hino seja registrado mesmo se salvo em pasta personalizada fora da pasta padrao }
    if dmDados.RegistrarHinoNoBanco(edtNome.Text, edtAutor.Text, mmoLetra.Text, CaminhoGerado, Erro) then
      OkIndex := True;

    if dmDados.qrHinos.Active then
      dmDados.qrHinos.Refresh
    else
      dmDados.qrHinos.Open;

    FHinoIndexado := OkIndex;

    if FHinoIndexado then
      WebSucesso('Hino indexado com sucesso no banco de dados!', 'Indexa'#231#227'o Conclu'#237'da')
    else
      WebAlerta('O arquivo .pptx foi salvo, mas ocorreu um aviso ao indexar no banco:' + #13#10 + Erro,
        'Aviso na Indexa'#231#227'o');
  end;

  if chkAbrirAposGerar.Checked then
  begin
    CfgPres := LerConfigApresentacaoHinos;
    if CfgPres.UsarApresentadorNativo then
    begin
      IdHinoGer := 0;
      if not dmDados.LocalizarHinoPorCaminho(CaminhoGerado, IdHinoGer) then
        IdHinoGer := 0;

      NumGer := '';
      TitGer := Trim(edtNome.Text);
      PosTraco := Pos(' - ', TitGer);
      if PosTraco > 1 then
      begin
        NumGer := Trim(Copy(TitGer, 1, PosTraco - 1));
        TitGer := Trim(Copy(TitGer, PosTraco + 3, MaxInt));
      end;
      HinarioGer := ExtractFileName(ExcludeTrailingPathDelimiter(Trim(edtPastaDestino.Text)));

      AbrirApresentadorHinoEmAba(IdHinoGer, CaminhoGerado, NumGer, TitGer,
        Trim(edtAutor.Text), HinarioGer, mmoLetra.Text);
    end
    else
      dmDados.AbrirArquivoPowerPoint(CaminhoGerado);
  end;

  ModalResult := mrOk;
end;

procedure TFormGeradorHino.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TFormGeradorHino.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_F3 then
  begin
    Key := 0;
    btnBuscarLetraWebClick(nil);
  end;
end;

procedure TFormGeradorHino.btnBuscarLetraWebClick(Sender: TObject);
var
  FrmWeb: TFormBuscaLetraWeb;
  TitRet, NumSufixo, NomeParte: string;
  P: Integer;
begin
  FrmWeb := TFormBuscaLetraWeb.Create(Self);
  try
    FrmWeb.TermoInicial := Trim(edtNome.Text);
    if FrmWeb.ShowModal = mrOk then
    begin
      TitRet := Trim(FrmWeb.TituloEscolhido);
      { Converte padrao "Nome - 15" do Letras.mus.br/Harpa para "015 - Nome" se aplicavel }
      P := LastDelimiter('-', TitRet);
      if (P > 1) and (P < Length(TitRet)) then
      begin
        NumSufixo := Trim(Copy(TitRet, P + 1, MaxInt));
        NomeParte := Trim(Copy(TitRet, 1, P - 1));
        if (StrToIntDef(NumSufixo, -1) >= 0) and (NomeParte <> '') then
          TitRet := Format('%.3d - %s', [StrToInt(NumSufixo), NomeParte]);
      end;

      if TitRet <> '' then
        edtNome.Text := TitRet;

      if Trim(FrmWeb.AutorEscolhido) <> '' then
        edtAutor.Text := Trim(FrmWeb.AutorEscolhido);

      mmoLetra.Lines.Text := FrmWeb.LetraEscolhida;

      if FrmWeb.FormatarDuasLinhas then
      begin
        chkFormatacaoAuto.Checked := True;
        FormatarLetraAutomaticamente;
      end
      else
        AtualizarResumo;
    end;
  finally
    FrmWeb.Free;
  end;
end;

end.
