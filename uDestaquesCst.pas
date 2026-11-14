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
    sSqlWhere, sSqlDestaques : string;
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
begin
  dmDados.qrDestaques.Close;
  sSqlWhere := '';
  sSqlDestaques := dmDados.qrDestaques.SQL.Text;
  dmDados.qrDestaques.SQL.Clear;

  if (Trim(edtTitulo.Text) <> '') then
  begin
    sSqlWhere := ' AND DESTAQUES.TITULO LIKE ''%'+Trim(edtTitulo.Text)+'%'' ';
  end;

  if (Trim(edtPregador.Text) <> '') then
  begin
    sSqlWhere := sSqlWhere + ' AND DESTAQUES.PREGADOR LIKE ''%'+Trim(edtPregador.Text)+'%'' ';
  end;

  if (Trim(mmDestaques.Text) <> '') then
  begin
    sSqlWhere := sSqlWhere + ' AND DESTAQUES.DESCRICAO LIKE ''%'+Trim(mmDestaques.Text)+'%'' ';
  end;

  if (dtIniCulto.Value <> 0) and (dtFimCulto.Value = 0) then
    sSqlWhere := sSqlWhere + ' AND DESTAQUES.DATA_CULTO >= '+DateToStr(dtIniCulto.Value)+
                             ' AND DESTAQUES.DATA_CULTO <= CURRENT_DATE '
  else
  if (dtIniCulto.Value = 0) and (dtFimCulto.Value <> 0) then
    sSqlWhere := sSqlWhere + ' AND DESTAQUES.DATA_CULTO >= CURRENT_DATE '+
                             ' AND DESTAQUES.DATA_CULTO <= '+DateToStr(dtFimCulto.Value)
  else
  if (dtIniCulto.Value <> 0) and (dtFimCulto.Value <> 0) then
    sSqlWhere := sSqlWhere + ' AND DESTAQUES.DATA_CULTO >= '+DateToStr(dtIniCulto.Value)+
                             ' AND DESTAQUES.DATA_CULTO <= '+DateToStr(dtFimCulto.Value);

  if (dtIniCad.Value <> 0) and (dtFimCad.Value = 0) then
    sSqlWhere := sSqlWhere + ' AND DESTAQUES.DATA_CADASTRO >= '+DateToStr(dtIniCad.Value)+
                             ' AND DESTAQUES.DATA_CADASTRO <= CURRENT_DATE '
  else
  if (dtIniCad.Value = 0) and (dtFimCad.Value <> 0) then
    sSqlWhere := sSqlWhere + ' AND DESTAQUES.DATA_CADASTRO >= CURRENT_DATE '+
                             ' AND DESTAQUES.DATA_CADASTRO <= '+DateToStr(dtFimCad.Value)
  else
  if (dtIniCad.Value <> 0) and (dtFimCad.Value <> 0) then
    sSqlWhere := sSqlWhere + ' AND DESTAQUES.DATA_CADASTRO >= '+DateToStr(dtIniCad.Value)+
                             ' AND DESTAQUES.DATA_CADASTRO <= '+DateToStr(dtFimCad.Value);
  dmDados.qrDestaques.SQL.Text := sSqlDestaques;
  if (Trim(sSqlWhere) <> '') then
  begin
    dmDados.qrDestaques.SQL.Text := sSqlDestaques;
    dmDados.qrDestaques.SQLWhere.Add(sSqlWhere);
  end
  else
    dmDados.qrDestaques.SQL.Text := sSqlDestaques;

  dmDados.qrDestaques.Open;

  Close;
end;

end.
