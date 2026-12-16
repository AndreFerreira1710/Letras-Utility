object FDestaquesCst: TFDestaquesCst
  Left = 160
  Top = 60
  Width = 1176
  Height = 739
  Caption = 'Pesquisa Inteligente de Destaques'
  Color = 15855857
  Constraints.MinHeight = 600
  Constraints.MinWidth = 980
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Inter'
  Font.Style = []
  KeyPreview = True
  OldCreateOrder = False
  Position = poMainFormCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnKeyDown = FormKeyDown
  OnResize = FormResize
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlHeader: TWebPanel
    Left = 0
    Top = 0
    Width = 1160
    Height = 60
    Align = alTop
    BevelOuter = bvNone
    Color = 16774895
    TabOrder = 0
    PanelRole = wprTopHeader
    object lblTitulo: TWebLabel
      Left = 20
      Top = 10
      Width = 420
      Height = 19
      Caption = 'PESQUISAR DESTAQUES DO CULTO'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9058846
      Font.Height = -16
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblSub: TWebLabel
      Left = 20
      Top = 34
      Width = 900
      Height = 15
      Caption = 
        'Digite como voc'#234' fala: pregador, leitura b'#237'blica, tipo de cult' +
        'o, m'#234's, ano, hino ou qualquer palavra. Ex.: "ceia jo'#227'o 13 2025".'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 6904903
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
    end
  end
  object pnlBusca: TWebPanel
    Left = 0
    Top = 60
    Width = 1160
    Height = 128
    Align = alTop
    BevelOuter = bvNone
    Color = 16579836
    TabOrder = 1
    PanelRole = wprToolbar
    DesignSize = (
      1160
      128)
    object pbChips: TPaintBox
      Left = 20
      Top = 94
      Width = 1120
      Height = 30
      OnMouseDown = pbChipsMouseDown
      OnMouseMove = pbChipsMouseMove
      OnPaint = pbChipsPaint
    end
    object edtBusca: TWebEdit
      Left = 20
      Top = 12
      Width = 1000
      Height = 34
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      OnChange = edtBuscaChange
      OnExit = edtBuscaExit
      OnKeyDown = edtBuscaKeyDown
      OnKeyPress = edtBuscaKeyPress
    end
    object btnLimpar: TWebButton
      Left = 1030
      Top = 11
      Width = 110
      Height = 36
      Caption = 'Limpar'
      TabOrder = 1
      TabStop = False
      OnClick = btnLimparClick
      ButtonStyle = wbsSecondary
    end
    object btnRapCeia: TWebButton
      Left = 20
      Top = 56
      Width = 120
      Height = 28
      Caption = 'Santas Ceias'
      TabOrder = 2
      TabStop = False
      OnClick = btnRapidoClick
      ButtonStyle = wbsOutline
    end
    object btnRapOracao: TWebButton
      Left = 146
      Top = 56
      Width = 140
      Height = 28
      Caption = 'Cultos de ora'#231#227'o'
      TabOrder = 3
      TabStop = False
      OnClick = btnRapidoClick
      ButtonStyle = wbsOutline
    end
    object btnRapBatismo: TWebButton
      Left = 292
      Top = 56
      Width = 100
      Height = 28
      Caption = 'Batismos'
      TabOrder = 4
      TabStop = False
      OnClick = btnRapidoClick
      ButtonStyle = wbsOutline
    end
    object btnRapEsteMes: TWebButton
      Left = 398
      Top = 56
      Width = 100
      Height = 28
      Caption = 'Este m'#234's'
      TabOrder = 5
      TabStop = False
      OnClick = btnRapidoClick
      ButtonStyle = wbsOutline
    end
    object btnRapAnoPassado: TWebButton
      Left = 504
      Top = 56
      Width = 110
      Height = 28
      Caption = 'Ano passado'
      TabOrder = 6
      TabStop = False
      OnClick = btnRapidoClick
      ButtonStyle = wbsOutline
    end
    object btnRapClipe: TWebButton
      Left = 620
      Top = 56
      Width = 160
      Height = 28
      Caption = 'Com clipe do Profeta'
      TabOrder = 7
      TabStop = False
      OnClick = btnRapidoClick
      ButtonStyle = wbsOutline
    end
    object chkSinonimos: TWebToggle
      Left = 850
      Top = 60
      Width = 120
      Height = 20
      Hint = 'Ceia tamb'#233'm encontra comunh'#227'o e lava-p'#233's; clipe encontra Voz do Profeta...'
      Caption = 'Sin'#244'nimos'
      Checked = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2957086
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      State = cbChecked
      TabOrder = 8
      TabStop = False
      OnClick = OpcaoMotorClick
    end
    object chkAproximada: TWebToggle
      Left = 980
      Top = 60
      Width = 160
      Height = 20
      Hint = 'Tolera um erro de digita'#231#227'o por palavra (enfermso = enfermos)'
      Caption = 'Busca aproximada'
      Checked = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2957086
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      State = cbChecked
      TabOrder = 9
      TabStop = False
      OnClick = OpcaoMotorClick
    end
  end
  object pnlCorpo: TWebPanel
    Left = 0
    Top = 188
    Width = 1160
    Height = 456
    Align = alClient
    BevelOuter = bvNone
    Color = clWhite
    TabOrder = 2
    PanelRole = wprPlain
    object pnlEsquerda: TWebPanel
      Left = 0
      Top = 0
      Width = 560
      Height = 456
      Align = alLeft
      BevelOuter = bvNone
      Color = clWhite
      TabOrder = 0
      PanelRole = wprPlain
      object pnlHeadRes: TWebPanel
        Left = 0
        Top = 0
        Width = 560
        Height = 32
        Align = alTop
        BevelOuter = bvNone
        Color = 16579836
        TabOrder = 0
        PanelRole = wprPlain
        object lblTotal: TLabel
          Left = 0
          Top = 0
          Width = 560
          Height = 32
          Align = alClient
          AutoSize = False
          Caption = '  0 destaques'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 6904903
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          Layout = tlCenter
        end
      end
      object lstResultados: TWebListBox
        Left = 0
        Top = 32
        Width = 560
        Height = 424
        Style = lbOwnerDrawFixed
        Align = alClient
        BorderStyle = bsNone
        Color = clWhite
        ItemHeight = 118
        TabOrder = 1
        TabStop = False
        ShowIndexPills = False
        OnClick = lstResultadosClick
        OnDblClick = lstResultadosDblClick
        OnDrawItem = lstResultadosDrawItem
        OnKeyDown = lstResultadosKeyDown
      end
    end
    object pnlDireita: TWebPanel
      Left = 560
      Top = 0
      Width = 600
      Height = 456
      Align = alClient
      BevelOuter = bvNone
      Color = clWhite
      TabOrder = 1
      PanelRole = wprPlain
      object pnlHeadPrev: TWebPanel
        Left = 0
        Top = 0
        Width = 600
        Height = 110
        Align = alTop
        BevelOuter = bvNone
        Color = 16579320
        TabOrder = 0
        PanelRole = wprPlain
        DesignSize = (
          600
          110)
        object lblPrevTitulo: TLabel
          Left = 20
          Top = 10
          Width = 560
          Height = 22
              AutoSize = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2758415
          Font.Height = -16
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object lblPrevMeta: TLabel
          Left = 20
          Top = 34
          Width = 560
          Height = 16
              AutoSize = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 6904903
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
        end
        object pbEntidades: TPaintBox
          Left = 20
          Top = 58
          Width = 560
          Height = 46
              OnPaint = pbEntidadesPaint
        end
      end
      object lstPreview: TWebListBox
        Left = 0
        Top = 110
        Width = 600
        Height = 346
        Style = lbOwnerDrawVariable
        Align = alClient
        BorderStyle = bsNone
        Color = clWhite
        ItemHeight = 22
        TabOrder = 1
        TabStop = False
        ShowIndexPills = False
        OnDrawItem = lstPreviewDrawItem
        OnMeasureItem = lstPreviewMeasureItem
      end
    end
  end
  object pnlRodape: TWebPanel
    Left = 0
    Top = 644
    Width = 1160
    Height = 56
    Align = alBottom
    BevelOuter = bvNone
    Color = 16579836
    TabOrder = 3
    PanelRole = wprStatusFooter
    DesignSize = (
      1160
      56)
    object lblStatus: TWebLabel
      Left = 20
      Top = 20
      Width = 600
      Height = 15
      Caption = ''
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 6904903
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
    end
    object btnMostrarTodos: TWebButton
      Left = 630
      Top = 10
      Width = 160
      Height = 36
      Caption = 'Mostrar todos'
      TabOrder = 0
      TabStop = False
      OnClick = btnMostrarTodosClick
      ButtonStyle = wbsSecondary
    end
    object btnConfirma: TWebButton
      Left = 800
      Top = 10
      Width = 230
      Height = 36
      Caption = 'Aplicar na lista [Enter]'
      TabOrder = 1
      TabStop = False
      OnClick = btnConfirmaClick
      ButtonStyle = wbsSuccess
    end
    object btnCancela: TWebButton
      Left = 1040
      Top = 10
      Width = 100
      Height = 36
      Caption = 'Cancelar'
      TabOrder = 2
      TabStop = False
      OnClick = btnCancelaClick
      ButtonStyle = wbsSecondary
    end
  end
  object lstSugestoes: TWebListBox
    Left = 20
    Top = 108
    Width = 1000
    Height = 124
    Style = lbOwnerDrawFixed
    BorderStyle = bsSingle
    Color = clWhite
    ItemHeight = 30
    TabOrder = 4
    TabStop = False
    Visible = False
    ShowIndexPills = False
    ShowEmptyState = False
    OnDrawItem = lstSugestoesDrawItem
    OnMouseDown = lstSugestoesMouseDown
  end
  object tmrBusca: TTimer
    Enabled = False
    Interval = 180
    OnTimer = tmrBuscaTimer
    Left = 1100
    Top = 8
  end
end
