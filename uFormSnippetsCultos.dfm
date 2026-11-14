object FormSnippetsCultos: TFormSnippetsCultos
  Left = 240
  Top = 120
  BorderStyle = bsDialog
  Caption = 'Gerenciar Snippets de Cultos - Modelos de Destaques'
  ClientHeight = 600
  ClientWidth = 900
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
    Width = 900
    Height = 65
    Align = alTop
    BevelOuter = bvNone
    Color = 15984080
    TabOrder = 0
    PanelRole = wprTopHeader
    DesignSize = (
      900
      65)
    object lblTituloForm: TWebLabel
      Left = 20
      Top = 12
      Width = 428
      Height = 19
      Caption = 'GERENCIAR SNIPPETS DE CULTOS (MODELOS)'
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
      Width = 580
      Height = 15
      Caption = 
        'Cadastre, altere ou exclua os modelos pr'#233'-prontos utilizados par' +
        'a preencher os destaques do culto.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 5395026
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = []
      ParentFont = False
    end
    object btnNovoSnippet: TWebButton
      Left = 710
      Top = 12
      Width = 170
      Height = 40
      Anchors = [akTop, akRight]
      Caption = '+ Novo Snippet [F2]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = btnNovoSnippetClick
      ButtonStyle = wbsSuccess
    end
  end
  object pnlCorpo: TWebPanel
    Left = 0
    Top = 65
    Width = 900
    Height = 475
    Align = alClient
    BevelOuter = bvNone
    Color = clWhite
    TabOrder = 1
    PanelRole = wprSurface
    object grdSnippets: TWebGrid
      Left = 0
      Top = 0
      Width = 350
      Height = 475
      CustomGlyphsSupplied = []
      DataSource = dsSnippets
      Align = alLeft
      ParentBackground = False
      TabOrder = 0
    end
    object pnlLateral: TWebPanel
      Left = 350
      Top = 0
      Width = 550
      Height = 475
      Align = alClient
      BevelOuter = bvNone
      Color = clWhite
      TabOrder = 1
      PanelRole = wprSidePanel
      DesignSize = (
        550
        475)
      object lblCampoTitulo: TWebLabel
        Left = 24
        Top = 16
        Width = 168
        Height = 15
        Caption = 'T'#237'tulo do Culto / Snippet:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lblCampoPrefixo: TWebLabel
        Left = 380
        Top = 16
        Width = 98
        Height = 15
        Caption = 'Prefixo / Atalho:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lblCampoConteudo: TWebLabel
        Left = 24
        Top = 76
        Width = 285
        Height = 15
        Caption = 'Texto Padr'#227'o do Snippet (Estrutura do Culto):'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Inter'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object IB_EditTitulo: TWebIBEdit
        Left = 24
        Top = 36
        Width = 336
        Height = 25
        DataField = 'TITULO'
        DataSource = dsSnippets
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        ParentBackground = False
        TabOrder = 0
      end
      object IB_EditPrefixo: TWebIBEdit
        Left = 380
        Top = 36
        Width = 146
        Height = 25
        Anchors = [akLeft, akTop, akRight]
        DataField = 'PREFIXO'
        DataSource = dsSnippets
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        ParentBackground = False
        TabOrder = 1
      end
      object IB_MemoConteudo: TWebIBMemo
        Left = 24
        Top = 98
        Width = 502
        Height = 356
        Anchors = [akLeft, akTop, akRight, akBottom]
        DataField = 'CONTEUDO'
        DataSource = dsSnippets
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Inter'
        Font.Style = []
        ParentFont = False
        ParentBackground = False
        TabOrder = 2
        AutoSize = False
        ScrollBars = ssVertical
      end
    end
  end
  object pnlRodape: TWebPanel
    Left = 0
    Top = 540
    Width = 900
    Height = 60
    Align = alBottom
    BevelOuter = bvNone
    Color = 15984080
    TabOrder = 2
    PanelRole = wprToolbar
    DesignSize = (
      900
      60)
    object btnExcluir: TWebButton
      Left = 20
      Top = 12
      Width = 145
      Height = 36
      Caption = 'Excluir Snippet'
      TabOrder = 0
      OnClick = btnExcluirClick
      ButtonStyle = wbsDanger
    end
    object btnSalvar: TWebButton
      Left = 580
      Top = 12
      Width = 165
      Height = 36
      Anchors = [akTop, akRight]
      Caption = 'Salvar Snippet'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Inter'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnSalvarClick
      ButtonStyle = wbsPrimary
    end
    object btnFechar: TWebButton
      Left = 755
      Top = 12
      Width = 125
      Height = 36
      Anchors = [akTop, akRight]
      Cancel = True
      Caption = 'Fechar [Esc]'
      TabOrder = 2
      OnClick = btnFecharClick
      ButtonStyle = wbsSecondary
    end
  end
  object qrSnippets: TIB_Query
    FieldsDisplayLabel.Strings = (
      'TITULO=Culto / Modelo'
      'PREFIXO=Prefixo')
    FieldsDisplayWidth.Strings = (
      'TITULO=215'
      'PREFIXO=85')
    FieldsVisible.Strings = (
      'ID_SNIPPET=FALSE'
      'CONTEUDO=FALSE'
      'DESCRICAO=FALSE'
      'TITULO=TRUE'
      'PREFIXO=TRUE')
    IB_Connection = dmDados.cnMestre
    IB_Transaction = dmDados.IB_Transaction1
    SQL.Strings = (
      'SELECT ID_SNIPPET, TITULO, PREFIXO, CONTEUDO, DESCRICAO'
      'FROM SNIPPETS_CULTOS'
      'ORDER BY ID_SNIPPET')
    GeneratorLinks.Strings = (
      'SNIPPETS_CULTOS.ID_SNIPPET=GEN_SNIPPETS_CULTOS_ID')
    KeyLinks.Strings = (
      'SNIPPETS_CULTOS.ID_SNIPPET')
    KeyRelation = 'SNIPPETS_CULTOS'
    RequestLive = True
    Left = 180
    Top = 140
  end
  object dsSnippets: TIB_DataSource
    Dataset = qrSnippets
    Left = 240
    Top = 140
  end
end
