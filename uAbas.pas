unit uAbas;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, Menus, uWebTabBar;

type
  TItemAba = class
  public
    TabSheet: TTabSheet;
    FormInstancia: TForm;
    FormClass: TFormClass;
    Titulo: string;
    Chave: string;
  end;

  TGerenciadorAbas = class
  private
    FPageControl: TPageControl;
    FTabPrincipal: TTabSheet;
    FWebTabBar: TWebTabBar;
    FListaAbas: TList;
    FPopupMenu: TPopupMenu;
    FMenuFecharAba: TMenuItem;
    FMenuFecharOutras: TMenuItem;
    FMenuFecharTodas: TMenuItem;
    FSubTabPopupIndex: Integer;
    FFinalizando: Boolean;
    FOldAppOnMessage: TMessageEvent;

    procedure OnWebTabClose(Sender: TObject; ATabIndex: Integer);
    procedure OnWebTabChange(Sender: TObject);
    procedure OnPopupMenu(Sender: TObject);
    procedure MenuFecharAbaClick(Sender: TObject);
    procedure MenuFecharOutrasClick(Sender: TObject);
    procedure MenuFecharTodasClick(Sender: TObject);
    procedure AppOnMessage(var Msg: TMsg; var Handled: Boolean);

    function ObterActivePageIndex: Integer;
    function ObterItemPorIndex(AIndex: Integer): TItemAba;
    function ObterItemPorForm(AForm: TForm): TItemAba;
    function ObterItemPorClasse(AFormClass: TFormClass): TItemAba;
    function ObterItemPorChave(const AChave: string): TItemAba;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Inicializar(APageControl: TPageControl; ATabPrincipal: TTabSheet);
    procedure Finalizar;
    function AbrirAba(AFormClass: TFormClass; const ATitulo: string; out AForm: TForm): TTabSheet;
    function AbrirAbaMultipla(AFormClass: TFormClass; const ATitulo, AChave: string; out AForm: TForm): TTabSheet;
    procedure AtualizarAbaDoForm(AForm: TForm; const ANovoTitulo: string; const ANovaChave: string = '');
    procedure FecharAba(AIndex: Integer);
    procedure FecharAbaAtiva;
    procedure FecharAbaDoForm(AForm: TForm);
    procedure FecharAbaPorChave(const AChave: string);
    procedure FecharOutrasAbas(AIndexManter: Integer);
    procedure FecharTodasAbas;

    property PageControl: TPageControl read FPageControl;
    property TabPrincipal: TTabSheet read FTabPrincipal;
    property WebTabBar: TWebTabBar read FWebTabBar;
  end;

var
  GerenciadorAbas: TGerenciadorAbas;

function GerenciadorAbasAtivo: Boolean;

implementation

uses
  uFormHinos,
  uFormBibliaMens,
  uFormMaterias,
  uFormDestaques,
  uFormConfiguracoes,
  uFormAgendaCulto,
  uFormVisualizadorImagens,
  uWebButton;

{ TGerenciadorAbas }

constructor TGerenciadorAbas.Create;
begin
  inherited Create;
  FListaAbas := TList.Create;
  FSubTabPopupIndex := -1;
  FFinalizando := False;

  FPopupMenu := TPopupMenu.Create(nil);
  FPopupMenu.OnPopup := OnPopupMenu;

  FMenuFecharAba := TMenuItem.Create(FPopupMenu);
  FMenuFecharAba.Caption := 'Fechar Aba (Ctrl+W)';
  FMenuFecharAba.ShortCut := ShortCut(Ord('W'), [ssCtrl]);
  FMenuFecharAba.OnClick := MenuFecharAbaClick;
  FPopupMenu.Items.Add(FMenuFecharAba);

  FMenuFecharOutras := TMenuItem.Create(FPopupMenu);
  FMenuFecharOutras.Caption := 'Fechar Outras Abas';
  FMenuFecharOutras.OnClick := MenuFecharOutrasClick;
  FPopupMenu.Items.Add(FMenuFecharOutras);

  FMenuFecharTodas := TMenuItem.Create(FPopupMenu);
  FMenuFecharTodas.Caption := 'Fechar Todas as Abas Abertas';
  FMenuFecharTodas.OnClick := MenuFecharTodasClick;
  FPopupMenu.Items.Add(FMenuFecharTodas);
