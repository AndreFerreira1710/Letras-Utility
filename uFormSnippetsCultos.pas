unit uFormSnippetsCultos;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Grids, IB_Components, IB_Access, IB_Controls, IB_Grid,
  Mask, uWebButton, uWebLabel, uWebPanel, uWebGrid, uWebInput;

type
  TFormSnippetsCultos = class(TForm)
    pnlHeader: TWebPanel;
    lblTituloForm: TWebLabel;
    lblSubTitulo: TWebLabel;
    btnNovoSnippet: TWebButton;
    pnlCorpo: TWebPanel;
    grdSnippets: TWebGrid;
    pnlLateral: TWebPanel;
    lblCampoTitulo: TWebLabel;
    lblCampoPrefixo: TWebLabel;
    lblCampoConteudo: TWebLabel;
    IB_EditTitulo: TWebIBEdit;
    IB_EditPrefixo: TWebIBEdit;
    IB_MemoConteudo: TWebIBMemo;
    pnlRodape: TWebPanel;
    btnExcluir: TWebButton;
    btnSalvar: TWebButton;
    btnFechar: TWebButton;
    qrSnippets: TIB_Query;
    dsSnippets: TIB_DataSource;
    procedure FormShow(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnNovoSnippetClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormSnippetsCultos: TFormSnippetsCultos;

implementation

uses udmDados, uWebDialog;

{$R *.dfm}

procedure TFormSnippetsCultos.FormShow(Sender: TObject);
begin
  qrSnippets.IB_Connection := dmDados.cnMestre;
  qrSnippets.IB_Transaction := dmDados.IB_Transaction1;
  if not qrSnippets.Active then
    qrSnippets.Open
  else
    qrSnippets.Refresh;
end;

procedure TFormSnippetsCultos.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_F2 then
  begin
    Key := 0;
    btnNovoSnippetClick(nil);
  end;
end;

procedure TFormSnippetsCultos.btnNovoSnippetClick(Sender: TObject);
begin
  if not qrSnippets.Active then
    qrSnippets.Open;

  if qrSnippets.State in [dssInsert, dssEdit] then
    qrSnippets.Post;

  qrSnippets.Insert;
  IB_EditTitulo.SetFocus;
end;

procedure TFormSnippetsCultos.btnSalvarClick(Sender: TObject);
begin
  if not qrSnippets.Active then Exit;

  IB_MemoConteudo.LimparMultiCursor;

  if Trim(qrSnippets.FieldByName('TITULO').AsString) = '' then
  begin
    WebAlerta('Por favor, informe o T'#237'tulo do Culto / Snippet.', 'Campo Obrigat'#243'rio');
    IB_EditTitulo.SetFocus;
    Exit;
  end;

  if (qrSnippets.State = dssInsert) and qrSnippets.FieldByName('ID_SNIPPET').IsNull then
    qrSnippets.FieldByName('ID_SNIPPET').AsInteger := dmDados.ObterProximoID('GEN_SNIPPETS_CULTOS_ID');

  if qrSnippets.State in [dssInsert, dssEdit] then
    qrSnippets.Post;

  dmDados.IB_Transaction1.CommitRetaining;
  WebSucesso('Snippet salvo com sucesso no banco de dados!', 'Snippet Salvo');
end;

procedure TFormSnippetsCultos.btnExcluirClick(Sender: TObject);
var
  Tit: string;
begin
  if not qrSnippets.Active or qrSnippets.IsEmpty then Exit;

  Tit := qrSnippets.FieldByName('TITULO').AsString;
  if WebConfirmarExclusao('Excluir Snippet de Culto?',
       'Deseja realmente excluir o snippet "' + Tit + '"?',
       'Sim, Excluir', 'Cancelar') then
  begin
    qrSnippets.Delete;
    dmDados.IB_Transaction1.CommitRetaining;
  end;
end;

procedure TFormSnippetsCultos.btnFecharClick(Sender: TObject);
begin
  IB_MemoConteudo.LimparMultiCursor;
  if qrSnippets.State in [dssInsert, dssEdit] then
    qrSnippets.Cancel;
  ModalResult := mrOk;
end;

end.
