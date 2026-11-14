object FormFiltroHinariosDtSearch: TFormFiltroHinariosDtSearch
  Left = 240
  Top = 110
  Width = 920
  Height = 650
  Caption = 'Filtro de Hin'#225'rios & Assistente de Sintaxe de Busca (dtSearch)'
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
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlHeader: TWebPanel
    Left = 0
    Top = 0
    Width = 904
    Height = 62
    Align = alTop
    Color = clWhite
    TabOrder = 0
    PanelRole = wprTopHeader
    object lblTitulo: TWebLabel
      Left = 20
      Top = 10
      Width = 460
      Height = 20
      Caption = 'FILTRO MULTI-HIN'#193'RIOS && ASSISTENTE dtSearch'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblSubTitulo: TWebLabel
      Left = 20
      Top = 33
      Width = 640
      Height = 16
      Caption = 'Selecione os hin'#225'rios para pesquisa simult'#226'nea e insira operadores booleanos no campo de busca do formul'#225'rio.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5587251
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object btnFechar: TWebButton
      Left = 794
      Top = 14
      Width = 96
      Height = 34
      Anchors = [akTop, akRight]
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
  object pnlCentral: TWebPanel
    Left = 0
    Top = 62
    Width = 904
    Height = 500
    Align = alClient
    Color = 16579320
    TabOrder = 1
    PanelRole = wprBackground
    object pnlEsquerda: TWebPanel
      Left = 14
      Top = 12
      Width = 470
      Height = 476
      Color = clWhite
      TabOrder = 0
      PanelRole = wprCard
      object lblHinariosDisponiveis: TWebLabel
        Left = 16
        Top = 12
        Width = 240
        Height = 17
        Caption = 'HIN'#193'RIOS DISPON'#205'VEIS PARA BUSCA:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 2758415
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lblContadorSelecionados: TWebLabel
        Left = 270
        Top = 13
        Width = 184
        Height = 15
        Alignment = taRightJustify
        Caption = 'Calculando...'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 15426085
        Font.Height = -11
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object pnlAcoesLista: TWebPanel
        Left = 16
        Top = 34
        Width = 438
        Height = 32
        Color = 16316664
        TabOrder = 0
        PanelRole = wprToolbar
        object btnMarcarTodos: TWebButton
          Left = 6
          Top = 4
          Width = 110
          Height = 24
          ButtonStyle = wbsSecondary
          Caption = 'Marcar Todos'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 0
          OnClick = btnMarcarTodosClick
        end
        object btnDesmarcarTodos: TWebButton
          Left = 122
          Top = 4
          Width = 115
          Height = 24
          ButtonStyle = wbsSecondary
          Caption = 'Desmarcar Todos'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          TabOrder = 1
          OnClick = btnDesmarcarTodosClick
        end
        object btnInverterSelecao: TWebButton
          Left = 243
          Top = 4
          Width = 110
          Height = 24
          ButtonStyle = wbsSecondary
          Caption = 'Inverter Sele'#231#227'o'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          TabOrder = 2
          OnClick = btnInverterSelecaoClick
        end
      end
      object clbHinarios: TWebCheckListBox
        Left = 16
        Top = 72
        Width = 438
        Height = 196
        Flat = True
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ItemHeight = 38
        ParentFont = False
        TabOrder = 1
        OnClickCheck = clbHinariosClickCheck
      end
      object pnlOpcoesBusca: TWebPanel
        Left = 16
        Top = 274
        Width = 438
        Height = 188
        Color = 16316664
        TabOrder = 2
        PanelRole = wprToolbar
        object lblTituloOpcoes: TWebLabel
          Left = 10
          Top = 6
          Width = 230
          Height = 15
          Caption = 'PAR'#194'METROS E RECURSOS DE PESQUISA:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2758415
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object chkSemAcentos: TWebToggle
          Left = 12
          Top = 24
          Width = 410
          Height = 20
          Caption = 'Ignorar Acentua'#231#227'o (ex: "ceu" acha "c'#233'u", "nao" acha "n'#227'o")'
          Checked = True
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 4287749
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          State = cbChecked
          TabOrder = 0
        end
        object chkSinonimos: TWebToggle
          Left = 12
          Top = 44
          Width = 410
          Height = 20
          Caption = 'Busca com Sin'#244'nimos B'#237'blicos (C'#233'u <-> Gl'#243'ria, Para'#237'so, Mans'#227'o)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          TabOrder = 1
        end
        object chkStemming: TWebToggle
          Left = 12
          Top = 64
          Width = 410
          Height = 20
          Caption = 'Radicais e Varia'#231#245'es Gramaticais (Stemming: amar <-> amou)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          TabOrder = 2
        end
        object rgTipoBusca: TWebRadioGroup
          Left = 10
          Top = 86
          Width = 418
          Height = 62
          Columns = 2
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = []
          ItemIndex = 0
          Items.Strings = (
            'Booleana dtSearch'
            'Todas as Palavras'
            'Qualquer Palavra'
            'Frase Exata ("...")')
          ParentFont = False
          TabOrder = 3
        end
        object lblFuzziness: TWebLabel
          Left = 10
          Top = 158
          Width = 62
          Height = 15
          Caption = 'Fuzziness:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2758415
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object cboFuzziness: TWebComboBox
          Left = 74
          Top = 154
          Width = 132
          Height = 23
          Style = csDropDownList
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = []
          ItemHeight = 15
          ItemIndex = 0
          ParentFont = False
          TabOrder = 4
          Text = '0 - Exato'
          Items.Strings = (
            '0 - Exato'
            '1 - Leve (1 erro)'
            '2 - M'#233'dio (2 erros)'
            '3 - Amplo (3 erros)')
        end
        object lblOrdenacao: TWebLabel
          Left = 216
          Top = 158
          Width = 46
          Height = 15
          Caption = 'Ordem:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2758415
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object cboOrdenacao: TWebComboBox
          Left = 264
          Top = 154
          Width = 164
          Height = 23
          Style = csDropDownList
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = []
          ItemHeight = 15
          ItemIndex = 0
          ParentFont = False
          TabOrder = 5
          Text = 'Relev'#226'ncia (dtSearch)'
          Items.Strings = (
            'Relev'#226'ncia (dtSearch)'
            'N'#250'mero / T'#237'tulo'
            'Mais Ocorr'#234'ncias (Hits)')
        end
      end
    end
    object pnlDireita: TWebPanel
      Left = 496
      Top = 12
      Width = 394
      Height = 476
      Color = clWhite
      TabOrder = 1
      PanelRole = wprCard
      object lblTituloOperadores: TWebLabel
        Left = 16
        Top = 12
        Width = 260
        Height = 17
        Caption = 'OPERADORES BOOLEANOS DE PESQUISA:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 2758415
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lblSubOperadores: TWebLabel
        Left = 16
        Top = 30
        Width = 340
        Height = 15
        Caption = 'Clique para inserir o operador no edit do uFormHinos:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 5587251
        Font.Height = -11
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object pnlGradeOperadores: TWebPanel
        Left = 16
        Top = 48
        Width = 362
        Height = 76
        Color = 16316664
        TabOrder = 0
        PanelRole = wprToolbar
        object btnAnd: TWebButton
          Left = 6
          Top = 6
          Width = 112
          Height = 30
          ButtonStyle = wbsPrimary
          Caption = '+ AND (E)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 0
          OnClick = btnAndClick
        end
        object btnOr: TWebButton
          Left = 124
          Top = 6
          Width = 112
          Height = 30
          ButtonStyle = wbsSuccess
          Caption = '+ OR (OU)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 1
          OnClick = btnOrClick
        end
        object btnNot: TWebButton
          Left = 242
          Top = 6
          Width = 112
          Height = 30
          ButtonStyle = wbsDanger
          Caption = '+ NOT (N'#195'O)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 2
          OnClick = btnNotClick
        end
        object btnNear: TWebButton
          Left = 6
          Top = 40
          Width = 112
          Height = 30
          ButtonStyle = wbsWarning
          Caption = '+ W/5 (Pr'#243'ximo)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 3
          OnClick = btnNearClick
        end
        object btnFrase: TWebButton
          Left = 124
          Top = 40
          Width = 112
          Height = 30
          ButtonStyle = wbsSecondary
          Caption = '"" (Frase Exata)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 4
          OnClick = btnFraseClick
        end
        object btnSinonimosExp: TWebButton
          Left = 242
          Top = 40
          Width = 112
          Height = 30
          ButtonStyle = wbsGhostBlue
          Caption = '+ Sin'#244'nimos...'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 5
          OnClick = btnSinonimosExpClick
        end
      end
      object lblTituloPalavras: TWebLabel
        Left = 16
        Top = 132
        Width = 270
        Height = 17
        Caption = 'PALAVRAS INDEXADAS (AO VIVO):'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 2758415
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lblSubPalavras: TWebLabel
        Left = 16
        Top = 149
        Width = 340
        Height = 15
        Caption = 'Filtre ou d'#234' duplo clique para inserir no campo de busca:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 5587251
        Font.Height = -11
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object edtFiltroPalavra: TWebEdit
        Left = 16
        Top = 167
        Width = 228
        Height = 23
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        TabOrder = 3
        OnChange = edtFiltroPalavraChange
      end
      object chkOcultarCurtas: TWebToggle
        Left = 252
        Top = 168
        Width = 126
        Height = 20
        Caption = 'Ocultar artigos/prep.'
        Checked = True
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        State = cbChecked
        TabOrder = 4
        OnClick = chkOcultarCurtasClick
      end
      object lstPalavrasFrequentes: TWebListBox
        Left = 16
        Top = 195
        Width = 362
        Height = 181
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        TabOrder = 1
        OnDblClick = lstPalavrasFrequentesDblClick
      end
      object pnlPreviewBusca: TWebPanel
        Left = 16
        Top = 384
        Width = 362
        Height = 78
        Color = 16316664
        TabOrder = 2
        PanelRole = wprToolbar
        object lblPreviewBusca: TWebLabel
          Left = 10
          Top = 8
          Width = 280
          Height = 15
          Caption = 'Express'#227'o atual na barra de pesquisa:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2758415
          Font.Height = -11
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object edtPreviewBusca: TWebEdit
          Left = 10
          Top = 28
          Width = 342
          Height = 23
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 0
          OnChange = edtPreviewBuscaChange
        end
      end
    end
  end
  object pnlRodape: TWebPanel
    Left = 0
    Top = 562
    Width = 904
    Height = 49
    Align = alBottom
    Color = clWhite
    TabOrder = 2
    PanelRole = wprBottomFooter
    object btnAplicar: TWebButton
      Left = 574
      Top = 8
      Width = 200
      Height = 34
      Anchors = [akTop, akRight]
      ButtonStyle = wbsPrimary
      Caption = 'Aplicar e Pesquisar [F5]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnAplicarClick
    end
    object btnCancelar: TWebButton
      Left = 782
      Top = 8
      Width = 108
      Height = 34
      Anchors = [akTop, akRight]
      ButtonStyle = wbsSecondary
      Caption = 'Cancelar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 1
      OnClick = btnCancelarClick
    end
  end
end
