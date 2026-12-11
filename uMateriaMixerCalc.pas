unit uMateriaMixerCalc;

{==============================================================================
  Letras Utility - Materias Separadas: contas do mixer de audio
  Modelo de um canal (strip) do mixer e conversoes entre ganho em dB, posicao do
  fader e volume em % do input. O desenho e o mouse do mixer continuam em
  uFormMaterias.pas, pois usam o estado interno do formulario.
  Extraido de uFormMaterias.pas sem mudanca de comportamento.
 ==============================================================================}

interface

uses
  Windows, Graphics;

type
  TMixerStripEntry = record
    TargetId: Integer; // -1=Master,-2=A,-3=B,-4=C,-5=D,-6=Phones,>=0=CacheIdx
    Titulo: string;
    SubTag: string;
    FootTag: string;
    VuL: Double;
    VuR: Double;
    GainDb: Double;
    Muted: Boolean;
    Solo: Boolean;
    HasSoloCol: Boolean;
    Afv: Boolean;
    IsMaster: Boolean;
    AccentCol: TColor;
  end;

  TMixerStripArray = array of TMixerStripEntry;

function DbGainToSliderFrac(const AGainDb: Double): Double;
function SliderFracToDbGain(const AFrac: Double): Double;
function InputVolPctToDb(AVolPct: Integer): Double;
procedure CalcularTrilhaFaderCanal(const StripR: TRect; out AFaderTop, AFaderBot: Integer);

implementation

uses
  Math;

function DbGainToSliderFrac(const AGainDb: Double): Double;
begin
  Result := EnsureRange((AGainDb + 48.0) / 54.0, 0.0, 1.0);
end;

function SliderFracToDbGain(const AFrac: Double): Double;
begin
  Result := -48.0 + EnsureRange(AFrac, 0.0, 1.0) * 54.0;
end;

{ Curva nominal de canal de entrada: 0..100% -> -48.0 dB .. 0.0 dB (sem inflar 100% para +6 dB: INST-08) }
function InputVolPctToDb(AVolPct: Integer): Double;
var
  F: Double;
begin
  F := EnsureRange(AVolPct / 100.0, 0.0, 1.0);
  if F <= 0.001 then
    Result := -48.0
  else
    Result := -48.0 + (F * 48.0);
end;

procedure CalcularTrilhaFaderCanal(const StripR: TRect; out AFaderTop, AFaderBot: Integer);
begin
  AFaderTop := StripR.Top + 38;
  AFaderBot := StripR.Bottom - 54;
  if AFaderBot <= AFaderTop + 20 then
    AFaderBot := AFaderTop + 24;
end;

end.
