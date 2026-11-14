object FormImpressaoHino: TFormImpressaoHino
  Left = 200
  Top = 80
  Width = 1100
  Height = 720
  Caption = 'Visualiza'#231#227'o e Impress'#227'o de Hino'
  Color = 16579320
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
  PixelsPerInch = 96
  TextHeight = 15
  object pnlToolbar: TWebPanel
    Left = 0
    Top = 0
    Width = 1084
    Height = 62
    Align = alTop
    BevelOuter = bvNone
    Color = 15984080
    TabOrder = 0
    PanelRole = wprTopHeader
    object btnImprimir: TWebButton
      Left = 14
      Top = 10
      Width = 160
      Height = 42
      Caption = 'Imprimir Hino [Ctrl+P]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnImprimirClick
      ButtonStyle = wbsPrimary
    end
    object lblImpressora: TWebLabel
      Left = 184
      Top = 8
      Width = 65
      Height = 13
      Caption = 'Impressora:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5395026
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object cboImpressoras: TWebComboBox
      Left = 184
      Top = 26
      Width = 220
      Height = 24
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ItemHeight = 16
      ParentFont = False
      TabOrder = 1
    end
    object btnPropriedades: TWebButton
      Left = 412
      Top = 12
      Width = 155
      Height = 38
      Caption = 'Propriedades / Prefs...'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      TabOrder = 2
      OnClick = btnPropriedadesClick
      ButtonStyle = wbsSecondary
    end
    object btnSalvarWord: TWebButton
      Left = 574
      Top = 12
      Width = 165
      Height = 38
      Caption = 'Salvar em Word (.docx)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = btnSalvarWordClick
      ButtonStyle = wbsSecondary
    end
    object btnAbrirWord: TWebButton
      Left = 746
      Top = 12
      Width = 115
      Height = 38
      Caption = 'Abrir no Word'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      TabOrder = 4
      OnClick = btnAbrirWordClick
      ButtonStyle = wbsSecondary
    end
    object btnPaginaAnterior: TWebButton
      Left = 870
      Top = 14
      Width = 32
      Height = 34
      Caption = '<'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 5
      OnClick = btnPaginaAnteriorClick
      ButtonStyle = wbsSecondary
    end
    object lblStatusPagina: TWebLabel
      Left = 908
      Top = 22
      Width = 85
      Height = 15
      Alignment = taCenter
      Caption = 'P'#225'gina 1 de 1'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 3355443
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object btnPaginaProxima: TWebButton
      Left = 1000
      Top = 14
      Width = 32
      Height = 34
      Caption = '>'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 6
      OnClick = btnPaginaProximaClick
      ButtonStyle = wbsSecondary
    end
    object cboZoom: TWebComboBox
      Left = 1040
      Top = 19
      Width = 72
      Height = 24
      Style = csDropDownList
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ItemHeight = 16
      ItemIndex = 1
      ParentFont = False
      TabOrder = 7
      Text = '100%'
      OnChange = cboZoomChange
      Items.Strings = (
        '75%'
        '100%'
        '125%')
    end
    object btnFechar: TWebButton
      Left = 1120
      Top = 14
      Width = 80
      Height = 34
      Caption = 'Fechar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      TabOrder = 8
      OnClick = btnFecharClick
      ButtonStyle = wbsSecondary
    end
  end
  object sbxPreview: TScrollBox
    Left = 0
    Top = 62
    Width = 1084
    Height = 619
    Align = alClient
    Color = 6905671
    ParentColor = False
    TabOrder = 1
    object pnlFolhaContainer: TWebPanel
      Left = 16
      Top = 16
      Width = 810
      Height = 1147
      Color = 3355443
      TabOrder = 0
      PanelRole = wprPlain
      object pbFolha: TPaintBox
        Left = 8
        Top = 8
        Width = 794
        Height = 1123
        OnPaint = pbFolhaPaint
      end
    end
  end
end
