object FormMaterias: TFormMaterias
  Left = 250
  Top = 110
  Width = 1040
  Height = 750
  Caption = 'vMix STUDIO '#8226' MAT'#201'RIAS SEPARADAS'
  Color = 1642251
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWhite
  Font.Height = -12
  Font.Name = 'Inter'
  Font.Style = []
  AutoScroll = False
  OldCreateOrder = True
  Position = poScreenCenter
  OnCreate = FormCreate
  OnResize = FormResize
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlTop: TWebPanel
    Left = 0
    Top = 0
    Width = 1024
    Height = 48
    Align = alTop
    BevelOuter = bvNone
    Color = 2758415
    TabOrder = 0
    PanelRole = wprPlain
    DesignSize = (
      1024
      48)
    object lblTitulo: TWebLabel
      Left = 16
      Top = 14
      Width = 190
      Height = 18
      Caption = 'vMix STUDIO '#8226' MAT'#201'RIAS'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -15
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object lblMonitor: TWebLabel
      Left = 246
      Top = 16
      Width = 70
      Height = 15
      Caption = 'Sa'#237'da Tel'#227'o:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 14869218
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object lblPlayer: TWebLabel
      Left = 542
      Top = 16
      Width = 42
      Height = 15
      Caption = 'Engine:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 14869218
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      LabelStyle = wlsCustom
    end
    object cboMonitores: TWebComboBox
      Left = 322
      Top = 12
      Width = 210
      Height = 23
      Style = csDropDownList
      ItemHeight = 15
      TabOrder = 0
      OnChange = cboMonitoresChange
    end
    object cboPlayer: TWebComboBox
      Left = 590
      Top = 12
      Width = 165
      Height = 23
      Style = csDropDownList
      ItemHeight = 15
      TabOrder = 1
      OnChange = cboPlayerChange
    end
    object btnFullscreenTelao: TWebButton
      Left = 746
      Top = 8
      Width = 136
      Height = 32
      Anchors = [akTop, akRight]
      Caption = 'Fullscreen Tel'#227'o'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = btnFullscreenTelaoClick
      ButtonStyle = wbsSuccess
    end
    object btnFecharExibicao: TWebButton
      Left = 890
      Top = 8
      Width = 122
      Height = 32
      Anchors = [akTop, akRight]
      Caption = 'Fechar Tel'#227'o [Esc]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = btnFecharExibicaoClick
      ButtonStyle = wbsDanger
    end
  end
  object pnlStudioDeck: TWebPanel
    Left = 0
    Top = 48
    Width = 1024
    Height = 352
    Align = alTop
    BevelOuter = bvNone
    Color = 1642251
    TabOrder = 1
    PanelRole = wprPlain
    object pnlMonitorPreview: TWebPanel
      Left = 12
      Top = 6
      Width = 430
      Height = 340
      BevelOuter = bvNone
      Color = 2758415
      TabOrder = 0
      PanelRole = wprPlain
      object pnlHeaderPreview: TWebPanel
        Left = 0
        Top = 0
        Width = 430
        Height = 26
        Align = alTop
        BevelOuter = bvNone
        Color = 423897
        TabOrder = 0
        PanelRole = wprPlain
        object lblHeaderPreview: TWebLabel
          Left = 10
          Top = 5
          Width = 175
          Height = 15
          Caption = 'PREVIEW '#8226' PR'#201'-VISUALIZA'#199#195'O'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          LabelStyle = wlsCustom
        end
        object lblPreviewTag: TWebLabel
          Left = 360
          Top = 5
          Width = 60
          Height = 15
          Alignment = taRightJustify
          Caption = 'INPUT 1'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          LabelStyle = wlsCustom
        end
      end
      object pnlBoxPreview: TWebPanel
        Left = 0
        Top = 26
        Width = 430
        Height = 224
        Align = alClient
        BevelOuter = bvNone
        Color = clBlack
        TabOrder = 1
        PanelRole = wprDarkPreview
        object imgPreview: TImage
          Left = 0
          Top = 0
          Width = 430
          Height = 224
          Align = alClient
          Center = True
          Proportional = True
          Stretch = True
          OnDblClick = btnExibirClick
        end
      end
      object pnlFooterPreview: TWebPanel
        Left = 0
        Top = 250
        Width = 430
        Height = 90
        Align = alBottom
        BevelOuter = bvNone
        Color = 1971727
        TabOrder = 2
        PanelRole = wprPlain
        object lblPreview: TWebLabel
          Left = 8
          Top = 6
          Width = 36
          Height = 14
          Caption = 'INPUT:'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 423897
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          LabelStyle = wlsCustom
        end
        object lblInfoItem: TWebLabel
          Left = 50
          Top = 6
          Width = 150
          Height = 14
          AutoSize = False
          Caption = '(Selecione um item na lista de entradas)'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 14869218
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
          LabelStyle = wlsCustom
        end
        object btnMarkInPrev: TWebButton
          Left = 204
          Top = 3
          Width = 40
          Height = 20
          Hint = 'Marcar Ponto de Entrada (Mark In)'
          Caption = '[ In'
          CornerRadius = 5
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          IconStyle = wisNone
          ParentFont = False
          ParentShowHint = False
          ShowHint = True
          TabOrder = 6
          OnClick = btnMarkInPrevClick
          ButtonStyle = wbsDarkSlate
        end
        object btnMarkOutPrev: TWebButton
          Left = 246
          Top = 3
          Width = 42
          Height = 20
          Hint = 'Marcar Ponto de Sa'#237'da (Mark Out)'
          Caption = 'Out ]'
          CornerRadius = 5
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          IconStyle = wisNone
          ParentFont = False
          ParentShowHint = False
          ShowHint = True
          TabOrder = 7
          OnClick = btnMarkOutPrevClick
          ButtonStyle = wbsDarkSlate
        end
        object btnClearInOutPrev: TWebButton
          Left = 290
          Top = 3
          Width = 42
          Height = 20
          Hint = 'Limpar Corte Mark In / Mark Out'
          Caption = 'Limpar'
          CornerRadius = 5
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          IconStyle = wisNone
          ParentFont = False
          ParentShowHint = False
          ShowHint = True
          TabOrder = 8
          OnClick = btnClearInOutPrevClick
          ButtonStyle = wbsDarkSlate
        end
        object btnStepPrev: TWebButton
          Left = 334
          Top = 3
          Width = 36
          Height = 20
          Hint = 'Avan'#231'ar 1 Quadro Exato (Frame Step)'
          Caption = '+1f'
          CornerRadius = 5
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          IconStyle = wisNone
          ParentFont = False
          ParentShowHint = False
          ShowHint = True
          TabOrder = 9
          OnClick = btnStepPrevClick
          ButtonStyle = wbsDarkSlate
        end
        object btnRatePrev: TWebButton
          Left = 372
          Top = 3
          Width = 50
          Height = 20
          Hint = 'Velocidade / Slow-Motion (0.25x a 2.0x)'
          Caption = '1.00x'
          CornerRadius = 5
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          IconStyle = wisNone
          ParentFont = False
          ParentShowHint = False
          ShowHint = True
          TabOrder = 10
          OnClick = btnRatePrevClick
          ButtonStyle = wbsAmber
        end
        object lblTimePreview: TWebLabel
          Left = 8
          Top = 25
          Width = 412
          Height = 16
          Alignment = taCenter
          AutoSize = False
          Caption = '00:00:00 / 00:00:00 / 00:00:00'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 423897
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          LabelStyle = wlsCustom
        end
        object pbScrubPreview: TPaintBox
          Left = 8
          Top = 44
          Width = 414
          Height = 14
          Cursor = crHandPoint
          OnMouseDown = pbScrubPreviewMouseDown
          OnMouseMove = pbScrubPreviewMouseMove
          OnMouseUp = pbScrubPreviewMouseUp
          OnPaint = pbScrubPreviewPaint
        end
        object btnPlayPrev: TWebButton
          Left = 8
          Top = 62
          Width = 64
          Height = 24
          Caption = '> Play'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 0
          OnClick = btnPlayPrevClick
          ButtonStyle = wbsSecondary
        end
        object btnStopPrev: TWebButton
          Left = 76
          Top = 62
          Width = 56
          Height = 24
          Caption = 'Parar'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
          TabOrder = 1
          OnClick = btnStopPrevClick
          ButtonStyle = wbsSecondary
        end
        object btnReinicPrev: TWebButton
          Left = 136
          Top = 62
          Width = 60
          Height = 24
          Caption = 'Reinic'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
          TabOrder = 2
          OnClick = btnReinicPrevClick
          ButtonStyle = wbsSecondary
        end
        object btnPrevRew5: TWebButton
          Left = 200
          Top = 62
          Width = 50
          Height = 24
          Caption = '<< -5s'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
          TabOrder = 3
          OnClick = btnPrevRew5Click
          ButtonStyle = wbsSecondary
        end
        object btnPrevFwd5: TWebButton
          Left = 254
          Top = 62
          Width = 50
          Height = 24
          Caption = '+5s >>'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
          TabOrder = 4
          OnClick = btnPrevFwd5Click
          ButtonStyle = wbsSecondary
        end
        object tbVolPreview: TWebTrackBar
          Left = 312
          Top = 64
          Width = 110
          Height = 20
          Max = 100
          Position = 80
          TabOrder = 5
          TickStyle = tsNone
          OnChange = tbVolPreviewChange
        end
      end
    end
    object pnlCenterSwitcher: TWebPanel
      Left = 450
      Top = 6
      Width = 124
      Height = 340
      BevelOuter = bvNone
      Color = 2758415
      TabOrder = 1
      PanelRole = wprPlain
      object btnExibir: TWebButton
        Left = 6
        Top = 4
        Width = 112
        Height = 28
        Caption = 'Quick Play'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 0
        OnClick = btnExibirClick
        ButtonStyle = wbsSuccess
      end
      object btnCut: TWebButton
        Left = 6
        Top = 34
        Width = 112
        Height = 24
        Caption = 'Cut [Corte]'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 1
        OnClick = btnCutClick
        ButtonStyle = wbsSecondary
      end
      object btnFade: TWebButton
        Left = 6
        Top = 60
        Width = 112
        Height = 24
        Caption = 'Fade [Suave]'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 2
        OnClick = btnFadeClick
        ButtonStyle = wbsPrimary
      end
      object btnTransStyle: TWebButton
        Left = 6
        Top = 86
        Width = 112
        Height = 20
        Hint = 'Alternar Efeito de Transi'#231#227'o GPU (Dissolve / Wipe H / Wipe V)'
        Caption = 'Efeito: Dissolve'
        CornerRadius = 5
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -11
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        IconStyle = wisNone
        ParentFont = False
        ParentShowHint = False
        ShowHint = True
        TabOrder = 3
        OnClick = btnTransStyleClick
        ButtonStyle = wbsAmber
      end
      object btnPararLateral: TWebButton
        Left = 6
        Top = 108
        Width = 112
        Height = 24
        Caption = 'FTB [Blackout]'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 4
        OnClick = btnFTBClick
        ButtonStyle = wbsDanger
      end
      object pnlTBarBox: TWebPanel
        Left = 6
        Top = 134
        Width = 112
        Height = 52
        BevelOuter = bvNone
        Color = 1971727
        TabOrder = 5
        PanelRole = wprPlain
        object lblTBarTitulo: TWebLabel
          Left = 4
          Top = 2
          Width = 104
          Height = 12
          Alignment = taCenter
          AutoSize = False
          Caption = 'T-BAR FADER'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 14869218
          Font.Height = -10
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          LabelStyle = wlsCustom
        end
        object tbTBar: TWebTrackBar
          Left = 6
          Top = 16
          Width = 100
          Height = 32
          Max = 100
          TabOrder = 0
          TickStyle = tsNone
          OnChange = tbTBarChange
        end
      end
      object lblFadeMs: TWebLabel
        Left = 8
        Top = 190
        Width = 46
        Height = 14
        Caption = 'Fade ms'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 14869218
        Font.Height = -11
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        LabelStyle = wlsCustom
      end
      object edtFadeMs: TWebEdit
        Left = 60
        Top = 187
        Width = 58
        Height = 20
        TabOrder = 6
        Text = '500'
        OnExit = edtTransicaoExit
        OnKeyPress = edtTransicaoKeyPress
      end
      object lblFtbMs: TWebLabel
        Left = 8
        Top = 213
        Width = 46
        Height = 14
        Caption = 'FTB ms'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 14869218
        Font.Height = -11
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        LabelStyle = wlsCustom
      end
      object edtFtbMs: TWebEdit
        Left = 60
        Top = 210
        Width = 58
        Height = 20
        TabOrder = 7
        Text = '1000'
        OnExit = edtTransicaoExit
        OnKeyPress = edtTransicaoKeyPress
      end
      object chkFadeAudio: TWebToggle
        Left = 8
        Top = 234
        Width = 112
        Height = 16
        Caption = 'Fade de '#225'udio'
        Checked = True
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -11
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        State = cbChecked
        TabOrder = 8
        OnClick = edtTransicaoExit
      end
      object chkLoopVideo: TWebToggle
        Left = 8
        Top = 252
        Width = 112
        Height = 16
        Caption = 'Repetir (Loop)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -11
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 9
        OnClick = chkLoopVideoClick
      end
      object chkAutoNext: TWebToggle
        Left = 8
        Top = 270
        Width = 112
        Height = 16
        Caption = 'Auto-Play Lista'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -11
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 10
        OnClick = chkAutoNextClick
      end
      object pnlTimecodeBox: TWebPanel
        Left = 6
        Top = 290
        Width = 112
        Height = 44
        BevelOuter = bvNone
        Color = 1511183
        TabOrder = 11
        PanelRole = wprPlain
        object lblClockStudio: TWebLabel
          Left = 4
          Top = 4
          Width = 104
          Height = 18
          Alignment = taCenter
          AutoSize = False
          Caption = '00:00:00'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -13
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          LabelStyle = wlsCustom
        end
        object lblTempoVideo: TWebLabel
          Left = 4
          Top = 24
          Width = 104
          Height = 16
          Alignment = taCenter
          AutoSize = False
          Caption = 'vMix GPU LIVE'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 6919685
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          LabelStyle = wlsCustom
        end
      end
    end
    object pnlMonitorProgram: TWebPanel
      Left = 582
      Top = 6
      Width = 430
      Height = 340
      BevelOuter = bvNone
      Color = 2758415
      TabOrder = 2
      PanelRole = wprPlain
      object pnlHeaderProgram: TWebPanel
        Left = 0
        Top = 0
        Width = 430
        Height = 26
        Align = alTop
        BevelOuter = bvNone
        Color = 6919685
        TabOrder = 0
        PanelRole = wprPlain
        object lblHeaderProgram: TWebLabel
          Left = 10
          Top = 5
          Width = 200
          Height = 15
          Caption = 'PROGRAM (AO VIVO) '#8226' TEL'#195'O'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          LabelStyle = wlsCustom
        end
        object lblLiveBadge: TWebLabel
          Left = 330
          Top = 5
          Width = 90
          Height = 15
          Alignment = taRightJustify
          Caption = #9679' NO TEL'#195'O'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          LabelStyle = wlsCustom
        end
      end
      object pnlBoxProgram: TWebPanel
        Left = 0
        Top = 26
        Width = 430
        Height = 224
        Align = alClient
        BevelOuter = bvNone
        Color = clBlack
        TabOrder = 1
        PanelRole = wprDarkPreview
        object imgProgram: TImage
          Left = 0
          Top = 0
          Width = 430
          Height = 224
          Align = alClient
          Center = True
          Proportional = True
          Stretch = True
        end
        object pnlProgramVideo: TWebPanel
          Left = 0
          Top = 0
          Width = 430
          Height = 224
          Align = alClient
          BevelOuter = bvNone
          Color = clBlack
          TabOrder = 0
          Visible = False
          PanelRole = wprDarkPreview
        end
      end
      object pnlFooterProgram: TWebPanel
        Left = 0
        Top = 250
        Width = 430
        Height = 90
        Align = alBottom
        BevelOuter = bvNone
        Color = 1971727
        TabOrder = 2
        PanelRole = wprPlain
        object lblInfoProgram: TWebLabel
          Left = 8
          Top = 6
          Width = 310
          Height = 14
          AutoSize = False
          Caption = 'Nenhum sinal ativo no Program / Tel'#227'o'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 8501520
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          LabelStyle = wlsCustom
        end
        object btnStepProg: TWebButton
          Left = 326
          Top = 3
          Width = 40
          Height = 20
          Hint = 'Avan'#231'ar 1 Quadro no Program (Frame Step)'
          Caption = '+1f'
          CornerRadius = 5
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          IconStyle = wisNone
          ParentFont = False
          ParentShowHint = False
          ShowHint = True
          TabOrder = 7
          OnClick = btnStepProgClick
          ButtonStyle = wbsDarkSlate
        end
        object btnRateProg: TWebButton
          Left = 368
          Top = 3
          Width = 54
          Height = 20
          Hint = 'Velocidade / Slow-Motion Ao Vivo (0.25x a 2.0x)'
          Caption = '1.00x'
          CornerRadius = 5
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          IconStyle = wisNone
          ParentFont = False
          ParentShowHint = False
          ShowHint = True
          TabOrder = 8
          OnClick = btnRateProgClick
          ButtonStyle = wbsAmber
        end
        object lblTimeProgram: TWebLabel
          Left = 8
          Top = 25
          Width = 414
          Height = 16
          Alignment = taCenter
          AutoSize = False
          Caption = '00:00:00 / 00:00:00 / 00:00:00'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 6919685
          Font.Height = -12
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          LabelStyle = wlsCustom
        end
        object pbScrubProgram: TPaintBox
          Left = 8
          Top = 44
          Width = 414
          Height = 14
          Cursor = crHandPoint
          OnMouseDown = pbScrubProgramMouseDown
          OnMouseMove = pbScrubProgramMouseMove
          OnMouseUp = pbScrubProgramMouseUp
          OnPaint = pbScrubProgramPaint
        end
        object btnPlayPauseVideo: TWebButton
          Left = 8
          Top = 62
          Width = 75
          Height = 24
          Caption = '> Reproduzir'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = [fsBold]
          ParentFont = False
          TabOrder = 0
          OnClick = btnPlayPauseVideoClick
          ButtonStyle = wbsSuccess
        end
        object btnStopVideo: TWebButton
          Left = 88
          Top = 62
          Width = 56
          Height = 24
          Caption = 'Parar'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
          TabOrder = 1
          OnClick = btnStopVideoClick
          ButtonStyle = wbsDanger
        end
        object btnReinicProg: TWebButton
          Left = 148
          Top = 62
          Width = 56
          Height = 24
          Caption = 'Reinic'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
          TabOrder = 2
          OnClick = btnReinicProgClick
          ButtonStyle = wbsSecondary
        end
        object btnRetroceder10: TWebButton
          Left = 208
          Top = 62
          Width = 50
          Height = 24
          Caption = '<< -10s'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
          TabOrder = 3
          OnClick = btnRetroceder10Click
          ButtonStyle = wbsSecondary
        end
        object btnAvancar10: TWebButton
          Left = 262
          Top = 62
          Width = 50
          Height = 24
          Caption = '+10s >>'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
          TabOrder = 4
          OnClick = btnAvancar10Click
          ButtonStyle = wbsSecondary
        end
        object btnMudoVideo: TWebButton
          Left = 316
          Top = 62
          Width = 46
          Height = 24
          Caption = 'Som'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -11
          Font.Name = 'Inter'
          Font.Style = []
          ParentFont = False
          TabOrder = 5
          OnClick = btnMudoVideoClick
          ButtonStyle = wbsSecondary
        end
        object tbVolumeVideo: TWebTrackBar
          Left = 364
          Top = 64
          Width = 60
          Height = 20
          Max = 100
          Position = 100
          TabOrder = 6
          TickStyle = tsNone
          OnChange = tbVolumeVideoChange
        end
      end
    end
  end
  object pnlBotoes: TWebPanel
    Left = 0
    Top = 400
    Width = 1024
    Height = 44
    Align = alTop
    BevelOuter = bvNone
    Color = 2758415
    TabOrder = 2
    PanelRole = wprPlain
    DesignSize = (
      1024
      44)
    object btnAbaInputs: TWebButton
      Left = 10
      Top = 7
      Width = 132
      Height = 30
      Caption = 'Entradas (Inputs)'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnAbaInputsClick
      ButtonStyle = wbsPrimary
    end
    object btnAbaPlaylist: TWebButton
      Left = 146
      Top = 7
      Width = 126
      Height = 30
      Caption = 'PlayList vMix'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnAbaPlaylistClick
      ButtonStyle = wbsAmber
    end
    object btnAbaMixer: TWebButton
      Left = 276
      Top = 7
      Width = 124
      Height = 30
      Caption = 'Mixer de '#193'udio'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = btnAbaMixerClick
      ButtonStyle = wbsSecondary
    end
    object btnAbaGrade: TWebButton
      Left = 404
      Top = 7
      Width = 122
      Height = 30
      Caption = 'Grade Detalhada'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = btnAbaGradeClick
      ButtonStyle = wbsSecondary
    end
    object btnAddImagem: TWebButton
      Left = 532
      Top = 7
      Width = 96
      Height = 30
      Caption = '+ Imagem'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 4
      OnClick = btnAddImagemClick
      ButtonStyle = wbsSecondary
    end
    object btnAddVideo: TWebButton
      Left = 632
      Top = 7
      Width = 92
      Height = 30
      Caption = '+ V'#237'deo'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 5
      OnClick = btnAddVideoClick
      ButtonStyle = wbsSecondary
    end
    object btnRemover: TWebButton
      Left = 728
      Top = 7
      Width = 82
      Height = 30
      Caption = 'Remover'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      TabOrder = 6
      OnClick = btnRemoverClick
      ButtonStyle = wbsDanger
    end
    object btnLimparTodos: TWebButton
      Left = 814
      Top = 7
      Width = 68
      Height = 30
      Caption = 'Limpar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
      TabOrder = 7
      OnClick = btnLimparTodosClick
      ButtonStyle = wbsSecondary
    end
    object btnProjetarLateral: TWebButton
      Left = 888
      Top = 7
      Width = 128
      Height = 30
      Anchors = [akTop, akRight]
      Caption = 'Enviar Tel'#227'o [Enter]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 8
      OnClick = btnExibirClick
      ButtonStyle = wbsSuccess
    end
  end
  object pnlCentral: TWebPanel
    Left = 0
    Top = 444
    Width = 1024
    Height = 267
    Align = alClient
    BevelOuter = bvNone
    Color = 1642251
    TabOrder = 3
    PanelRole = wprPlain
    object pnlCardsDeck: TWebPanel
      Left = 0
      Top = 0
      Width = 1024
      Height = 267
      Align = alClient
      BevelOuter = bvNone
      Color = 1642251
      TabOrder = 0
      PanelRole = wprPlain
      object pbCards: TPaintBox
        Left = 0
        Top = 0
        Width = 1024
        Height = 267
        Align = alClient
        Cursor = crHandPoint
        OnDblClick = pbCardsDblClick
        OnMouseDown = pbCardsMouseDown
        OnPaint = pbCardsPaint
      end
    end
    object pnlPlaylistDeck: TWebPanel
      Left = 0
      Top = 0
      Width = 1024
      Height = 267
      Align = alClient
      BevelOuter = bvNone
      Color = 1642251
      TabOrder = 1
      Visible = False
      PanelRole = wprPlain
      object pbPlaylist: TPaintBox
        Left = 0
        Top = 0
        Width = 1024
        Height = 267
        Align = alClient
        Cursor = crHandPoint
        OnDblClick = pbPlaylistDblClick
        OnMouseDown = pbPlaylistMouseDown
        OnPaint = pbPlaylistPaint
      end
    end
    object pnlMixerDeck: TWebPanel
      Left = 0
      Top = 0
      Width = 1024
      Height = 267
      Align = alClient
      BevelOuter = bvNone
      Color = 1642251
      TabOrder = 2
      Visible = False
      PanelRole = wprPlain
      object pbAudioMixer: TPaintBox
        Left = 0
        Top = 0
        Width = 1024
        Height = 267
        Align = alClient
        Cursor = crHandPoint
        OnMouseDown = pbAudioMixerMouseDown
        OnPaint = pbAudioMixerPaint
      end
    end
    object pnlGradeDeck: TWebPanel
      Left = 0
      Top = 0
      Width = 1024
      Height = 267
      Align = alClient
      BevelOuter = bvNone
      Color = 1642251
      TabOrder = 3
      Visible = False
      PanelRole = wprPlain
      object grdMaterias: TWebGrid
        Left = 0
        Top = 0
        Width = 1024
        Height = 267
        CustomGlyphsSupplied = []
        Align = alClient
        OnDblClick = grdMateriasDblClick
        ParentBackground = False
        TabOrder = 0
        OnKeyDown = grdMateriasKeyDown
      end
    end
  end
  object dlgOpenImagem: TOpenDialog
    Filter = 
      'Imagens (*.jpg;*.jpeg;*.png;*.bmp;*.gif)|*.jpg;*.jpeg;*.png;*.bm' +
      'p;*.gif'
    Title = 'Selecionar Imagem para Input vMix'
    Left = 240
    Top = 500
  end
  object dlgOpenVideo: TOpenDialog
    Filter = 
      'V'#237'deos (*.mp4;*.mkv;*.wmv;*.avi;*.mpeg;*.mpg;*.mov)|*.mp4;*.mkv;' +
      '*.wmv;*.avi;*.mpeg;*.mpg;*.mov'
    Title = 'Selecionar V'#237'deo para Input vMix'
    Left = 320
    Top = 500
  end
  object tmrVideo: TTimer
    Interval = 250
    OnTimer = tmrVideoTimer
    Left = 400
    Top = 500
  end
  object tmrAudioVU: TTimer
    Interval = 80
    OnTimer = tmrAudioVUTimer
    Left = 480
    Top = 500
  end
end
