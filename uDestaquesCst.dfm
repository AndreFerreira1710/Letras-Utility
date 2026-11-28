object FDestaquesCst: TFDestaquesCst
  Left = 669
  Top = 226
  Width = 680
  Height = 668
  Caption = 'Filtro Avan'#231'ando - Destaques'
  Color = 16579320
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Segoe UI'
  Font.Style = []
  OldCreateOrder = False
  Position = poMainFormCenter
  PixelsPerInch = 96
  TextHeight = 13
  object WebPanel1: TWebPanel
    Left = 0
    Top = 0
    Width = 664
    Height = 629
    Align = alClient
    Caption = 'WebPanel1'
    Color = clWhite
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 0
    object WebLabel1: TWebLabel
      Left = 24
      Top = 132
      Width = 49
      Height = 21
      Caption = 'T'#237'tulo:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object WebLabel2: TWebLabel
      Left = 8
      Top = 232
      Width = 83
      Height = 21
      Caption = 'Destaques:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object WebLabel3: TWebLabel
      Left = 16
      Top = 485
      Width = 107
      Height = 21
      Caption = 'Data do culto:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object WebLabel4: TWebLabel
      Left = 301
      Top = 485
      Width = 11
      Height = 21
      Caption = #192
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object WebLabel5: TWebLabel
      Left = 16
      Top = 520
      Width = 132
      Height = 21
      Caption = 'Data de cadastro:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object WebLabel6: TWebLabel
      Left = 302
      Top = 520
      Width = 12
      Height = 21
      Caption = #192
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object WebLabel7: TWebLabel
      Left = 24
      Top = 172
      Width = 75
      Height = 21
      Caption = 'Pregador:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object btnConfirma: TWebButton
      Left = 407
      Top = 586
      Width = 120
      Height = 36
      ButtonStyle = wbsSuccess
      Caption = 'Confirmar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnConfirmaClick
    end
    object btnCancela: TWebButton
      Left = 535
      Top = 586
      Width = 120
      Height = 36
      ButtonStyle = wbsDanger
      Caption = 'Cancelar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnCancelaClick
    end
    object WebPanel2: TWebPanel
      Left = 0
      Top = 0
      Width = 664
      Height = 65
      Align = alTop
      Caption = 'dfdf'
      Color = 16316664
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentBackground = False
      ParentFont = False
      TabOrder = 2
      object lblTitulo: TWebLabel
        Left = 16
        Top = 12
        Width = 146
        Height = 21
        Caption = 'FILTRO DESTAQUES'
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
        Width = 319
        Height = 15
        Caption = 'Pesquise de diversas formas para filtrar os destaques no grid.'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 9139300
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
    end
    object edtTitulo: TWebEdit
      Left = 112
      Top = 132
      Width = 529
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
      TabOrder = 3
    end
    object mmDestaques: TWebIBMemo
      Left = 109
      Top = 236
      Width = 529
      Height = 177
      Color = clWhite
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ParentBackground = False
      TabOrder = 4
      AutoSize = False
    end
    object dtIniCulto: TWebIBDate
      Left = 157
      Top = 484
      Width = 132
      Height = 23
      ParentBackground = False
      TabOrder = 5
      IncCellHeight = 1
      IncCellWidth = 2
      DrawYearArrow = False
    end
    object dtFimCulto: TWebIBDate
      Left = 326
      Top = 484
      Width = 132
      Height = 23
      ParentBackground = False
      TabOrder = 6
      IncCellHeight = 1
      IncCellWidth = 2
      DrawYearArrow = False
    end
    object dtIniCad: TWebIBDate
      Left = 158
      Top = 519
      Width = 132
      Height = 23
      ParentBackground = False
      TabOrder = 7
      IncCellHeight = 1
      IncCellWidth = 2
      DrawYearArrow = False
    end
    object dtFimCad: TWebIBDate
      Left = 327
      Top = 519
      Width = 132
      Height = 23
      ParentBackground = False
      TabOrder = 8
      IncCellHeight = 1
      IncCellWidth = 2
      DrawYearArrow = False
    end
    object edtPregador: TWebEdit
      Left = 112
      Top = 172
      Width = 529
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
