object FormExibicao: TFormExibicao
  Left = 100
  Top = 100
  AutoScroll = False
  BorderStyle = bsNone
  Caption = 'Proje'#231#227'o de Mat'#233'rias - Tel'#227'o'
  ClientHeight = 600
  ClientWidth = 800
  Color = clBlack
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWhite
  Font.Height = -12
  Font.Name = 'Inter'
  Font.Style = []
  KeyPreview = True
  WindowState = wsNormal
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnKeyDown = FormKeyDown
  OnResize = FormResize
  PixelsPerInch = 96
  TextHeight = 15
  object pnlVideo: TWebPanel
    Left = 0
    Top = 0
    Width = 800
    Height = 544
    Align = alClient
    BevelOuter = bvNone
    Color = clBlack
    TabOrder = 0
    Visible = False
    OnResize = pnlVideoResize
    PanelRole = wprPlain
  end
  object imgExibicao: TImage
    Left = 0
    Top = 0
    Width = 800
    Height = 544
    Align = alClient
    Center = True
    Proportional = True
    Stretch = True
    OnDblClick = imgExibicaoDblClick
  end
  object pnlHud: TWebPanel
    Left = 0
    Top = 544
    Width = 800
    Height = 56
    Align = alBottom
    Color = 2758415
    TabOrder = 1
    Visible = False
    PanelRole = wprHudDark
    object pbHudTimeline: TPaintBox
      Left = 16
      Top = 8
      Width = 768
      Height = 14
      Cursor = crHandPoint
      Anchors = [akLeft, akTop, akRight]
      OnMouseDown = pbHudTimelineMouseDown
      OnMouseMove = pbHudTimelineMouseMove
      OnMouseUp = pbHudTimelineMouseUp
      OnPaint = pbHudTimelinePaint
    end
    object lblHudTempo: TWebLabel
      Left = 16
      Top = 28
      Width = 120
      Height = 18
      AutoSize = False
      Caption = '00:00 / 00:00'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 16631187
      Font.Height = -13
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object btnHudPlayPause: TWebButton
      Left = 148
      Top = 25
      Width = 108
      Height = 26
      ButtonStyle = wbsPrimary
      Caption = 'Pausar'
      IconKind = wikPause
      TabOrder = 0
      OnClick = btnHudPlayPauseClick
    end
    object btnHudStop: TWebButton
      Left = 262
      Top = 25
      Width = 82
      Height = 26
      ButtonStyle = wbsDarkDanger
      Caption = 'Parar'
      IconKind = wikStopSquare
      TabOrder = 1
      OnClick = btnHudStopClick
    end
    object btnHudBack10: TWebButton
      Left = 350
      Top = 25
      Width = 72
      Height = 26
      ButtonStyle = wbsDarkSlate
      Caption = '-10s'
      IconKind = wikArrowLeft
      TabOrder = 2
      OnClick = btnHudBack10Click
    end
    object btnHudFwd10: TWebButton
      Left = 428
      Top = 25
      Width = 72
      Height = 26
      ButtonStyle = wbsDarkSlate
      Caption = '+10s'
      IconKind = wikArrowRight
      TabOrder = 3
      OnClick = btnHudFwd10Click
    end
    object btnHudFechar: TWebButton
      Left = 664
      Top = 25
      Width = 120
      Height = 26
      Anchors = [akTop, akRight]
      ButtonStyle = wbsDarkDanger
      Caption = 'Sair Tel'#227'o [Esc]'
      IconKind = wikCloseTab
      TabOrder = 4
      OnClick = btnHudFecharClick
    end
  end
end