end;

destructor TGerenciadorAbas.Destroy;
begin
  Finalizar;
  FListaAbas.Free;
  FListaAbas := nil;
  FPopupMenu.Free;
  FPopupMenu := nil;
  inherited Destroy;
end;

procedure TGerenciadorAbas.Finalizar;
var
  MsgHandler: TMessageEvent;
begin
  if FFinalizando then Exit;
  FFinalizando := True;
  try
    MsgHandler := AppOnMessage;
    if (Application <> nil) and
       (TMethod(Application.OnMessage).Code = TMethod(MsgHandler).Code) and
       (TMethod(Application.OnMessage).Data = TMethod(MsgHandler).Data) then
      Application.OnMessage := FOldAppOnMessage;
    FOldAppOnMessage := nil;

    if FPageControl <> nil then
      FecharTodasAbas;
  except
  end;
  FPageControl := nil;
  FTabPrincipal := nil;
  FWebTabBar := nil;
end;

function TGerenciadorAbas.ObterActivePageIndex: Integer;
begin
  Result := 0;
  if (FPageControl <> nil) and (FPageControl.ActivePage <> nil) then
    Result := FPageControl.ActivePage.PageIndex;
end;

procedure TGerenciadorAbas.Inicializar(APageControl: TPageControl; ATabPrincipal: TTabSheet);
var
  i: Integer;
  MsgHandler: TMessageEvent;
begin
  FFinalizando := False;
  FPageControl := APageControl;
  FTabPrincipal := ATabPrincipal;
  FWebTabBar := nil;
  MsgHandler := AppOnMessage;
  if (Application <> nil) and
     ((TMethod(Application.OnMessage).Code <> TMethod(MsgHandler).Code) or
      (TMethod(Application.OnMessage).Data <> TMethod(MsgHandler).Data)) then
    FOldAppOnMessage := Application.OnMessage;
  Application.OnMessage := AppOnMessage;

  if FPageControl <> nil then
  begin
    FPageControl.Font.Name := ObterNomeFonte;
    FPageControl.Font.Size := 9;
    FPageControl.Style := tsFlatButtons;

    if FTabPrincipal <> nil then
    begin
      FTabPrincipal.Font.Name := ObterNomeFonte;
      FTabPrincipal.Caption := 'Painel Principal';
      FTabPrincipal.TabVisible := False;
      FPageControl.ActivePage := FTabPrincipal;
    end;

    { Procura se ja existe um componente TWebTabBar no formulario vinculado a este PageControl }
    if (FWebTabBar = nil) and (FPageControl.Owner <> nil) then
    begin
      for i := 0 to FPageControl.Owner.ComponentCount - 1 do
      begin
        if (FPageControl.Owner.Components[i] is TWebTabBar) and
           (TWebTabBar(FPageControl.Owner.Components[i]).PageControl = FPageControl) then
        begin
          FWebTabBar := TWebTabBar(FPageControl.Owner.Components[i]);
          Break;
        end;
      end;
    end;

    { Caso nao tenha sido adicionado no DFM, cria dinamicamente como fallback }
    if FWebTabBar = nil then
    begin
      FWebTabBar := TWebTabBar.Create(FPageControl.Owner);
      FWebTabBar.Parent := FPageControl.Parent;
      FWebTabBar.Top := FPageControl.Top - 1;
      FWebTabBar.Align := alTop;
      FWebTabBar.Height := 42;
      FWebTabBar.AllowCloseTabs := True;
      FWebTabBar.PageControl := FPageControl;
    end;

    FWebTabBar.OnTabClose := OnWebTabClose;
    FWebTabBar.OnTabChange := OnWebTabChange;
    FWebTabBar.PopupMenu := FPopupMenu;
    FWebTabBar.SyncTabs;
    FWebTabBar.ActivateTab(0);
  end;
end;

procedure TGerenciadorAbas.OnWebTabClose(Sender: TObject; ATabIndex: Integer);
begin
  FecharAba(ATabIndex);
end;

