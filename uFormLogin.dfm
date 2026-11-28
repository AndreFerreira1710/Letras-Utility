object FormLogin: TFormLogin
  Left = 360
  Top = 200
  BorderStyle = bsDialog
  Caption = 'Letras Utility - Identifica'#231#227'o do Operador'
  ClientHeight = 390
  ClientWidth = 680
  Color = clWhite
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
  object pnlTop: TWebPanel
    Left = 0
    Top = 0
    Width = 256
    Height = 390
    Align = alLeft
    Color = 1973790
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWhite
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 0
    PanelRole = wprHeroDark
    object imgLogo: TImage
      Left = 83
      Top = 54
      Width = 90
      Height = 90
      Center = True
      Proportional = True
      Stretch = True
    end
    object lblTitulo: TWebLabel
      Left = 16
      Top = 174
      Width = 224
      Height = 26
      Alignment = taCenter
      AutoSize = False
      Caption = 'LETRAS UTILITY'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -19
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object lblSubtitulo: TWebLabel
      Left = 16
      Top = 204
      Width = 224
      Height = 18
      Alignment = taCenter
      AutoSize = False
      Caption = 'Sistema de Apoio para Cultos'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 16702399
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object lblIgreja: TWebLabel
      Left = 20
      Top = 318
      Width = 216
      Height = 36
      Alignment = taCenter
      AutoSize = False
      Caption = 'Igreja Evang'#233'lica Tabern'#225'culo Crist'#227'o - Somente Crer'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 14800331
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      WordWrap = True
      LabelStyle = wlsCustom
    end
  end
  object pnlCorpo: TWebPanel
    Left = 256
    Top = 0
    Width = 424
    Height = 390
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
    PanelRole = wprSurface
    object lblBoasVindas: TWebLabel
      Left = 44
      Top = 36
      Width = 196
      Height = 28
      Caption = 'Bem-vindo de volta'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -20
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblDescLogin: TWebLabel
      Left = 44
      Top = 66
      Width = 318
      Height = 16
      Caption = 'Informe suas credenciais de operador para continuar.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object lblUsuario: TWebLabel
      Left = 44
      Top = 106
      Width = 46
      Height = 16
      Caption = 'Usu'#225'rio'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5587251
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblSenha: TWebLabel
      Left = 44
      Top = 176
      Width = 37
      Height = 16
      Caption = 'Senha'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5587251
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblAviso: TWebLabel
      Left = 44
      Top = 316
      Width = 336
      Height = 36
      Alignment = taCenter
      AutoSize = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2500316
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      WordWrap = True
    end
    object edtUsuario: TWebEdit
      Left = 49
      Top = 131
      Width = 326
      Height = 21
      BorderStyle = bsNone
      Color = clWhite
      Ctl3D = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentCtl3D = False
      ParentFont = False
      TabOrder = 0
    end
    object edtSenha: TWebEdit
      Left = 49
      Top = 201
      Width = 326
      Height = 21
      BorderStyle = bsNone
      Color = clWhite
      Ctl3D = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentCtl3D = False
      ParentFont = False
      PasswordChar = '*'
      TabOrder = 1
    end
    object btnEntrar: TWebButton
      Left = 44
      Top = 258
      Width = 226
      Height = 40
      ButtonStyle = wbsPrimary
      Caption = 'Entrar'
      Default = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = btnEntrarClick
    end
    object btnSair: TWebButton
      Left = 280
      Top = 258
      Width = 100
      Height = 40
      ButtonStyle = wbsSecondary
      Cancel = True
      Caption = 'Sair'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = btnSairClick
    end
  end
end
