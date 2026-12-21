object dmDados: TdmDados
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Left = 240
  Top = 180
  Height = 373
  Width = 520
  object cnMestre: TIB_Connection
    SQLDialect = 3
    Params.Strings = (
      'USER NAME=SYSDBA'
      'PASSWORD=masterkey'
      'CHARACTER SET=UTF8'
      'PATH=D:\Projects\Letras Utility\DATA\LETRAS.FDB')
    Left = 40
    Top = 24
  end
  object IB_Transaction1: TIB_Transaction
    IB_Connection = cnMestre
    Isolation = tiCommitted
    Left = 140
    Top = 24
  end
  object qrOperadores: TIB_Query
    FieldsDisplayLabel.Strings = (
      'NOME=Nome do Operador'
      'USUARIO=Usu'#225'rio'
      'SENHA=Senha'
      'PERMISSAO=Permiss'#227'o'
      'ATIVO=Ativo')
    FieldsDisplayWidth.Strings = (
      'NOME=151'
      'USUARIO=91'
      'SENHA=56'
      'PERMISSAO=82'
      'ATIVO=74')
    FieldsVisible.Strings = (
      'ID_OPERADOR=FALSE'
      'DATA_CADASTRO=FALSE'
      'NOME=TRUE'
      'USUARIO=TRUE'
      'SENHA=FALSE'
      'PERMISSAO=TRUE'
      'ATIVO=TRUE')
    IB_Connection = cnMestre
    IB_Transaction = IB_Transaction1
    SQL.Strings = (
      
        'SELECT ID_OPERADOR, NOME, USUARIO, SENHA, PERMISSAO, ATIVO, DATA' +
        '_CADASTRO'
      'FROM OPERADORES'
      'ORDER BY NOME')
    DeleteSQL.Strings = (
      'DELETE FROM OPERADORES OPERADORES'
      'WHERE'
      '   ID_OPERADOR = :OLD_ID_OPERADOR')
    EditSQL.Strings = (
      'UPDATE OPERADORES OPERADORES SET'
      '   OPERADORES.ID_OPERADOR = :ID_OPERADOR, /*PK*/'
      '   OPERADORES.NOME = :NOME,'
      '   OPERADORES.USUARIO = :USUARIO,'
      '   OPERADORES.SENHA = :SENHA,'
      '   OPERADORES.PERMISSAO = :PERMISSAO,'
      '   OPERADORES.ATIVO = :ATIVO,'
      '   OPERADORES.DATA_CADASTRO = :DATA_CADASTRO'
      'WHERE'
      '   ID_OPERADOR = :OLD_ID_OPERADOR')
    GeneratorLinks.Strings = (
      'OPERADORES.ID_OPERADOR=GEN_OPERADORES_ID')
    InsertSQL.Strings = (
      'INSERT INTO OPERADORES('
      '   ID_OPERADOR, /*PK*/'
      '   NOME,'
      '   USUARIO,'
      '   SENHA,'
      '   PERMISSAO,'
      '   ATIVO,'
      '   DATA_CADASTRO)'
      'VALUES ('
      '   :ID_OPERADOR,'
      '   :NOME,'
      '   :USUARIO,'
      '   :SENHA,'
      '   :PERMISSAO,'
      '   :ATIVO,'
      '   :DATA_CADASTRO)')
    KeyLinks.Strings = (
      'OPERADORES.ID_OPERADOR')
    KeyRelation = 'OPERADORES'
    RequestLive = True
    Left = 40
    Top = 96
  end
  object dsOperadores: TIB_DataSource
    Dataset = qrOperadores
    Left = 140
    Top = 96
  end
  object qrConfig: TIB_Query
    IB_Connection = cnMestre
    IB_Transaction = IB_Transaction1
    SQL.Strings = (
      
        'SELECT ID_CONFIG, CAMINHO_HINOS, CAMINHO_DESTAQUES, MONITOR_PADR' +
        'AO, TAM_FONT_DESTAQUES'
      'FROM CONFIGURACOES'
      'WHERE ID_CONFIG = 1')
    DeleteSQL.Strings = (
      'DELETE FROM CONFIGURACOES CONFIGURACOES'
      'WHERE'
      '   ID_CONFIG = :OLD_ID_CONFIG')
    EditSQL.Strings = (
      'UPDATE CONFIGURACOES CONFIGURACOES SET'
      '   CONFIGURACOES.ID_CONFIG = :ID_CONFIG, /*PK*/'
      '   CONFIGURACOES.CAMINHO_HINOS = :CAMINHO_HINOS,'
      '   CONFIGURACOES.CAMINHO_DESTAQUES = :CAMINHO_DESTAQUES,'
      '   CONFIGURACOES.MONITOR_PADRAO = :MONITOR_PADRAO,'
      '   CONFIGURACOES.TAM_FONT_DESTAQUES = :TAM_FONT_DESTAQUES'
      'WHERE'
      '   ID_CONFIG = :OLD_ID_CONFIG')
    InsertSQL.Strings = (
      'INSERT INTO CONFIGURACOES('
      '   ID_CONFIG, /*PK*/'
      '   CAMINHO_HINOS,'
      '   CAMINHO_DESTAQUES,'
      '   MONITOR_PADRAO,'
      '   TAM_FONT_DESTAQUES)'
      'VALUES ('
      '   :ID_CONFIG,'
      '   :CAMINHO_HINOS,'
      '   :CAMINHO_DESTAQUES,'
      '   :MONITOR_PADRAO,'
      '   :TAM_FONT_DESTAQUES)')
    KeyLinks.Strings = (
      'CONFIGURACOES.ID_CONFIG')
    KeyRelation = 'CONFIGURACOES'
    RequestLive = True
    Left = 240
    Top = 96
  end
  object dsConfig: TIB_DataSource
    Dataset = qrConfig
    Left = 330
    Top = 96
  end
  object qrHinos: TIB_Query
    FieldsDisplayLabel.Strings = (
      'NUMERO=N'#186
      'TITULO=Nome do Hino'
      'AUTOR=Autor'
      'PASTA=Hin'#225'rio / Pasta'
      'SELECIONADO=Selec.')
    FieldsDisplayWidth.Strings = (
      'NUMERO=58'
      'TITULO=270'
      'AUTOR=170'
      'PASTA=290'
      'SELECIONADO=80')
    FieldsVisible.Strings = (
      'ID_HINO=FALSE'
      'CAMINHO_ARQUIVO=FALSE'
      'LETRA_TEXTO=FALSE'
      'NUMERO=TRUE'
      'TITULO=TRUE'
      'AUTOR=TRUE'
      'PASTA=TRUE'
      'SELECIONADO=TRUE')
    IB_Connection = cnMestre
    IB_Transaction = IB_Transaction1
    SQL.Strings = (
      
        'SELECT ID_HINO, NUMERO, TITULO, SELECIONADO, AUTOR, PASTA, CAMIN' +
        'HO_ARQUIVO, LETRA_TEXTO'
      'FROM HINOS'
      'ORDER BY NUMERO, TITULO')
    GeneratorLinks.Strings = (
      'HINOS.ID_HINO=GEN_HINOS_ID')
    KeyLinks.Strings = (
      'HINOS.ID_HINO')
    KeyRelation = 'HINOS'
    RequestLive = True
    Left = 40
    Top = 168
  end
  object dsHinos: TIB_DataSource
    Dataset = qrHinos
    Left = 140
    Top = 168
  end
  object qrMaterias: TIB_Query
    FieldsDisplayLabel.Strings = (
      'ORDEM=Ordem'
      'TITULO=T'#237'tulo da Mat'#233'ria'
      'TIPO=Tipo'
      'CAMINHO_ARQUIVO=Arquivo / Caminho')
    FieldsDisplayWidth.Strings = (
      'ORDEM=47'
      'TITULO=302'
      'TIPO=59'
      'CAMINHO_ARQUIVO=240')
    FieldsVisible.Strings = (
      'ID_MATERIA=FALSE'
      'DATA_CADASTRO=FALSE'
      'ORDEM=TRUE'
      'TITULO=TRUE'
      'TIPO=TRUE'
      'CAMINHO_ARQUIVO=TRUE')
    IB_Connection = cnMestre
    IB_Transaction = IB_Transaction1
    SQL.Strings = (
      
        'SELECT ID_MATERIA, TITULO, TIPO, CAMINHO_ARQUIVO, ORDEM, DATA_CA' +
        'DASTRO, VOLUME, AUDIO_ATIVO, LOOP_ATIVO, DURACAO_SEG, MARK_IN_SE' +
        'G, MARK_OUT_SEG, VELOCIDADE, AUTO_NEXT, OVERLAY_CANAL, FONTE_SUB' +
        'TIPO, DISPOSITIVO_ID, CHROMA_ATIVO, CHROMA_COR, CHROMA_TOLERANCI' +
        'A, AFV_ATIVO, BUS_DESTINO, GANHO_DB, CROP_LEFT, CROP_TOP, CROP_R' +
        'IGHT, CROP_BOTTOM, HW_DECODE'
      'FROM MATERIAS'
      'ORDER BY ORDEM, ID_MATERIA')
    GeneratorLinks.Strings = (
      'MATERIAS.ID_MATERIA=GEN_MATERIAS_ID')
    KeyLinks.Strings = (
      'MATERIAS.ID_MATERIA')
    KeyRelation = 'MATERIAS'
    RequestLive = True
    Left = 240
    Top = 168
  end
  object dsMaterias: TIB_DataSource
    Dataset = qrMaterias
    Left = 330
    Top = 168
  end
  object qrDestaques: TIB_Query
    FieldsDisplayLabel.Strings = (
      'TITULO=T'#237'tulo dos Destaques'
      'PREGADOR=Pregador / Obreiro'
      'DESCRICAO=Descri'#231#227'o dos Destaques'
      'DATA_CULTO=Data Culto'
      'ARQUIVO_TXT=Arquivo TXT')
    FieldsDisplayWidth.Strings = (
      'TITULO=142'
      'PREGADOR=158'
      'DESCRICAO=114'
      'DATA_CULTO=118'
      'ARQUIVO_TXT=245')
    FieldsVisible.Strings = (
      'ID_DESTAQUE=FALSE'
      'DATA_CADASTRO=FALSE'
      'TITULO=TRUE'
      'PREGADOR=TRUE'
      'DESCRICAO=TRUE'
      'DATA_CULTO=TRUE'
      'ARQUIVO_TXT=TRUE')
    IB_Connection = cnMestre
    IB_Transaction = IB_Transaction1
    SQL.Strings = (
      
        'SELECT ID_DESTAQUE, TITULO, PREGADOR, DESCRICAO, DATA_CULTO, DAT' +
        'A_CADASTRO, ARQUIVO_TXT'
      'FROM DESTAQUES'
      'WHERE ID_DESTAQUE IS NOT NULL'
      'ORDER BY ID_DESTAQUE DESC')
    GeneratorLinks.Strings = (
      'DESTAQUES.ID_DESTAQUE=GEN_DESTAQUES_ID')
    KeyLinks.Strings = (
      'DESTAQUES.ID_DESTAQUE')
    KeyRelation = 'DESTAQUES'
    RequestLive = True
    Left = 40
    Top = 240
  end
  object dsDestaques: TIB_DataSource
    Dataset = qrDestaques
    Left = 140
    Top = 240
  end
  object qrDedicatorias: TIB_Query
    IB_Connection = cnMestre
    IB_Transaction = IB_Transaction1
    SQL.Strings = (
      'SELECT ID_DEDICATORIA, TIPO, TITULO, REFERENCIA, TEXTO'
      'FROM DEDICATORIAS'
      'ORDER BY ID_DEDICATORIA')
    GeneratorLinks.Strings = (
      'DEDICATORIAS.ID_DEDICATORIA=GEN_DEDICATORIAS_ID')
    KeyLinks.Strings = (
      'DEDICATORIAS.ID_DEDICATORIA')
    KeyRelation = 'DEDICATORIAS'
    RequestLive = True
    Left = 240
    Top = 240
  end
end
