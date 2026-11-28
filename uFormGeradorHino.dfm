object FormGeradorHino: TFormGeradorHino
  Left = 240
  Top = 110
  BorderStyle = bsDialog
  Caption = 'Gerador de Hinos em PowerPoint (.pptx) - Somente Crer'
  ClientHeight = 625
  ClientWidth = 920
  Color = 16579320
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Inter'
  Font.Style = []
  KeyPreview = True
  OldCreateOrder = True
  Position = poScreenCenter
  OnKeyDown = FormKeyDown
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlHeader: TWebPanel
    Left = 0
    Top = 0
    Width = 920
    Height = 65
    Align = alTop
    BevelOuter = bvNone
    Color = 15984080
    TabOrder = 0
    PanelRole = wprTopHeader
    object lblTituloForm: TWebLabel
      Left = 20
      Top = 12
      Width = 358
      Height = 19
      Caption = 'GERADOR DE HINOS EM POWERPOINT (.PPTX)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9452032
      Font.Height = -16
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblSubTitulo: TWebLabel
      Left = 20
      Top = 36
      Width = 612
      Height = 15
      Caption = 
        'Insira o n'#250'mero/nome, autor e a letra do hino para gerar automat' +
        'icamente a apresenta'#231#227'o em slides (.pptx).'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5395026
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
    end
    object btnBuscarLetraWeb: TWebButton
      Left = 690
      Top = 14
      Width = 206
      Height = 36
      Caption = 'Buscar na Internet [F3]'
      TabOrder = 0
      OnClick = btnBuscarLetraWebClick
      ButtonStyle = wbsPrimary
    end
  end
  object pnlCorpo: TWebPanel
    Left = 0
    Top = 65
    Width = 920
    Height = 500
    Align = alClient
    BevelOuter = bvNone
    Color = clWhite
    TabOrder = 1
    PanelRole = wprSurface
    object pnlFormulario: TWebPanel
      Left = 0
      Top = 0
      Width = 550
      Height = 500
      Align = alClient
      BevelOuter = bvNone
      Color = clWhite
      TabOrder = 0
      PanelRole = wprSurface
      object lblNome: TWebLabel
        Left = 24
        Top = 14
        Width = 95
        Height = 15
        Caption = 'N'#250'mero e Nome:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lblSubNome: TWebLabel
        Left = 360
        Top = 14
        Width = 166
        Height = 15
        Alignment = taRightJustify
        Caption = 'Ex: 100 - Cegueira '#224' vista'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 5395026
        Font.Height = -11
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
      end
      object lblAutor: TWebLabel
        Left = 24
        Top = 72
        Width = 37
        Height = 15
        Caption = 'Autor:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lblSubAutor: TWebLabel
        Left = 390
        Top = 72
        Width = 136
        Height = 15
        Alignment = taRightJustify
        Caption = 'Ex: Harpa Crist'#227
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 5395026
        Font.Height = -11
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
      end
      object lblPastaDestino: TWebLabel
        Left = 24
        Top = 130
        Width = 225
        Height = 15
        Caption = 'Pasta de Destino para Salvar o .pptx:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lblLetra: TWebLabel
        Left = 24
        Top = 188
        Width = 84
        Height = 15
        Caption = 'Letra do Hino:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lblSubLetra: TWebLabel
        Left = 230
        Top = 188
        Width = 296
        Height = 15
        Alignment = taRightJustify
        Caption = 'Separe cada slide com uma linha em branco'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 5395026
        Font.Height = -11
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
      end
      object edtNome: TWebEdit
        Left = 24
        Top = 34
        Width = 502
        Height = 24
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        TabOrder = 0
        OnChange = edtNomeChange
      end
      object edtAutor: TWebEdit
        Left = 24
        Top = 92
        Width = 502
        Height = 24
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        TabOrder = 1
      end
      object edtPastaDestino: TWebEdit
        Left = 24
        Top = 150
        Width = 382
        Height = 24
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        TabOrder = 2
      end
      object btnProcurarPasta: TWebButton
        Left = 416
        Top = 146
        Width = 110
        Height = 30
        Caption = 'Escolher Pasta...'
        TabOrder = 3
        OnClick = btnProcurarPastaClick
        ButtonStyle = wbsSecondary
      end
      object mmoLetra: TWebMemo
        Left = 24
        Top = 208
        Width = 502
        Height = 240
        Color = clWhite
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        ScrollBars = ssVertical
        TabOrder = 4
        OnChange = mmoLetraChange
      end
      object chkFormatacaoAuto: TWebToggle
        Left = 24
        Top = 464
        Width = 260
        Height = 20
        Caption = 'Formata'#231#227'o autom'#225'tica (2 linhas por slide)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        TabOrder = 5
        OnClick = chkFormatacaoAutoClick
      end
      object btnFormatarLetra: TWebButton
        Left = 294
        Top = 459
        Width = 112
        Height = 28
        Caption = 'Formatar Letra'
        TabOrder = 6
        OnClick = btnFormatarLetraClick
        ButtonStyle = wbsSecondary
      end
      object btnMarcarCoro: TWebButton
        Left = 414
        Top = 459
        Width = 112
        Height = 28
        Caption = '* Marcar Coro *'
        TabOrder = 7
        OnClick = btnMarcarCoroClick
        ButtonStyle = wbsGhostBlue
      end
    end
    object pnlLateral: TWebPanel
      Left = 550
      Top = 0
      Width = 370
      Height = 500
      Align = alRight
      BevelOuter = bvNone
      Color = clWhite
      TabOrder = 1
      PanelRole = wprSidePanel
      object lblTituloInstrucoes: TWebLabel
        Left = 20
        Top = 14
        Width = 225
        Height = 19
        Caption = 'INSTRU'#199#213'ES DE FORMATA'#199#195'O'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 9452032
        Font.Height = -14
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lblSubInstrucoes: TWebLabel
        Left = 20
        Top = 36
        Width = 320
        Height = 15
        Caption = 'Estrutura id'#234'ntica ao gerador Somente Crer (.pptx):'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 5395026
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
      end
      object pnlBoxPreview: TWebPanel
        Left = 20
        Top = 64
        Width = 330
        Height = 76
        BevelOuter = bvNone
        Color = 2760463
        TabOrder = 0
        PanelRole = wprDarkPreview
        object lblExTextoEstrofe: TWebLabel
          Left = 10
          Top = 16
          Width = 310
          Height = 44
          Alignment = taCenter
          AutoSize = False
          Caption = 
            'OH, QU'#195'O CEGO EU ANDEI E PERDIDO VAGUEI'#13#10'LONGE, LONGE DO MEU SAL' +
            'VADOR'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          Transparent = True
          WordWrap = True
          LabelStyle = wlsCustom
        end
      end
      object lblDescEstrofe: TWebLabel
        Left = 24
        Top = 146
        Width = 322
        Height = 30
        AutoSize = False
        Caption = 
          'Estrofe com duas linhas (Texto Branco no slide).'#13#10'Deixe uma linh' +
          'a em branco entre cada estrofe.'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 5395026
        Font.Height = -11
        Font.Name = 'Inter'
        Font.Style = [fsItalic]
        ParentFont = False
        WordWrap = True
      end
      object pnlBoxProgram: TWebPanel
        Left = 20
        Top = 190
        Width = 330
        Height = 76
        BevelOuter = bvNone
        Color = 2760463
        TabOrder = 1
        PanelRole = wprDarkPreview
        object lblExTextoCoro: TWebLabel
          Left = 10
          Top = 16
          Width = 310
          Height = 44
          Alignment = taCenter
          AutoSize = False
          Caption = '*FOI NA CRUZ, FOI NA CRUZ'#13#10'ONDE UM DIA EU VI*'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clYellow
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          Transparent = True
          WordWrap = True
          LabelStyle = wlsCustom
        end
      end
      object lblDescCoro: TWebLabel
        Left = 24
        Top = 272
        Width = 322
        Height = 30
        AutoSize = False
        Caption = 
          'Coro com duas linhas (Texto Amarelo no slide).'#13#10'Coloque * no in'#237 +
          'cio e * no fim do bloco do coro.'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 5395026
        Font.Height = -11
        Font.Name = 'Inter'
        Font.Style = [fsItalic]
        ParentFont = False
        WordWrap = True
      end
      object lblTituloResumo: TWebLabel
        Left = 20
        Top = 322
        Width = 220
        Height = 15
        Caption = 'Resumo da Apresenta'#231#227'o a Gerar:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 9452032
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lblResumoArquivo: TWebLabel
        Left = 20
        Top = 346
        Width = 330
        Height = 18
        AutoSize = False
        Caption = 'Arquivo: Hino - NOMEAR.pptx'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
      end
      object lblResumoSlides: TWebLabel
        Left = 20
        Top = 370
        Width = 330
        Height = 18
        AutoSize = False
        Caption = 'Slides: 2 no total (1 Capa + 0 Estrofes + 1 Final)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
      end
      object lblSubPadrao: TWebLabel
        Left = 20
        Top = 394
        Width = 330
        Height = 32
        AutoSize = False
        Caption = 
          'Layout: Widescreen 16:9 com fundo padr'#227'o Somente Crer e fonte VA' +
          'GRundschriftD.'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 5395026
        Font.Height = -11
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        WordWrap = True
      end
      object chkAbrirAposGerar: TWebToggle
        Left = 20
        Top = 464
        Width = 320
        Height = 20
        Caption = 'Abrir apresenta'#231#227'o no PowerPoint ap'#243's gerar'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        TabOrder = 2
      end
    end
  end
  object pnlRodape: TWebPanel
    Left = 0
    Top = 565
    Width = 920
    Height = 60
    Align = alBottom
    BevelOuter = bvNone
    Color = 15984080
    TabOrder = 2
    PanelRole = wprToolbar
    object btnLimpar: TWebButton
      Left = 24
      Top = 12
      Width = 135
      Height = 36
      Caption = 'Limpar Campos'
      TabOrder = 0
      OnClick = btnLimparClick
      ButtonStyle = wbsSecondary
    end
    object btnGerarPPT: TWebButton
      Left = 535
      Top = 12
      Width = 225
      Height = 36
      Caption = 'Gerar Apresenta'#231#227'o (.pptx)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnGerarPPTClick
      ButtonStyle = wbsPrimary
    end
    object btnCancelar: TWebButton
      Left = 770
      Top = 12
      Width = 126
      Height = 36
      Cancel = True
      Caption = 'Fechar [Esc]'
      TabOrder = 2
      OnClick = btnCancelarClick
      ButtonStyle = wbsSecondary
    end
  end
end
