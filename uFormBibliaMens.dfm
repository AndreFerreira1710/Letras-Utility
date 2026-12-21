object FormBibliaMens: TFormBibliaMens
  Left = 372
  Top = 72
  AutoScroll = False
  Caption = 
    'B'#237'blia Sagrada & Mensagens (William M. Branham) - Tabern'#225'culo da' +
    ' F'#233
  ClientHeight = 753
  ClientWidth = 1164
  Color = 16579320
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Inter'
  Font.Style = []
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
    Width = 1164
    Height = 54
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
    object lblTitulo: TWebLabel
      Left = 16
      Top = 8
      Width = 378
      Height = 20
      Caption = 'B'#205'BLIA SAGRADA & MENSAGENS (W. M. BRANHAM)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
    end
    object lblSubTitulo: TWebLabel
      Left = 16
      Top = 30
      Width = 348
      Height = 13
      Caption = 
        'Almeida ARC (66 Livros) ? Acervo Tabern'#225'culo da F'#233' (415 Mensagen' +
        's)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ShowAccelChar = False
    end
    object lblBuscaRapida: TWebLabel
      Left = 398
      Top = 18
      Width = 65
      Height = 15
      Caption = 'Ref. R'#225'pida:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5587251
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
    end
    object lblMonitor: TWebLabel
      Left = 794
      Top = 18
      Width = 32
      Height = 15
      Caption = 'Tel'#227'o:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5587251
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
    end
    object edtBuscaRapida: TWebEdit
      Left = 480
      Top = 15
      Width = 165
      Height = 21
      Hint = 'Ex: Sl 23:1, Jo 3:16, Hb 11:1 ou termo de busca'
      Color = clWhite
      Ctl3D = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentCtl3D = False
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      TabOrder = 0
      OnKeyDown = edtBuscaRapidaKeyDown
    end
    object btnBuscarRapido: TWebButton
      Left = 651
      Top = 11
      Width = 74
      Height = 32
      ButtonStyle = wbsPrimary
      Caption = 'Ir / Ler'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnBuscarRapidoClick
    end
    object btnLimparBusca: TWebButton
      Left = 730
      Top = 11
      Width = 54
      Height = 32
      Hint = 'Voltar para os vers'#237'culos do cap'#237'tulo selecionado'
      ButtonStyle = wbsSecondary
      Caption = 'Cap.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      TabOrder = 2
      OnClick = btnLimparBuscaClick
    end
    object cboMonitores: TWebComboBox
      Left = 834
      Top = 15
      Width = 130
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
      ParentCtl3D = False
      ParentFont = False
      TabOrder = 3
      OnChange = cboMonitoresChange
    end
    object btnEditarLayout: TWebButton
      Left = 970
      Top = 11
      Width = 110
      Height = 32
      Hint = 
        'Abrir Est'#250'dio de Camadas (Estilo Photoshop) para editar o layout' +
        ' da proje'#231#227'o [F4]'
      ButtonStyle = wbsWarning
      Caption = 'Layout [F4]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      TabOrder = 4
      OnClick = btnEditarLayoutClick
    end
    object btnFecharExibicao: TWebButton
      Left = 1086
      Top = 11
      Width = 98
      Height = 32
      ButtonStyle = wbsDanger
      Caption = 'Parar [Esc]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 5
      OnClick = btnFecharExibicaoClick
    end
  end
  object tabBarBibliaMens: TWebTabBar
    Left = 0
    Top = 54
    Width = 1164
    Height = 40
    Cursor = crHandPoint
    AllowCloseTabs = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    PageControl = pgcBibliaMens
    OnTabChange = tabBarBibliaMensTabChange
  end
  object pnlStudioDeck: TWebPanel
    Left = 784
    Top = 94
    Width = 380
    Height = 659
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
    PanelRole = wprBackground
    object pnlMonitorPreview: TWebPanel
      Left = 14
      Top = 6
      Width = 460
      Height = 204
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
      CornerRadius = 10
      object pnlHeaderPreview: TWebPanel
        Left = 10
        Top = 6
        Width = 440
        Height = 22
        Color = 1971222
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 0
        PanelRole = wprPlain
        object lblHeaderPreview: TWebLabel
          Left = 10
          Top = 3
          Width = 161
          Height = 13
          Caption = 'PREVIEW - ITEM SELECIONADO'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 8454016
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
      end
      object pnlBoxPreview: TWebPanel
        Left = 10
        Top = 30
        Width = 440
        Height = 148
        Color = 984839
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 1
        PanelRole = wprDarkPreview
        object imgPreview: TImage
          Left = 0
          Top = 0
          Width = 440
          Height = 148
          Align = alClient
          Center = True
          Proportional = True
          Stretch = True
          OnDblClick = btnProjetarClick
        end
      end
      object pnlFooterPreview: TWebPanel
        Left = 10
        Top = 180
        Width = 440
        Height = 20
        Color = clWhite
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 2
        PanelRole = wprPlain
        object lblInfoPreview: TWebLabel
          Left = 4
          Top = 2
          Width = 420
          Height = 15
          AutoSize = False
          Caption = 'Selecionado: Salmos 23:1 (ARC)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 15426341
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
      end
    end
    object pnlCenterSwitcher: TWebPanel
      Left = 482
      Top = 6
      Width = 196
      Height = 204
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
      CornerRadius = 10
      object lblAtalhosHint: TWebLabel
        Left = 12
        Top = 178
        Width = 172
        Height = 14
        Alignment = taCenter
        AutoSize = False
        Caption = 'Setas: Navegar ? Enter/F5: Tel'#227'o'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 9139300
        Font.Height = -11
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        ShowAccelChar = False
      end
      object btnProjetar: TWebButton
        Left = 12
        Top = 10
        Width = 172
        Height = 36
        ButtonStyle = wbsPrimary
        Caption = 'PROJETAR [F5]'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 0
        OnClick = btnProjetarClick
      end
      object btnVersAnt: TWebButton
        Left = 12
        Top = 50
        Width = 83
        Height = 32
        ButtonStyle = wbsSecondary
        Caption = '<< Ant.'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 1
        OnClick = btnVersAntClick
      end
      object btnVersProx: TWebButton
        Left = 101
        Top = 50
        Width = 83
        Height = 32
        ButtonStyle = wbsSecondary
        Caption = 'Pr'#243'x. >>'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 2
        OnClick = btnVersProxClick
      end
      object btnBlackout: TWebButton
        Left = 12
        Top = 86
        Width = 172
        Height = 30
        ButtonStyle = wbsDark
        Caption = 'Tela Preta / Limpar [B]'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 3
        OnClick = btnBlackoutClick
      end
      object btnFixarFila: TWebButton
        Left = 12
        Top = 120
        Width = 172
        Height = 30
        Hint = 
          'Adiciona o vers'#237'culo ou par'#225'grafo atual ao Estudo ativo e ao Rot' +
          'eiro'
        ButtonStyle = wbsWarning
        Caption = '+ Adicionar ao Estudo'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        TabOrder = 4
        OnClick = btnFixarFilaClick
      end
      object chkSincronizarTelao: TWebToggle
        Left = 14
        Top = 156
        Width = 168
        Height = 20
        Caption = 'Atualizar Tel'#227'o ao clicar'
        Checked = True
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 5587251
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        State = cbChecked
        TabOrder = 5
      end
    end
    object pnlMonitorProgram: TWebPanel
      Left = 686
      Top = 6
      Width = 460
      Height = 204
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
      CornerRadius = 10
      object pnlHeaderProgram: TWebPanel
        Left = 10
        Top = 6
        Width = 440
        Height = 22
        Color = 1971235
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 0
        PanelRole = wprPlain
        object lblHeaderProgram: TWebLabel
          Left = 10
          Top = 3
          Width = 205
          Height = 13
          Caption = 'PROGRAM - NO AR (PROJE'#199#195'O TEL'#195'O)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 7237375
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
      end
      object pnlBoxProgram: TWebPanel
        Left = 10
        Top = 30
        Width = 440
        Height = 148
        Color = 984839
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 1
        PanelRole = wprDarkPreview
        object imgProgram: TImage
          Left = 0
          Top = 0
          Width = 440
          Height = 148
          Align = alClient
          Center = True
          Proportional = True
          Stretch = True
        end
      end
      object pnlFooterProgram: TWebPanel
        Left = 10
        Top = 180
        Width = 440
        Height = 20
        Color = clWhite
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 2
        PanelRole = wprPlain
        object lblInfoProgram: TWebLabel
          Left = 4
          Top = 2
          Width = 420
          Height = 15
          AutoSize = False
          Caption = 'Status: TEL'#195'O EM ESPERA (OFF)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 9139300
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
      end
    end
  end
  object pgcBibliaMens: TPageControl
    Left = 0
    Top = 337
    Width = 1164
    Height = 416
    ActivePage = tsBiblia
    Align = alClient
    TabOrder = 2
    OnChange = pgcBibliaMensChange
    object tsBiblia: TTabSheet
      Caption = '  B'#237'blia  '
      object pnlCentral: TWebPanel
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
        object pnlColLivros: TWebPanel
          Left = 0
          Top = 0
          Width = 265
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
          object pnlTopoLivros: TWebPanel
            Left = 0
            Top = 0
            Width = 265
            Height = 76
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
            object lblFiltroLivro: TWebLabel
              Left = 10
              Top = 46
              Width = 31
              Height = 15
              Caption = 'Livro:'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              ShowAccelChar = False
            end
            object btnTestTodos: TWebButton
              Left = 8
              Top = 8
              Width = 76
              Height = 28
              ButtonStyle = wbsPrimary
              Caption = 'Todos (66)'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 0
              OnClick = btnTestTodosClick
            end
            object btnTestAT: TWebButton
              Left = 88
              Top = 8
              Width = 82
              Height = 28
              ButtonStyle = wbsSecondary
              Caption = 'Antigo (39)'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 1
              OnClick = btnTestATClick
            end
            object btnTestNT: TWebButton
              Left = 174
              Top = 8
              Width = 82
              Height = 28
              ButtonStyle = wbsSecondary
              Caption = 'Novo (27)'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 2
              OnClick = btnTestNTClick
            end
            object edtFiltroLivro: TWebEdit
              Left = 56
              Top = 43
              Width = 196
              Height = 21
              Hint = 'Filtrar livro pelo nome ou sigla...'
              Color = clWhite
              Ctl3D = False
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = []
              ParentCtl3D = False
              ParentFont = False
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
            Height = 310
            CustomGlyphsSupplied = []
            DataSource = dsLivros
            Align = alClient
            Color = clWhite
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 5587251
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ParentBackground = False
            ReadOnly = True
            TabOrder = 1
            OnKeyDown = grdLivrosKeyDown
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
            OnCellClick = grdLivrosCellClick
          end
        end
        object pnlColCapitulos: TWebPanel
          Left = 265
          Top = 0
          Width = 215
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
          TabOrder = 1
          PanelRole = wprSidePanel
          object pnlTopoCapitulos: TWebPanel
            Left = 0
            Top = 0
            Width = 215
            Height = 40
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
            object lblTituloCapitulos: TWebLabel
              Left = 12
              Top = 12
              Width = 114
              Height = 15
              Caption = 'CAP'#205'TULOS (Salmos)'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 2758415
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              ShowAccelChar = False
            end
          end
          object dgCapitulos: TDrawGrid
            Left = 0
            Top = 40
            Width = 215
            Height = 346
            Align = alClient
            BorderStyle = bsNone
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
          Width = 676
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
          TabOrder = 2
          PanelRole = wprSidePanel
          object pnlTopoVersiculos: TWebPanel
            Left = 0
            Top = 0
            Width = 676
            Height = 40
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
            DesignSize = (
              676
              40)
            object lblTituloVersiculos: TWebLabel
              Left = 14
              Top = 12
              Width = 215
              Height = 15
              Caption = 'SALMOS - CAP'#205'TULO 23 (VERS'#205'CULOS)'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 2758415
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              ShowAccelChar = False
            end
            object lblRoteiro: TWebLabel
              Left = 335
              Top = 12
              Width = 45
              Height = 15
              Anchors = [akTop, akRight]
              Caption = 'Roteiro:'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              ShowAccelChar = False
            end
            object cboRoteiroCulto: TWebComboBox
              Left = 392
              Top = 8
              Width = 196
              Height = 24
              Style = csOwnerDrawFixed
              Anchors = [akTop, akRight]
              Color = clWhite
              Ctl3D = False
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = []
              ItemHeight = 28
              ParentCtl3D = False
              ParentFont = False
              TabOrder = 0
              OnChange = cboRoteiroCultoChange
            end
            object btnLimparRoteiro: TWebButton
              Left = 594
              Top = 6
              Width = 68
              Height = 28
              Anchors = [akTop, akRight]
              ButtonStyle = wbsSecondary
              Caption = 'Limpar'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 1
              OnClick = btnLimparRoteiroClick
            end
          end
          object grdVersiculos: TWebGrid
            Left = 0
            Top = 40
            Width = 676
            Height = 346
            CustomGlyphsSupplied = []
            DataSource = dsVersiculos
            Align = alClient
            Color = clWhite
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 5587251
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            OnDblClick = grdVersiculosDblClick
            ParentBackground = False
            ReadOnly = True
            TabOrder = 1
            OnKeyDown = grdVersiculosKeyDown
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
        end
      end
    end
    object tsMensagens: TTabSheet
      Caption = '  Mensagens  '
      ImageIndex = 2
      object pnlMensagensWrap: TWebPanel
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
        object pnlColCatMensagens: TWebPanel
          Left = 0
          Top = 0
          Width = 350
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
          object pnlTopoCatMensagens: TWebPanel
            Left = 0
            Top = 0
            Width = 350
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
            TabOrder = 0
            PanelRole = wprToolbar
            object lblCatMsgHeader: TWebLabel
              Left = 10
              Top = 11
              Width = 150
              Height = 15
              Caption = 'CAT'#193'LOGO (415 SERM'#213'ES)'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 2758415
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              ShowAccelChar = False
            end
            object lblAnoCatMsg: TWebLabel
              Left = 178
              Top = 11
              Width = 25
              Height = 13
              Caption = 'Ano:'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -11
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              ShowAccelChar = False
            end
            object lblFiltroCatMsg: TWebLabel
              Left = 10
              Top = 45
              Width = 36
              Height = 15
              Caption = 'Filtrar:'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              ShowAccelChar = False
            end
            object cboAnoMensagens: TWebComboBox
              Left = 210
              Top = 8
              Width = 130
              Height = 22
              Style = csOwnerDrawFixed
              Color = clWhite
              Ctl3D = False
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = []
              ItemHeight = 28
              ParentCtl3D = False
              ParentFont = False
              TabOrder = 0
              OnChange = cboAnoMensagensChange
            end
            object edtFiltroTituloMsg: TWebEdit
              Left = 56
              Top = 42
              Width = 236
              Height = 22
              Hint = 'Filtrar por t'#237'tulo, data ou cidade...'
              Color = clWhite
              Ctl3D = False
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = []
              ParentCtl3D = False
              ParentFont = False
              ParentShowHint = False
              ShowHint = True
              TabOrder = 1
              OnChange = edtFiltroTituloMsgChange
            end
            object btnLimparFiltroMsg: TWebButton
              Left = 296
              Top = 40
              Width = 44
              Height = 26
              ButtonStyle = wbsSecondary
              Caption = 'Limpar'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 2
              OnClick = btnLimparFiltroMsgClick
            end
            object btnImportarMensagens: TWebButton
              Left = 10
              Top = 72
              Width = 330
              Height = 28
              ButtonStyle = wbsPrimary
              Caption = 'Importar / Sincronizar Mensagens'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 3
              OnClick = btnImportarMensagensClick
            end
          end
          object lbCatMensagens: TWebListBox
            Left = 0
            Top = 108
            Width = 350
            Height = 278
            Style = lbOwnerDrawFixed
            Align = alClient
            BorderStyle = bsNone
            Color = clWhite
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 5587251
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = []
            ItemHeight = 58
            ParentFont = False
            TabOrder = 1
            OnClick = lbCatMensagensClick
            OnDrawItem = lbCatMensagensDrawItem
          end
        end
        object pnlColLeitorMensagem: TWebPanel
          Left = 350
          Top = 0
          Width = 806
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
          object pnlTopoLeitorMensagem: TWebPanel
            Left = 0
            Top = 0
            Width = 806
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
            object lblTituloMensagemAtiva: TWebLabel
              Left = 12
              Top = 13
              Width = 300
              Height = 15
              AutoSize = False
              Caption = 'SELECIONE UMA MENSAGEM'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 2758415
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              ShowAccelChar = False
            end
            object lblIrParaPar: TWebLabel
              Left = 320
              Top = 13
              Width = 33
              Height = 13
              Caption = 'Ir p/ '#167':'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -11
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              ShowAccelChar = False
            end
            object edtIrParaPar: TWebEdit
              Left = 368
              Top = 10
              Width = 48
              Height = 22
              Hint = 'Digite o n'#250'mero do par'#225'grafo e pressione Enter'
              Color = clWhite
              Ctl3D = False
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = []
              ParentCtl3D = False
              ParentFont = False
              ParentShowHint = False
              ShowHint = True
              TabOrder = 0
              OnKeyDown = edtIrParaParKeyDown
            end
            object btnIrParaPar: TWebButton
              Left = 420
              Top = 8
              Width = 36
              Height = 26
              ButtonStyle = wbsSecondary
              Caption = 'Ir'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 1
              OnClick = btnIrParaParClick
            end
            object edtBuscaInternaMsg: TWebEdit
              Left = 464
              Top = 10
              Width = 140
              Height = 22
              Hint = 'Filtrar palavra dentro desta mensagem...'
              Color = clWhite
              Ctl3D = False
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = []
              ParentCtl3D = False
              ParentFont = False
              ParentShowHint = False
              ShowHint = True
              TabOrder = 2
              OnChange = edtBuscaInternaMsgChange
            end
            object btnMsgProjetarPar: TWebButton
              Left = 612
              Top = 7
              Width = 96
              Height = 28
              ButtonStyle = wbsPrimary
              Caption = 'Projetar '#167
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 3
              OnClick = btnMsgProjetarParClick
            end
            object btnMsgAddEstudo: TWebButton
              Left = 714
              Top = 7
              Width = 82
              Height = 28
              ButtonStyle = wbsWarning
              Caption = '+ Estudo'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 4
              OnClick = btnMsgAddEstudoClick
            end
            object btnMsgAbrirSelecao: TWebButton
              Left = 802
              Top = 7
              Width = 150
              Height = 28
              ButtonStyle = wbsSuccess
              Caption = 'Selecionar / Imprimir'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 5
              OnClick = btnMsgAbrirSelecaoClick
            end
          end
          object lbParagrafosMensagem: TWebListBox
            Left = 0
            Top = 42
            Width = 806
            Height = 344
            Style = lbOwnerDrawVariable
            Align = alClient
            BorderStyle = bsNone
            Color = 16316664
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 5587251
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = []
            ItemHeight = 76
            ParentFont = False
            TabOrder = 1
            OnClick = lbParagrafosMensagemClick
            OnDblClick = btnMsgProjetarParClick
            OnDrawItem = lbParagrafosMensagemDrawItem
            OnKeyDown = lbParagrafosMensagemKeyDown
            OnMeasureItem = lbParagrafosMensagemMeasureItem
          end
        end
      end
    end
  end
  object btnEscondeProjetor: TWebButton
    Left = 0
    Top = 310
    Width = 1164
    Height = 27
    ButtonStyle = wbsDarkSlate
    Caption = 'Esconder Projetor'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    IconKind = wikArrowUp
    ParentFont = False
    TabOrder = 4
    OnClick = btnEscondeProjetorClick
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
      'ABREVIACAO=50'
      'NOME=148'
      'QTD_CAPITULOS=48')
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
    AfterScroll = qrLivrosAfterScroll
    Left = 40
    Top = 420
  end
  object dsLivros: TIB_DataSource
    Dataset = qrLivros
    Left = 96
    Top = 420
  end
  object qrVersiculos: TIB_Query
    FieldsAlignment.Strings = (
      'VERSICULO=CENTER')
    FieldsDisplayLabel.Strings = (
      'VERSICULO=Vers.'
      'REFERENCIA=Refer'#234'ncia'
      'TEXTO=Texto B'#237'blico (Almeida Revista e Corrigida - ARC)')
    FieldsDisplayWidth.Strings = (
      'VERSICULO=54'
      'REFERENCIA=120'
      'TEXTO=480')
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
    AfterScroll = qrVersiculosAfterScroll
    Left = 520
    Top = 420
  end
  object dsVersiculos: TIB_DataSource
    Dataset = qrVersiculos
    Left = 584
    Top = 420
  end
end