procedure TGerenciadorAbas.OnPopupMenu(Sender: TObject);
begin
  if FWebTabBar <> nil then
    FSubTabPopupIndex := FWebTabBar.PopupTabIndex
  else
    FSubTabPopupIndex := ObterActivePageIndex;

  if FSubTabPopupIndex < 0 then
    FSubTabPopupIndex := ObterActivePageIndex;

  FMenuFecharAba.Enabled := (FSubTabPopupIndex > 0);
  FMenuFecharOutras.Enabled := (FPageControl <> nil) and (FPageControl.PageCount > 2) and (FSubTabPopupIndex > 0);
  FMenuFecharTodas.Enabled := (FPageControl <> nil) and (FPageControl.PageCount > 1);
end;

procedure TGerenciadorAbas.OnWebTabChange(Sender: TObject);
var
  i: Integer;
  Item: TItemAba;
  ActiveSheet: TTabSheet;
begin
  if (FPageControl = nil) or (FPageControl.ActivePage = nil) then Exit;

  ActiveSheet := FPageControl.ActivePage;

  { Realinha e foca o form da aba ativa sem alternar Form.Visible repetidamente }
  for i := 0 to FListaAbas.Count - 1 do
  begin
    Item := TItemAba(FListaAbas[i]);
    if (Item <> nil) and (Item.FormInstancia <> nil) and (Item.TabSheet = ActiveSheet) then
    begin
      Item.TabSheet.Realign;
      Item.FormInstancia.Realign;
      if Assigned(Item.FormInstancia.OnResize) then
        Item.FormInstancia.OnResize(Item.FormInstancia);
      if Item.FormInstancia.HandleAllocated then
        RedrawWindow(Item.FormInstancia.Handle, nil, 0, RDW_INVALIDATE or RDW_ALLCHILDREN);
      if Item.FormInstancia.CanFocus then
        Item.FormInstancia.SetFocus;
    end;
  end;
end;

function TGerenciadorAbas.ObterItemPorIndex(AIndex: Integer): TItemAba;
var
  i: Integer;
  Sheet: TTabSheet;
begin
  Result := nil;
  if (FPageControl = nil) or (AIndex < 0) or (AIndex >= FPageControl.PageCount) then
    Exit;

  Sheet := FPageControl.Pages[AIndex];
  for i := 0 to FListaAbas.Count - 1 do
  begin
    if TItemAba(FListaAbas[i]).TabSheet = Sheet then
    begin
      Result := TItemAba(FListaAbas[i]);
      Exit;
    end;
  end;
end;

function TGerenciadorAbas.ObterItemPorForm(AForm: TForm): TItemAba;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to FListaAbas.Count - 1 do
  begin
    if TItemAba(FListaAbas[i]).FormInstancia = AForm then
    begin
      Result := TItemAba(FListaAbas[i]);
      Exit;
    end;
  end;
end;

function TGerenciadorAbas.ObterItemPorClasse(AFormClass: TFormClass): TItemAba;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to FListaAbas.Count - 1 do
  begin
    if TItemAba(FListaAbas[i]).FormClass = AFormClass then
    begin
      Result := TItemAba(FListaAbas[i]);
      Exit;
    end;
  end;
end;

function TGerenciadorAbas.ObterItemPorChave(const AChave: string): TItemAba;
var
  i: Integer;
begin
  Result := nil;
  if AChave = '' then Exit;
  for i := 0 to FListaAbas.Count - 1 do
  begin
    if SameText(TItemAba(FListaAbas[i]).Chave, AChave) then
    begin
      Result := TItemAba(FListaAbas[i]);
      Exit;
    end;
  end;
end;

function TGerenciadorAbas.AbrirAbaMultipla(AFormClass: TFormClass; const ATitulo, AChave: string; out AForm: TForm): TTabSheet;
var
  ItemExistente: TItemAba;
  NovoItem: TItemAba;
  Sheet: TTabSheet;
