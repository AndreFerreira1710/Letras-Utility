object FormSelecaoParagrafosMsg: TFormSelecaoParagrafosMsg
  Left = 180
  Top = 90
  Width = 1060
  Height = 700
  Caption = 'Sele'#231#227'o e Impress'#227'o de Par'#225'grafos da Mensagem'
  Color = 16579320
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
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
  object pnlTop: TWebPanel
    Left = 0
    Top = 0
    Width = 1044
    Height = 62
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
    object lblTituloSermao: TWebLabel
      Left = 16
      Top = 10
      Width = 840
      Height = 20
      AutoSize = False
      Caption = 'MENSAGEM: CARREGANDO...'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblSubInfo: TWebLabel
      Left = 16
      Top = 34
      Width = 840
      Height = 16
      AutoSize = False
      Caption = 'Data: --/--/---- | Local: ---- | Total: 0 par'#225'grafos'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5587251
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object btnFechar: TWebButton
      Left = 932
      Top = 14
      Width = 96
      Height = 32
      ButtonStyle = wbsSecondary
      Caption = 'Fechar [Esc]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnFecharClick
    end
  end
  object pnlResumoIA: TWebPanel
    Left = 0
    Top = 62
    Width = 1044
    Height = 54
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
    object lblTituloResumo: TWebLabel
      Left = 16
      Top = 6
      Width = 250
      Height = 15
      Caption = 'S'#205'NTESE DA PESQUISA IA (GEMINI):'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 10040115
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblTextoResumo: TWebLabel
      Left = 16
      Top = 23
      Width = 1000
      Height = 26
      AutoSize = False
      Caption = 'Resumo teol'#243'gico identificado...'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
  end
  object pnlBarraFerramentas: TWebPanel
    Left = 0
    Top = 116
    Width = 1044
    Height = 44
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
    object lblSelecao: TWebLabel
      Left = 14
      Top = 14
      Width = 47
      Height = 15
      Caption = 'Sele'#231#227'o:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblDe: TWebLabel
      Left = 246
      Top = 14
      Width = 28
      Height = 15
      Caption = 'De '#167':'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5587251
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblAte: TWebLabel
      Left = 330
      Top = 14
      Width = 32
      Height = 15
      Caption = 'At'#233' '#167':'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5587251
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblTotalMarcados: TWebLabel
      Left = 650
      Top = 14
      Width = 160
      Height = 15
      Caption = '0 par'#225'grafo(s) selecionado(s)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object btnMarcarTodos: TWebButton
      Left = 68
      Top = 8
      Width = 92
      Height = 28
      ButtonStyle = wbsSecondary
      Caption = 'Marcar Todos'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnMarcarTodosClick
    end
    object btnDesmarcarTodos: TWebButton
      Left = 166
      Top = 8
      Width = 68
      Height = 28
      ButtonStyle = wbsSecondary
      Caption = 'Limpar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnDesmarcarTodosClick
    end
    object edtParIni: TWebEdit
      Left = 278
      Top = 10
      Width = 44
      Height = 23
      Color = clWhite
      Ctl3D = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentCtl3D = False
      ParentFont = False
      TabOrder = 2
    end
    object edtParFim: TWebEdit
      Left = 366
      Top = 10
      Width = 44
      Height = 23
      Color = clWhite
      Ctl3D = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentCtl3D = False
      ParentFont = False
      TabOrder = 3
    end
    object btnMarcarBloco: TWebButton
      Left = 418
      Top = 8
      Width = 92
      Height = 28
      ButtonStyle = wbsPrimary
      Caption = 'Marcar Bloco'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 4
      OnClick = btnMarcarBlocoClick
    end
    object btnRolarParaFoco: TWebButton
      Left = 518
      Top = 8
      Width = 120
      Height = 28
      ButtonStyle = wbsAuto
      Caption = 'Ir p/ '#167' Alvo'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 5
      OnClick = btnRolarParaFocoClick
    end
  end
  object pnlCorpo: TWebPanel
    Left = 0
    Top = 160
    Width = 1044
    Height = 442
    Align = alClient
    Color = 16316664
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 3
    PanelRole = wprBackground
    object clbParagrafos: TWebCheckListBox
      Left = 0
      Top = 0
      Width = 1044
      Height = 442
      Align = alClient
      BorderStyle = bsNone
      Color = 16316664
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ItemHeight = 82
      ParentFont = False
      Style = lbOwnerDrawVariable
      TabOrder = 0
      OnClick = clbParagrafosClick
      OnClickCheck = clbParagrafosClickCheck
      OnDrawItem = clbParagrafosDrawItem
      OnMeasureItem = clbParagrafosMeasureItem
      OnMouseDown = clbParagrafosMouseDown
      OnKeyDown = clbParagrafosKeyDown
    end
  end
  object pnlRodape: TWebPanel
    Left = 0
    Top = 602
    Width = 1044
    Height = 59
    Align = alBottom
    Color = clWhite
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 4
    PanelRole = wprToolbar
    object btnExportarWord: TWebButton
      Left = 16
      Top = 12
      Width = 185
      Height = 36
      ButtonStyle = wbsPrimary
      Caption = 'Salvar no Word (.docx)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnExportarWordClick
    end
    object btnImprimir: TWebButton
      Left = 210
      Top = 12
      Width = 175
      Height = 36
      ButtonStyle = wbsSuccess
      Caption = 'Imprimir Selecionados'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnImprimirClick
    end
    object btnCopiarTexto: TWebButton
      Left = 394
      Top = 12
      Width = 135
      Height = 36
      ButtonStyle = wbsSecondary
      Caption = 'Copiar Cita'#231#245'es'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = btnCopiarTextoClick
    end
    object btnProjetarTelao: TWebButton
      Left = 538
      Top = 12
      Width = 160
      Height = 36
      ButtonStyle = wbsSecondary
      Caption = 'Projetar no Tel'#227'o [F5]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = btnProjetarTelaoClick
    end
  end
  object dlgSalvarDocx: TSaveDialog
    DefaultExt = 'docx'
    Filter = 'Documento do Word (*.docx)|*.docx|Documento RTF (*.rtf)|*.rtf|Arquivo de Texto (*.txt)|*.txt'
    Title = 'Salvar Par'#225'grafos Selecionados'
    Left = 740
    Top = 610
  end
  object dlgImprimir: TPrintDialog
    Left = 780
    Top = 610
  end
end
