object FormCadDestaque: TFormCadDestaque
  Left = 287
  Top = 167
  BorderStyle = bsDialog
  Caption = 'Anota'#231#245'es dos Destaques do Culto'
  ClientHeight = 762
  ClientWidth = 1247
  Color = 2892321
  Font.Charset = DEFAULT_CHARSET
  Font.Color = 15923448
  Font.Height = -12
  Font.Name = 'Inter'
  Font.Style = []
  KeyPreview = True
  OldCreateOrder = True
  Position = poScreenCenter
  OnClose = FormClose
  OnKeyDown = FormKeyDown
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlHeader: TWebPanel
    Left = 0
    Top = 0
    Width = 1247
    Height = 65
    Align = alTop
    Color = 2694942
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 15923448
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 0
    PanelRole = wprTopHeader
    DesignSize = (
      1247
      65)
    object lblTituloForm: TWebLabel
      Left = 24
      Top = 12
      Width = 282
      Height = 21
      Caption = 'ANOTA'#199#213'ES DO CULTO (DESTAQUES)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 16356285
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object lblSubTitulo: TWebLabel
      Left = 24
      Top = 36
      Width = 472
      Height = 15
      Caption = 
        'Selecione um snippet de culto ou anote livremente os principais ' +
        'destaques do culto atual.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 13207672
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object btnGerenciarSnippets: TWebButton
      Left = 1043
      Top = 12
      Width = 180
      Height = 40
      Anchors = [akTop, akRight]
      ButtonStyle = wbsDarkSlate
      Caption = 'Gerenciar Snippets...'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 15923448
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnGerenciarSnippetsClick
    end
  end
  object pnlCorpo: TWebPanel
    Left = 0
    Top = 65
    Width = 1247
    Height = 637
    Align = alClient
    Color = 2892321
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 15923448
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 1
    PanelRole = wprSurface
    DesignSize = (
      1247
      637)
    object lblSnippets: TWebLabel
      Left = 24
      Top = 22
      Width = 105
      Height = 15
      Caption = 'Snippets de Cultos:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 15923448
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object lblSubSnippet: TWebLabel
      Left = 456
      Top = 22
      Width = 360
      Height = 13
      Caption = 
        '(Selecione um modelo para preencher os destaques automaticamente' +
        ')'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 13207672
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object lblCampoTitulo: TWebLabel
      Left = 24
      Top = 64
      Width = 84
      Height = 15
      Caption = 'T'#237'tulo do Culto:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 16640395
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object lblCampoPregador: TWebLabel
      Left = 440
      Top = 64
      Width = 108
      Height = 15
      Caption = 'Pregador / Obreiro:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 16356285
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object lblCampoDestaques: TWebLabel
      Left = 24
      Top = 124
      Width = 132
      Height = 15
      Caption = 'Destaques e Anota'#231#245'es:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 16640395
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object lblAtalhosVSCode: TWebLabel
      Left = 175
      Top = 124
      Width = 665
      Height = 13
      Cursor = crHandPoint
      Anchors = [akLeft, akTop, akRight]
      Caption = 
        'Atalhos VS Code: [Ctrl+D] Multi-Cursor  |  [Alt+Seta] Mover  |  ' +
        '[Shift+Alt+Seta] Duplicar  |  [Ctrl+B] Negrito  |  [Ctrl+F] Localizar' +
        '  |  [Clique aqui p/ ver todos]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 16640395
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      LabelStyle = wlsCustom
      OnClick = lblAtalhosVSCodeClick
    end
    object WebLabel1: TWebLabel
      Left = 877
      Top = 22
      Width = 64
      Height = 15
      Caption = 'Tam. Fonte:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 15923448
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object cboSnippets: TWebComboBox
      Left = 148
      Top = 18
      Width = 296
      Height = 23
      Style = csDropDownList
      Color = 3549736
      Ctl3D = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 15923448
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ItemHeight = 15
      ParentCtl3D = False
      ParentFont = False
      TabOrder = 0
      OnChange = cboSnippetsChange
    end
    object IB_EditTitulo: TWebIBEdit
      Left = 24
      Top = 84
      Width = 396
      Height = 25
      DataField = 'TITULO'
      DataSource = dsDestaque
      Color = 3549736
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 15923448
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentBackground = False
      TabOrder = 1
    end
    object IB_EditPregador: TWebIBEdit
      Left = 440
      Top = 84
      Width = 783
      Height = 25
      DataField = 'PREGADOR'
      DataSource = dsDestaque
      Anchors = [akLeft, akTop, akRight]
      Color = 3549736
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 15923448
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentBackground = False
      TabOrder = 2
    end
    object IB_MemoDestaques: TWebIBMemo
      Left = 24
      Top = 144
      Width = 1199
      Height = 475
      DataField = 'DESCRICAO'
      DataSource = dsDestaque
      Anchors = [akLeft, akTop, akRight, akBottom]
      Color = 3549736
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 15923448
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentBackground = False
      TabOrder = 4
      AutoSize = False
      ScrollBars = ssVertical
    end
    object edtTamFonte: TWebEdit
      Left = 952
      Top = 19
      Width = 97
      Height = 21
      Color = 3549736
      Ctl3D = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 15923448
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentCtl3D = False
      ParentFont = False
      TabOrder = 3
      OnEnter = edtTamFonteEnter
      OnExit = edtTamFonteExit
    end
  end
  object pnlRodape: TWebPanel
    Left = 0
    Top = 702
    Width = 1247
    Height = 60
    Align = alBottom
    Color = 2694942
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 15923448
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 2
    PanelRole = wprToolbar
    DesignSize = (
      1247
      60)
    object lblStatusArquivo: TWebLabel
      Left = 24
      Top = 22
      Width = 181
      Height = 15
      Caption = 'Pronto para edi'#231#227'o dos destaques.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 13207672
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object btnSalvar: TWebButton
      Left = 923
      Top = 12
      Width = 150
      Height = 36
      Anchors = [akTop, akRight]
      ButtonStyle = wbsSuccess
      Caption = 'Salvar e Gerar TXT'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGreen
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnSalvarClick
    end
    object btnCancelar: TWebButton
      Left = 1083
      Top = 12
      Width = 140
      Height = 36
      Anchors = [akTop, akRight]
      ButtonStyle = wbsDarkSlate
      Cancel = True
      Caption = 'Fechar Aba'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 15923448
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnCancelarClick
    end
  end
  object qrDestaque: TIB_Query
    IB_Connection = dmDados.cnMestre
    IB_Transaction = dmDados.IB_Transaction1
    SQL.Strings = (
      
        'SELECT ID_DESTAQUE, TITULO, PREGADOR, DESCRICAO, DATA_CULTO, DAT' +
        'A_CADASTRO, ARQUIVO_TXT'
      'FROM DESTAQUES'
      'WHERE ID_DESTAQUE = :P_ID')
    GeneratorLinks.Strings = (
      'DESTAQUES.ID_DESTAQUE=GEN_DESTAQUES_ID')
    KeyLinks.Strings = (
      'DESTAQUES.ID_DESTAQUE')
    KeyRelation = 'DESTAQUES'
    RequestLive = True
    Left = 620
    Top = 72
  end
  object dsDestaque: TIB_DataSource
    Dataset = qrDestaque
    Left = 668
    Top = 72
  end
  object qSnippetsCultos: TIB_Query
    IB_Connection = dmDados.cnMestre
    IB_Transaction = dmDados.IB_Transaction1
    SQL.Strings = (
      'SELECT ID_SNIPPET, TITULO, PREFIXO, CONTEUDO, DESCRICAO'
      'FROM SNIPPETS_CULTOS'
      'ORDER BY ID_SNIPPET')
    KeyLinks.Strings = (
      'SNIPPETS_CULTOS.ID_SNIPPET')
    KeyRelation = 'SNIPPETS_CULTOS'
    Left = 720
    Top = 72
  end
  object dsSnippetsCultos: TIB_DataSource
    Dataset = qSnippetsCultos
    Left = 768
    Top = 72
  end
end
