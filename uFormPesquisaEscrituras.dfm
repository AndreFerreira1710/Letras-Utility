object FormPesquisaEscrituras: TFormPesquisaEscrituras
  Left = 300
  Top = 80
  AutoScroll = False
  Caption = 'Pesquisa nas Escrituras'
  ClientHeight = 753
  ClientWidth = 1164
  Color = 16579320
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  OldCreateOrder = False
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnKeyDown = FormKeyDown
  OnResize = FormResize
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlTopo: TWebPanel
    Left = 0
    Top = 0
    Width = 1164
    Height = 112
    Align = alTop
    Color = clWhite
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentFont = False
    ParentBackground = False
    PanelRole = wprTopHeader
    object lblTitulo: TWebLabel
      Left = 16
      Top = 10
      Width = 300
      Height = 20
      Caption = 'PESQUISA NAS ESCRITURAS'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
      LabelStyle = wlsCustom
    end
    object lblSubtitulo: TWebLabel
      Left = 16
      Top = 32
      Width = 700
      Height = 15
      AutoSize = False
      Caption = 'B'#237'blia Almeida ARC e Mensagens de W. M. Branham  '#8226'  refer'#234'ncia, palavras, frase exata ou uma pergunta para a IA'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ShowAccelChar = False
      LabelStyle = wlsCustom
    end
    object btnJanela: TWebButton
      Left = 838
      Top = 12
      Width = 150
      Height = 30
      Hint = 'Tira a Pesquisa da aba e abre numa janela separada (ex.: no segundo monitor)'
      ButtonStyle = wbsSecondary
      Caption = 'Abrir em janela'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      IconKind = wikLayers
      ParentShowHint = False
      ShowHint = True
      TabOrder = 0
      OnClick = btnJanelaClick
    end
    object btnIrProjecao: TWebButton
      Left = 996
      Top = 12
      Width = 152
      Height = 30
      ButtonStyle = wbsGhostBlue
      Caption = 'Ir para a Proje'#231#227'o'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      IconKind = wikMonitorPlay
      TabOrder = 1
      OnClick = btnIrProjecaoClick
    end
    object edtConsulta: TWebEdit
      Left = 16
      Top = 58
      Width = 470
      Height = 34
      Hint = 'F3 volta para c'#225'. Enter pesquisa; seta para baixo vai aos resultados.'
      Color = clWhite
      Ctl3D = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentCtl3D = False
      ParentShowHint = False
      ShowHint = True
      TabOrder = 2
      OnChange = edtConsultaChange
      OnKeyDown = edtConsultaKeyDown
      EditKind = wekSearch
      Placeholder = 'Jo 3:16   '#8226'   "frase exata"   '#8226'   palavras   '#8226'   ou pergunte: onde o profeta fala do esquilo?'
      ShortcutBadge = 'F3'
    end
    object btnPesquisar: TWebButton
      Left = 496
      Top = 58
      Width = 110
      Height = 34
      ButtonStyle = wbsPrimary
      Caption = 'Pesquisar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      IconKind = wikSearch
      TabOrder = 3
      OnClick = btnPesquisarClick
    end
    object lblFonte: TWebLabel
      Left = 618
      Top = 50
      Width = 60
      Height = 13
      Caption = 'FONTE'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -10
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
      LabelStyle = wlsCustom
    end
    object btnFonteMsg: TWebButton
      Left = 618
      Top = 64
      Width = 96
      Height = 28
      ButtonStyle = wbsPrimary
      Caption = 'Mensagens'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 4
      OnClick = btnFonteClick
    end
    object btnFonteBib: TWebButton
      Left = 718
      Top = 64
      Width = 70
      Height = 28
      ButtonStyle = wbsSecondary
      Caption = 'B'#237'blia'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 5
      OnClick = btnFonteClick
    end
    object btnFonteAmbas: TWebButton
      Left = 792
      Top = 64
      Width = 70
      Height = 28
      ButtonStyle = wbsSecondary
      Caption = 'Ambas'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 6
      OnClick = btnFonteClick
    end
    object lblModo: TWebLabel
      Left = 878
      Top = 50
      Width = 60
      Height = 13
      Caption = 'MODO'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -10
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
      LabelStyle = wlsCustom
    end
    object btnModoAuto: TWebButton
      Left = 878
      Top = 64
      Width = 58
      Height = 28
      Hint = 'Reconhece sozinho: refer'#234'ncia, "frase", palavras ou pergunta (IA)'
      ButtonStyle = wbsPrimary
      Caption = 'Auto'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      TabOrder = 7
      OnClick = btnModoClick
    end
    object btnModoPalavras: TWebButton
      Left = 940
      Top = 64
      Width = 76
      Height = 28
      ButtonStyle = wbsSecondary
      Caption = 'Palavras'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 8
      OnClick = btnModoClick
    end
    object btnModoFrase: TWebButton
      Left = 1020
      Top = 64
      Width = 62
      Height = 28
      ButtonStyle = wbsSecondary
      Caption = 'Frase'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 9
      OnClick = btnModoClick
    end
    object btnModoIA: TWebButton
      Left = 1086
      Top = 64
      Width = 62
      Height = 28
      Hint = 'Pergunta em linguagem natural (s'#243' nas Mensagens)'
      ButtonStyle = wbsSecondary
      Caption = 'IA'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      IconKind = wikSparkles
      ParentShowHint = False
      ShowHint = True
      TabOrder = 10
      OnClick = btnModoClick
    end
    object lblDica: TWebLabel
      Left = 18
      Top = 95
      Width = 470
      Height = 14
      AutoSize = False
      Caption = ''
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ShowAccelChar = False
      LabelStyle = wlsCustom
    end
  end
  object tabBarPesquisa: TWebTabBar
    Left = 0
    Top = 112
    Width = 1164
    Height = 40
    Cursor = crHandPoint
    AllowCloseTabs = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    PageControl = pgcPesquisa
    OnTabChange = tabBarPesquisaTabChange
  end
  object pgcPesquisa: TPageControl
    Left = 0
    Top = 152
    Width = 1164
    Height = 601
    ActivePage = tsResultados
    Align = alClient
    TabOrder = 30
    object tsResultados: TTabSheet
      Caption = '  Resultados  '
      object pnlFiltros: TWebPanel
        Left = 0
        Top = 0
        Width = 230
        Height = 561
        Align = alLeft
        Color = clWhite
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        ParentBackground = False
        PanelRole = wprSidePanel
        object lblFiltrosHeader: TWebLabel
          Left = 14
          Top = 12
          Width = 190
          Height = 15
          Caption = 'FILTROS'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2758415
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
          LabelStyle = wlsCustom
        end
        object lblPeriodo: TWebLabel
          Left = 14
          Top = 42
          Width = 200
          Height = 15
          Caption = 'Per'#237'odo das Mensagens'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
          LabelStyle = wlsCustom
        end
        object cboAnoIni: TWebComboBox
          Left = 14
          Top = 60
          Width = 86
          Height = 24
          Style = csOwnerDrawFixed
          Color = clWhite
          Ctl3D = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ItemHeight = 28
          ParentCtl3D = False
          TabOrder = 11
        end
        object lblAte: TWebLabel
          Left = 106
          Top = 64
          Width = 20
          Height = 15
          Caption = 'at'#233
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 9139300
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ShowAccelChar = False
          LabelStyle = wlsCustom
        end
        object cboAnoFim: TWebComboBox
          Left = 128
          Top = 60
          Width = 86
          Height = 24
          Style = csOwnerDrawFixed
          Color = clWhite
          Ctl3D = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ItemHeight = 28
          ParentCtl3D = False
          TabOrder = 12
        end
        object lblEscopoBib: TWebLabel
          Left = 14
          Top = 98
          Width = 200
          Height = 15
          Caption = 'Escopo na B'#237'blia'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
          LabelStyle = wlsCustom
        end
        object cboEscopoBib: TWebComboBox
          Left = 14
          Top = 116
          Width = 200
          Height = 24
          Style = csOwnerDrawFixed
          Color = clWhite
          Ctl3D = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ItemHeight = 28
          ParentCtl3D = False
          TabOrder = 13
        end
        object lblCombinar: TWebLabel
          Left = 14
          Top = 154
          Width = 200
          Height = 15
          Caption = 'Palavras no mesmo trecho'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
          LabelStyle = wlsCustom
        end
        object btnCombTodas: TWebButton
          Left = 14
          Top = 172
          Width = 98
          Height = 28
          ButtonStyle = wbsPrimary
          Caption = 'Todas'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 14
          OnClick = btnCombinarClick
        end
        object btnCombQualquer: TWebButton
          Left = 116
          Top = 172
          Width = 98
          Height = 28
          ButtonStyle = wbsSecondary
          Caption = 'Qualquer'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 15
          OnClick = btnCombinarClick
        end
        object lblOrdem: TWebLabel
          Left = 14
          Top = 212
          Width = 200
          Height = 15
          Caption = 'Ordem das Mensagens'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
          LabelStyle = wlsCustom
        end
        object cboOrdem: TWebComboBox
          Left = 14
          Top = 230
          Width = 200
          Height = 24
          Style = csOwnerDrawFixed
          Color = clWhite
          Ctl3D = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ItemHeight = 28
          ParentCtl3D = False
          TabOrder = 16
        end
        object lblEstudoHeader: TWebLabel
          Left = 14
          Top = 272
          Width = 200
          Height = 15
          Caption = 'ESTUDO ATIVO'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2758415
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
          LabelStyle = wlsCustom
        end
        object lblEstudoAtivo: TWebLabel
          Left = 14
          Top = 292
          Width = 200
          Height = 30
          AutoSize = False
          WordWrap = True
          Caption = 'Nenhum estudo aberto'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ShowAccelChar = False
          LabelStyle = wlsCustom
        end
        object btnVerEstudos: TWebButton
          Left = 14
          Top = 324
          Width = 200
          Height = 28
          ButtonStyle = wbsSecondary
          Caption = 'Abrir Estudos'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          IconKind = wikBookOpen
          TabOrder = 17
          OnClick = btnVerEstudosClick
        end
        object lblRecentes: TWebLabel
          Left = 14
          Top = 366
          Width = 200
          Height = 15
          Caption = 'PESQUISAS RECENTES'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2758415
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
          LabelStyle = wlsCustom
        end
        object lbRecentes: TWebListBox
          Left = 8
          Top = 386
          Width = 214
          Height = 167
          Anchors = [akLeft, akTop, akRight, akBottom]
          BorderStyle = bsNone
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ItemHeight = 30
          TabOrder = 18
          ShowIndexPills = False
          OnClick = lbRecentesClick
        end
      end
      object pnlLeitor: TWebPanel
        Left = 764
        Top = 0
        Width = 400
        Height = 561
        Align = alRight
        Color = clWhite
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        ParentBackground = False
        PanelRole = wprSidePanel
        object pnlLeitorTopo: TWebPanel
          Left = 0
          Top = 0
          Width = 400
          Height = 64
          Align = alTop
          Color = 16579320
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ParentBackground = False
          PanelRole = wprToolbar
          object lblLeitorTitulo: TWebLabel
            Left = 12
            Top = 10
            Width = 300
            Height = 18
            AutoSize = False
            Anchors = [akLeft, akTop, akRight]
            Caption = 'Leitor'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            LabelStyle = wlsCustom
          end
          object lblLeitorSub: TWebLabel
            Left = 12
            Top = 32
            Width = 300
            Height = 15
            AutoSize = False
            Anchors = [akLeft, akTop, akRight]
            Caption = 'Escolha um resultado para ler com o contexto'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 9139300
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            LabelStyle = wlsCustom
          end
          object btnLeitorAnt: TWebButton
            Left = 318
            Top = 16
            Width = 34
            Height = 30
            Anchors = [akTop, akRight]
            Hint = 'Par'#225'grafo/vers'#237'culo anterior'
            ButtonStyle = wbsSecondary
            Caption = '<'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ParentShowHint = False
            ShowHint = True
            TabOrder = 19
            OnClick = btnLeitorAntClick
          end
          object btnLeitorProx: TWebButton
            Left = 356
            Top = 16
            Width = 34
            Height = 30
            Anchors = [akTop, akRight]
            Hint = 'Pr'#243'ximo par'#225'grafo/vers'#237'culo'
            ButtonStyle = wbsSecondary
            Caption = '>'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ParentShowHint = False
            ShowHint = True
            TabOrder = 20
            OnClick = btnLeitorProxClick
          end
        end
        object pnlLeitorAcoes: TWebPanel
          Left = 0
          Top = 437
          Width = 400
          Height = 124
          Align = alBottom
          Color = 16579320
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ParentBackground = False
          PanelRole = wprToolbar
          object btnEnviarPreview: TWebButton
            Left = 10
            Top = 8
            Width = 186
            Height = 34
            Hint = 'Manda para o Preview da Proje'#231#227'o (Enter ou duplo-clique)'
            ButtonStyle = wbsPrimary
            Caption = 'Enviar ao Preview'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            IconKind = wikEye
            ParentShowHint = False
            ShowHint = True
            TabOrder = 21
            OnClick = btnEnviarPreviewClick
          end
          object btnProjetarVivo: TWebButton
            Left = 204
            Top = 8
            Width = 186
            Height = 34
            Hint = 'Coloca no tel'#227'o agora (F5 ou Ctrl+Enter)'
            ButtonStyle = wbsDanger
            Caption = 'Projetar ao vivo [F5]'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            IconKind = wikCast
            ParentShowHint = False
            ShowHint = True
            TabOrder = 22
            OnClick = btnProjetarVivoClick
          end
          object btnAddAgenda: TWebButton
            Left = 10
            Top = 46
            Width = 122
            Height = 30
            Hint = 'Adiciona '#224' Agenda do Culto (aparece na Fila da Proje'#231#227'o)'
            ButtonStyle = wbsGhostBlue
            Caption = '+ Agenda'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ParentShowHint = False
            ShowHint = True
            TabOrder = 23
            OnClick = btnAddAgendaClick
          end
          object btnAddEstudo: TWebButton
            Left = 136
            Top = 46
            Width = 122
            Height = 30
            Hint = 'Adiciona ao Estudo ativo'
            ButtonStyle = wbsWarning
            Caption = '+ Estudo'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ParentShowHint = False
            ShowHint = True
            TabOrder = 24
            OnClick = btnAddEstudoClick
          end
          object btnCopiar: TWebButton
            Left = 262
            Top = 46
            Width = 128
            Height = 30
            ButtonStyle = wbsSecondary
            Caption = 'Copiar'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            IconKind = wikCopy
            TabOrder = 25
            OnClick = btnCopiarClick
          end
          object btnAbrirNaProjecao: TWebButton
            Left = 10
            Top = 82
            Width = 248
            Height = 30
            ButtonStyle = wbsSecondary
            Caption = 'Abrir serm'#227'o na Proje'#231#227'o'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            IconKind = wikBookOpen
            TabOrder = 26
            OnClick = btnAbrirNaProjecaoClick
          end
          object btnSelecaoPar: TWebButton
            Left = 262
            Top = 82
            Width = 128
            Height = 30
            Hint = 'Abre a sele'#231#227'o de par'#225'grafos do serm'#227'o (copiar, imprimir, projetar)'
            ButtonStyle = wbsSecondary
            Caption = 'Sele'#231#227'o '#167
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ParentShowHint = False
            ShowHint = True
            TabOrder = 27
            OnClick = btnSelecaoParClick
          end
        end
        object lbLeitor: TWebListBox
          Left = 0
          Top = 0
          Width = 300
          Height = 300
          Style = lbOwnerDrawVariable
          Align = alClient
          BorderStyle = bsNone
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ItemHeight = 60
          TabOrder = 28
          ShowIndexPills = False
          OnClick = lbLeitorClick
          OnDblClick = lbLeitorDblClick
          OnDrawItem = lbLeitorDrawItem
          OnKeyDown = lbLeitorKeyDown
          OnMeasureItem = lbLeitorMeasureItem
        end
      end
      object pnlCentro: TWebPanel
        Left = 230
        Top = 0
        Width = 534
        Height = 561
        Align = alClient
        Color = 16579320
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        ParentBackground = False
        PanelRole = wprBackground
        object pnlResumoIA: TWebPanel
          Left = 0
          Top = 0
          Width = 534
          Height = 96
          Align = alTop
          Color = 15465471
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ParentBackground = False
          PanelRole = wprCard
          object lblResumoIATitulo: TWebLabel
            Left = 14
            Top = 8
            Width = 300
            Height = 15
            Caption = 'RESUMO DA IA'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 611252
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
            LabelStyle = wlsCustom
          end
          object lblResumoIA: TWebLabel
            Left = 14
            Top = 26
            Width = 500
            Height = 62
            AutoSize = False
            WordWrap = True
            Caption = ''
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            LabelStyle = wlsCustom
          end
        end
        object pnlStatus: TWebPanel
          Left = 0
          Top = 96
          Width = 534
          Height = 30
          Align = alTop
          Color = 16579320
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ParentBackground = False
          PanelRole = wprToolbar
          object lblStatus: TWebLabel
            Left = 12
            Top = 7
            Width = 510
            Height = 15
            AutoSize = False
            Anchors = [akLeft, akTop, akRight]
            Caption = 'Digite acima e tecle Enter.'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 5587251
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
            LabelStyle = wlsCustom
          end
        end
        object lbResultados: TWebListBox
          Left = 0
          Top = 0
          Width = 300
          Height = 300
          Style = lbOwnerDrawVariable
          Align = alClient
          BorderStyle = bsNone
          Color = 16381425
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ItemHeight = 80
          EmptyTitle = 'Pesquise na B'#237'blia e nas Mensagens'
          EmptySubtitle = 'Refer'#234'ncia, palavras, "frase" ou uma pergunta para a IA.'
          TabOrder = 29
          ShowIndexPills = False
          OnClick = lbResultadosClick
          OnDblClick = lbResultadosDblClick
          OnDrawItem = lbResultadosDrawItem
          OnKeyDown = lbResultadosKeyDown
          OnMeasureItem = lbResultadosMeasureItem
        end
      end
    end
    object tsEstudos: TTabSheet
      Caption = '  Estudos  '
      ImageIndex = 1
      object pnlEstudoWrap: TWebPanel
        Left = 0
        Top = 0
        Width = 1156
        Height = 386
        Align = alClient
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
        object pnlColListaEstudos: TWebPanel
          Left = 0
          Top = 0
          Width = 310
          Height = 386
          Align = alLeft
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 0
          PanelRole = wprSidePanel
          object pnlTopoListaEstudos: TWebPanel
            Left = 0
            Top = 0
            Width = 310
            Height = 42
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
            PanelRole = wprToolbar
            object lblListaEstudosHeader: TWebLabel
              Left = 10
              Top = 13
              Width = 90
              Height = 15
              Caption = 'MEUS ESTUDOS'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 2758415
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              ShowAccelChar = False
            end
            object btnNovoEstudo: TWebButton
              Left = 122
              Top = 7
              Width = 66
              Height = 28
              ButtonStyle = wbsPrimary
              Caption = '+ Novo'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 0
              OnClick = btnNovoEstudoClick
            end
            object btnRenomearEstudo: TWebButton
              Left = 192
              Top = 7
              Width = 56
              Height = 28
              ButtonStyle = wbsSecondary
              Caption = 'Editar'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 1
              OnClick = btnRenomearEstudoClick
            end
            object btnExcluirEstudo: TWebButton
              Left = 252
              Top = 7
              Width = 50
              Height = 28
              ButtonStyle = wbsDanger
              Caption = 'Excl.'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 2
              OnClick = btnExcluirEstudoClick
            end
          end
          object lbEstudos: TWebListBox
            Left = 0
            Top = 42
            Width = 310
            Height = 344
            Style = lbOwnerDrawFixed
            Align = alClient
            BorderStyle = bsNone
            Color = clWhite
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 5587251
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = []
            ItemHeight = 54
            ParentFont = False
            TabOrder = 1
            OnClick = lbEstudosClick
            OnDrawItem = lbEstudosDrawItem
          end
        end
        object pnlColItensEstudo: TWebPanel
          Left = 310
          Top = 0
          Width = 846
          Height = 386
          Align = alClient
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 1
          PanelRole = wprSidePanel
          object pnlTopoItensEstudo: TWebPanel
            Left = 0
            Top = 0
            Width = 846
            Height = 42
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
            PanelRole = wprToolbar
            object lblTituloEstudoAtivo: TWebLabel
              Left = 12
              Top = 13
              Width = 300
              Height = 15
              AutoSize = False
              Caption = 'ITENS DO ESTUDO'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 2758415
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              ShowAccelChar = False
            end
            object btnEstudoAddAgenda: TWebButton
              Left = 314
              Top = 7
              Width = 82
              Height = 28
              Hint = 'Manda o estudo para a Agenda do Culto (os itens aparecem na Fila da Proje'#231#227'o)'
              ButtonStyle = wbsGhostBlue
              Caption = '+ Agenda'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              ParentShowHint = False
              ShowHint = True
              TabOrder = 7
              OnClick = btnEstudoAddAgendaClick
            end
            object btnEstudoAddComentario: TWebButton
              Left = 400
              Top = 7
              Width = 104
              Height = 28
              ButtonStyle = wbsSecondary
              Caption = '+ Coment'#225'rio'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 0
              OnClick = btnEstudoAddComentarioClick
            end
            object btnEstudoEditarNota: TWebButton
              Left = 508
              Top = 7
              Width = 80
              Height = 28
              ButtonStyle = wbsSecondary
              Caption = 'Nota Item'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 1
              OnClick = btnEstudoEditarNotaClick
            end
            object btnEstudoSubirItem: TWebButton
              Left = 592
              Top = 7
              Width = 54
              Height = 28
              ButtonStyle = wbsSecondary
              Caption = 'Subir'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 2
              OnClick = btnEstudoSubirItemClick
            end
            object btnEstudoDescerItem: TWebButton
              Left = 650
              Top = 7
              Width = 58
              Height = 28
              ButtonStyle = wbsSecondary
              Caption = 'Descer'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 3
              OnClick = btnEstudoDescerItemClick
            end
            object btnEstudoRemoverItem: TWebButton
              Left = 712
              Top = 7
              Width = 68
              Height = 28
              ButtonStyle = wbsDanger
              Caption = 'Remover'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 4
              OnClick = btnEstudoRemoverItemClick
            end
            object btnEstudoExportarRTF: TWebButton
              Left = 784
              Top = 7
              Width = 74
              Height = 28
              ButtonStyle = wbsSecondary
              Caption = 'Gerar RTF'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 5
              OnClick = btnEstudoExportarRTFClick
            end
            object btnEstudoProjetarItem: TWebButton
              Left = 862
              Top = 7
              Width = 76
              Height = 28
              ButtonStyle = wbsPrimary
              Caption = 'Projetar'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 6
              OnClick = btnEstudoProjetarItemClick
            end
          end
          object lbItensEstudo: TWebListBox
            Left = 0
            Top = 42
            Width = 846
            Height = 344
            Style = lbOwnerDrawFixed
            Align = alClient
            BorderStyle = bsNone
            Color = 16316664
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 5587251
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = []
            ItemHeight = 82
            ParentFont = False
            TabOrder = 1
            OnClick = lbItensEstudoClick
            OnDblClick = btnEstudoProjetarItemClick
            OnDrawItem = lbItensEstudoDrawItem
            OnKeyDown = lbItensEstudoKeyDown
            EmptyTitle = 'Estudo sem itens'
            EmptySubtitle = 'Use + Estudo nos resultados da pesquisa ou na Proje'#231#227'o.'
          end
        end
      end
    end
  end
  object dlgSalvarEstudo: TSaveDialog
    DefaultExt = 'rtf'
    Filter = 'Documento Rich Text (*.rtf)|*.rtf|Arquivo de Texto (*.txt)|*.txt'
    Title = 'Exportar Estudo do Culto'
    Left = 660
    Top = 420
  end
end
