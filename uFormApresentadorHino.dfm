object FormApresentadorHino: TFormApresentadorHino
  Left = 180
  Top = 80
  Width = 1260
  Height = 760
  Caption = 'Apresentador de Hino'
  Color = 16117480
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Inter'
  Font.Style = []
  KeyPreview = True
  OldCreateOrder = True
  Position = poScreenCenter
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
    Width = 1244
    Height = 68
    Align = alTop
    BevelOuter = bvNone
    Color = clWhite
    TabOrder = 0
    PanelRole = wprTopHeader
    object pbHeaderBadge: TPaintBox
      Left = 14
      Top = 14
      Width = 40
      Height = 40
      OnPaint = pbHeaderBadgePaint
    end
    object lblTituloHino: TWebLabel
      Left = 64
      Top = 12
      Width = 310
      Height = 21
      AutoSize = False
      Caption = 'HINO'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2759439
      Font.Height = -15
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      ShowHint = True
      LabelStyle = wlsCustom
    end
    object lblSubHino: TWebLabel
      Left = 64
      Top = 37
      Width = 310
      Height = 16
      AutoSize = False
      Caption = 'Estilo Cl'#225'ssico PPT Fiel  |  Zoom 300ms'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9140836
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      ShowHint = True
      LabelStyle = wlsCustom
    end
    object lblMonitor: TWebLabel
      Left = 390
      Top = 9
      Width = 216
      Height = 14
      Caption = 'Tel'#227'o de Sa'#237'da:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 7496519
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object lblTransicao: TWebLabel
      Left = 614
      Top = 9
      Width = 146
      Height = 14
      Caption = 'Transi'#231#227'o:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 7496519
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object cboMonitores: TWebComboBox
      Left = 390
      Top = 26
      Width = 216
      Height = 25
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ItemHeight = 16
      ParentFont = False
      TabOrder = 0
      OnChange = cboMonitoresChange
    end
    object cboTransicao: TWebComboBox
      Left = 614
      Top = 26
      Width = 146
      Height = 25
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ItemHeight = 16
      ParentFont = False
      TabOrder = 1
      OnChange = cboTransicaoChange
    end
    object btnProjetar: TWebButton
      Left = 770
      Top = 16
      Width = 152
      Height = 36
      Caption = 'Projetar [F5]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = btnProjetarClick
      ButtonStyle = wbsPrimary
      CornerRadius = 8
    end
    object btnBlackout: TWebButton
      Left = 928
      Top = 16
      Width = 104
      Height = 36
      Caption = 'Blackout [B]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = btnBlackoutClick
      ButtonStyle = wbsDark
      CornerRadius = 8
    end
    object btnSoFundo: TWebButton
      Left = 1038
      Top = 16
      Width = 104
      Height = 36
      Caption = 'S'#243' Fundo [F]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 4
      OnClick = btnSoFundoClick
      ButtonStyle = wbsSecondary
      CornerRadius = 8
    end
    object btnPararTelao: TWebButton
      Left = 1148
      Top = 16
      Width = 114
      Height = 36
      Caption = 'Encerrar [Esc]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 5
      OnClick = btnPararTelaoClick
      ButtonStyle = wbsDanger
      CornerRadius = 8
    end
    object btnAbrirPPTExt: TWebButton
      Left = 1140
      Top = 16
      Width = 96
      Height = 36
      Caption = 'Abrir PPT'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 6
      Visible = False
      OnClick = btnAbrirPPTExtClick
      ButtonStyle = wbsOutline
      CornerRadius = 8
    end
  end
  object pnlCorpo: TWebPanel
    Left = 0
    Top = 68
    Width = 1244
    Height = 653
    Align = alClient
    BevelOuter = bvNone
    Color = 16117480
    TabOrder = 1
    PanelRole = wprPlain
    object splPrincipal: TSplitter
      Left = 800
      Top = 0
      Width = 6
      Height = 653
      Align = alRight
      Color = 14933468
      ParentColor = False
    end
    object pnlSlidesPane: TWebPanel
      Left = 0
      Top = 0
      Width = 800
      Height = 653
      Align = alClient
      BevelOuter = bvNone
      Color = 16117480
      TabOrder = 0
      PanelRole = wprPlain
      object pnlSlidesTop: TWebPanel
        Left = 0
        Top = 0
        Width = 800
        Height = 46
        Align = alTop
        BevelOuter = bvNone
        Color = clWhite
        TabOrder = 0
        PanelRole = wprSubHeader
        object lblSlidesInfo: TWebLabel
          Left = 14
          Top = 15
          Width = 390
          Height = 16
          AutoSize = False
          Caption = 'SLIDES DO HINO (16:9)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 6904903
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          LabelStyle = wlsCustom
        end
        object btnEditarLayout: TWebButton
          Left = 266
          Top = 9
          Width = 136
          Height = 28
          Caption = 'Editar Layout [F4]'
          Hint = 'Abrir Est'#250'dio de Camadas e Personaliza'#231#227'o Visual do Tel'#227'o [F4]'
          ParentShowHint = False
          ShowHint = True
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 0
          OnClick = btnEditarLayoutClick
          ButtonStyle = wbsOutline
          CornerRadius = 6
        end
        object btnModoMiniatura: TWebButton
          Left = 408
          Top = 9
          Width = 112
          Height = 28
          Caption = 'Zoom Letra'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 1
          OnClick = btnModoMiniaturaClick
          ButtonStyle = wbsOutline
          CornerRadius = 6
        end
        object btnSaltoCapa: TWebButton
          Left = 526
          Top = 9
          Width = 90
          Height = 28
          Caption = 'Capa [Home]'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 2
          OnClick = btnSaltoCapaClick
          ButtonStyle = wbsSecondary
          CornerRadius = 6
        end
        object btnSaltoCoro: TWebButton
          Left = 622
          Top = 9
          Width = 84
          Height = 28
          Caption = 'Coro [C]'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 3
          OnClick = btnSaltoCoroClick
          ButtonStyle = wbsAmber
          CornerRadius = 6
        end
        object btnSaltoFinal: TWebButton
          Left = 712
          Top = 9
          Width = 78
          Height = 28
          Caption = 'Fim [End]'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 4
          OnClick = btnSaltoFinalClick
          ButtonStyle = wbsSecondary
          CornerRadius = 6
        end
      end
      object sbxThumbs: TScrollBox
        Left = 0
        Top = 46
        Width = 800
        Height = 607
        Align = alClient
        BorderStyle = bsNone
        Color = 16117480
        ParentColor = False
        TabOrder = 1
        object pnlThumbsHost: TWebPanel
          Left = 0
          Top = 0
          Width = 780
          Height = 590
          BevelOuter = bvNone
          Color = 16117480
          TabOrder = 0
          PanelRole = wprPlain
          object pbThumbs: TPaintBox
            Left = 0
            Top = 0
            Width = 780
            Height = 590
            Cursor = crHandPoint
            OnDblClick = pbThumbsDblClick
            OnMouseDown = pbThumbsMouseDown
            OnMouseMove = pbThumbsMouseMove
            OnPaint = pbThumbsPaint
          end
        end
      end
    end
    object pnlPalcoRight: TWebPanel
      Left = 806
      Top = 0
      Width = 438
      Height = 653
      Align = alRight
      BevelOuter = bvNone
      Color = 16117480
      TabOrder = 1
      PanelRole = wprPlain
      object pnlLiveCard: TWebPanel
        Left = 10
        Top = 10
        Width = 418
        Height = 266
        BevelOuter = bvNone
        Color = clWhite
        TabOrder = 0
        PanelRole = wprCard
        CornerRadius = 10
        object pbLiveHeader: TPaintBox
          Left = 10
          Top = 8
          Width = 398
          Height = 28
          OnPaint = pbLiveHeaderPaint
        end
        object pbLiveMonitor: TPaintBox
          Left = 10
          Top = 40
          Width = 398
          Height = 216
          Cursor = crHandPoint
          OnDblClick = pbLiveMonitorDblClick
          OnPaint = pbLiveMonitorPaint
        end
      end
      object pnlNextCard: TWebPanel
        Left = 10
        Top = 286
        Width = 418
        Height = 186
        BevelOuter = bvNone
        Color = clWhite
        TabOrder = 1
        PanelRole = wprCard
        CornerRadius = 10
        object pbNextHeader: TPaintBox
          Left = 10
          Top = 8
          Width = 398
          Height = 26
          OnPaint = pbNextHeaderPaint
        end
        object pbNextMonitor: TPaintBox
          Left = 10
          Top = 36
          Width = 398
          Height = 140
          Cursor = crHandPoint
          OnDblClick = pbNextMonitorDblClick
          OnPaint = pbNextMonitorPaint
        end
      end
      object pnlControlesPalco: TWebPanel
        Left = 10
        Top = 482
        Width = 418
        Height = 162
        BevelOuter = bvNone
        Color = clWhite
        TabOrder = 2
        PanelRole = wprCard
        CornerRadius = 10
        object btnSlideAnt: TWebButton
          Left = 12
          Top = 12
          Width = 192
          Height = 38
          Caption = 'Anterior [Seta Esq]'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 0
          OnClick = btnSlideAntClick
          ButtonStyle = wbsSecondary
          CornerRadius = 8
        end
        object btnSlideProx: TWebButton
          Left = 212
          Top = 12
          Width = 192
          Height = 38
          Caption = 'Pr'#243'ximo [Espa'#231'o]'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 1
          OnClick = btnSlideProxClick
          ButtonStyle = wbsPrimary
          CornerRadius = 8
        end
        object btnPularCoro: TWebButton
          Left = 12
          Top = 56
          Width = 394
          Height = 36
          Caption = 'Ir para o Coro [C]'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 2
          OnClick = btnSaltoCoroClick
          ButtonStyle = wbsAmber
          CornerRadius = 8
        end
        object pbAtalhos: TPaintBox
          Left = 12
          Top = 98
          Width = 394
          Height = 56
          OnPaint = pbAtalhosPaint
        end
      end
    end
  end
end