begin
  AForm := nil;
  Result := nil;
  if FPageControl = nil then Exit;

  { 1. Se possui Chave unica (ex: DESTAQUE_10), foca na aba caso ja esteja aberta }
  if AChave <> '' then
  begin
    ItemExistente := ObterItemPorChave(AChave);
    if (ItemExistente <> nil) and (ItemExistente.FormInstancia <> nil) then
    begin
      if FWebTabBar <> nil then
        FWebTabBar.ActivateTab(ItemExistente.TabSheet.PageIndex)
      else
        FPageControl.ActivePage := ItemExistente.TabSheet;
      AForm := ItemExistente.FormInstancia;
      if AForm.CanFocus then AForm.SetFocus;
      Result := ItemExistente.TabSheet;
      Exit;
    end;
  end;

  { 2. Cria nova TTabSheet independente (estilo Notepad Windows 11) }
  Sheet := TTabSheet.Create(FPageControl);
  Sheet.PageControl := FPageControl;
  Sheet.Font.Name := ObterNomeFonte;
  Sheet.Caption := ATitulo;
  Sheet.TabVisible := False;

  { 3. Cria nova instancia dinamica do Form embutido na aba }
  AForm := AFormClass.Create(Sheet);
  AForm.AutoScroll := False;
  AForm.HorzScrollBar.Visible := False;
  AForm.VertScrollBar.Visible := False;
  AForm.BorderStyle := bsNone;
  AForm.Parent := Sheet;
  AForm.Align := alClient;
  AForm.Visible := True;
  AForm.Realign;
  if Assigned(AForm.OnResize) then
    AForm.OnResize(AForm);

  { 4. Registra o item na lista de abas }
  NovoItem := TItemAba.Create;
  NovoItem.TabSheet := Sheet;
  NovoItem.FormInstancia := AForm;
  NovoItem.FormClass := AFormClass;
  NovoItem.Titulo := ATitulo;
  NovoItem.Chave := AChave;
  FListaAbas.Add(NovoItem);

  if FWebTabBar <> nil then
  begin
    FWebTabBar.SyncTabs;
    FWebTabBar.ActivateTab(Sheet.PageIndex);
  end
  else
    FPageControl.ActivePage := Sheet;

  if AForm.CanFocus then AForm.SetFocus;
  Result := Sheet;
end;

procedure TGerenciadorAbas.AtualizarAbaDoForm(AForm: TForm; const ANovoTitulo: string; const ANovaChave: string = '');
var
  Item: TItemAba;
begin
  Item := ObterItemPorForm(AForm);
  if Item <> nil then
  begin
    if ANovoTitulo <> '' then
    begin
      Item.Titulo := ANovoTitulo;
      if Item.TabSheet <> nil then
        Item.TabSheet.Caption := ANovoTitulo;
    end;
    if ANovaChave <> '' then
      Item.Chave := ANovaChave;
    if FWebTabBar <> nil then
    begin
      FWebTabBar.SyncTabs;
      FWebTabBar.Invalidate;
    end;
  end;
end;

function TGerenciadorAbas.AbrirAba(AFormClass: TFormClass; const ATitulo: string; out AForm: TForm): TTabSheet;
var
  ItemExistente: TItemAba;
  NovoItem: TItemAba;
  Sheet: TTabSheet;
