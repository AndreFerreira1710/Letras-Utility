object FormBiblia: TFormBiblia
  Left = 180
  Top = 90
  Width = 1120
  Height = 720
  Caption = 'B'#237'blia Sagrada - Jo'#227'o Ferreira de Almeida Revista e Corrigida (ARC)'
  Color = 16579320
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Inter'
  Font.Style = []
  AutoScroll = False
  KeyPreview = True
  OldCreateOrder = False
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnKeyDown = FormKeyDown
  OnResize = FormResize
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlTop: TWebPanel
    Left = 0
    Top = 0
    Width = 1104
    Height = 56
    Align = alTop
    BevelOuter = bvNone
    Color = clWhite
    TabOrder = 0
    PanelRole = wprTopHeader
    DesignSize = (
      1104
      56)
    object lblTitulo: TWebLabel
      Left = 16
      Top = 10
      Width = 265
      Height = 20
      Caption = 'LEITURA B'#205'BLICA (ALMEIDA ARC)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -16
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblSubTitulo: TWebLabel
      Left = 16
      Top = 32
      Width = 278
      Height = 14
      Caption = 'Jo'#227'o Ferreira de Almeida Revista e Corrigida '#8226' 66 Livros'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
    end
    object lblBuscaRapida: TWebLabel
      Left = 316
      Top = 19
      Width = 82
      Height = 15
      Caption = 'Ref. / Palavra:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5587251
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object edtBuscaRapida: TWebEdit
      Left = 408
      Top = 16
      Width = 215
      Height = 23
      Hint = 'Ex: Sl 23:1, Jo 3:16, Gn 1:1 ou digite uma palavra'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 0
      OnKeyDown = edtBuscaRapidaKeyDown
    end
    object btnBuscarRapido: TWebButton
      Left = 632
      Top = 12
      Width = 88
      Height = 32
      Caption = 'Ir / Buscar'
      TabOrder = 1
      OnClick = btnBuscarRapidoClick
      ButtonStyle = wbsPrimary
    end
    object btnLimparBusca: TWebButton
      Left = 724
      Top = 12
      Width = 64
      Height = 32
      Caption = 'Cap.'
      Hint = 'Voltar para os vers'#237'culos do cap'#237'tulo selecionado'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 2
      OnClick = btnLimparBuscaClick
      ButtonStyle = wbsSecondary
    end
    object lblMonitor: TWebLabel
      Left = 804
      Top = 19
      Width = 36
      Height = 15
      Anchors = [akTop, akRight]
      Caption = 'Tel'#227'o:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5587251
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object cboMonitores: TWebComboBox
      Left = 710
      Top = 15
      Width = 140
      Height = 23
      Style = csDropDownList
      Anchors = [akTop, akRight]
      ItemHeight = 15
      TabOrder = 3
      OnChange = cboMonitoresChange
    end
    object btnEditarLayout: TWebButton
      Left = 858
      Top = 12
      Width = 136
      Height = 32
      Hint = 'Abrir Est'#250'dio de Camadas (Estilo Photoshop) para editar o layout da proje'#231#227'o [F4]'
      Anchors = [akTop, akRight]
      Caption = 'Editar Layout [F4]'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 4
      OnClick = btnEditarLayoutClick
      ButtonStyle = wbsWarning
    end
    object btnFecharExibicao: TWebButton
      Left = 1002
      Top = 12
      Width = 90
      Height = 32
      Anchors = [akTop, akRight]
      Caption = 'Parar [Esc]'
      TabOrder = 5
      OnClick = btnFecharExibicaoClick
      ButtonStyle = wbsDanger
    end
  end
  object pnlStudioDeck: TWebPanel
    Left = 0
    Top = 56
    Width = 1104
    Height = 236
    Align = alTop
    BevelOuter = bvNone
    Color = 16579320
    TabOrder = 1
    PanelRole = wprBackground
    object pnlMonitorPreview: TWebPanel
      Left = 14
      Top = 8
      Width = 435
      Height = 220
      BevelOuter = bvNone
      Color = clWhite
      PanelRole = wprCard
      CornerRadius = 10
      TabOrder = 0
      object pnlHeaderPreview: TWebPanel
        Left = 10
        Top = 8
        Width = 415
        Height = 24
        BevelOuter = bvNone
        Color = 1971222
        PanelRole = wprPlain
        TabOrder = 0
        object lblHeaderPreview: TWebLabel
          Left = 10
          Top = 4
          Width = 234
          Height = 15
          Caption = 'PREVIEW '#8212' VERS'#205'CULO SELECIONADO'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 8454016
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object pnlBoxPreview: TWebPanel
        Left = 10
        Top = 34
        Width = 415
        Height = 156
        BevelOuter = bvNone
        Color = 984839
        PanelRole = wprDarkPreview
        TabOrder = 1
        object imgPreview: TImage
          Left = 2
          Top = 2
          Width = 411
          Height = 152
          Align = alClient
          Center = True
          Proportional = True
          Stretch = True
          OnDblClick = btnProjetarClick
        end
      end
      object pnlFooterPreview: TWebPanel
        Left = 10
        Top = 192
        Width = 415
        Height = 22
        BevelOuter = bvNone
        Color = clWhite
        PanelRole = wprPlain
        TabOrder = 2
        object lblInfoPreview: TWebLabel
          Left = 4
          Top = 3
          Width = 186
          Height = 15
          Caption = 'Selecionado: Salmos 23:1 (ARC)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 15426341
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
    end
    object pnlCenterSwitcher: TWebPanel
      Left = 457
      Top = 8
      Width = 190
      Height = 220
      BevelOuter = bvNone
      Color = clWhite
      PanelRole = wprCard
      CornerRadius = 10
      TabOrder = 1
      object btnProjetar: TWebButton
        Left = 12
        Top = 12
        Width = 166
        Height = 38
        Caption = 'PROJETAR [F5]'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 0
        OnClick = btnProjetarClick
        ButtonStyle = wbsPrimary
      end
      object btnVersAnt: TWebButton
        Left = 12
        Top = 56
        Width = 80
        Height = 34
        Caption = '<< Ant.'
        TabOrder = 1
        OnClick = btnVersAntClick
        ButtonStyle = wbsSecondary
      end
      object btnVersProx: TWebButton
        Left = 98
        Top = 56
        Width = 80
        Height = 34
        Caption = 'Pr'#243'x. >>'
        TabOrder = 2
        OnClick = btnVersProxClick
        ButtonStyle = wbsSecondary
      end
      object btnBlackout: TWebButton
        Left = 12
        Top = 96
        Width = 166
        Height = 32
        Caption = 'Tela Preta / Limpar [B]'
        TabOrder = 3
        OnClick = btnBlackoutClick
        ButtonStyle = wbsDark
      end
      object btnFixarFila: TWebButton
        Left = 12
        Top = 134
        Width = 166
        Height = 30
        Caption = '+ Fixar no Roteiro'
        TabOrder = 4
        OnClick = btnFixarFilaClick
        ButtonStyle = wbsSecondary
      end
      object chkSincronizarTelao: TWebToggle
        Left = 14
        Top = 171
        Width = 164
        Height = 20
        Caption = 'Atualizar Tel'#227'o ao clicar'
        Checked = True
        State = cbChecked
        TabOrder = 5
      end
      object lblAtalhosHint: TWebLabel
        Left = 14
        Top = 194
        Width = 162
        Height = 14
        Alignment = taCenter
        AutoSize = False
        Caption = 'Setas: Navegar '#8226' Enter/F5: Tel'#227'o'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 9139300
        Font.Height = -11
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
      end
    end
    object pnlMonitorProgram: TWebPanel
      Left = 655
      Top = 8
      Width = 435
      Height = 220
      BevelOuter = bvNone
      Color = clWhite
      PanelRole = wprCard
      CornerRadius = 10
      TabOrder = 2
      object pnlHeaderProgram: TWebPanel
        Left = 10
        Top = 8
        Width = 415
        Height = 24
        BevelOuter = bvNone
        Color = 1971235
        PanelRole = wprPlain
        TabOrder = 0
        object lblHeaderProgram: TWebLabel
          Left = 10
          Top = 4
          Width = 216
          Height = 15
          Caption = 'PROGRAM '#8212' NO AR (PROJE'#199#195'O TEL'#195'O)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 7237375
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object pnlBoxProgram: TWebPanel
        Left = 10
        Top = 34
        Width = 415
        Height = 156
        BevelOuter = bvNone
        Color = 984839
        PanelRole = wprDarkPreview
        TabOrder = 1
        object imgProgram: TImage
          Left = 2
          Top = 2
          Width = 411
          Height = 152
          Align = alClient
          Center = True
          Proportional = True
          Stretch = True
        end
      end
      object pnlFooterProgram: TWebPanel
        Left = 10
        Top = 192
        Width = 415
        Height = 22
        BevelOuter = bvNone
        Color = clWhite
        PanelRole = wprPlain
        TabOrder = 2
        object lblInfoProgram: TWebLabel
          Left = 4
          Top = 3
          Width = 185
          Height = 15
          Caption = 'Status: TEL'#195'O EM ESPERA (OFF)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 9139300
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
    end
  end
  object pnlCentral: TWebPanel
    Left = 0
    Top = 292
    Width = 1104
    Height = 389
    Align = alClient
    BevelOuter = bvNone
    Color = 16579320
    TabOrder = 2
    PanelRole = wprBackground
    object pnlColLivros: TWebPanel
      Left = 0
      Top = 0
      Width = 265
      Height = 389
      Align = alLeft
      BevelOuter = bvNone
      Color = clWhite
      PanelRole = wprSidePanel
      TabOrder = 0
      object pnlTopoLivros: TWebPanel
        Left = 0
        Top = 0
        Width = 265
        Height = 76
        Align = alTop
        BevelOuter = bvNone
        Color = 16579320
        PanelRole = wprToolbar
        TabOrder = 0
        object btnTestTodos: TWebButton
          Left = 8
          Top = 8
          Width = 76
          Height = 28
          Caption = 'Todos (66)'
          TabOrder = 0
          OnClick = btnTestTodosClick
          ButtonStyle = wbsPrimary
        end
        object btnTestAT: TWebButton
          Left = 88
          Top = 8
          Width = 82
          Height = 28
          Caption = 'Antigo (39)'
          TabOrder = 1
          OnClick = btnTestATClick
          ButtonStyle = wbsSecondary
        end
        object btnTestNT: TWebButton
          Left = 174
          Top = 8
          Width = 82
          Height = 28
          Caption = 'Novo (27)'
          TabOrder = 2
          OnClick = btnTestNTClick
          ButtonStyle = wbsSecondary
        end
        object lblFiltroLivro: TWebLabel
          Left = 10
          Top = 46
          Width = 37
          Height = 15
          Caption = 'Livro:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object edtFiltroLivro: TWebEdit
          Left = 56
          Top = 43
          Width = 196
          Height = 22
          Hint = 'Filtrar livro pelo nome ou sigla...'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 3
          OnChange = edtFiltroLivroChange
        end
      end
      object grdLivros: TWebGrid
        Left = 0
        Top = 76
        Width = 265
        Height = 313
        Align = alClient
        BorderStyle = bsNone
        DataSource = dsLivros
        ReadOnly = True
        RowSelect = True
        TabOrder = 1
        OnCellClick = grdLivrosCellClick
        OnKeyDown = grdLivrosKeyDown
      end
    end
    object pnlColCapitulos: TWebPanel
      Left = 265
      Top = 0
      Width = 215
      Height = 389
      Align = alLeft
      BevelOuter = bvNone
      Color = clWhite
      PanelRole = wprSidePanel
      TabOrder = 1
      object pnlTopoCapitulos: TWebPanel
        Left = 0
        Top = 0
        Width = 215
        Height = 40
        Align = alTop
        BevelOuter = bvNone
        Color = 16579320
        PanelRole = wprToolbar
        TabOrder = 0
        object lblTituloCapitulos: TWebLabel
          Left = 12
          Top = 12
          Width = 135
          Height = 15
          Caption = 'CAP'#205'TULOS (Salmos)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2758415
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object dgCapitulos: TDrawGrid
        Left = 0
        Top = 40
        Width = 215
        Height = 349
        Align = alClient
        BorderStyle = bsNone
        ColCount = 5
        DefaultColWidth = 37
        DefaultRowHeight = 32
        DefaultDrawing = False
        FixedCols = 0
        RowCount = 30
        FixedRows = 0
        GridLineWidth = 0
        Options = [goThumbTracking]
        ScrollBars = ssVertical
        TabOrder = 1
        OnDrawCell = dgCapitulosDrawCell
        OnSelectCell = dgCapitulosSelectCell
      end
    end
    object pnlColVersiculos: TWebPanel
      Left = 480
      Top = 0
      Width = 624
      Height = 389
      Align = alClient
      BevelOuter = bvNone
      Color = clWhite
      PanelRole = wprSidePanel
      TabOrder = 2
      object pnlTopoVersiculos: TWebPanel
        Left = 0
        Top = 0
        Width = 624
        Height = 40
        Align = alTop
        BevelOuter = bvNone
        Color = 16579320
        PanelRole = wprToolbar
        TabOrder = 0
        DesignSize = (
          624
          40)
        object lblTituloVersiculos: TWebLabel
          Left = 14
          Top = 12
          Width = 245
          Height = 15
          Caption = 'SALMOS '#8212' CAP'#205'TULO 23 (VERS'#205'CULOS)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2758415
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object lblRoteiro: TWebLabel
          Left = 285
          Top = 12
          Width = 50
          Height = 15
          Anchors = [akTop, akRight]
          Caption = 'Roteiro:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object cboRoteiroCulto: TWebComboBox
          Left = 342
          Top = 8
          Width = 196
          Height = 23
          Style = csDropDownList
          Anchors = [akTop, akRight]
          ItemHeight = 15
          TabOrder = 0
          OnChange = cboRoteiroCultoChange
        end
        object btnLimparRoteiro: TWebButton
          Left = 544
          Top = 6
          Width = 68
          Height = 28
          Anchors = [akTop, akRight]
          Caption = 'Limpar'
          TabOrder = 1
          OnClick = btnLimparRoteiroClick
          ButtonStyle = wbsSecondary
        end
      end
      object grdVersiculos: TWebGrid
        Left = 0
        Top = 40
        Width = 624
        Height = 349
        Align = alClient
        BorderStyle = bsNone
        DataSource = dsVersiculos
        ReadOnly = True
        RowSelect = True
        TabOrder = 1
        OnDblClick = grdVersiculosDblClick
        OnKeyDown = grdVersiculosKeyDown
      end
    end
  end
  object qrLivros: TIB_Query
    FieldsAlignment.Strings = (
      'ABREVIACAO=CENTER'
      'QTD_CAPITULOS=CENTER')
    FieldsDisplayLabel.Strings = (
      'ABREVIACAO=Sigla'
      'NOME=Livro da B'#237'blia'
      'QTD_CAPITULOS=Caps.')
    FieldsDisplayWidth.Strings = (
      'ABREVIACAO=42'
      'NOME=148'
      'QTD_CAPITULOS=44')
    FieldsVisible.Strings = (
      'ID_LIVRO=FALSE'
      'TESTAMENTO=FALSE'
      'ABREVIACAO=TRUE'
      'NOME=TRUE'
      'QTD_CAPITULOS=TRUE')
    IB_Connection = dmDados.cnMestre
    IB_Transaction = dmDados.IB_Transaction1
    SQL.Strings = (
      'SELECT ID_LIVRO, TESTAMENTO, ABREVIACAO, NOME, QTD_CAPITULOS'
      'FROM BIBLIA_LIVROS'
      'ORDER BY ID_LIVRO')
    KeyLinks.Strings = (
      'BIBLIA_LIVROS.ID_LIVRO')
    KeyRelation = 'BIBLIA_LIVROS'
    RequestLive = False
    AfterScroll = qrLivrosAfterScroll
    Left = 40
    Top = 360
  end
  object dsLivros: TIB_DataSource
    Dataset = qrLivros
    Left = 96
    Top = 360
  end
  object qrVersiculos: TIB_Query
    FieldsAlignment.Strings = (
      'VERSICULO=CENTER')
    FieldsDisplayLabel.Strings = (
      'VERSICULO=Vers.'
      'REFERENCIA=Refer'#234'ncia'
      'TEXTO=Texto B'#237'blico (Almeida Revista e Corrigida - ARC)')
    FieldsDisplayWidth.Strings = (
      'VERSICULO=46'
      'REFERENCIA=115'
      'TEXTO=460')
    FieldsVisible.Strings = (
      'ID_VERSICULO=FALSE'
      'ID_LIVRO=FALSE'
      'NOME_LIVRO=FALSE'
      'ABREVIACAO=FALSE'
      'TESTAMENTO=FALSE'
      'CAPITULO=FALSE'
      'VERSICULO=TRUE'
      'REFERENCIA=TRUE'
      'TEXTO=TRUE')
    IB_Connection = dmDados.cnMestre
    IB_Transaction = dmDados.IB_Transaction1
    SQL.Strings = (
      
        'SELECT ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, TESTAMENT' +
        'O, CAPITULO, VERSICULO, REFERENCIA, TEXTO'
      'FROM BIBLIA_VERSICULOS'
      'WHERE ID_LIVRO = 19 AND CAPITULO = 23'
      'ORDER BY VERSICULO')
    KeyLinks.Strings = (
      'BIBLIA_VERSICULOS.ID_VERSICULO')
    KeyRelation = 'BIBLIA_VERSICULOS'
    RequestLive = False
    AfterScroll = qrVersiculosAfterScroll
    Left = 520
    Top = 360
  end
  object dsVersiculos: TIB_DataSource
    Dataset = qrVersiculos
    Left = 584
    Top = 360
  end
end
