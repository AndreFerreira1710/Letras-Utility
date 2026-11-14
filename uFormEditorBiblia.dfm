object FormEditorBiblia: TFormEditorBiblia
  Left = 80
  Top = 40
  ClientWidth = 1180
  ClientHeight = 680
  Caption = 'Est'#250'dio de Layout da Proje'#231#227'o B'#237'blica (Editor de Camadas)'
  Color = 16579320
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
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
  TextHeight = 13
  object pnlTopBar: TWebPanel
    Left = 0
    Top = 0
    Width = 1180
    Height = 54
    Align = alTop
    BevelOuter = bvNone
    Color = clWhite
    TabOrder = 0
    PanelRole = wprTopHeader
    object lblTituloEditor: TWebLabel
      Left = 14
      Top = 9
      Width = 225
      Height = 18
      Caption = 'EST'#218'DIO DE CAMADAS (B'#205'BLIA)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -14
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblSubEditor: TWebLabel
      Left = 14
      Top = 30
      Width = 235
      Height = 14
      Caption = 'Arraste e redimensione cada elemento'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
    end
    object lblPreset: TWebLabel
      Left = 252
      Top = 19
      Width = 44
      Height = 15
      Caption = 'Modelo:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5587251
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object cboPresets: TWebComboBox
      Left = 300
      Top = 16
      Width = 195
      Height = 22
      Style = csDropDownList
      ItemHeight = 14
      ItemIndex = 0
      TabOrder = 0
      Text = '1. Solene Dourado (Padr'#227'o)'
      OnChange = cboPresetsChange
      Items.Strings = (
        '1. Solene Dourado (Padr'#227'o)'
        '2. Cinema Escuro Minimalista'
        '3. Pergaminho Cl'#225'ssico Claro'
        '4. Esmeralda & Ouro Real'
        '5. Editorial Moderno (Lateral)')
    end
    object btnCentralizarH: TWebButton
      Left = 502
      Top = 11
      Width = 86
      Height = 32
      Hint = 'Centralizar camada selecionada horizontalmente no slide'
      Caption = 'Centrar H.'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 1
      OnClick = btnCentralizarHClick
      ButtonStyle = wbsSecondary
    end
    object btnCentralizarV: TWebButton
      Left = 594
      Top = 11
      Width = 86
      Height = 32
      Hint = 'Centralizar camada selecionada verticalmente no slide'
      Caption = 'Centrar V.'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 2
      OnClick = btnCentralizarVClick
      ButtonStyle = wbsSecondary
    end
    object chkGuiasSnap: TWebToggle
      Left = 670
      Top = 18
      Width = 126
      Height = 20
      Caption = 'Guias de Centro'
      Checked = True
      State = cbChecked
      TabOrder = 3
      OnClick = chkGuiasSnapClick
    end
    object btnRestaurarPadrao: TWebButton
      Left = 804
      Top = 11
      Width = 84
      Height = 32
      Caption = 'Restaurar'
      TabOrder = 4
      OnClick = btnRestaurarPadraoClick
      ButtonStyle = wbsSecondary
    end
    object btnCancelar: TWebButton
      Left = 894
      Top = 11
      Width = 82
      Height = 32
      Caption = 'Cancelar'
      TabOrder = 5
      OnClick = btnCancelarClick
      ButtonStyle = wbsSecondary
    end
    object btnSalvarAplicar: TWebButton
      Left = 982
      Top = 11
      Width = 132
      Height = 32
      Caption = 'Salvar e Aplicar'
      TabOrder = 6
      OnClick = btnSalvarAplicarClick
      ButtonStyle = wbsPrimary
    end
  end
  object pnlMainArea: TWebPanel
    Left = 0
    Top = 54
    Width = 1180
    Height = 626
    Align = alClient
    BevelOuter = bvNone
    Color = 16579320
    TabOrder = 1
    PanelRole = wprBackground
    object pnlCanvasHost: TWebPanel
      Left = 0
      Top = 0
      Width = 800
      Height = 626
      Align = alClient
      BevelOuter = bvNone
      Color = 2761246
      TabOrder = 0
      PanelRole = wprDarkPreview
      object pbCanvas: TPaintBox
        Left = 0
        Top = 0
        Width = 800
        Height = 598
        Align = alClient
        OnMouseDown = pbCanvasMouseDown
        OnMouseMove = pbCanvasMouseMove
        OnMouseUp = pbCanvasMouseUp
        OnPaint = pbCanvasPaint
      end
      object pnlCanvasFooter: TWebPanel
        Left = 0
        Top = 598
        Width = 800
        Height = 28
        Align = alBottom
        BevelOuter = bvNone
        Color = 1577234
        TabOrder = 0
        PanelRole = wprPlain
        object lblStatusCanvas: TWebLabel
          Left = 12
          Top = 6
          Width = 480
          Height = 14
          AutoSize = False
          Caption = 'Camada Ativa: Texto do Vers'#237'culo'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 14803425
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object lblDicaCanvas: TWebLabel
          Left = 500
          Top = 6
          Width = 288
          Height = 14
          Alignment = taRightJustify
          AutoSize = False
          Caption = 'Arraste: Mover  |  Al'#231'as: Tamanho  |  Scroll: Fonte'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 9733240
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
        end
      end
    end
    object pnlRightDock: TWebPanel
      Left = 800
      Top = 0
      Width = 380
      Height = 626
      Align = alRight
      BevelOuter = bvNone
      Color = clWhite
      TabOrder = 1
      PanelRole = wprSidePanel
      object pnlLayersBox: TWebPanel
        Left = 0
        Top = 0
        Width = 380
        Height = 200
        Align = alTop
        BevelOuter = bvNone
        Color = clWhite
        TabOrder = 0
        PanelRole = wprPlain
        object lblTituloLayers: TWebLabel
          Left = 10
          Top = 10
          Width = 126
          Height = 15
          Caption = 'CAMADAS (LAYERS)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2758415
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object btnNovaCamada: TWebButton
          Left = 142
          Top = 6
          Width = 70
          Height = 24
          Hint = 'Adicionar nova camada de texto personalizado'
          Caption = '+ Camada'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 0
          OnClick = btnNovaCamadaClick
          ButtonStyle = wbsPrimary
        end
        object btnExcluirCamada: TWebButton
          Left = 216
          Top = 6
          Width = 46
          Height = 24
          Hint = 'Remover camada selecionada'
          Caption = 'Excl.'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 1
          OnClick = btnExcluirCamadaClick
          ButtonStyle = wbsDanger
        end
        object btnSubirCamada: TWebButton
          Left = 266
          Top = 6
          Width = 48
          Height = 24
          Hint = 'Trazer camada para frente (subir na lista)'
          Caption = 'Subir'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 2
          OnClick = btnSubirCamadaClick
          ButtonStyle = wbsSecondary
        end
        object btnDescerCamada: TWebButton
          Left = 318
          Top = 6
          Width = 52
          Height = 24
          Hint = 'Enviar camada para tr'#225's (descer na lista)'
          Caption = 'Descer'
          ParentShowHint = False
          ShowHint = True
          TabOrder = 3
          OnClick = btnDescerCamadaClick
          ButtonStyle = wbsSecondary
        end
        object lbCamadas: TWebListBox
          Left = 10
          Top = 34
          Width = 360
          Height = 160
          Style = lbOwnerDrawFixed
          BorderStyle = bsSingle
          ItemHeight = 30
          TabOrder = 4
          OnClick = lbCamadasClick
          OnDrawItem = lbCamadasDrawItem
          OnMouseDown = lbCamadasMouseDown
        end
      end
      object pnlPropsBox: TWebPanel
        Left = 0
        Top = 200
        Width = 380
        Height = 426
        Align = alClient
        BevelOuter = bvNone
        Color = clWhite
        TabOrder = 1
        PanelRole = wprPlain
        object tabBarInspector: TWebTabBar
          Left = 8
          Top = 4
          Width = 364
          Height = 36
          Cursor = crHandPoint
          AllowCloseTabs = False
          PageControl = pgcInspector
        end
        object pgcInspector: TPageControl
          Left = 8
          Top = 42
          Width = 364
          Height = 378
          ActivePage = tabCamada
          TabOrder = 0
          object tabCamada: TTabSheet
            Caption = 'Camada'
            object lblPropNome: TWebLabel
              Left = 8
              Top = 4
              Width = 336
              Height = 14
              Caption = 'CAMADA SELECIONADA'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 15426341
              Font.Height = -11
              Font.Name = 'Inter'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object edtPropTexto: TWebEdit
              Left = 8
              Top = 20
              Width = 340
              Height = 22
              TabOrder = 0
              OnChange = PropCamadaChange
            end
            object lblTagsHint: TWebLabel
              Left = 8
              Top = 44
              Width = 340
              Height = 13
              Caption = 'Tags: {TEXTO} {REFERENCIA} {LIVRO} {CAPITULO} {VERSICULO}'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 9139300
              Font.Height = -10
              Font.Name = 'Inter'
              Font.Style = []
              ParentFont = False
            end
            object lblPropFonte: TWebLabel
              Left = 8
              Top = 62
              Width = 35
              Height = 14
              Caption = 'Fonte:'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -11
              Font.Name = 'Inter'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object cboFonteNome: TWebComboBox
              Left = 8
              Top = 78
              Width = 192
              Height = 22
              Style = csDropDownList
              ItemHeight = 14
              TabOrder = 1
              OnChange = PropCamadaChange
            end
            object lblPropTam: TWebLabel
              Left = 208
              Top = 62
              Width = 54
              Height = 14
              Caption = 'Tamanho:'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -11
              Font.Name = 'Inter'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object edtFonteTam: TWebEdit
              Left = 208
              Top = 78
              Width = 48
              Height = 22
              TabOrder = 2
              Text = '54'
              OnChange = PropCamadaChange
            end
            object btnTamMenos: TWebButton
              Left = 260
              Top = 77
              Width = 42
              Height = 24
              Caption = 'A-'
              TabOrder = 3
              OnClick = btnTamMenosClick
              ButtonStyle = wbsSecondary
            end
            object btnTamMais: TWebButton
              Left = 306
              Top = 77
              Width = 42
              Height = 24
              Caption = 'A+'
              TabOrder = 4
              OnClick = btnTamMaisClick
              ButtonStyle = wbsSecondary
            end
            object btnNegrito: TWebButton
              Left = 8
              Top = 106
              Width = 46
              Height = 25
              Caption = 'B'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Inter'
              Font.Style = [fsBold]
              ParentFont = False
              TabOrder = 5
              OnClick = btnEstiloFonteClick
              ButtonStyle = wbsPrimary
            end
            object btnItalico: TWebButton
              Left = 58
              Top = 106
              Width = 46
              Height = 25
              Caption = 'I'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Inter'
              Font.Style = [fsItalic]
              ParentFont = False
              TabOrder = 6
              OnClick = btnEstiloFonteClick
              ButtonStyle = wbsSecondary
            end
            object btnSublinhado: TWebButton
              Left = 108
              Top = 106
              Width = 46
              Height = 25
              Caption = 'S'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -12
              Font.Name = 'Inter'
              Font.Style = [fsUnderline]
              ParentFont = False
              TabOrder = 7
              OnClick = btnEstiloFonteClick
              ButtonStyle = wbsSecondary
            end
            object btnAlinEsq: TWebButton
              Left = 164
              Top = 106
              Width = 58
              Height = 25
              Caption = 'Esq.'
              TabOrder = 8
              OnClick = btnAlinhamentoClick
              ButtonStyle = wbsSecondary
            end
            object btnAlinCentro: TWebButton
              Left = 226
              Top = 106
              Width = 60
              Height = 25
              Caption = 'Centro'
              TabOrder = 9
              OnClick = btnAlinhamentoClick
              ButtonStyle = wbsPrimary
            end
            object btnAlinDir: TWebButton
              Left = 290
              Top = 106
              Width = 58
              Height = 25
              Caption = 'Dir.'
              TabOrder = 10
              OnClick = btnAlinhamentoClick
              ButtonStyle = wbsSecondary
            end
            object chkAutoAjustar: TWebToggle
              Left = 8
              Top = 135
              Width = 160
              Height = 20
              Caption = 'Auto-reduzir texto longo'
              TabOrder = 11
              OnClick = PropCamadaChange
            end
            object chkAspasAuto: TWebToggle
              Left = 174
              Top = 135
              Width = 90
              Height = 20
              Caption = 'Aspas " "'
              TabOrder = 12
              OnClick = PropCamadaChange
            end
            object chkCaixaAlta: TWebToggle
              Left = 268
              Top = 135
              Width = 80
              Height = 20
              Caption = 'MAI'#218'SC.'
              TabOrder = 13
              OnClick = PropCamadaChange
            end
            object lblCorTexto: TWebLabel
              Left = 8
              Top = 162
              Width = 74
              Height = 14
              Caption = 'Cor da Fonte:'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -11
              Font.Name = 'Inter'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object pnlCorTextoPreview: TWebPanel
              Left = 86
              Top = 158
              Width = 26
              Height = 22
              Cursor = crHandPoint
              Color = clWhite
              TabOrder = 14
              PanelRole = wprColorSwatch
              OnClick = btnEscolherCorTextoClick
            end
            object btnEscolherCorTexto: TWebButton
              Left = 116
              Top = 157
              Width = 54
              Height = 24
              Caption = 'Cor...'
              TabOrder = 15
              OnClick = btnEscolherCorTextoClick
              ButtonStyle = wbsSecondary
            end
            object chkSombraTexto: TWebToggle
              Left = 180
              Top = 159
              Width = 72
              Height = 20
              Caption = 'Sombra'
              TabOrder = 16
              OnClick = PropCamadaChange
            end
            object pnlCorSombraPreview: TWebPanel
              Left = 256
              Top = 158
              Width = 26
              Height = 22
              Cursor = crHandPoint
              Color = clBlack
              TabOrder = 17
              PanelRole = wprColorSwatch
              OnClick = btnEscolherCorSombraClick
            end
            object btnEscolherCorSombra: TWebButton
              Left = 286
              Top = 157
              Width = 62
              Height = 24
              Caption = 'Cor...'
              TabOrder = 18
              OnClick = btnEscolherCorSombraClick
              ButtonStyle = wbsSecondary
            end
            object chkFundoCaixa: TWebToggle
              Left = 8
              Top = 190
              Width = 96
              Height = 20
              Caption = 'Fundo'
              TabOrder = 19
              OnClick = PropCamadaChange
            end
            object pnlCorFundoCaixaPreview: TWebPanel
              Left = 106
              Top = 189
              Width = 26
              Height = 22
              Cursor = crHandPoint
              Color = 4199450
              TabOrder = 20
              PanelRole = wprColorSwatch
              OnClick = btnEscolherCorFundoCaixaClick
            end
            object btnEscolherCorFundoCaixa: TWebButton
              Left = 136
              Top = 188
              Width = 52
              Height = 24
              Caption = 'Cor...'
              TabOrder = 21
              OnClick = btnEscolherCorFundoCaixaClick
              ButtonStyle = wbsSecondary
            end
            object chkBordaCaixa: TWebToggle
              Left = 196
              Top = 190
              Width = 60
              Height = 20
              Caption = 'Borda'
              TabOrder = 22
              OnClick = PropCamadaChange
            end
            object pnlCorBordaCaixaPreview: TWebPanel
              Left = 256
              Top = 189
              Width = 26
              Height = 22
              Cursor = crHandPoint
              Color = 424917
              TabOrder = 23
              PanelRole = wprColorSwatch
              OnClick = btnEscolherCorBordaCaixaClick
            end
            object btnEscolherCorBordaCaixa: TWebButton
              Left = 286
              Top = 188
              Width = 62
              Height = 24
              Caption = 'Cor...'
              TabOrder = 24
              OnClick = btnEscolherCorBordaCaixaClick
              ButtonStyle = wbsSecondary
            end
            object lblRaioBorda: TWebLabel
              Left = 8
              Top = 224
              Width = 96
              Height = 14
              Caption = 'Arredondar (px):'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -11
              Font.Name = 'Inter'
              Font.Style = []
              ParentFont = False
            end
            object edtRaioCantos: TWebEdit
              Left = 108
              Top = 220
              Width = 52
              Height = 22
              TabOrder = 25
              Text = '8'
              OnChange = PropCamadaChange
            end
            object lblEspessuraBorda: TWebLabel
              Left = 176
              Top = 224
              Width = 104
              Height = 14
              Caption = 'Espessura Borda:'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -11
              Font.Name = 'Inter'
              Font.Style = []
              ParentFont = False
            end
            object edtEspessuraBorda: TWebEdit
              Left = 286
              Top = 220
              Width = 62
              Height = 22
              TabOrder = 26
              Text = '1'
              OnChange = PropCamadaChange
            end
            object lblPosicaoBox: TWebLabel
              Left = 8
              Top = 252
              Width = 336
              Height = 14
              Caption = 'Posi'#231#227'o & Dimens'#227'o (% X, Y, Largura, Altura):'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -11
              Font.Name = 'Inter'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object edtPosX: TWebEdit
              Left = 8
              Top = 270
              Width = 78
              Height = 22
              Hint = 'Posi'#231#227'o X (%)'
              TabOrder = 27
              OnExit = edtCoordenadasExit
            end
            object edtPosY: TWebEdit
              Left = 95
              Top = 270
              Width = 78
              Height = 22
              Hint = 'Posi'#231#227'o Y (%)'
              TabOrder = 28
              OnExit = edtCoordenadasExit
            end
            object edtPosW: TWebEdit
              Left = 182
              Top = 270
              Width = 78
              Height = 22
              Hint = 'Largura (%)'
              TabOrder = 29
              OnExit = edtCoordenadasExit
            end
            object edtPosH: TWebEdit
              Left = 269
              Top = 270
              Width = 79
              Height = 22
              Hint = 'Altura (%)'
              TabOrder = 30
              OnExit = edtCoordenadasExit
            end
          end
          object tabFundoSlide: TTabSheet
            Caption = 'Fundo do Slide'
            ImageIndex = 1
            object lblTipoFundo: TWebLabel
              Left = 10
              Top = 12
              Width = 140
              Height = 14
              Caption = 'Estilo do Plano de Fundo:'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -11
              Font.Name = 'Inter'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object cboTipoFundo: TWebComboBox
              Left = 10
              Top = 30
              Width = 336
              Height = 22
              Style = csDropDownList
              ItemHeight = 14
              ItemIndex = 0
              TabOrder = 0
              Text = 'Gradiente Suave (Duas Cores)'
              OnChange = PropFundoChange
              Items.Strings = (
                'Gradiente Suave (Duas Cores)'
                'Cor S'#243'lida '#218'nica'
                'Imagem de Fundo Personalizada (.jpg / .png / .bmp)')
            end
            object lblCorFundo1: TWebLabel
              Left = 10
              Top = 68
              Width = 112
              Height = 14
              Caption = 'Cor Principal / Centro:'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -11
              Font.Name = 'Inter'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object pnlCorFundo1Preview: TWebPanel
              Left = 10
              Top = 86
              Width = 42
              Height = 26
              Cursor = crHandPoint
              Color = 4464915
              TabOrder = 1
              PanelRole = wprColorSwatch
              OnClick = btnEscolherCorFundo1Click
            end
            object btnEscolherCorFundo1: TWebButton
              Left = 58
              Top = 86
              Width = 104
              Height = 26
              Caption = 'Escolher Cor 1'
              TabOrder = 2
              OnClick = btnEscolherCorFundo1Click
              ButtonStyle = wbsSecondary
            end
            object lblCorFundo2: TWebLabel
              Left = 182
              Top = 68
              Width = 132
              Height = 14
              Caption = 'Cor Secund'#225'ria / Bordas:'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -11
              Font.Name = 'Inter'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object pnlCorFundo2Preview: TWebPanel
              Left = 182
              Top = 86
              Width = 42
              Height = 26
              Cursor = crHandPoint
              Color = 1444615
              TabOrder = 3
              PanelRole = wprColorSwatch
              OnClick = btnEscolherCorFundo2Click
            end
            object btnEscolherCorFundo2: TWebButton
              Left = 230
              Top = 86
              Width = 116
              Height = 26
              Caption = 'Escolher Cor 2'
              TabOrder = 4
              OnClick = btnEscolherCorFundo2Click
              ButtonStyle = wbsSecondary
            end
            object lblImgFundo: TWebLabel
              Left = 10
              Top = 130
              Width = 220
              Height = 14
              Caption = 'Arquivo de Imagem de Fundo:'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -11
              Font.Name = 'Inter'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object edtImgFundo: TWebEdit
              Left = 10
              Top = 148
              Width = 336
              Height = 22
              TabOrder = 5
              OnChange = PropFundoChange
            end
            object btnSelecionarImgFundo: TWebButton
              Left = 10
              Top = 176
              Width = 220
              Height = 28
              Caption = 'Selecionar Imagem do Computador...'
              TabOrder = 6
              OnClick = btnSelecionarImgFundoClick
              ButtonStyle = wbsPrimary
            end
            object btnLimparImgFundo: TWebButton
              Left = 236
              Top = 176
              Width = 110
              Height = 28
              Caption = 'Remover Imagem'
              TabOrder = 7
              OnClick = btnLimparImgFundoClick
              ButtonStyle = wbsSecondary
            end
            object lblEscurecerImg: TWebLabel
              Left = 10
              Top = 222
              Width = 260
              Height = 14
              Caption = 'Escurecer Imagem de Fundo (Contraste Letra):'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 5587251
              Font.Height = -11
              Font.Name = 'Inter'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object lblEscurecerValor: TWebLabel
              Left = 300
              Top = 222
              Width = 46
              Height = 14
              Alignment = taRightJustify
              AutoSize = False
              Caption = '45%'
              Font.Charset = DEFAULT_CHARSET
              Font.Color = 15426341
              Font.Height = -11
              Font.Name = 'Inter'
              Font.Style = [fsBold]
              ParentFont = False
            end
            object tbEscurecerImg: TWebTrackBar
              Left = 6
              Top = 242
              Width = 342
              Height = 28
              Max = 90
              Min = 0
              Position = 45
              TabOrder = 8
              TickMarks = tmBoth
              TickStyle = tsNone
              OnChange = tbEscurecerImgChange
            end
          end
        end
      end
    end
  end
  object dlgCor: TColorDialog
    Ctl3D = True
    Options = [cdFullOpen, cdAnyColor]
    Left = 740
    Top = 72
  end
  object dlgAbrirImagem: TOpenDialog
    Filter = 'Imagens (*.jpg;*.jpeg;*.png;*.bmp)|*.jpg;*.jpeg;*.png;*.bmp|Todos os Arquivos (*.*)|*.*'
    Title = 'Selecionar Imagem de Fundo para Leitura B'#237'blica'
    Left = 740
    Top = 120
  end
end
