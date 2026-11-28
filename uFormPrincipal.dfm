object FormPrincipal: TFormPrincipal
  Left = 100
  Top = 50
  Width = 1463
  Height = 879
  Caption = 'Letras Utility - Painel de Controle de Culto | Somente Crer'
  Color = 16579320
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Inter'
  Font.Style = []
  OldCreateOrder = True
  Position = poScreenCenter
  ShowHint = True
  WindowState = wsMaximized
  OnClose = FormClose
  OnCreate = FormCreate
  OnResize = FormResize
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlHeader: TWebPanel
    Left = 0
    Top = 0
    Width = 1447
    Height = 85
    Align = alTop
    Color = clWhite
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
      1447
      85)
    object imgLogo: TImage
      Left = 16
      Top = 8
      Width = 68
      Height = 68
      Center = True
      Proportional = True
      Stretch = True
    end
    object lblAppTitulo: TWebLabel
      Left = 96
      Top = 14
      Width = 158
      Height = 30
      Caption = 'LETRAS UTILITY'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -21
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
    end
    object lblAppSub: TWebLabel
      Left = 96
      Top = 44
      Width = 362
      Height = 17
      Caption = 'Igreja Evang'#233'lica Tabern'#225'culo Crist'#227'o '#8226' Somente Crer Uberl'#226'ndia'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsItalic]
      ParentFont = False
      ShowAccelChar = False
    end
    object lblOperadorInfo: TWebLabel
      Left = 1019
      Top = 20
      Width = 161
      Height = 17
      Alignment = taRightJustify
      Anchors = [akTop, akRight]
      Caption = 'Operador: Operador Geral'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clNavy
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
    end
    object lblPerfilInfo: TWebLabel
      Left = 1069
      Top = 44
      Width = 109
      Height = 15
      Alignment = taRightJustify
      Anchors = [akTop, akRight]
      Caption = 'Perfil: Administrador'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ShowAccelChar = False
    end
    object btnFecharAba: TWebButton
      Left = 1199
      Top = 20
      Width = 136
      Height = 42
      Anchors = [akTop, akRight]
      ButtonStyle = wbsWarning
      Caption = 'Fechar Aba [X]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnFecharAbaClick
    end
    object btnLogout: TWebButton
      Left = 1329
      Top = 20
      Width = 122
      Height = 42
      Anchors = [akTop, akRight]
      ButtonStyle = wbsDanger
      Caption = 'Sair [Logout]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clMaroon
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnLogoutClick
    end
  end
  object tabBarPrincipal: TWebTabBar
    Left = 0
    Top = 85
    Width = 1447
    Height = 42
    Cursor = crHandPoint
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    PageControl = pgcAbas
  end
  object pgcAbas: TPageControl
    Left = 0
    Top = 127
    Width = 1447
    Height = 677
    ActivePage = tabPrincipal
    Align = alClient
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Inter'
    Font.Style = []
    ParentFont = False
    TabHeight = 28
    TabOrder = 1
    OnChange = pgcAbasChange
    object tabPrincipal: TTabSheet
      Caption = '  Painel Principal  '
      object pnlCardDedicatoria: TWebPanel
        Left = 0
        Top = 0
        Width = 1439
        Height = 122
        Align = alTop
        Color = clWhite
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 0
        PanelRole = wprSurface
        DesignSize = (
          1439
          122)
        object pnlBordaDedicatoria: TWebPanel
          Left = 16
          Top = 8
          Width = 1407
          Height = 106
          Anchors = [akLeft, akTop, akRight, akBottom]
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 0
          PanelRole = wprAccentLeft
          CornerRadius = 10
          DesignSize = (
            1407
            106)
          object lblTagDedicatoria: TWebLabel
            Left = 16
            Top = 10
            Width = 193
            Height = 15
            Caption = 'DEDICAT'#211'RIA & PALAVRA DO DIA:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 15426341
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
          end
          object lblRefDedicatoria: TWebLabel
            Left = 240
            Top = 10
            Width = 695
            Height = 15
            Anchors = [akLeft, akTop, akRight]
            Caption = 'Jo'#227'o 3:16 (Almeida Revista e Corrigida - ARC)'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clNavy
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold, fsItalic]
            ParentFont = False
            ShowAccelChar = False
          end
          object lblTextoDedicatoria: TWebLabel
            Left = 16
            Top = 33
            Width = 1255
            Height = 62
            Anchors = [akLeft, akTop, akRight, akBottom]
            AutoSize = False
            Caption = 'Texto da dedicat'#243'ria...'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2171169
            Font.Height = -14
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            WordWrap = True
          end
          object btnProximaMensagem: TWebButton
            Left = 1271
            Top = 30
            Width = 120
            Height = 46
            Anchors = [akTop, akRight]
            ButtonStyle = wbsSecondary
            Caption = 'Pr'#243'xima'#13#10'Mensagem'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            TabOrder = 0
            OnClick = btnProximaMensagemClick
          end
        end
      end
      object pnlKpiStrip: TWebPanel
        Left = 0
        Top = 122
        Width = 1439
        Height = 108
        Align = alTop
        Color = 16579320
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 1
        PanelRole = wprBackground
        object pnlKpiHinos: TWebPanel
          Left = 16
          Top = 4
          Width = 186
          Height = 96
          Cursor = crHandPoint
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 0
          OnClick = btnAbrirHinosClick
          PanelRole = wprCard
          CardBadge = wcbNone
          CornerRadius = 10
          object pbKpiDotHinos: TPaintBox
            Tag = 1
            Left = 160
            Top = 12
            Width = 14
            Height = 14
            Cursor = crHandPoint
            OnClick = btnAbrirHinosClick
            OnPaint = pbKpiDotPaint
          end
          object lblKpiTitHinos: TWebLabel
            Left = 14
            Top = 12
            Width = 140
            Height = 14
            Cursor = crHandPoint
            AutoSize = False
            Caption = 'ACERVO DE HINOS'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9147492
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirHinosClick
            LabelStyle = wlsCustom
          end
          object lblKpiValHinos: TWebLabel
            Left = 14
            Top = 32
            Width = 158
            Height = 28
            Cursor = crHandPoint
            AutoSize = False
            Caption = '0'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -22
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirHinosClick
            LabelStyle = wlsCustom
          end
          object lblKpiSubHinos: TWebLabel
            Left = 14
            Top = 67
            Width = 158
            Height = 16
            Cursor = crHandPoint
            AutoSize = False
            Caption = 'Carregando hinos...'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9147492
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirHinosClick
            LabelStyle = wlsCustom
          end
        end
        object pnlKpiBiblia: TWebPanel
          Left = 212
          Top = 4
          Width = 186
          Height = 96
          Cursor = crHandPoint
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 1
          OnClick = btnAbrirBibliaClick
          PanelRole = wprCard
          CardBadge = wcbNone
          CornerRadius = 10
          object pbKpiDotBiblia: TPaintBox
            Tag = 2
            Left = 160
            Top = 12
            Width = 14
            Height = 14
            Cursor = crHandPoint
            OnClick = btnAbrirBibliaClick
            OnPaint = pbKpiDotPaint
          end
          object lblKpiTitBiblia: TWebLabel
            Left = 14
            Top = 12
            Width = 140
            Height = 14
            Cursor = crHandPoint
            AutoSize = False
            Caption = 'WMB & B'#205'BLIA (ARC)'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9147492
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirBibliaClick
            LabelStyle = wlsCustom
          end
          object lblKpiValBiblia: TWebLabel
            Left = 14
            Top = 32
            Width = 158
            Height = 28
            Cursor = crHandPoint
            AutoSize = False
            Caption = '0'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -22
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirBibliaClick
            LabelStyle = wlsCustom
          end
          object lblKpiSubBiblia: TWebLabel
            Left = 14
            Top = 67
            Width = 158
            Height = 16
            Cursor = crHandPoint
            AutoSize = False
            Caption = 'Carregando acervo...'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9147492
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirBibliaClick
            LabelStyle = wlsCustom
          end
        end
        object pnlKpiMaterias: TWebPanel
          Left = 408
          Top = 4
          Width = 186
          Height = 96
          Cursor = crHandPoint
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 2
          OnClick = btnAbrirMateriasClick
          PanelRole = wprCard
          CardBadge = wcbNone
          CornerRadius = 10
          object pbKpiDotMaterias: TPaintBox
            Tag = 3
            Left = 160
            Top = 12
            Width = 14
            Height = 14
            Cursor = crHandPoint
            OnClick = btnAbrirMateriasClick
            OnPaint = pbKpiDotPaint
          end
          object lblKpiTitMaterias: TWebLabel
            Left = 14
            Top = 12
            Width = 140
            Height = 14
            Cursor = crHandPoint
            AutoSize = False
            Caption = 'MAT'#201'RIAS DO CULTO'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9147492
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirMateriasClick
            LabelStyle = wlsCustom
          end
          object lblKpiValMaterias: TWebLabel
            Left = 14
            Top = 32
            Width = 158
            Height = 28
            Cursor = crHandPoint
            AutoSize = False
            Caption = '0 itens'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -22
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirMateriasClick
            LabelStyle = wlsCustom
          end
          object lblKpiSubMaterias: TWebLabel
            Left = 14
            Top = 67
            Width = 158
            Height = 16
            Cursor = crHandPoint
            AutoSize = False
            Caption = 'Verificando fila...'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9147492
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirMateriasClick
            LabelStyle = wlsCustom
          end
        end
        object pnlKpiDestaques: TWebPanel
          Left = 604
          Top = 4
          Width = 186
          Height = 96
          Cursor = crHandPoint
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 3
          OnClick = btnAbrirDestaquesClick
          PanelRole = wprCard
          CardBadge = wcbNone
          CornerRadius = 10
          object pbKpiDotDestaques: TPaintBox
            Tag = 4
            Left = 160
            Top = 12
            Width = 14
            Height = 14
            Cursor = crHandPoint
            OnClick = btnAbrirDestaquesClick
            OnPaint = pbKpiDotPaint
          end
          object lblKpiTitDestaques: TWebLabel
            Left = 14
            Top = 12
            Width = 140
            Height = 14
            Cursor = crHandPoint
            AutoSize = False
            Caption = 'DESTAQUES & CULTOS'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9147492
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirDestaquesClick
            LabelStyle = wlsCustom
          end
          object lblKpiValDestaques: TWebLabel
            Left = 14
            Top = 32
            Width = 158
            Height = 28
            Cursor = crHandPoint
            AutoSize = False
            Caption = '0 cultos'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -22
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirDestaquesClick
            LabelStyle = wlsCustom
          end
          object lblKpiSubDestaques: TWebLabel
            Left = 14
            Top = 67
            Width = 158
            Height = 16
            Cursor = crHandPoint
            AutoSize = False
            Caption = 'Carregando hist'#243'rico...'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9147492
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirDestaquesClick
            LabelStyle = wlsCustom
          end
        end
        object pnlKpiSaude: TWebPanel
          Left = 800
          Top = 4
          Width = 184
          Height = 96
          Cursor = crHandPoint
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 4
          OnClick = btnAbrirConfigClick
          PanelRole = wprCard
          CardBadge = wcbNone
          CornerRadius = 10
          object pbKpiDotSaude: TPaintBox
            Tag = 5
            Left = 158
            Top = 12
            Width = 14
            Height = 14
            Cursor = crHandPoint
            OnClick = btnAbrirConfigClick
            OnPaint = pbKpiDotPaint
          end
          object lblKpiTitSaude: TWebLabel
            Left = 14
            Top = 12
            Width = 138
            Height = 14
            Cursor = crHandPoint
            AutoSize = False
            Caption = 'PRONTID'#195'O SISTEMA'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9147492
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirConfigClick
            LabelStyle = wlsCustom
          end
          object lblKpiValSaude: TWebLabel
            Left = 14
            Top = 32
            Width = 156
            Height = 28
            Cursor = crHandPoint
            AutoSize = False
            Caption = 'Verificando...'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -22
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirConfigClick
            LabelStyle = wlsCustom
          end
          object lblKpiSubSaude: TWebLabel
            Left = 14
            Top = 67
            Width = 156
            Height = 16
            Cursor = crHandPoint
            AutoSize = False
            Caption = 'Checando ambiente...'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9147492
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            OnClick = btnAbrirConfigClick
            LabelStyle = wlsCustom
          end
        end
      end
      object pnlModulos: TWebPanel
        Left = 0
        Top = 230
        Width = 1439
        Height = 409
        Align = alClient
        Color = 16579320
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 2
        PanelRole = wprBackground
        object pnlTileHinos: TWebPanel
          Left = 40
          Top = 30
          Width = 440
          Height = 160
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 0
          PanelRole = wprCard
          CardBadge = wcbHinos
          CornerRadius = 10
          object lblIconHinos: TWebLabel
            Left = 20
            Top = 16
            Width = 42
            Height = 42
            Alignment = taCenter
            AutoSize = False
            Caption = 'H'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 15426341
            Font.Height = -20
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            Layout = tlCenter
            Visible = False
          end
          object lblTituloHinos: TWebLabel
            Left = 74
            Top = 24
            Width = 162
            Height = 25
            Caption = 'LETRAS DE HINOS'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -19
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
          end
          object lblDescHinos: TWebLabel
            Left = 20
            Top = 60
            Width = 395
            Height = 45
            AutoSize = False
            Caption = 
              'Pesquisa r'#225'pida por n'#250'mero (3 d'#237'gitos), t'#237'tulo, autor e letras d' +
              'e m'#250'sicas. Abertura direta no PowerPoint sem necessidade de dtSe' +
              'arch.'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9139300
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            WordWrap = True
          end
          object btnAbrirHinos: TWebButton
            Left = 20
            Top = 110
            Width = 400
            Height = 36
            ButtonStyle = wbsPrimary
            Caption = 'Acessar Hinos e PowerPoint ->'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            TabOrder = 0
            OnClick = btnAbrirHinosClick
          end
        end
        object pnlTileMaterias: TWebPanel
          Left = 525
          Top = 30
          Width = 440
          Height = 160
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 1
          PanelRole = wprCard
          CardBadge = wcbMaterias
          CornerRadius = 10
          object lblIconMaterias: TWebLabel
            Left = 20
            Top = 16
            Width = 42
            Height = 42
            Alignment = taCenter
            AutoSize = False
            Caption = 'M'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 12542464
            Font.Height = -20
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            Layout = tlCenter
            Visible = False
          end
          object lblTituloMaterias: TWebLabel
            Left = 74
            Top = 24
            Width = 206
            Height = 25
            Caption = 'MAT'#201'RIAS SEPARADAS'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -19
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
          end
          object lblDescMaterias: TWebLabel
            Left = 20
            Top = 60
            Width = 395
            Height = 45
            AutoSize = False
            Caption = 
              'Separa'#231#227'o de v'#237'deos e imagens para rodar no culto. Escolha o mon' +
              'itor do Windows (tel'#227'o/secund'#225'rio) com reprodu'#231#227'o em tela cheia.'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9139300
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            WordWrap = True
          end
          object btnAbrirMaterias: TWebButton
            Left = 20
            Top = 110
            Width = 400
            Height = 36
            ButtonStyle = wbsSuccess
            Caption = 'Acessar Mat'#233'rias Separadas ->'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            TabOrder = 0
            OnClick = btnAbrirMateriasClick
          end
        end
        object pnlTileDestaques: TWebPanel
          Left = 40
          Top = 220
          Width = 440
          Height = 160
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 2
          PanelRole = wprCard
          CardBadge = wcbDestaques
          CornerRadius = 10
          object lblIconDestaques: TWebLabel
            Left = 20
            Top = 16
            Width = 42
            Height = 42
            Alignment = taCenter
            AutoSize = False
            Caption = 'D'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clGreen
            Font.Height = -20
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            Layout = tlCenter
            Visible = False
          end
          object lblTituloDestaques: TWebLabel
            Left = 74
            Top = 24
            Width = 204
            Height = 25
            Caption = 'DESTAQUES DO CULTO'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -19
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
          end
          object lblDescDestaques: TWebLabel
            Left = 20
            Top = 60
            Width = 395
            Height = 45
            AutoSize = False
            Caption = 
              'Anota'#231#245'es do culto, pregador e fatos marcantes com exporta'#231#227'o au' +
              'tom'#225'tica para arquivo TXT na pasta do sistema.'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9139300
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            WordWrap = True
          end
          object btnAbrirDestaques: TWebButton
            Left = 20
            Top = 110
            Width = 400
            Height = 36
            ButtonStyle = wbsPrimary
            Caption = 'Acessar Destaques do Culto ->'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            TabOrder = 0
            OnClick = btnAbrirDestaquesClick
          end
        end
        object pnlTileConfig: TWebPanel
          Left = 525
          Top = 220
          Width = 440
          Height = 160
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 3
          PanelRole = wprCard
          CardBadge = wcbConfig
          CornerRadius = 10
          object lblIconConfig: TWebLabel
            Left = 20
            Top = 16
            Width = 42
            Height = 42
            Alignment = taCenter
            AutoSize = False
            Caption = 'C'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 5395026
            Font.Height = -20
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            Layout = tlCenter
            Visible = False
          end
          object lblTituloConfig: TWebLabel
            Left = 74
            Top = 24
            Width = 157
            Height = 25
            Caption = 'CONFIGURA'#199#213'ES'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -19
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
          end
          object lblDescConfig: TWebLabel
            Left = 20
            Top = 60
            Width = 395
            Height = 45
            AutoSize = False
            Caption = 
              'Cadastro de operadores de letras, controle de acessos e defini'#231#227 +
              'o de caminhos das pastas de PowerPoint e TXT.'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9139300
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            WordWrap = True
          end
          object btnAbrirConfig: TWebButton
            Left = 20
            Top = 110
            Width = 400
            Height = 36
            ButtonStyle = wbsDark
            Caption = 'Acessar Configura'#231#245'es ->'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            TabOrder = 0
            OnClick = btnAbrirConfigClick
          end
        end
        object pnlTileBiblia: TWebPanel
          Left = 40
          Top = 220
          Width = 440
          Height = 160
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 4
          PanelRole = wprCard
          CardBadge = wcbBiblia
          CornerRadius = 10
          object lblIconBiblia: TWebLabel
            Left = 20
            Top = 16
            Width = 42
            Height = 42
            Alignment = taCenter
            AutoSize = False
            Caption = 'B'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 611252
            Font.Height = -20
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            Layout = tlCenter
            Visible = False
          end
          object lblTituloBiblia: TWebLabel
            Left = 74
            Top = 24
            Width = 154
            Height = 25
            Caption = 'B'#205'BLIA SAGRADA'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 611252
            Font.Height = -19
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
          end
          object lblDescBiblia: TWebLabel
            Left = 20
            Top = 60
            Width = 395
            Height = 45
            AutoSize = False
            Caption = 
              'Apresenta'#231#227'o de leitura b'#237'blica (Jo'#227'o Ferreira de Almeida Revist' +
              'a e Corrigida - ARC) com est'#250'dio Preview/Program e proje'#231#227'o no t' +
              'el'#227'o.'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9139300
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            WordWrap = True
          end
          object btnAbrirBiblia: TWebButton
            Left = 20
            Top = 110
            Width = 400
            Height = 36
            ButtonStyle = wbsWarning
            Caption = 'Acessar Leitura B'#237'blica (ARC) ->'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            TabOrder = 0
            OnClick = btnAbrirBibliaClick
          end
        end
      end
    end
  end
  object pnlStatus: TWebPanel
    Left = 0
    Top = 804
    Width = 1447
    Height = 36
    Align = alBottom
    Color = clWhite
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 2
    PanelRole = wprStatusBar
    DesignSize = (
      1447
      36)
    object pbStatusPills: TPaintBox
      Left = 12
      Top = 1
      Width = 790
      Height = 34
      Cursor = crHandPoint
      Hint = 'Clique para atualizar os KPIs e o status do sistema'
      OnClick = btnAtualizarStatusClick
      OnPaint = pbStatusPillsPaint
    end
    object lblHora: TWebLabel
      Left = 1331
      Top = 10
      Width = 103
      Height = 13
      Alignment = taRightJustify
      Anchors = [akTop, akRight]
      Caption = '02/11/2026 00:00:00'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9147492
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
      LabelStyle = wlsCustom
    end
    object btnAtualizarStatus: TWebButton
      Left = 1249
      Top = 6
      Width = 88
      Height = 24
      Anchors = [akTop, akRight]
      ButtonStyle = wbsSecondary
      Caption = 'Atualizar'
      CornerRadius = 6
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnAtualizarStatusClick
    end
  end
  object tmrRelogio: TTimer
    OnTimer = tmrRelogioTimer
    Left = 300
    Top = 18
  end
end