begin
  AForm := nil;
  Result := nil;
  if FPageControl = nil then Exit;

  { 1. Verifica se formulario ja esta aberto em alguma aba }
  ItemExistente := ObterItemPorClasse(AFormClass);
  if (ItemExistente <> nil) and (ItemExistente.FormInstancia <> nil) then
  begin
    if FWebTabBar <> nil then
      FWebTabBar.ActivateTab(ItemExistente.TabSheet.PageIndex)
    else
      FPageControl.ActivePage := ItemExistente.TabSheet;
    AForm := ItemExistente.FormInstancia;
    if AForm.CanFocus then AForm.SetFocus;
    Result := ItemExistente.TabSheet;
    Exit;
  end;

  { 2. Cria nova TTabSheet sem cabecalho Win32 nativo }
  Sheet := TTabSheet.Create(FPageControl);
  Sheet.PageControl := FPageControl;
  Sheet.Font.Name := ObterNomeFonte;
  Sheet.Caption := ATitulo;
  Sheet.TabVisible := False;

  { 3. Cria a instancia do Form filho embutido na aba ocupando 100% }
  AForm := AFormClass.Create(Sheet);
  AForm.AutoScroll := False;
  AForm.HorzScrollBar.Visible := False;
  AForm.VertScrollBar.Visible := False;
  AForm.BorderStyle := bsNone;
  AForm.Parent := Sheet;
  AForm.Align := alClient;
  AForm.Visible := True;
  AForm.Realign;
  if Assigned(AForm.OnResize) then
    AForm.OnResize(AForm);

  { 4. Sincroniza as variaveis globais dos modulos caso existam }
  if AForm is TFormHinos then FormHinos := TFormHinos(AForm)
  else if AForm is TFormBibliaMens then FormBibliaMens := TFormBibliaMens(AForm)
  else if AForm is TFormMaterias then FormMaterias := TFormMaterias(AForm)
  else if AForm is TFormDestaques then FormDestaques := TFormDestaques(AForm)
  else if AForm is TFormConfiguracoes then FormConfiguracoes := TFormConfiguracoes(AForm)
  else if AForm is TFormAgendaCulto then FormAgendaCulto := TFormAgendaCulto(AForm)
  else if AForm is TFormVisualizadorImagens then FormVisualizadorImagens := TFormVisualizadorImagens(AForm);

  { 5. Registra o item na lista de abas }
  NovoItem := TItemAba.Create;
  NovoItem.TabSheet := Sheet;
  NovoItem.FormInstancia := AForm;
  NovoItem.FormClass := AFormClass;
  NovoItem.Titulo := ATitulo;
  FListaAbas.Add(NovoItem);

  if FWebTabBar <> nil then
  begin
    FWebTabBar.SyncTabs;
    FWebTabBar.ActivateTab(Sheet.PageIndex);
  end
  else
    FPageControl.ActivePage := Sheet;

  if AForm.CanFocus then AForm.SetFocus;
  Result := Sheet;
end;

procedure TGerenciadorAbas.FecharAba(AIndex: Integer);
var
  Item: TItemAba;
  Frm: TForm;
  Sheet: TTabSheet;
  NovoIndex: Integer;
begin
  if (FPageControl = nil) or (AIndex <= 0) or (AIndex >= FPageControl.PageCount) then
    Exit;

  Item := ObterItemPorIndex(AIndex);
  if Item <> nil then
  begin
    Frm := Item.FormInstancia;
    Sheet := Item.TabSheet;

    if (not FFinalizando) and (Frm <> nil) and (not Frm.CloseQuery) then
      Exit;

    if Frm is TFormHinos then FormHinos := nil
    else if Frm is TFormBibliaMens then FormBibliaMens := nil
    else if Frm is TFormMaterias then FormMaterias := nil
    else if Frm is TFormDestaques then FormDestaques := nil
    else if Frm is TFormConfiguracoes then FormConfiguracoes := nil
    else if Frm is TFormAgendaCulto then FormAgendaCulto := nil
    else if Frm is TFormVisualizadorImagens then FormVisualizadorImagens := nil;

    FListaAbas.Remove(Item);
    Item.Free;

    if Frm <> nil then
    begin
      Frm.OnCloseQuery := nil;
      Frm.OnClose := nil;
      Frm.OnActivate := nil;
      Frm.OnDeactivate := nil;
      try
        Frm.Free;
      except
      end;
    end;

    NovoIndex := AIndex - 1;
    if NovoIndex < 0 then NovoIndex := 0;

    if Sheet <> nil then
    begin
      if FFinalizando then
      begin
        try
          Sheet.Free;
        except
        end;
      end
      else
      begin
        Sheet.PageControl := nil;
        Sheet.Free;
      end;
    end;

    if (not FFinalizando) and (FPageControl <> nil) and (FPageControl.PageCount > 0) then
    begin
      if NovoIndex >= FPageControl.PageCount then
        NovoIndex := 0;
      if FWebTabBar <> nil then
      begin
        FWebTabBar.SyncTabs;
        FWebTabBar.ActivateTab(NovoIndex);
      end
      else
        FPageControl.ActivePage := FPageControl.Pages[NovoIndex];
    end;
  end;
end;

procedure TGerenciadorAbas.FecharAbaAtiva;
begin
  if FPageControl <> nil then
    FecharAba(ObterActivePageIndex);
