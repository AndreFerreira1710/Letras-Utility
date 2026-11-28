object FormAgendaCulto: TFormAgendaCulto
  Left = 240
  Top = 140
  AutoScroll = False
  Caption = 'Agenda / Fila Unificada do Culto'
  ClientHeight = 620
  ClientWidth = 1120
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
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlTop: TWebPanel
    Left = 0
    Top = 0
    Width = 1120
    Height = 76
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
      Left = 18
      Top = 10
      Width = 288
      Height = 21
      Caption = 'AGENDA E FILA UNIFICADA DO CULTO'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
    end
    object lblSub: TWebLabel
      Left = 18
      Top = 36
      Width = 464
      Height = 15
      Caption = 
        'Organize Hinos, Vers'#237'culos, Mensagens WMB, Destaques e M'#237'dias em' +
        ' ordem sequencial.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 9139300
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ShowAccelChar = False
    end
  end
  object pnlAddBar: TWebPanel
    Left = 0
    Top = 76
    Width = 1120
    Height = 48
    Align = alTop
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
    object lblResumoFila: TWebLabel
      Left = 1027
      Top = 16
      Width = 73
      Height = 15
      Alignment = taRightJustify
      Caption = '0 itens na fila'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 6974058
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ShowAccelChar = False
    end
    object btnAddHino: TWebButton
      Left = 18
      Top = 9
      Width = 120
      Height = 30
      Caption = '+ Hino'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnAddHinoClick
    end
    object btnAddBiblia: TWebButton
      Left = 146
      Top = 9
      Width = 132
      Height = 30
      Caption = '+ Vers'#237'culo'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnAddBibliaClick
    end
    object btnAddMensagem: TWebButton
      Left = 286
      Top = 9
      Width = 148
      Height = 30
      Caption = '+ Mensagem WMB'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = btnAddMensagemClick
    end
    object btnAddDestaque: TWebButton
      Left = 442
      Top = 9
      Width = 128
      Height = 30
      Caption = '+ Destaque'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = btnAddDestaqueClick
    end
    object btnAddMateria: TWebButton
      Left = 578
      Top = 9
      Width = 134
      Height = 30
      Caption = '+ M'#237'dia / V'#237'deo'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 4
      OnClick = btnAddMateriaClick
    end
  end
  object pnlCorpo: TWebPanel
    Left = 0
    Top = 124
    Width = 1120
    Height = 496
    Align = alClient
    Color = 16579320
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentBackground = False
    ParentFont = False
    TabOrder = 2
    PanelRole = wprPlain
    object lbAgenda: TListBox
      Left = 18
      Top = 14
      Width = 820
      Height = 468
      Style = lbOwnerDrawFixed
      BorderStyle = bsNone
      Color = clWhite
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2758415
      Font.Height = -13
      Font.Name = 'Inter'
      Font.Style = []
      ItemHeight = 52
      ParentFont = False
      TabOrder = 0
      OnClick = lbAgendaClick
      OnDblClick = lbAgendaDblClick
      OnDrawItem = lbAgendaDrawItem
    end
    object pnlAcoes: TWebPanel
      Left = 854
      Top = 14
      Width = 248
      Height = 468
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
      object lblAcoesTit: TWebLabel
        Left = 16
        Top = 14
        Width = 104
        Height = 13
        Caption = 'EXECU'#199#195'O AO VIVO'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 6974058
        Font.Height = -11
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        ShowAccelChar = False
      end
      object btnAbrirItem: TWebButton
        Left = 16
        Top = 38
        Width = 216
        Height = 36
        Caption = 'Abrir no M'#243'dulo [Enter]'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 0
        OnClick = btnAbrirItemClick
      end
      object btnProjetarItem: TWebButton
        Left = 16
        Top = 82
        Width = 216
        Height = 36
        Caption = 'Projetar Agora [F5]'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 1
        OnClick = btnProjetarItemClick
      end
      object btnProximoItem: TWebButton
        Left = 16
        Top = 126
        Width = 216
        Height = 36
        Caption = 'Feito e Pr'#243'ximo [F9]'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 2
        OnClick = btnProximoItemClick
      end
      object btnSubir: TWebButton
        Left = 16
        Top = 180
        Width = 104
        Height = 32
        Caption = 'Subir'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 3
        OnClick = btnSubirClick
      end
      object btnDescer: TWebButton
        Left = 128
        Top = 180
        Width = 104
        Height = 32
        Caption = 'Descer'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 4
        OnClick = btnDescerClick
      end
      object btnAlternarConcluido: TWebButton
        Left = 16
        Top = 220
        Width = 216
        Height = 32
        Caption = 'Marcar / Desmarcar Feito'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 5
        OnClick = btnAlternarConcluidoClick
      end
      object btnEditarObs: TWebButton
        Left = 16
        Top = 260
        Width = 216
        Height = 32
        Caption = 'Editar Nota / Observa'#231#227'o'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 6
        OnClick = btnEditarObsClick
      end
      object btnRemoverItem: TWebButton
        Left = 16
        Top = 310
        Width = 216
        Height = 32
        Caption = 'Remover da Agenda'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 7
        OnClick = btnRemoverItemClick
      end
      object btnLimparConcluidos: TWebButton
        Left = 16
        Top = 350
        Width = 216
        Height = 32
        Caption = 'Limpar Conclu'#237'dos'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 8
        OnClick = btnLimparConcluidosClick
      end
    end
  end
end
