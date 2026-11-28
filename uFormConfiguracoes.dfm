object FormConfiguracoes: TFormConfiguracoes
  Left = 300
  Top = 150
  BorderStyle = bsDialog
  Caption = 'Configura'#231#245'es do Sistema - Operadores e Pastas'
  ClientHeight = 625
  ClientWidth = 1222
  Color = 16579320
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Inter'
  Font.Style = []
  OldCreateOrder = True
  Position = poScreenCenter
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlHeader: TWebPanel
    Left = 0
    Top = 0
    Width = 1222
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
    object lblTitulo: TWebLabel
      Left = 16
      Top = 12
      Width = 191
      Height = 21
      Caption = 'CONFIGURA'#199#213'ES GERAIS'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
    end
    object lblSub: TWebLabel
      Left = 16
      Top = 36
      Width = 477
      Height = 15
      Caption = 
        'Gerencie o cadastro de operadores de letras e configure os camin' +
        'hos de pastas do sistema.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ShowAccelChar = False
    end
  end
  object tabBarConfig: TWebTabBar
    Left = 0
    Top = 65
    Width = 1222
    Height = 42
    Cursor = crHandPoint
    AllowCloseTabs = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    PageControl = pgcConfig
  end
  object pgcConfig: TPageControl
    Left = 0
    Top = 107
    Width = 1222
    Height = 518
    ActivePage = tsOperadores
    Align = alClient
    TabOrder = 1
    object tsOperadores: TTabSheet
      Caption = '  Cadastro de Operadores  '
      object splOperadores: TSplitter
        Left = 0
        Top = 253
        Width = 1214
        Height = 4
        Cursor = crVSplit
        Align = alBottom
      end
      object grdOperadores: TWebGrid
        Left = 0
        Top = 0
        Width = 1214
        Height = 253
        CustomGlyphsSupplied = []
        Align = alClient
        Color = clWhite
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 5587251
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        OnDblClick = grdOperadoresDblClick
        ParentBackground = False
        TabOrder = 0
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
      object pnlEditOperador: TWebPanel
        Left = 0
        Top = 257
        Width = 1214
        Height = 231
        Align = alBottom
        Color = clWhite
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 1
        PanelRole = wprSurface
        object lblNomeOp: TWebLabel
          Left = 24
          Top = 15
          Width = 110
          Height = 15
          Caption = 'Nome do Operador:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object lblUsuarioOp: TWebLabel
          Left = 24
          Top = 68
          Width = 45
          Height = 15
          Caption = 'Usu'#225'rio:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object lblSenhaOp: TWebLabel
          Left = 270
          Top = 68
          Width = 37
          Height = 15
          Caption = 'Senha:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object lblPermissaoOp: TWebLabel
          Left = 515
          Top = 68
          Width = 59
          Height = 15
          Caption = 'Permiss'#227'o:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object IB_EditNome: TWebIBEdit
          Left = 24
          Top = 33
          Width = 465
          Height = 23
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ParentBackground = False
          TabOrder = 0
        end
        object IB_EditUsuario: TWebIBEdit
          Left = 24
          Top = 86
          Width = 220
          Height = 23
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ParentBackground = False
          TabOrder = 1
        end
        object IB_EditSenha: TWebIBEdit
          Left = 270
          Top = 86
          Width = 220
          Height = 23
          Color = clWhite
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ParentBackground = False
          TabOrder = 2
          PasswordChar = '#'
        end
        object cboPermissao: TWebComboBox
          Left = 515
          Top = 86
          Width = 140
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
          ItemIndex = 0
          ParentCtl3D = False
          ParentFont = False
          TabOrder = 3
          Text = 'ADMIN'
          Items.Strings = (
            'ADMIN'
            'OPERADOR')
        end
        object chkAtivo: TWebToggle
          Left = 515
          Top = 35
          Width = 140
          Height = 20
          Caption = 'Operador Ativo'
          Checked = True
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          State = cbChecked
          TabOrder = 4
        end
        object btnNovoOp: TWebButton
          Left = 24
          Top = 140
          Width = 120
          Height = 36
          ButtonStyle = wbsPrimary
          Caption = '+ Novo Operador'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 5
          OnClick = btnNovoOpClick
        end
        object btnSalvarOp: TWebButton
          Left = 154
          Top = 140
          Width = 130
          Height = 36
          ButtonStyle = wbsSuccess
          Caption = 'Gravar Operador'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clGreen
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 6
          OnClick = btnSalvarOpClick
        end
        object btnCancelarOp: TWebButton
          Left = 294
          Top = 140
          Width = 100
          Height = 36
          ButtonStyle = wbsSecondary
          Caption = 'Cancelar'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 7
          OnClick = btnCancelarOpClick
        end
        object btnExcluirOp: TWebButton
          Left = 404
          Top = 140
          Width = 120
          Height = 36
          ButtonStyle = wbsDanger
          Caption = 'Excluir Operador'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 8
          OnClick = btnExcluirOpClick
        end
      end
    end
    object tsCaminhos: TTabSheet
      Caption = '  Caminhos de Pastas e Telas  '
      ImageIndex = 1
      object pnlCaminhos: TWebPanel
        Left = 0
        Top = 0
        Width = 1214
        Height = 488
        Align = alClient
        Color = clWhite
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentBackground = False
        ParentFont = False
        TabOrder = 0
        PanelRole = wprSurface
        object lblCaminhoHinos: TWebLabel
          Left = 32
          Top = 25
          Width = 230
          Height = 15
          Caption = 'Pasta dos Arquivos PowerPoint dos Hinos:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object lblCaminhoTxt: TWebLabel
          Left = 32
          Top = 95
          Width = 209
          Height = 15
          Caption = 'Pasta dos Arquivos TXT de Destaques:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object lblMonitorPref: TWebLabel
          Left = 32
          Top = 165
          Width = 207
          Height = 15
          Caption = 'Monitor Padr'#227'o para Proje'#231#227'o / Tel'#227'o:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object lblBancoFB: TWebLabel
          Left = 32
          Top = 235
          Width = 205
          Height = 15
          Caption = 'Caminho do Banco de Dados Firebird:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object WebLabel1: TWebLabel
          Left = 824
          Top = 25
          Width = 190
          Height = 15
          Caption = 'Tamanho Fonte Padr'#227'o Destaques:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          ShowAccelChar = False
        end
        object edtCaminhoHinos: TWebEdit
          Left = 32
          Top = 45
          Width = 570
          Height = 21
          Color = clWhite
          Ctl3D = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentCtl3D = False
          ParentFont = False
          TabOrder = 0
        end
        object btnBrowseHinos: TWebButton
          Left = 612
          Top = 44
          Width = 110
          Height = 27
          ButtonStyle = wbsSecondary
          Caption = 'Selecionar...'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 1
          OnClick = btnBrowseHinosClick
        end
        object edtCaminhoDestaques: TWebEdit
          Left = 32
          Top = 115
          Width = 570
          Height = 21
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
        object btnBrowseDestaques: TWebButton
          Left = 612
          Top = 114
          Width = 110
          Height = 27
          ButtonStyle = wbsSecondary
          Caption = 'Selecionar...'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 3
          OnClick = btnBrowseDestaquesClick
        end
        object cboMonitorPadrao: TWebComboBox
          Left = 32
          Top = 185
          Width = 400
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
          TabOrder = 4
        end
        object edtBancoDados: TWebEdit
          Left = 32
          Top = 255
          Width = 570
          Height = 21
          Color = clWhite
          Ctl3D = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentCtl3D = False
          ParentFont = False
          TabOrder = 5
        end
        object btnSalvarConfig: TWebButton
          Left = 32
          Top = 320
          Width = 190
          Height = 42
          ButtonStyle = wbsSuccess
          Caption = 'Salvar Configura'#231#245'es'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clGreen
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 6
          OnClick = btnSalvarConfigClick
        end
        object btnSincronizarHinos: TWebButton
          Left = 240
          Top = 320
          Width = 230
          Height = 42
          ButtonStyle = wbsPrimary
          Caption = 'Sincronizar Hinos da Pasta'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 7
          OnClick = btnSincronizarHinosClick
        end
        object btnAtualizarMensagens: TWebButton
          Left = 485
          Top = 320
          Width = 240
          Height = 42
          ButtonStyle = wbsWarning
          Caption = 'Atualizar Mensagens (Tabern'#225'culo da F'#233')'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 8
          OnClick = btnAtualizarMensagensClick
        end
        object edtTamFontePadrao: TWebEdit
          Left = 824
          Top = 45
          Width = 121
          Height = 21
          Color = clWhite
          Ctl3D = False
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentCtl3D = False
          ParentFont = False
          TabOrder = 9
        end
      end
    end
  end
end
