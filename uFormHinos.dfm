object FormHinos: TFormHinos
  Left = 260
  Top = 130
  AutoScroll = False
  Caption = 'Letras de Hinos - Apresenta'#231#227'o e Pesquisa PowerPoint'
  ClientHeight = 611
  ClientWidth = 1462
  Color = 16579320
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Inter'
  Font.Style = []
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
    Width = 1462
    Height = 65
    Align = alTop
    Color = 15984080
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 0
    PanelRole = wprTopHeader
    DesignSize = (
      1462
      65)
    object lblTitulo: TWebLabel
      Left = 16
      Top = 10
      Width = 235
      Height = 21
      Caption = 'PESQUISA DE HINOS DE CULTO'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
    end
    object lblSub: TWebLabel
      Left = 16
      Top = 34
      Width = 490
      Height = 15
      Caption = 
        'Pesquise por n'#250'mero, t'#237'tulo, autor ou letra. Duplo clique para a' +
        'presentar os slides no sistema.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ShowAccelChar = False
    end
    object btnImprimirLetra: TWebButton
      Left = 878
      Top = 12
      Width = 175
      Height = 40
      Anchors = [akTop, akRight]
      ButtonStyle = wbsPrimary
      Caption = 'Imprimir Letra [Ctrl+P]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnImprimirLetraClick
    end
    object btnGerarHino: TWebButton
      Left = 1063
      Top = 12
      Width = 184
      Height = 40
      Anchors = [akTop, akRight]
      ButtonStyle = wbsSuccess
      Caption = '+ Criar Hino (.pptx) [F2]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnGerarHinoClick
    end
    object btnAbrirPPT: TWebButton
      Left = 1257
      Top = 12
      Width = 190
      Height = 40
      Anchors = [akTop, akRight]
      ButtonStyle = wbsSecondary
      Caption = 'Apresentar Hino [Enter]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = btnAbrirPPTClick
    end
  end
  object pnlFiltros: TWebPanel
    Left = 0
    Top = 65
    Width = 1462
    Height = 55
    Align = alTop
    Color = 16316664
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 1
    PanelRole = wprFilterBar
    object lblBusca: TWebLabel
      Left = 16
      Top = 18
      Width = 55
      Height = 15
      Caption = 'Pesquisar:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
    end
    object edtPesquisa: TWebEdit
      Left = 82
      Top = 14
      Width = 280
      Height = 21
      Color = clWhite
      Ctl3D = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentCtl3D = False
      ParentFont = False
      TabOrder = 0
      OnChange = edtPesquisaChange
      OnKeyDown = edtPesquisaKeyDown
    end
    object cboTipoFiltro: TWebComboBox
      Left = 368
      Top = 14
      Width = 125
      Height = 24
      Style = csOwnerDrawFixed
      Color = clWhite
      Ctl3D = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ItemHeight = 28
      ItemIndex = 0
      ParentCtl3D = False
      ParentFont = False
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
      ButtonStyle = wbsSecondary
      Caption = 'Hin'#225'rios: Todos [F4]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = btnFiltroDtSearchClick
    end
    object btnLimpar: TWebButton
      Left = 705
      Top = 14
      Width = 65
      Height = 25
      ButtonStyle = wbsSecondary
      Caption = 'Limpar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = btnLimparClick
    end
    object btnReindexar: TWebButton
      Left = 776
      Top = 14
      Width = 78
      Height = 25
      ButtonStyle = wbsWarning
      Caption = 'Reindexar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 4
      OnClick = btnReindexarClick
    end
    object btnDesmarcaSelec: TWebButton
      Left = 865
      Top = 14
      Width = 136
      Height = 25
      ButtonStyle = wbsWarning
      Caption = 'Desmarcar Selec.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 5
      OnClick = btnDesmarcaSelecClick
    end
  end
  object pnlCentral: TWebPanel
    Left = 0
    Top = 120
    Width = 1462
    Height = 460
    Align = alClient
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 2
    PanelRole = wprBackground
    object splSplitter: TSplitter
      Left = 0
      Top = 455
      Width = 1462
      Height = 5
      Cursor = crVSplit
      Align = alBottom
    end
    object grdHinos: TWebGrid
      Left = 0
      Top = 0
      Width = 1102
      Height = 455
      CustomGlyphsSupplied = []
      Align = alClient
      Color = clWhite
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5587251
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      OnDblClick = grdHinosDblClick
      ParentBackground = False
      TabOrder = 0
      OnKeyDown = grdHinosKeyDown
      FixedColor = 16381425
      CurrentRowColor = 16691163
      CurrentRowFont.Charset = DEFAULT_CHARSET
      CurrentRowFont.Color = 9058846
      CurrentRowFont.Height = -12
      CurrentRowFont.Name = 'Segoe UI'
      CurrentRowFont.Style = [fsBold]
      OrderingFont.Charset = DEFAULT_CHARSET
      OrderingFont.Color = clWindowText
      OrderingFont.Height = -11
      OrderingFont.Name = 'MS Sans Serif'
      OrderingFont.Style = []
      RowIndicatorColWidth = 18
      FixedFont.Charset = DEFAULT_CHARSET
      FixedFont.Color = 2758415
      FixedFont.Height = -12
      FixedFont.Name = 'Segoe UI'
      FixedFont.Style = [fsBold]
    end
    object pnlPreview: TWebPanel
      Left = 1102
      Top = 0
      Width = 360
      Height = 455
      Align = alRight
      Color = 16579320
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentBackground = False
      ParentFont = False
      TabOrder = 1
      PanelRole = wprSidePanel
      DesignSize = (
        360
        455)
      object lblPreview: TWebLabel
        Left = 12
        Top = 6
        Width = 256
        Height = 15
        Caption = 'Pr'#233'-visualiza'#231#227'o da Letra do Hino Selecionado:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 15426341
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        ShowAccelChar = False
        Visible = False
      end
      object pnlHeaderCard: TWebPanel
        Left = 0
        Top = 0
        Width = 360
        Height = 64
        Align = alTop
        Color = 16579320
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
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
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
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
        Font.Name = 'Segoe UI'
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
    Width = 1462
    Height = 31
    Align = alBottom
    Alignment = taLeftJustify
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 3
    PanelRole = wprStatusBar
    object lblContador: TWebLabel
      Left = 12
      Top = 8
      Width = 103
      Height = 15
      Caption = 'Carregando hinos...'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ShowAccelChar = False
    end
  end
end
