unit uDestaquesCst;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, uWebPanel, uWebButton, StdCtrls, uWebInput, uWebLabel,
  Mask, IB_EditButton, IB_Controls, uWebIBDate;

type
  TFDestaquesCst = class(TForm)
    WebPanel1: TWebPanel;
    btnConfirma: TWebButton;
    btnCancela: TWebButton;
    WebPanel2: TWebPanel;
    lblTitulo: TWebLabel;
    lblSub: TWebLabel;
    edtTitulo: TWebEdit;
    WebLabel1: TWebLabel;
    WebLabel2: TWebLabel;
    mmDestaques: TWebIBMemo;
    dtIniCulto: TWebIBDate;
    WebLabel3: TWebLabel;
    dtFimCulto: TWebIBDate;
    WebLabel4: TWebLabel;
    WebLabel5: TWebLabel;
    dtIniCad: TWebIBDate;
    WebLabel6: TWebLabel;
    dtFimCad: TWebIBDate;
    WebLabel7: TWebLabel;
    edtPregador: TWebEdit;
    procedure btnCancelaClick(Sender: TObject);
    procedure btnConfirmaClick(Sender: TObject);
  private
    { Private declarations }
    sSqlWhere: string;
  public
    { Public declarations }
  end;

var
  FDestaquesCst: TFDestaquesCst;

implementation

uses udmDados, uFormCadDestaque, uFormSnippetsCultos, uWebDialog,
     uFormDestaques;

{$R *.dfm}

procedure TFDestaquesCst.btnCancelaClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TFDestaquesCst.btnConfirmaClick(Sender: TObject);
const
  BASE_SQL =
    'SELECT ID_DESTAQUE, TITULO, PREGADOR, DESCRICAO, DATA_CULTO, DATA_CADASTRO, ARQUIVO_TXT ' +
    'FROM DESTAQUES ' +
    'WHERE ID_DESTAQUE IS NOT NULL ';
  ORDER_SQL = ' ORDER BY ID_DESTAQUE DESC';
var
  LDtIniC, LDtFimC, LDtIniCad, LDtFimCad: TDateTime;
begin
  sSqlWhere := '';

  if Trim(edtTitulo.Text) <> '' then
    sSqlWhere := sSqlWhere + ' AND UPPER(DESTAQUES.TITULO) CONTAINING :P_TITULO ';

  if Trim(edtPregador.Text) <> '' then
    sSqlWhere := sSqlWhere + ' AND UPPER(DESTAQUES.PREGADOR) CONTAINING :P_PREGADOR ';

  if Trim(mmDestaques.Text) <> '' then
    sSqlWhere := sSqlWhere + ' AND DESTAQUES.DESCRICAO CONTAINING :P_DESCRICAO ';

  if dtIniCulto.Value <> 0 then
    sSqlWhere := sSqlWhere + ' AND CAST(DESTAQUES.DATA_CULTO AS DATE) >= :P_DT_CULTO_INI ';
  if dtFimCulto.Value <> 0 then
    sSqlWhere := sSqlWhere + ' AND CAST(DESTAQUES.DATA_CULTO AS DATE) <= :P_DT_CULTO_FIM ';

  if dtIniCad.Value <> 0 then
    sSqlWhere := sSqlWhere + ' AND CAST(DESTAQUES.DATA_CADASTRO AS DATE) >= :P_DT_CAD_INI ';
  if dtFimCad.Value <> 0 then
    sSqlWhere := sSqlWhere + ' AND CAST(DESTAQUES.DATA_CADASTRO AS DATE) <= :P_DT_CAD_FIM ';

  try
    dmDados.qrDestaques.Close;
    dmDados.qrDestaques.SQLWhere.Clear;
    dmDados.qrDestaques.SQL.Text := BASE_SQL + sSqlWhere + ORDER_SQL;

    if Trim(edtTitulo.Text) <> '' then
      dmDados.qrDestaques.ParamByName('P_TITULO').AsString := UpperCase(Trim(edtTitulo.Text));
    if Trim(edtPregador.Text) <> '' then
      dmDados.qrDestaques.ParamByName('P_PREGADOR').AsString := UpperCase(Trim(edtPregador.Text));
    if Trim(mmDestaques.Text) <> '' then
      dmDados.qrDestaques.ParamByName('P_DESCRICAO').AsString := Trim(mmDestaques.Text);

    if dtIniCulto.Value <> 0 then
    begin
      LDtIniC := Trunc(dtIniCulto.Value);
      dmDados.qrDestaques.ParamByName('P_DT_CULTO_INI').AsDate := LDtIniC;
    end;
    if dtFimCulto.Value <> 0 then
    begin
      LDtFimC := Trunc(dtFimCulto.Value);
      dmDados.qrDestaques.ParamByName('P_DT_CULTO_FIM').AsDate := LDtFimC;
    end;
    if dtIniCad.Value <> 0 then
    begin
      LDtIniCad := Trunc(dtIniCad.Value);
      dmDados.qrDestaques.ParamByName('P_DT_CAD_INI').AsDate := LDtIniCad;
    end;
    if dtFimCad.Value <> 0 then
    begin
      LDtFimCad := Trunc(dtFimCad.Value);
      dmDados.qrDestaques.ParamByName('P_DT_CAD_FIM').AsDate := LDtFimCad;
    end;

    dmDados.qrDestaques.Open;
    ModalResult := mrOk;
  except
    on E: Exception do
    begin
      dmDados.qrDestaques.SQLWhere.Clear;
      dmDados.qrDestaques.SQL.Text := BASE_SQL + ORDER_SQL;
      try
        dmDados.qrDestaques.Open;
      except
      end;
      WebErro('Erro ao aplicar filtros de consulta: ' + E.Message, 'Filtro de Destaques');
    end;
  end;
end;

end.