end;

procedure TGerenciadorAbas.FecharAbaDoForm(AForm: TForm);
var
  Item: TItemAba;
begin
  Item := ObterItemPorForm(AForm);
  if Item <> nil then
    FecharAba(Item.TabSheet.PageIndex);
end;

procedure TGerenciadorAbas.FecharAbaPorChave(const AChave: string);
var
  Item: TItemAba;
begin
  if Trim(AChave) = '' then Exit;
  Item := ObterItemPorChave(AChave);
  if (Item <> nil) and (Item.TabSheet <> nil) then
    FecharAba(Item.TabSheet.PageIndex);
end;

procedure TGerenciadorAbas.FecharOutrasAbas(AIndexManter: Integer);
var
  i: Integer;
begin
  if FPageControl = nil then Exit;
  for i := FPageControl.PageCount - 1 downto 1 do
  begin
    if i <> AIndexManter then
      FecharAba(i);
  end;
end;

procedure TGerenciadorAbas.FecharTodasAbas;
var
  i: Integer;
begin
  if FPageControl = nil then Exit;
  for i := FPageControl.PageCount - 1 downto 1 do
    FecharAba(i);
end;

procedure TGerenciadorAbas.MenuFecharAbaClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := FSubTabPopupIndex;
  FSubTabPopupIndex := -1;
  if Idx > 0 then
    FecharAba(Idx)
  else
    FecharAbaAtiva;
end;

procedure TGerenciadorAbas.MenuFecharOutrasClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := FSubTabPopupIndex;
  FSubTabPopupIndex := -1;
  if Idx > 0 then
    FecharOutrasAbas(Idx)
  else if FPageControl <> nil then
    FecharOutrasAbas(ObterActivePageIndex);
end;

procedure TGerenciadorAbas.MenuFecharTodasClick(Sender: TObject);
begin
  FSubTabPopupIndex := -1;
  FecharTodasAbas;
end;

type
  THackTabForm = class(TForm)
  public
    property OnKeyDown;
  end;

procedure TGerenciadorAbas.AppOnMessage(var Msg: TMsg; var Handled: Boolean);
var
  Item: TItemAba;
  K: Word;
begin
  if (Msg.message = WM_KEYDOWN) and (Msg.wParam = Ord('W')) and
     (GetKeyState(VK_CONTROL) < 0) and (GetKeyState(VK_MENU) >= 0) then
  begin
    if (FPageControl <> nil) and (FPageControl.Owner <> nil) and
       (Screen.ActiveForm = FPageControl.Owner) and
       (ObterActivePageIndex > 0) then
    begin
      FecharAbaAtiva;
      Handled := True;
    end;
  end
  else if (Msg.message = WM_KEYDOWN) and (Msg.wParam = Ord('S')) and
     (GetKeyState(VK_CONTROL) < 0) and (GetKeyState(VK_MENU) >= 0) and
     (GetKeyState(VK_SHIFT) >= 0) then
  begin
    if (FPageControl <> nil) and (FPageControl.Owner <> nil) and
       (Screen.ActiveForm = FPageControl.Owner) and
       (ObterActivePageIndex > 0) then
    begin
      Item := ObterItemPorIndex(ObterActivePageIndex);
      if (Item <> nil) and (Item.FormInstancia <> nil) and
         Assigned(THackTabForm(Item.FormInstancia).OnKeyDown) then
      begin
        K := Ord('S');
        THackTabForm(Item.FormInstancia).OnKeyDown(Item.FormInstancia, K, [ssCtrl]);
        if K = 0 then
          Handled := True;
      end;
    end;
  end;
  if (not Handled) and Assigned(FOldAppOnMessage) then
    FOldAppOnMessage(Msg, Handled);
end;

var
  G_AbasFinalized: Boolean = False;

function GerenciadorAbasAtivo: Boolean;
begin
  Result := (GerenciadorAbas <> nil) and (not G_AbasFinalized);
end;

initialization
  GerenciadorAbas := TGerenciadorAbas.Create;

finalization
  G_AbasFinalized := True;
  FreeAndNil(GerenciadorAbas);

end.
