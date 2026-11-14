object FormDestaques: TFormDestaques
  Left = 280
  Top = 150
  AutoScroll = False
  Caption = 'Destaques do Culto - Anota'#231#245'es e Gera'#231#227'o de Arquivo TXT'
  ClientHeight = 561
  ClientWidth = 1428
  Color = 16579320
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Inter'
  Font.Style = []
  OldCreateOrder = True
  Position = poScreenCenter
  OnResize = FormResize
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlTop: TWebPanel
    Left = 0
    Top = 0
    Width = 1428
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
      1428
      65)
    object lblTitulo: TWebLabel
      Left = 16
      Top = 12
      Width = 256
      Height = 21
      Caption = 'DESTAQUES E RESUMO DO CULTO'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblSub: TWebLabel
      Left = 16
      Top = 36
      Width = 504
      Height = 15
      Caption = 
        'Duplo clique para abrir cada destaque em uma nova aba (estilo No' +
        'tepad) e gerar o arquivo TXT.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object btnNovoDestaque: TWebButton
      Left = 1244
      Top = 12
      Width = 170
      Height = 40
      Anchors = [akTop, akRight]
      ButtonStyle = wbsSuccess
      Caption = '+ Novo Destaque [F2]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnNovoDestaqueClick
    end
  end
  object pnlBarraBotoes: TWebPanel
    Left = 0
    Top = 65
    Width = 1428
    Height = 45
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
    PanelRole = wprToolbar
    object btnEditar: TWebButton
      Left = 16
      Top = 8
      Width = 145
      Height = 30
      ButtonStyle = wbsPrimary
      Caption = 'Abrir em Aba [Enter]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnEditarClick
    end
    object btnExcluir: TWebButton
      Left = 167
      Top = 8
      Width = 105
      Height = 30
      ButtonStyle = wbsDanger
      Caption = 'Excluir'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnExcluirClick
    end
    object btnAbrirTXT: TWebButton
      Left = 278
      Top = 8
      Width = 145
      Height = 30
      ButtonStyle = wbsSecondary
      Caption = 'Abrir Arquivo TXT'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = btnAbrirTXTClick
    end
    object btnAbrirPastaTXT: TWebButton
      Left = 429
      Top = 8
      Width = 160
      Height = 30
      ButtonStyle = wbsSecondary
      Caption = 'Abrir Pasta DESTAQUES'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = btnAbrirPastaTXTClick
    end
    object btnSnippets: TWebButton
      Left = 595
      Top = 8
      Width = 148
      Height = 30
      ButtonStyle = wbsGhostBlue
      Caption = 'Snippets de Cultos...'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 4
      OnClick = btnSnippetsClick
    end
    object btnImportarTXT: TWebButton
      Left = 749
      Top = 8
      Width = 145
      Height = 30
      ButtonStyle = wbsGhostBlue
      Caption = 'Importar TXTs'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 5
      OnClick = btnImportarTXTClick
    end
    object btnFiltros: TWebButton
      Left = 912
      Top = 5
      Width = 120
      Height = 36
      Caption = 'Filtros'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 6
      OnClick = btnFiltrosClick
    end
  end
  object pnlCentral: TWebPanel
    Left = 0
    Top = 110
    Width = 1428
    Height = 451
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
    object grdDestaques: TWebGrid
      Left = 0
      Top = 0
      Width = 1428
      Height = 451
      CustomGlyphsSupplied = []
      Align = alClient
      Color = clWhite
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5587251
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      OnDblClick = grdDestaquesDblClick
      ParentBackground = False
      TabOrder = 0
      OnKeyDown = grdDestaquesKeyDown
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
