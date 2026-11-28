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
    Left = 0
    Top = 94
    Width = 1164
    Height = 216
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
    object tsBuscaBiblia: TTabSheet
      Caption = '  Busca na B'#237'blia  '
      ImageIndex = 1
      object pnlBuscaBibliaTop: TWebPanel
        Left = 0
        Top = 0
        Width = 1156
        Height = 82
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
        PanelRole = wprToolbar
        object lblTermoBuscaBib: TWebLabel
          Left = 14
          Top = 14
          Width = 55
          Height = 15
          Caption = 'Pesquisar:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2758415
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object lblModoBuscaBib: TWebLabel
          Left = 514
          Top = 14
          Width = 113
          Height = 15
          Caption = 'Considerar no Verso:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object lblEscopoBuscaBib: TWebLabel
          Left = 14
          Top = 50
          Width = 61
          Height = 15
          Caption = 'Buscar em:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object edtTermoBuscaBib: TWebEdit
          Left = 84
          Top = 11
          Width = 280
          Height = 21
          Hint = 'Digite palavras ou frase para pesquisar na B'#237'blia ARC'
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
          OnKeyDown = edtTermoBuscaBibKeyDown
        end
        object btnExecBuscaBib: TWebButton
          Left = 370
          Top = 8
          Width = 128
          Height = 30
          ButtonStyle = wbsPrimary
          Caption = 'Buscar na B'#237'blia'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 1
          OnClick = btnExecBuscaBibClick
        end
        object btnModoBibTodas: TWebButton
          Left = 648
          Top = 8
          Width = 124
          Height = 30
          ButtonStyle = wbsPrimary
          Caption = 'Todas as palavras'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 2
          OnClick = btnModoBibClick
        end
        object btnModoBibExata: TWebButton
          Left = 776
          Top = 8
          Width = 92
          Height = 30
          ButtonStyle = wbsSecondary
          Caption = 'Frase exata'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 3
          OnClick = btnModoBibClick
        end
        object btnModoBibQualquer: TWebButton
          Left = 872
          Top = 8
          Width = 118
          Height = 30
          ButtonStyle = wbsSecondary
          Caption = 'Qualquer palavra'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 4
          OnClick = btnModoBibClick
        end
        object cboEscopoBuscaBib: TWebComboBox
          Left = 84
          Top = 46
          Width = 280
          Height = 23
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
          TabOrder = 5
          OnChange = cboEscopoBuscaBibChange
        end
        object btnBibBuscaProjetar: TWebButton
          Left = 730
          Top = 44
          Width = 126
          Height = 30
          ButtonStyle = wbsPrimary
          Caption = 'Projetar [Enter]'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 6
          OnClick = btnBibBuscaProjetarClick
        end
        object btnBibBuscaAbrirCap: TWebButton
          Left = 862
          Top = 44
          Width = 132
          Height = 30
          ButtonStyle = wbsSecondary
          Caption = 'Abrir no Cap'#237'tulo'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 7
          OnClick = btnBibBuscaAbrirCapClick
        end
        object btnBibBuscaAddEstudo: TWebButton
          Left = 1000
          Top = 44
          Width = 142
          Height = 30
          ButtonStyle = wbsWarning
          Caption = '+ Adicionar Estudo'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 8
          OnClick = btnBibBuscaAddEstudoClick
        end
      end
      object pnlBuscaBibliaStats: TWebPanel
        Left = 0
        Top = 82
        Width = 1156
        Height = 28
        Align = alTop
        Color = 16709615
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 1
        PanelRole = wprPlain
        object lblStatsBuscaBib: TWebLabel
          Left = 14
          Top = 6
          Width = 1100
          Height = 15
          AutoSize = False
          Caption = 
            'Digite uma palavra ou express'#227'o acima e clique em "Buscar na B'#237'b' +
            'lia" (31.106 vers'#237'culos dispon'#237'veis).'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 9058846
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
      end
      object lbResultadosBuscaBiblia: TWebListBox
        Left = 0
        Top = 110
        Width = 1156
        Height = 276
        Style = lbOwnerDrawFixed
        Align = alClient
        BorderStyle = bsNone
        Color = 16316664
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 5587251
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ItemHeight = 68
        ParentFont = False
        TabOrder = 2
        OnClick = lbResultadosBuscaBibliaClick
        OnDblClick = btnBibBuscaProjetarClick
        OnDrawItem = lbResultadosBuscaBibliaDrawItem
        OnKeyDown = lbResultadosBuscaBibliaKeyDown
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
            Style = lbOwnerDrawFixed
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
          end
        end
      end
    end
    object tsBuscaMensagens: TTabSheet
      Caption = '  Busca nas Mensagens  '
      ImageIndex = 3
      object pnlBuscaMsgTop: TWebPanel
        Left = 0
        Top = 0
        Width = 1156
        Height = 82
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
        PanelRole = wprToolbar
        object lblTermoBuscaMsg: TWebLabel
          Left = 14
          Top = 14
          Width = 55
          Height = 15
          Caption = 'Pesquisar:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2758415
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object lblModoBuscaMsg: TWebLabel
          Left = 532
          Top = 14
          Width = 136
          Height = 15
          Caption = 'Considerar no Par'#225'grafo:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object lblAnosBuscaMsg: TWebLabel
          Left = 14
          Top = 50
          Width = 58
          Height = 15
          Caption = 'Ano In'#237'cio:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object lblAteAnoMsg: TWebLabel
          Left = 174
          Top = 50
          Width = 48
          Height = 15
          Caption = 'Ano Fim:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object lblOrdemBuscaMsg: TWebLabel
          Left = 328
          Top = 50
          Width = 49
          Height = 15
          Caption = 'Ordenar:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object edtTermoBuscaMsg: TWebEdit
          Left = 84
          Top = 11
          Width = 280
          Height = 23
          Hint = 
            'Digite palavras ou express'#227'o para buscar nos 91.165 par'#225'grafos d' +
            'e W. M. Branham'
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
          OnKeyDown = edtTermoBuscaMsgKeyDown
        end
        object btnExecBuscaMsg: TWebButton
          Left = 370
          Top = 8
          Width = 150
          Height = 30
          ButtonStyle = wbsPrimary
          Caption = 'Buscar nas Mensagens'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 1
          OnClick = btnExecBuscaMsgClick
        end
        object btnModoMsgTodas: TWebButton
          Left = 688
          Top = 8
          Width = 124
          Height = 30
          ButtonStyle = wbsPrimary
          Caption = 'Todas as palavras'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 2
          OnClick = btnModoMsgClick
        end
        object btnModoMsgExata: TWebButton
          Left = 816
          Top = 8
          Width = 92
          Height = 30
          ButtonStyle = wbsSecondary
          Caption = 'Frase exata'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 3
          OnClick = btnModoMsgClick
        end
        object btnModoMsgQualquer: TWebButton
          Left = 912
          Top = 8
          Width = 118
          Height = 30
          ButtonStyle = wbsSecondary
          Caption = 'Qualquer palavra'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 4
          OnClick = btnModoMsgClick
        end
        object cboAnoIniBuscaMsg: TWebComboBox
          Left = 84
          Top = 46
          Width = 82
          Height = 23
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
          TabOrder = 5
        end
        object cboAnoFimBuscaMsg: TWebComboBox
          Left = 232
          Top = 46
          Width = 82
          Height = 23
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
          TabOrder = 6
        end
        object cboOrdemBuscaMsg: TWebComboBox
          Left = 386
          Top = 46
          Width = 160
          Height = 23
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
          TabOrder = 7
        end
        object btnBuscaMsgProjetar: TWebButton
          Left = 720
          Top = 44
          Width = 118
          Height = 30
          ButtonStyle = wbsPrimary
          Caption = 'Projetar '#167' [Enter]'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 8
          OnClick = btnBuscaMsgProjetarClick
        end
        object btnBuscaMsgAbrir: TWebButton
          Left = 844
          Top = 44
          Width = 148
          Height = 30
          ButtonStyle = wbsSecondary
          Caption = 'Abrir Mensagem no '#167
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 9
          OnClick = btnBuscaMsgAbrirClick
        end
        object btnAbrirSelecaoPar: TWebButton
          Left = 838
          Top = 44
          Width = 168
          Height = 30
          ButtonStyle = wbsSuccess
          Caption = 'Selecionar e Imprimir...'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 11
          OnClick = btnAbrirSelecaoParClick
        end
        object btnBuscaMsgAddEstudo: TWebButton
          Left = 998
          Top = 44
          Width = 144
          Height = 30
          ButtonStyle = wbsWarning
          Caption = '+ Adicionar Estudo'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 10
          OnClick = btnBuscaMsgAddEstudoClick
        end
      end
      object pnlBuscaMsgStats: TWebPanel
        Left = 0
        Top = 82
        Width = 1156
        Height = 28
        Align = alTop
        Color = 16709615
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 1
        PanelRole = wprPlain
        object lblStatsBuscaMsg: TWebLabel
          Left = 14
          Top = 6
          Width = 1100
          Height = 15
          AutoSize = False
          Caption = 
            'Pesquise em 415 Mensagens e 91.165 Par'#225'grafos do Irm'#227'o William M' +
            'arrion Branham (Tabern'#225'culo da F'#233').'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 9058846
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
      end
      object lbResultadosBuscaMsg: TWebListBox
        Left = 0
        Top = 110
        Width = 1156
        Height = 276
        Style = lbOwnerDrawFixed
        Align = alClient
        BorderStyle = bsNone
        Color = 16316664
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 5587251
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ItemHeight = 78
        ParentFont = False
        TabOrder = 2
        OnClick = lbResultadosBuscaMsgClick
        OnDblClick = btnBuscaMsgProjetarClick
        OnDrawItem = lbResultadosBuscaMsgDrawItem
        OnKeyDown = lbResultadosBuscaMsgKeyDown
      end
    end
    object tsEstudo: TTabSheet
      Caption = '  Estudo  '
      ImageIndex = 4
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
              Width = 280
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
            object btnEstudoAddComentario: TWebButton
              Left = 300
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
              Left = 408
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
              Left = 492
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
              Left = 550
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
              Left = 612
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
              Left = 684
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
              Left = 762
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
          end
        end
      end
    end
    object tsPesquisaIA: TTabSheet
      Caption = '  Pesquisa IA  '
      ImageIndex = 5
      object pnlPesquisaIAWrap: TWebPanel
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
        object pnlPesquisaIATop: TWebPanel
          Left = 0
          Top = 0
          Width = 1156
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
          PanelRole = wprToolbar
          object lblPromptIA: TWebLabel
            Left = 14
            Top = 18
            Width = 132
            Height = 15
            Caption = 'Contexto / Pergunta IA:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
          end
          object edtPromptIA: TWebEdit
            Left = 156
            Top = 13
            Width = 610
            Height = 28
            Hint = 
              'Digite o contexto, hist'#243'ria ou d'#250'vida em linguagem natural (ex: ' +
              'Em qual mensagem o irm'#227'o Branham fala...)'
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
            OnKeyDown = edtPromptIAKeyDown
          end
          object btnExecutarPesquisaIA: TWebButton
            Left = 774
            Top = 12
            Width = 160
            Height = 30
            ButtonStyle = wbsPrimary
            Caption = 'Consultar IA (Gemini)'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            TabOrder = 1
            OnClick = btnExecutarPesquisaIAClick
          end
          object btnLimparPromptIA: TWebButton
            Left = 942
            Top = 12
            Width = 70
            Height = 30
            ButtonStyle = wbsSecondary
            Caption = 'Limpar'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            TabOrder = 2
            OnClick = btnLimparPromptIAClick
          end
        end
        object pnlResumoIACard: TWebPanel
          Left = 0
          Top = 54
          Width = 1156
          Height = 56
          Align = alTop
          Color = 16643567
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 1
          PanelRole = wprToolbar
          object lblTituloResumoIA: TWebLabel
            Left = 14
            Top = 7
            Width = 336
            Height = 13
            Caption = 'S'#205'NTESE DO GEMINI 3.8 FLASH ? RASTREIO NO BANCO FIREBIRD:'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
          end
          object lblTextoResumoIA: TWebLabel
            Left = 14
            Top = 25
            Width = 1120
            Height = 24
            AutoSize = False
            Caption = 
              'Digite sua pergunta acima e clique em "Consultar IA (Gemini)" pa' +
              'ra pesquisar em todos os serm'#245'es.'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -11
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            ShowAccelChar = False
          end
        end
        object pnlAcoesResultadoIA: TWebPanel
          Left = 0
          Top = 110
          Width = 1156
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
          TabOrder = 2
          PanelRole = wprToolbar
          object lblStatsResultadosIA: TWebLabel
            Left = 14
            Top = 12
            Width = 272
            Height = 15
            Caption = 'Mensagens identificadas (duplo clique para abrir):'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 2758415
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            ShowAccelChar = False
          end
          object btnAbrirSermaoFocadoIA: TWebButton
            Left = 680
            Top = 6
            Width = 240
            Height = 28
            ButtonStyle = wbsSuccess
            Caption = 'Abrir Serm'#227'o Focado no '#167' Alvo'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            TabOrder = 0
            OnClick = btnAbrirSermaoFocadoIAClick
          end
          object btnProjetarResultadoIA: TWebButton
            Left = 928
            Top = 6
            Width = 130
            Height = 28
            ButtonStyle = wbsPrimary
            Caption = 'Projetar '#167' [Enter]'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -12
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            TabOrder = 1
            OnClick = btnProjetarResultadoIAClick
          end
        end
        object lbResultadosIA: TWebListBox
          Left = 0
          Top = 150
          Width = 1156
          Height = 236
          Style = lbOwnerDrawFixed
          Align = alClient
          BorderStyle = bsNone
          Color = 16316664
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 5587251
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ItemHeight = 78
          ParentFont = False
          TabOrder = 3
          OnClick = lbResultadosIAClick
          OnDblClick = btnAbrirSermaoFocadoIAClick
          OnDrawItem = lbResultadosIADrawItem
          OnKeyDown = lbResultadosIAKeyDown
          OnMeasureItem = lbResultadosIAMeasureItem
        end
      end
    end
  end
  object btnEscondeProjetor: TWebButton
    Left = 0
    Top = 310
    Width = 1164
    Height = 27
    Align = alTop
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
  object dlgSalvarEstudo: TSaveDialog
    DefaultExt = 'rtf'
    Filter = 'Documento Rich Text (*.rtf)|*.rtf|Arquivo de Texto (*.txt)|*.txt'
    Title = 'Exportar Estudo do Culto'
    Left = 660
    Top = 420
  end
end
