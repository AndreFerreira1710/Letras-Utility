unit uMateriaTake;

{==============================================================================
  Letras Utility - Materias Separadas: estado do take (Preview / Program)
  Etapa 1 da separacao do motor de take: o estado que decide o que esta no Preview,
  o que esta no ar, take pendente de rede, T-Bar, FTB e estilo de transicao fica
  agrupado em um unico registro. O formulario guarda uma instancia (FTake) e
  continua com toda a logica; nas proximas etapas a logica vem para esta unit.
  Valores iniciais: zero / vazio / False, igual aos antigos campos do formulario.
 ==============================================================================}

interface

uses
  uVMixContracts;

type
  { Dados de um item da lista no momento do take. Montado pelo ID da materia (ver
    TFormMaterias.MontarItemTake), para o take nao depender de onde esta o cursor do
    dataset. Normalizacao igual a da lista: Tipo em maiusculas, textos sem espacos nas
    pontas, Volume 100 quando o campo nao existe ou esta vazio. }
  TMateriaTakeItem = record
    Id: Integer;
    RecNo: Integer;
    Tipo: string;
    Caminho: string;
    Titulo: string;
    Volume: Integer;
  end;

  TMateriaTakeState = record
    { Preview: item carregado e pronto para entrar no ar }
    IdPreview: Integer;
    RecNoPreview: Integer;
    TipoPreview: string;
    CaminhoPreview: string;
    TituloPreview: string;

    { Program: item no ar }
    IdProgram: Integer;
    RecNoProgram: Integer;
    TipoProgram: string;
    CaminhoProgram: string;
    TituloProgram: string;
    MarkInProgram: Double;
    MarkOutProgram: Double;
    RateProgram: Double;

    { Take aguardando o cache de midia de rede }
    PendenteRedeId: Integer;
    PendenteRedeCut: Boolean;
    PendenteRedeEstilo: TVMixTransitionStyle;
    PendenteRedeMs: Integer;
    PendenteRedeTick: Cardinal;

    { T-Bar }
    TBarCapturado: Boolean;
    TBarAtualizando: Boolean;
    TBarProgramVol: Integer;
    TBarPreviewVol: Integer;
    TBarArrastando: Boolean;
    TBarInvertido: Boolean;

    { Fade to Black e transicao }
    FtbAtivo: Boolean;
    FtbVolAnterior: Integer;
    EstiloTransicao: TVMixTransitionStyle;
    AutoNextAtivo: Boolean;
  end;

implementation

end.
