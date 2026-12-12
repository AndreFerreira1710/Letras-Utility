object FormBuscaLetraWeb: TFormBuscaLetraWeb
  Left = 180
  Top = 80
  BorderStyle = bsDialog
  Caption = 'Pesquisador de Letras na Internet (letras.mus.br) - Somente Crer'
  ClientHeight = 680
  ClientWidth = 1120
  Color = 15855857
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
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlHeader: TWebPanel
    Left = 0
    Top = 0
    Width = 1120
    Height = 60
    Align = alTop
    BevelOuter = bvNone
    Color = 16774895
    TabOrder = 0
    PanelRole = wprTopHeader
    object lblTituloForm: TWebLabel
      Left = 20
      Top = 10
      Width = 530
      Height = 19
      Caption = 'PESQUISADOR DE LETRAS NA INTERNET - FACILITADOR DE SLIDES'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9058846
      Font.Height = -16
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblSubTitulo: TWebLabel
      Left = 20
      Top = 34
      Width = 650
      Height = 15
      Caption = 
        'Pesquise pelo t'#237'tulo do hino, cantor/hin'#225'rio ou por qualquer fra' +
        'se da letra na internet (https://www.letras.mus.br).'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 6904903
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
    end
  end
  object pnlBarraBusca: TWebPanel
    Left = 0
    Top = 60
    Width = 1120
    Height = 92
    Align = alTop
    BevelOuter = bvNone
    Color = 16579836
    TabOrder = 1
    PanelRole = wprToolbar
    object pnlBadgeWeb: TWebPanel
      Left = 20
      Top = 12
      Width = 205
      Height = 34
      Caption = 'WEB: letras.mus.br (Ativo)'
      Color = 16121324
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 4611846
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      PanelRole = wprStatusPill
    end
    object edtBuscaWeb: TWebEdit
      Left = 234
      Top = 15
      Width = 716
      Height = 28
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      TabOrder = 1
      OnKeyDown = edtBuscaWebKeyDown
    end
    object btnPesquisarWeb: TWebButton
      Left = 960
      Top = 12
      Width = 140
      Height = 34
      Caption = 'Pesquisar [Enter]'
      TabOrder = 2
      OnClick = btnPesquisarWebClick
      ButtonStyle = wbsPrimary
    end
    object chkLetrasMusBr: TWebToggle
      Left = 20
      Top = 58
      Width = 140
      Height = 20
      Hint = 'Pesquisa no '#237'ndice do letras.mus.br (recomendado)'
      Caption = 'letras.mus.br'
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
      TabOrder = 3
      OnClick = FonteToggleClick
    end
    object chkFonteLetrasComBr: TWebToggle
      Left = 170
      Top = 58
      Width = 140
      Height = 20
      Hint = 'Pesquisa e letra completa do letras.com.br'
      Caption = 'letras.com.br'
      Checked = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2957086
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      State = cbChecked
      TabOrder = 4
      OnClick = FonteToggleClick
    end
    object chkFonteHarpa: TWebToggle
      Left = 320
      Top = 58
      Width = 165
      Height = 20
      Hint = 'Hinos da Harpa Crist'#227' (louvoresdaharpa.com.br)'
      Caption = 'Louvores da Harpa'
      Checked = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2957086
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      State = cbChecked
      TabOrder = 5
      OnClick = FonteToggleClick
    end
    object chkFonteVagalume: TWebToggle
      Left = 495
      Top = 58
      Width = 110
      Height = 20
      Hint = 'Usado para obter a letra (o Vagalume n'#227'o tem pesquisa aberta)'
      Caption = 'Vagalume'
      Checked = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2957086
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      State = cbChecked
      TabOrder = 6
      OnClick = FonteToggleClick
    end
    object chkFonteGenius: TWebToggle
      Left = 615
      Top = 58
      Width = 100
      Height = 20
      Hint = 'Pesquisa e letra do Genius (louvor contempor'#226'neo)'
      Caption = 'Genius'
      Checked = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2957086
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      State = cbChecked
      TabOrder = 7
      OnClick = FonteToggleClick
    end
    object chkFonteLrcLib: TWebToggle
      Left = 725
      Top = 58
      Width = 100
      Height = 20
      Hint = 'Base aberta de letras (pouca cobertura de hinos)'
      Caption = 'LRCLIB'
      Checked = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2957086
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      State = cbChecked
      TabOrder = 8
      OnClick = FonteToggleClick
    end
  end
  object pnlCorpo: TWebPanel
    Left = 0
    Top = 152
    Width = 1120
    Height = 472
    Align = alClient
    BevelOuter = bvNone
    Color = clWhite
    TabOrder = 2
    PanelRole = wprSurface
    object pnlEsquerda: TWebPanel
      Left = 0
      Top = 0
      Width = 460
      Height = 472
      Align = alLeft
      BevelOuter = bvNone
      Color = clWhite
      TabOrder = 0
      PanelRole = wprSidePanel
      object pnlHeaderResultados: TWebPanel
        Left = 0
        Top = 0
        Width = 460
        Height = 36
        Align = alTop
        Color = 16380657
        TabOrder = 0
        PanelRole = wprSubHeader
        object lblTotalResultados: TLabel
          Left = 14
          Top = 10
          Width = 266
          Height = 15
          Caption = 'HINOS ENCONTRADOS NA INTERNET (0)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5588019
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          Transparent = True
        end
      end
      object lstResultados: TWebListBox
        Left = 0
        Top = 36
        Width = 460
        Height = 436
        Style = lbOwnerDrawFixed
        Align = alClient
        BorderStyle = bsNone
        Color = clWhite
        ItemHeight = 68
        TabOrder = 1
        OnClick = lstResultadosClick
        OnDblClick = lstResultadosDblClick
        OnDrawItem = lstResultadosDrawItem
        OnKeyDown = lstResultadosKeyDown
      end
    end
    object pnlDireita: TWebPanel
      Left = 460
      Top = 0
      Width = 660
      Height = 472
      Align = alClient
      Color = 16579320
      TabOrder = 1
      PanelRole = wprBackground
      object pnlHeaderPreview: TWebPanel
        Left = 0
        Top = 0
        Width = 660
        Height = 54
        Align = alTop
        Color = 16579836
        TabOrder = 0
        PanelRole = wprSubHeader
        object lblTituloSelecionado: TLabel
          Left = 16
          Top = 8
          Width = 398
          Height = 17
          Caption = 'PR'#201'-VISUALIZA'#199#195'O DA LETRA SELECIONADA'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2759951
          Font.Height = -14
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          Transparent = True
        end
        object lblMetaSelecionado: TLabel
          Left = 16
          Top = 30
          Width = 430
          Height = 15
          Caption = 'Realize uma pesquisa ao lado e clique em um hino para visualizar.'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 6913541
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
          Transparent = True
        end
        object btnAlternarEdicao: TWebButton
          Left = 512
          Top = 12
          Width = 134
          Height = 30
          Caption = 'Editar Texto'
          TabOrder = 0
          OnClick = btnAlternarEdicaoClick
          ButtonStyle = wbsSecondary
        end
      end
      object pnlOpcoesPreview: TWebPanel
        Left = 0
        Top = 54
        Width = 660
        Height = 36
        Align = alTop
        Color = 15465471
        TabOrder = 1
        PanelRole = wprSubHeader
        object chkDetectarCoro: TWebToggle
          Left = 16
          Top = 8
          Width = 320
          Height = 20
          Caption = 'Detectar e marcar Coro automaticamente com *...*'
          Checked = True
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 616492
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          State = cbChecked
          TabOrder = 0
          OnClick = OpcoesFormatacaoClick
        end
        object chkDuasLinhasSlide: TWebToggle
          Left = 350
          Top = 8
          Width = 280
          Height = 20
          Caption = 'Formatar 2 linhas por slide ao importar'
          Checked = True
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2957086
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
          State = cbChecked
          TabOrder = 1
          OnClick = OpcoesFormatacaoClick
        end
      end
      object lstPreviewEstrofes: TWebListBox
        Left = 0
        Top = 90
        Width = 660
        Height = 382
        Style = lbOwnerDrawVariable
        Align = alClient
        BorderStyle = bsNone
        Color = clWhite
        ItemHeight = 80
        TabOrder = 2
        OnDrawItem = lstPreviewEstrofesDrawItem
        OnMeasureItem = lstPreviewEstrofesMeasureItem
      end
      object mmoEdicaoManual: TWebMemo
        Left = 14
        Top = 104
        Width = 632
        Height = 354
        Anchors = [akLeft, akTop, akRight, akBottom]
        BorderStyle = bsNone
        Color = clWhite
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 2957086
        Font.Height = -13
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        ScrollBars = ssVertical
        TabOrder = 3
        Visible = False
      end
    end
  end
  object pnlRodape: TWebPanel
    Left = 0
    Top = 624
    Width = 1120
    Height = 56
    Align = alBottom
    BevelOuter = bvNone
    Color = 16579836
    TabOrder = 3
    PanelRole = wprStatusFooter
    object lblDicaRodape: TWebLabel
      Left = 20
      Top = 20
      Width = 540
      Height = 15
      Caption = 
        'Dica: Duplo clique em qualquer hino ou pressione [Enter] para pr' +
        'eencher no Gerador.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 6904903
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
    end
    object btnAbrirNavegador: TWebButton
      Left = 582
      Top = 10
      Width = 150
      Height = 36
      Caption = 'Abrir no Navegador'
      TabOrder = 0
      OnClick = btnAbrirNavegadorClick
      ButtonStyle = wbsSecondary
    end
    object btnUsarLetra: TWebButton
      Left = 742
      Top = 10
      Width = 250
      Height = 36
      Caption = 'Usar Esta Letra no Gerador [Enter]'
      TabOrder = 1
      OnClick = btnUsarLetraClick
      ButtonStyle = wbsSuccess
    end
    object btnFechar: TWebButton
      Left = 1002
      Top = 10
      Width = 98
      Height = 36
      Caption = 'Cancelar'
      TabOrder = 2
      OnClick = btnFecharClick
      ButtonStyle = wbsSecondary
    end
  end
end
