object FormHinos: TFormHinos
  Left = 260
  Top = 130
  Width = 960
  Height = 650
  Caption = 'Letras de Hinos - Apresenta'#231#227'o e Pesquisa PowerPoint'
  Color = 16579320
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Inter'
  Font.Style = []
  AutoScroll = False
  OldCreateOrder = False
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnResize = FormResize
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlHeader: TWebPanel
    Left = 0
    Top = 0
    Width = 944
    Height = 65
    Align = alTop
    BevelOuter = bvNone
    Color = 15984080
    TabOrder = 0
    PanelRole = wprTopHeader
    DesignSize = (
      944
      65)
    object lblTitulo: TWebLabel
      Left = 16
      Top = 10
      Width = 250
      Height = 19
      Caption = 'PESQUISA DE HINOS DE CULTO'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9452032
      Font.Height = -16
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblSub: TWebLabel
      Left = 16
      Top = 34
      Width = 520
      Height = 15
      Caption = 
        'Pesquise por n'#250'mero, t'#237'tulo, autor ou letra. Duplo clique para a' +
        'presentar os slides no sistema.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5395026
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
    end
    object btnImprimirLetra: TWebButton
      Left = 360
      Top = 12
      Width = 175
      Height = 40
      Anchors = [akTop, akRight]
      Caption = 'Imprimir Letra [Ctrl+P]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnImprimirLetraClick
      ButtonStyle = wbsPrimary
    end
    object btnGerarHino: TWebButton
      Left = 545
      Top = 12
      Width = 184
      Height = 40
      Anchors = [akTop, akRight]
      Caption = '+ Criar Hino (.pptx) [F2]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnGerarHinoClick
      ButtonStyle = wbsSuccess
    end
    object btnAbrirPPT: TWebButton
      Left = 739
      Top = 12
      Width = 190
      Height = 40
      Anchors = [akTop, akRight]
      Caption = 'Apresentar Hino [Enter]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = btnAbrirPPTClick
      ButtonStyle = wbsSecondary
    end
  end
  object pnlFiltros: TWebPanel
    Left = 0
    Top = 65
    Width = 944
    Height = 55
    Align = alTop
    BevelOuter = bvNone
    Color = 16316664
    TabOrder = 1
    PanelRole = wprFilterBar
    object lblBusca: TWebLabel
      Left = 16
      Top = 18
      Width = 61
      Height = 15
      Caption = 'Pesquisar:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object edtPesquisa: TWebEdit
      Left = 82
      Top = 14
      Width = 280
      Height = 23
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      OnChange = edtPesquisaChange
      OnKeyDown = edtPesquisaKeyDown
    end
    object cboTipoFiltro: TWebComboBox
      Left = 368
      Top = 14
      Width = 125
      Height = 23
      Style = csDropDownList
      ItemHeight = 15
      ItemIndex = 0
      TabOrder = 1
      Text = 'Todos os Campos'
      OnChange = edtPesquisaChange
      Items.Strings = (
        'Todos os Campos'
        'N'#250'mero do Hino'
        'T'#237'tulo do Hino'
        'Letra / Conte'#250'do'
        'Autor do Hino')
    end
    object btnFiltroDtSearch: TWebButton
      Left = 502
      Top = 13
      Width = 195
      Height = 26
      Caption = 'Hin'#225'rios: Todos [F4]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = btnFiltroDtSearchClick
      ButtonStyle = wbsSecondary
    end
    object btnLimpar: TWebButton
      Left = 705
      Top = 14
      Width = 65
      Height = 25
      Caption = 'Limpar'
      TabOrder = 3
      OnClick = btnLimparClick
      ButtonStyle = wbsSecondary
    end
    object btnReindexar: TWebButton
      Left = 776
      Top = 14
      Width = 78
      Height = 25
      Caption = 'Reindexar'
      TabOrder = 4
      OnClick = btnReindexarClick
      ButtonStyle = wbsWarning
    end
  end
  object pnlCentral: TWebPanel
    Left = 0
    Top = 120
    Width = 944
    Height = 460
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 2
    PanelRole = wprBackground
    object splSplitter: TSplitter
      Left = 0
      Top = 455
      Width = 944
      Height = 5
      Cursor = crVSplit
      Align = alBottom
    end
    object grdHinos: TWebGrid
      Left = 0
      Top = 0
      Width = 616
      Height = 455
      CustomGlyphsSupplied = []
      Align = alClient
      OnDblClick = grdHinosDblClick
      ParentBackground = False
      TabOrder = 0
      OnKeyDown = grdHinosKeyDown
    end
    object pnlPreview: TWebPanel
      Left = 584
      Top = 0
      Width = 360
      Height = 455
      Align = alRight
      BevelOuter = bvNone
      Color = 16579320
      TabOrder = 1
      PanelRole = wprSidePanel
      DesignSize = (
        360
        455)
      object pnlHeaderCard: TWebPanel
        Left = 0
        Top = 0
        Width = 360
        Height = 64
        Align = alTop
        Color = 16579320
        TabOrder = 0
        PanelRole = wprPlain
        object pbHeaderCard: TPaintBox
          Left = 0
          Top = 0
          Width = 360
          Height = 64
          Align = alClient
          OnPaint = PbHeaderCardPaint
        end
      end
      object sbxCards: TScrollBox
        Left = 0
        Top = 64
        Width = 360
        Height = 391
        HorzScrollBar.Visible = False
        VertScrollBar.Increment = 28
        VertScrollBar.Tracking = True
        Align = alClient
        BorderStyle = bsNone
        Color = 16579320
        ParentColor = False
        TabOrder = 1
        object pnlCardsContainer: TWebPanel
          Left = 0
          Top = 0
          Width = 340
          Height = 391
          Color = 16579320
          TabOrder = 0
          PanelRole = wprBackground
          object pbCards: TPaintBox
            Left = 0
            Top = 0
            Width = 340
            Height = 391
            Align = alClient
            OnPaint = PbCardsPaint
          end
        end
      end
      object lblPreview: TWebLabel
        Left = 12
        Top = 6
        Width = 265
        Height = 15
        Caption = 'Pr'#233'-visualiza'#231#227'o da Letra do Hino Selecionado:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 9452032
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
        Visible = False
      end
      object mmoLetra: TWebMemo
        Left = 12
        Top = 26
        Width = 304
        Height = 420
        Anchors = [akLeft, akTop, akRight, akBottom]
        Color = 16316664
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        ReadOnly = True
        ScrollBars = ssVertical
        TabOrder = 2
        Visible = False
      end
    end
  end
  object pnlStatus: TWebPanel
    Left = 0
    Top = 580
    Width = 944
    Height = 31
    Align = alBottom
    Alignment = taLeftJustify
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Inter'
    Font.Style = []
    ParentFont = False
    TabOrder = 3
    PanelRole = wprStatusBar
    object lblContador: TWebLabel
      Left = 12
      Top = 8
      Width = 95
      Height = 14
      Caption = 'Carregando hinos...'
    end
  end
end
