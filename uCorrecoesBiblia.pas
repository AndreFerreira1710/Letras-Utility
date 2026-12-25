unit uCorrecoesBiblia;

{ Correcoes de digitacao do texto da Biblia (tabela BIBLIA_VERSICULOS), aplicadas pela
  Release 028 nos bancos ja instalados. Sao 637 versiculos, da lista aprovada em
  22/12/2026. O arquivo de origem (DATA\biblia_arc.json) ja esta com o texto certo.

  Cada linha troca, em um versiculo, o trecho errado (De) pelo certo (Para). O # marca o
  fim do versiculo. O trecho errado nunca existe no texto corrigido: rodar de novo, ou
  num banco que ja foi corrigido, nao muda nada. }

interface

uses
  IB_Components;

{ Aplica as correcoes numa transacao so: ou entram todas, ou nenhuma.
  ATrechos devolve quantos trechos foram trocados (0 = o banco ja estava certo). }
function CorrigirTextoBiblia(AConexao: TIB_Connection; out ATrechos: Integer; out AErro: string): Boolean;

implementation

uses
  SysUtils, IB_Access;

type
  TCorrecaoBiblia = record
    Id: Integer; { ID_VERSICULO }
    De, Para: string;
  end;

const
  CORRECOES: array[0..720] of TCorrecaoBiblia = (
    (Id: 78; De: 'eteridnte'; Para: 'eternamente'), { Gn 3:22 }
    (Id: 243; De: 'terra. 9'; Para: 'terra.'), { Gn 10:8 }
    (Id: 379; De: 'dizendo: «'; Para: 'dizendo: À'), { Gn 15:18 }
    (Id: 426; De: 'calor do dia#'; Para: 'calor do dia.#'), { Gn 18:1 }
    (Id: 478; De: 'pequena? )'; Para: 'pequena?)'), { Gn 19:20 }
    (Id: 542; De: 'pôs Abraão,'; Para: 'Pôs Abraão,'), { Gn 21:28 }
    (Id: 1595; De: 'eteridnte'; Para: 'eternamente'), { Êx 3:15 }
    (Id: 2036; De: 'eteridnte'; Para: 'eternamente'), { Êx 19:9 }
    (Id: 2296; De: 'oridnto'; Para: 'ornamento'), { Êx 28:2 }
    (Id: 2334; De: 'oridnto'; Para: 'ornamento'), { Êx 28:40 }
    (Id: 2452; De: 'eteridnte'; Para: 'eternamente'), { Êx 32:13 }
    (Id: 2730; De: 'pôs também'; Para: 'Pôs também'), { Êx 40:22 }
    (Id: 2732; De: 'pôs também'; Para: 'Pôs também'), { Êx 40:24 }
    (Id: 3058; De: 'dias; 6'; Para: 'dias;'), { Lv 13:5 }
    (Id: 4475; De: 'Baal-peor'; Para: 'Baal-Peor'), { Nm 25:3 }
    (Id: 4477; De: 'Baal-peor'; Para: 'Baal-Peor'), { Nm 25:5 }
    (Id: 5416; De: 'cumprí-los'; Para: 'cumpri-los'), { Dt 19:9 }
    (Id: 5504; De: 'eteridnte'; Para: 'eternamente'), { Dt 23:3 }
    (Id: 5505; De: 'mesopotâmia'; Para: 'Mesopotâmia'), { Dt 23:4 }
    (Id: 5632; De: 'repentiidnte'; Para: 'repentinamente'), { Dt 28:20 }
    (Id: 6422; De: 'dos dos levitas;'; Para: 'dos levitas;'), { Js 21:40 }
    (Id: 6577; De: 'mesopotâmia'; Para: 'Mesopotâmia'), { Jz 3:8 }
    (Id: 6742; De: 'oridntos'; Para: 'ornamentos'), { Jz 8:21 }
    (Id: 6747; De: 'oridntos'; Para: 'ornamentos'), { Jz 8:26 }
    (Id: 7225; De: 'benigidnte'; Para: 'benignamente'), { 1Sm 1:11 }
    (Id: 7747; De: 'eteridnte'; Para: 'eternamente'), { 1Sm 20:15 }
    (Id: 7755; De: 'eteridnte'; Para: 'eternamente'), { 1Sm 20:23 }
    (Id: 8044; De: 'oridnto'; Para: 'ornamento'), { 2Sm 1:19 }
    (Id: 8049; De: 'oridntos'; Para: 'ornamentos'), { 2Sm 1:24 }
    (Id: 8450; De: 'Possue as'; Para: 'Possui as'), { 2Sm 16:21 }
    (Id: 8903; De: 'gelósias'; Para: 'gelosias'), { 1Rs 6:4 }
    (Id: 9515; De: 'capítães'; Para: 'capitães'), { 1Rs 22:32 }
    (Id: 9518; De: 'nequele'; Para: 'naquele'), { 1Rs 22:35 }
    (Id: 10017; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 17:30 }
    (Id: 10018; De: 'Aidleque'; Para: 'Anameleque'), { 2Rs 17:31 }
    (Id: 10114; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 20:12 }
    (Id: 10116; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 20:14 }
    (Id: 10119; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 20:17 }
    (Id: 10120; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 20:18 }
    (Id: 10207; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 24:1 }
    (Id: 10213; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 24:7 }
    (Id: 10216; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 24:10 }
    (Id: 10217; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 24:11 }
    (Id: 10218; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 24:12 }
    (Id: 10221; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 24:15 }
    (Id: 10222; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 24:16 }
    (Id: 10223; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 24:17 }
    (Id: 10226; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 24:20 }
    (Id: 10227; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 25:1 }
    (Id: 10232; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 25:6 }
    (Id: 10233; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 25:7 }
    (Id: 10234; De: 'babilônia)'; Para: 'Babilônia)'), { 2Rs 25:8 }
    (Id: 10234; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 25:8 }
    (Id: 10237; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 25:11 }
    (Id: 10239; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 25:13 }
    (Id: 10246; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 25:20 }
    (Id: 10247; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 25:21 }
    (Id: 10248; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 25:22 }
    (Id: 10249; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 25:23 }
    (Id: 10250; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 25:24 }
    (Id: 10253; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 25:27 }
    (Id: 10254; De: 'benigidnte'; Para: 'benignamente'), { 2Rs 25:28 }
    (Id: 10254; De: 'babilônia'; Para: 'Babilônia'), { 2Rs 25:28 }
    (Id: 10797; De: 'eteridnte'; Para: 'eternamente'), { 1Cr 15:2 }
    (Id: 11000; De: 'eteridnte'; Para: 'eternamente'), { 1Cr 23:13 }
    (Id: 11151; De: 'eteridnte'; Para: 'eternamente'), { 1Cr 28:4 }
    (Id: 11170; De: 'oridntais'; Para: 'ornamentais'), { 1Cr 29:2 }
    (Id: 11239; De: 'oridnto'; Para: 'ornamento'), { 2Cr 3:6 }
    (Id: 11282; De: 'saíndo eles'; Para: 'saindo eles'), { 2Cr 5:10 }
    (Id: 11359; De: 'capitàes'; Para: 'capitães'), { 2Cr 8:9 }
    (Id: 11401; De: 'Jero-boão'; Para: 'Jeroboão'), { 2Cr 10:2 }
    (Id: 11429; De: 'capitàes'; Para: 'capitães'), { 2Cr 11:11 }
    (Id: 11541; De: 'capitàes'; Para: 'capitães'), { 2Cr 17:14 }
    (Id: 11669; De: 'capitàes'; Para: 'capitães'), { 2Cr 23:9 }
    (Id: 11673; De: 'pri?ncipes'; Para: 'príncipes'), { 2Cr 23:13 }
    (Id: 11713; De: 'capitàes'; Para: 'capitães'), { 2Cr 25:5 }
    (Id: 11747; De: 'capitàes'; Para: 'capitães'), { 2Cr 26:11 }
    (Id: 11853; De: 'benigidnte'; Para: 'benignamente'), { 2Cr 30:22 }
    (Id: 11885; De: 'capitàes'; Para: 'capitães'), { 2Cr 32:6 }
    (Id: 11900; De: 'capitàes'; Para: 'capitães'), { 2Cr 32:21 }
    (Id: 11910; De: 'babilônia'; Para: 'Babilônia'), { 2Cr 32:31 }
    (Id: 11916; De: 'eteridnte'; Para: 'eternamente'), { 2Cr 33:4 }
    (Id: 11923; De: 'capitàes'; Para: 'capitães'), { 2Cr 33:11 }
    (Id: 11926; De: 'capitàes'; Para: 'capitães'), { 2Cr 33:14 }
    (Id: 12003; De: 'babilônia'; Para: 'Babilônia'), { 2Cr 36:6 }
    (Id: 12004; De: 'babilônia'; Para: 'Babilônia'), { 2Cr 36:7 }
    (Id: 12007; De: 'babilônia'; Para: 'Babilônia'), { 2Cr 36:10 }
    (Id: 12008; De: 'anos anos'; Para: 'anos'), { 2Cr 36:11 }
    (Id: 12015; De: 'babilônia'; Para: 'Babilônia'), { 2Cr 36:18 }
    (Id: 12017; De: 'babilônia'; Para: 'Babilônia'), { 2Cr 36:20 }
    (Id: 12031; De: 'babilônia'; Para: 'Babilônia'), { Ed 1:11 }
    (Id: 12032; De: 'babilônia'; Para: 'Babilônia'), { Ed 2:1 }
    (Id: 12088; De: 'PoquereteHazebaim'; Para: 'Poquerete-Hazebaim'), { Ed 2:57 }
    (Id: 12150; De: 'babilônia'; Para: 'Babilônia'), { Ed 5:12 }
    (Id: 12151; De: 'babilônia'; Para: 'Babilônia'), { Ed 5:13 }
    (Id: 12152; De: 'babilônia'; Para: 'Babilônia'), { Ed 5:14 }
    (Id: 12155; De: 'babilônia'; Para: 'Babilônia'), { Ed 5:17 }
    (Id: 12156; De: 'babilônia'; Para: 'Babilônia'), { Ed 6:1 }
    (Id: 12160; De: 'babilônia'; Para: 'Babilônia'), { Ed 6:5 }
    (Id: 12183; De: 'babilônia'; Para: 'Babilônia'), { Ed 7:6 }
    (Id: 12186; De: 'babilônia'; Para: 'Babilônia'), { Ed 7:9 }
    (Id: 12193; De: 'babilônia'; Para: 'Babilônia'), { Ed 7:16 }
    (Id: 12202; De: 'possues'; Para: 'possuis'), { Ed 7:25 }
    (Id: 12206; De: 'babilônia'; Para: 'Babilônia'), { Ed 8:1 }
    (Id: 12320; De: 'capitàes'; Para: 'capitães'), { Ne 2:9 }
    (Id: 12427; De: 'assisti-rem'; Para: 'assistirem'), { Ne 7:3 }
    (Id: 12427; De: 'ponham?se'; Para: 'ponham-se'), { Ne 7:3 }
    (Id: 12681; De: 'babilônia'; Para: 'Babilônia'), { Ne 13:6 }
    (Id: 12707; De: 'India até'; Para: 'Índia até'), { Et 1:1 }
    (Id: 12734; De: 'babilônia'; Para: 'Babilônia'), { Et 2:6 }
    (Id: 12830; De: 'Úndia até'; Para: 'Índia até'), { Et 8:9 }
    (Id: 12847; De: 'Vaisata; ú'; Para: 'Vaisata;'), { Et 9:9 }
    (Id: 12954; De: 'eteridnte'; Para: 'eternamente'), { Jó 4:20 }
    (Id: 12986; De: 'TodoPoderoso'; Para: 'Todo-Poderoso'), { Jó 6:4 }
    (Id: 13036; De: 'TodoPoderoso'; Para: 'Todo-Poderoso'), { Jó 8:3 }
    (Id: 13098; De: 'full-versionmente'; Para: 'completamente'), { Jó 10:8 }
    (Id: 13209; De: 'và sabedoria?'; Para: 'vã sabedoria?'), { Jó 15:2 }
    (Id: 13314; De: 'pôs longe'; Para: 'Pôs longe'), { Jó 19:13 }
    (Id: 13474; De: 'pleidnte'; Para: 'plenamente'), { Jó 26:3 }
    (Id: 13495; De: 'TodoPoderoso'; Para: 'Todo-Poderoso'), { Jó 27:10 }
    (Id: 13594; De: 'TodoPoderoso'; Para: 'Todo-Poderoso'), { Jó 31:2 }
    (Id: 13640; De: 'TodoPoderoso'; Para: 'Todo-Poderoso'), { Jó 32:8 }
    (Id: 13863; De: 'capitàes'; Para: 'capitães'), { Jó 39:25 }
    (Id: 13950; De: 'coisas vàs?#'; Para: 'coisas vãs?#'), { Sl 2:1 }
    (Id: 13988; De: 'eteridnte'; Para: 'eternamente'), { Sl 5:11 }
    (Id: 13992; De: 'quando?.'; Para: 'quando?'), { Sl 6:3 }
    (Id: 14029; De: 'justamente;.'; Para: 'justamente;'), { Sl 9:4 }
    (Id: 14030; De: 'eteridnte'; Para: 'eternamente'), { Sl 9:5 }
    (Id: 14038; De: 'morte;.'; Para: 'morte;'), { Sl 9:13 }
    (Id: 14181; De: 'eteridnte'; Para: 'eternamente'), { Sl 19:9 }
    (Id: 14199; De: 'eteridnte'; Para: 'eternamente'), { Sl 21:4 }
    (Id: 14234; De: 'eteridnte'; Para: 'eternamente'), { Sl 22:26 }
    (Id: 14522; De: 'và aparência;'; Para: 'vã aparência;'), { Sl 39:6 }
    (Id: 14583; De: 'eteridnte'; Para: 'eternamente'), { Sl 44:8 }
    (Id: 14618; De: 'eteridnte'; Para: 'eternamente'), { Sl 45:17 }
    (Id: 14697; De: 'full-versionmente'; Para: 'completamente'), { Sl 51:2 }
    (Id: 14722; De: 'eteridnte'; Para: 'eternamente'), { Sl 52:8 }
    (Id: 14820; De: 'até Edom?.#'; Para: 'até Edom?#'), { Sl 60:9 }
    (Id: 14858; De: 'repentiidnte'; Para: 'repentinamente'), { Sl 64:4 }
    (Id: 14884; De: 'eteridnte'; Para: 'eternamente'), { Sl 66:7 }
    (Id: 14920; De: 'eteridnte'; Para: 'eternamente'), { Sl 68:16 }
    (Id: 15021; De: 'eteridnte'; Para: 'eternamente'), { Sl 72:17 }
    (Id: 15136; De: 'prepararnos'; Para: 'preparar-nos'), { Sl 78:19 }
    (Id: 15202; De: 'eteridnte'; Para: 'eternamente'), { Sl 79:13 }
    (Id: 15404; De: 'de dia,.#'; Para: 'de dia,#'), { Sl 91:5 }
    (Id: 15793; De: 'oridntos'; Para: 'ornamentos'), { Sl 110:3 }
    (Id: 15923; De: 'amaldiçoa-dos'; Para: 'amaldiçoados'), { Sl 119:21 }
    (Id: 15946; De: 'eteridnte'; Para: 'eternamente'), { Sl 119:44 }
    (Id: 16029; De: 'isso am#'; Para: 'isso amo os teus mandamentos mais do que o ouro, e ainda mais do que o ouro fino.#'), { Sl 119:127 }
    (Id: 16094; De: 'Vamos á'; Para: 'Vamos à'), { Sl 122:1 }
    (Id: 16234; De: 'babilônia'; Para: 'Babilônia'), { Sl 137:8 }
    (Id: 16355; De: 'eteridnte'; Para: 'eternamente'), { Sl 146:10 }
    (Id: 16381; De: 'eteridnte'; Para: 'eternamente'), { Sl 148:6 }
    (Id: 16412; De: 'ensiidnto'; Para: 'ensinamento'), { Pv 1:8 }
    (Id: 16559; De: 'repentiidnte'; Para: 'repentinamente'), { Pv 6:15 }
    (Id: 17377; De: 'eteridnte'; Para: 'eternamente'), { Ec 3:14 }
    (Id: 17491; De: 'que também'; Para: 'Que também'), { Ec 9:12 }
    (Id: 17532; De: 'pranteadore andarão'; Para: 'pranteadores andarão'), { Ec 12:5 }
    (Id: 17542; De: 'cântico dos'; Para: 'Cântico dos'), { Ct 1:1 }
    (Id: 17561; De: 'filhos;desejo'; Para: 'filhos; desejo'), { Ct 2:3 }
    (Id: 17561; De: 'assento;e'; Para: 'assento; e'), { Ct 2:3 }
    (Id: 17577; De: 'cidade;pelas'; Para: 'cidade; pelas'), { Ct 3:2 }
    (Id: 17577; De: 'alma;busquei-o'; Para: 'alma; busquei-o'), { Ct 3:2 }
    (Id: 17578; De: 'cidade;eu'; Para: 'cidade; eu'), { Ct 3:3 }
    (Id: 17621; De: 'meu;ele'; Para: 'meu; ele'), { Ct 6:3 }
    (Id: 17729; De: 'oridntos'; Para: 'ornamentos'), { Is 3:18 }
    (Id: 17731; De: 'oridntos'; Para: 'ornamentos'), { Is 3:20 }
    (Id: 17911; De: 'babilônia'; Para: 'Babilônia'), { Is 13:1 }
    (Id: 17929; De: 'babilônia'; Para: 'Babilônia'), { Is 13:19 }
    (Id: 17929; De: 'oridnto'; Para: 'ornamento'), { Is 13:19 }
    (Id: 17936; De: 'babilônia'; Para: 'Babilônia'), { Is 14:4 }
    (Id: 17954; De: 'babilônia'; Para: 'Babilônia'), { Is 14:22 }
    (Id: 18048; De: 'babilônia'; Para: 'Babilônia'), { Is 21:9 }
    (Id: 18155; De: 'seu mortos.#'; Para: 'seus mortos.#'), { Is 26:21 }
    (Id: 18169; De: 'oridnto'; Para: 'ornamento'), { Is 28:1 }
    (Id: 18172; De: 'oridnto'; Para: 'ornamento'), { Is 28:4 }
    (Id: 18417; De: 'babilônia'; Para: 'Babilônia'), { Is 39:1 }
    (Id: 18419; De: 'babilônia'; Para: 'Babilônia'), { Is 39:3 }
    (Id: 18422; De: 'babilônia'; Para: 'Babilônia'), { Is 39:6 }
    (Id: 18423; De: 'babilônia'; Para: 'Babilônia'), { Is 39:7 }
    (Id: 18426; De: 'benigidnte'; Para: 'benignamente'), { Is 40:2 }
    (Id: 18432; De: 'eteridnte'; Para: 'eternamente'), { Is 40:8 }
    (Id: 18523; De: 'babilônia'; Para: 'Babilônia'), { Is 43:14 }
    (Id: 18604; De: 'babilônia'; Para: 'Babilônia'), { Is 47:1 }
    (Id: 18632; De: 'babilônia'; Para: 'Babilônia'), { Is 48:14 }
    (Id: 18638; De: 'babilônia'; Para: 'Babilônia'), { Is 48:20 }
    (Id: 18658; De: 'oridnto'; Para: 'ornamento'), { Is 49:18 }
    (Id: 18738; De: 'oridnto'; Para: 'ornamento'), { Is 54:11 }
    (Id: 19002; De: 'oridntas'; Para: 'ornamentas'), { Jr 2:33 }
    (Id: 19168; De: 'leviaidnte'; Para: 'levianamente'), { Jr 8:11 }
    (Id: 19430; De: 'babilônia'; Para: 'Babilônia'), { Jr 20:4 }
    (Id: 19431; De: 'babilônia'; Para: 'Babilônia'), { Jr 20:5 }
    (Id: 19432; De: 'babilônia'; Para: 'Babilônia'), { Jr 20:6 }
    (Id: 19446; De: 'babilônia'; Para: 'Babilônia'), { Jr 21:2 }
    (Id: 19448; De: 'babilônia'; Para: 'Babilônia'), { Jr 21:4 }
    (Id: 19451; De: 'babilônia'; Para: 'Babilônia'), { Jr 21:7 }
    (Id: 19454; De: 'babilônia'; Para: 'Babilônia'), { Jr 21:10 }
    (Id: 19483; De: 'babilônia'; Para: 'Babilônia'), { Jr 22:25 }
    (Id: 19490; De: 'visitas-tes'; Para: 'visitastes'), { Jr 23:2 }
    (Id: 19529; De: 'babilônia'; Para: 'Babilônia'), { Jr 24:1 }
    (Id: 19539; De: 'babilônia)'; Para: 'Babilônia)'), { Jr 25:1 }
    (Id: 19547; De: 'babilônia'; Para: 'Babilônia'), { Jr 25:9 }
    (Id: 19549; De: 'babilônia'; Para: 'Babilônia'), { Jr 25:11 }
    (Id: 19550; De: 'babilônia'; Para: 'Babilônia'), { Jr 25:12 }
    (Id: 19606; De: 'babilônia'; Para: 'Babilônia'), { Jr 27:6 }
    (Id: 19608; De: 'babilônia'; Para: 'Babilônia'), { Jr 27:8 }
    (Id: 19609; De: 'babilônia'; Para: 'Babilônia'), { Jr 27:9 }
    (Id: 19611; De: 'babilônia'; Para: 'Babilônia'), { Jr 27:11 }
    (Id: 19612; De: 'babilônia'; Para: 'Babilônia'), { Jr 27:12 }
    (Id: 19613; De: 'babilônia'; Para: 'Babilônia'), { Jr 27:13 }
    (Id: 19614; De: 'babilônia'; Para: 'Babilônia'), { Jr 27:14 }
    (Id: 19616; De: 'babilônia'; Para: 'Babilônia'), { Jr 27:16 }
    (Id: 19617; De: 'babilônia'; Para: 'Babilônia'), { Jr 27:17 }
    (Id: 19618; De: 'babilônia'; Para: 'Babilônia'), { Jr 27:18 }
    (Id: 19620; De: 'babilônia'; Para: 'Babilônia'), { Jr 27:20 }
    (Id: 19624; De: 'babilônia'; Para: 'Babilônia'), { Jr 28:2 }
    (Id: 19625; De: 'babilônia'; Para: 'Babilônia'), { Jr 28:3 }
    (Id: 19626; De: 'babilônia'; Para: 'Babilônia'), { Jr 28:4 }
    (Id: 19628; De: 'babilônia'; Para: 'Babilônia'), { Jr 28:6 }
    (Id: 19633; De: 'babilônia'; Para: 'Babilônia'), { Jr 28:11 }
    (Id: 19636; De: 'babilônia'; Para: 'Babilônia'), { Jr 28:14 }
    (Id: 19640; De: 'babilônia'; Para: 'Babilônia'), { Jr 29:1 }
    (Id: 19642; De: 'babilônia,'; Para: 'Babilônia,'), { Jr 29:3 }
    (Id: 19642; De: 'babilônia)'; Para: 'Babilônia)'), { Jr 29:3 }
    (Id: 19643; De: 'babilônia'; Para: 'Babilônia'), { Jr 29:4 }
    (Id: 19649; De: 'babilônia'; Para: 'Babilônia'), { Jr 29:10 }
    (Id: 19654; De: 'babilônia'; Para: 'Babilônia'), { Jr 29:15 }
    (Id: 19659; De: 'babilônia'; Para: 'Babilônia'), { Jr 29:20 }
    (Id: 19660; De: 'babilônia'; Para: 'Babilônia'), { Jr 29:21 }
    (Id: 19661; De: 'babilônia'; Para: 'Babilônia'), { Jr 29:22 }
    (Id: 19667; De: 'babilônia'; Para: 'Babilônia'), { Jr 29:28 }
    (Id: 19735; De: 'eteridnte'; Para: 'eternamente'), { Jr 31:40 }
    (Id: 19737; De: 'babilônia'; Para: 'Babilônia'), { Jr 32:2 }
    (Id: 19738; De: 'babilônia'; Para: 'Babilônia'), { Jr 32:3 }
    (Id: 19739; De: 'babilônia'; Para: 'Babilônia'), { Jr 32:4 }
    (Id: 19740; De: 'babilônia'; Para: 'Babilônia'), { Jr 32:5 }
    (Id: 19742; De: 'Haidel,'; Para: 'Hanameel,'), { Jr 32:7 }
    (Id: 19743; De: 'Haidel,'; Para: 'Hanameel,'), { Jr 32:8 }
    (Id: 19744; De: 'Haidel,'; Para: 'Hanameel,'), { Jr 32:9 }
    (Id: 19747; De: 'Haidel,'; Para: 'Hanameel,'), { Jr 32:12 }
    (Id: 19763; De: 'babilônia'; Para: 'Babilônia'), { Jr 32:28 }
    (Id: 19771; De: 'babilônia'; Para: 'Babilônia'), { Jr 32:36 }
    (Id: 19806; De: 'babilônia'; Para: 'Babilônia'), { Jr 34:1 }
    (Id: 19807; De: 'babilônia'; Para: 'Babilônia'), { Jr 34:2 }
    (Id: 19808; De: 'babilônia'; Para: 'Babilônia'), { Jr 34:3 }
    (Id: 19812; De: 'babilônia'; Para: 'Babilônia'), { Jr 34:7 }
    (Id: 19826; De: 'babilônia'; Para: 'Babilônia'), { Jr 34:21 }
    (Id: 19838; De: 'babilônia'; Para: 'Babilônia'), { Jr 35:11 }
    (Id: 19875; De: 'babilônia'; Para: 'Babilônia'), { Jr 36:29 }
    (Id: 19879; De: 'babilônia'; Para: 'Babilônia'), { Jr 37:1 }
    (Id: 19895; De: 'babilônia'; Para: 'Babilônia'), { Jr 37:17 }
    (Id: 19897; De: 'babilônia'; Para: 'Babilônia'), { Jr 37:19 }
    (Id: 19902; De: 'babilônia'; Para: 'Babilônia'), { Jr 38:3 }
    (Id: 19916; De: 'babilônia'; Para: 'Babilônia'), { Jr 38:17 }
    (Id: 19917; De: 'babilônia'; Para: 'Babilônia'), { Jr 38:18 }
    (Id: 19921; De: 'babilônia'; Para: 'Babilônia'), { Jr 38:22 }
    (Id: 19922; De: 'babilônia'; Para: 'Babilônia'), { Jr 38:23 }
    (Id: 19928; De: 'babilônia'; Para: 'Babilônia'), { Jr 39:1 }
    (Id: 19930; De: 'babilônia'; Para: 'Babilônia'), { Jr 39:3 }
    (Id: 19932; De: 'babilônia'; Para: 'Babilônia'), { Jr 39:5 }
    (Id: 19933; De: 'babilônia'; Para: 'Babilônia'), { Jr 39:6 }
    (Id: 19934; De: 'babilônia'; Para: 'Babilônia'), { Jr 39:7 }
    (Id: 19936; De: 'babilônia'; Para: 'Babilônia'), { Jr 39:9 }
    (Id: 19938; De: 'babilônia'; Para: 'Babilônia'), { Jr 39:11 }
    (Id: 19940; De: 'babilônia'; Para: 'Babilônia'), { Jr 39:13 }
    (Id: 19946; De: 'babilônia'; Para: 'Babilônia'), { Jr 40:1 }
    (Id: 19949; De: 'babilônia'; Para: 'Babilônia'), { Jr 40:4 }
    (Id: 19950; De: 'babilônia'; Para: 'Babilônia'), { Jr 40:5 }
    (Id: 19952; De: 'babilônia'; Para: 'Babilônia'), { Jr 40:7 }
    (Id: 19954; De: 'babilônia'; Para: 'Babilônia'), { Jr 40:9 }
    (Id: 19956; De: 'babilônia'; Para: 'Babilônia'), { Jr 40:11 }
    (Id: 19963; De: 'babilônia'; Para: 'Babilônia'), { Jr 41:2 }
    (Id: 19979; De: 'babilônia'; Para: 'Babilônia'), { Jr 41:18 }
    (Id: 19990; De: 'babilônia'; Para: 'Babilônia'), { Jr 42:11 }
    (Id: 20004; De: 'babilônia'; Para: 'Babilônia'), { Jr 43:3 }
    (Id: 20011; De: 'babilônia'; Para: 'Babilônia'), { Jr 43:10 }
    (Id: 20044; De: 'babilônia'; Para: 'Babilônia'), { Jr 44:30 }
    (Id: 20051; De: 'babilônia'; Para: 'Babilônia'), { Jr 46:2 }
    (Id: 20062; De: 'babilônia'; Para: 'Babilônia'), { Jr 46:13 }
    (Id: 20075; De: 'babilônia'; Para: 'Babilônia'), { Jr 46:26 }
    (Id: 20159; De: 'babilônia'; Para: 'Babilônia'), { Jr 49:28 }
    (Id: 20161; De: 'babilônia'; Para: 'Babilônia'), { Jr 49:30 }
    (Id: 20171; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:1 }
    (Id: 20172; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:2 }
    (Id: 20178; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:8 }
    (Id: 20179; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:9 }
    (Id: 20183; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:13 }
    (Id: 20184; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:14 }
    (Id: 20186; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:16 }
    (Id: 20187; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:17 }
    (Id: 20188; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:18 }
    (Id: 20193; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:23 }
    (Id: 20194; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:24 }
    (Id: 20198; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:28 }
    (Id: 20199; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:29 }
    (Id: 20204; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:34 }
    (Id: 20205; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:35 }
    (Id: 20212; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:42 }
    (Id: 20213; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:43 }
    (Id: 20215; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:45 }
    (Id: 20216; De: 'babilônia'; Para: 'Babilônia'), { Jr 50:46 }
    (Id: 20217; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:1 }
    (Id: 20218; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:2 }
    (Id: 20222; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:6 }
    (Id: 20223; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:7 }
    (Id: 20224; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:8 }
    (Id: 20225; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:9 }
    (Id: 20227; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:11 }
    (Id: 20228; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:12 }
    (Id: 20240; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:24 }
    (Id: 20245; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:29 }
    (Id: 20246; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:30 }
    (Id: 20247; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:31 }
    (Id: 20249; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:33 }
    (Id: 20250; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:34 }
    (Id: 20251; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:35 }
    (Id: 20253; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:37 }
    (Id: 20257; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:41 }
    (Id: 20258; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:42 }
    (Id: 20260; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:44 }
    (Id: 20263; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:47 }
    (Id: 20264; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:48 }
    (Id: 20265; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:49 }
    (Id: 20269; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:53 }
    (Id: 20270; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:54 }
    (Id: 20271; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:55 }
    (Id: 20272; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:56 }
    (Id: 20274; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:58 }
    (Id: 20275; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:59 }
    (Id: 20276; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:60 }
    (Id: 20277; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:61 }
    (Id: 20280; De: 'babilônia'; Para: 'Babilônia'), { Jr 51:64 }
    (Id: 20283; De: 'babilônia'; Para: 'Babilônia'), { Jr 52:3 }
    (Id: 20284; De: 'babilônia'; Para: 'Babilônia'), { Jr 52:4 }
    (Id: 20289; De: 'babilônia'; Para: 'Babilônia'), { Jr 52:9 }
    (Id: 20290; De: 'babilônia'; Para: 'Babilônia'), { Jr 52:10 }
    (Id: 20291; De: 'babilônia'; Para: 'Babilônia'), { Jr 52:11 }
    (Id: 20292; De: 'babilônia'; Para: 'Babilônia'), { Jr 52:12 }
    (Id: 20295; De: 'babilônia'; Para: 'Babilônia'), { Jr 52:15 }
    (Id: 20297; De: 'babilônia'; Para: 'Babilônia'), { Jr 52:17 }
    (Id: 20306; De: 'babilônia'; Para: 'Babilônia'), { Jr 52:26 }
    (Id: 20307; De: 'babilônia'; Para: 'Babilônia'), { Jr 52:27 }
    (Id: 20311; De: 'babilônia'; Para: 'Babilônia'), { Jr 52:31 }
    (Id: 20312; De: 'benigidnte'; Para: 'benignamente'), { Jr 52:32 }
    (Id: 20312; De: 'babilônia'; Para: 'Babilônia'), { Jr 52:32 }
    (Id: 20314; De: 'babilônia'; Para: 'Babilônia'), { Jr 52:34 }
    (Id: 20412; De: 'águas correram'; Para: 'Águas correram'), { Lm 3:54 }
    (Id: 20465; De: 'eteridnte'; Para: 'eternamente'), { Lm 5:19 }
    (Id: 20588; De: 'manhà vem'; Para: 'manhã vem'), { Ez 7:7 }
    (Id: 20591; De: 'manhà, já'; Para: 'manhã, já'), { Ez 7:10 }
    (Id: 20601; De: 'oridnto'; Para: 'ornamento'), { Ez 7:20 }
    (Id: 20697; De: 'babilônia'; Para: 'Babilônia'), { Ez 12:13 }
    (Id: 20841; De: 'babilônia'; Para: 'Babilônia'), { Ez 17:12 }
    (Id: 20845; De: 'babilônia'; Para: 'Babilônia'), { Ez 17:16 }
    (Id: 20849; De: 'babilônia'; Para: 'Babilônia'), { Ez 17:20 }
    (Id: 20894; De: 'babilônia'; Para: 'Babilônia'), { Ez 19:9 }
    (Id: 20967; De: 'babilônia'; Para: 'Babilônia'), { Ez 21:19 }
    (Id: 20969; De: 'babilônia'; Para: 'Babilônia'), { Ez 21:21 }
    (Id: 20970; De: '« sua direita'; Para: 'À sua direita'), { Ez 21:22 }
    (Id: 20970; De: 'capitàes'; Para: 'capitães'), { Ez 21:22 }
    (Id: 20970; De: 'pôrem os'; Para: 'porem os'), { Ez 21:22 }
    (Id: 21017; De: 'capitàes'; Para: 'capitães'), { Ez 23:6 }
    (Id: 21023; De: 'capitàes'; Para: 'capitães'), { Ez 23:12 }
    (Id: 21026; De: 'babilônia'; Para: 'Babilônia'), { Ez 23:15 }
    (Id: 21028; De: 'babilônia'; Para: 'Babilônia'), { Ez 23:17 }
    (Id: 21034; De: 'capitàes'; Para: 'capitães'), { Ez 23:23 }
    (Id: 21062; De: 'babilônia'; Para: 'Babilônia'), { Ez 24:2 }
    (Id: 21111; De: 'babilônia'; Para: 'Babilônia'), { Ez 26:7 }
    (Id: 21116; De: 'arrazarão'; Para: 'arrasarão'), { Ez 26:12 }
    (Id: 21197; De: 'full-version'; Para: 'completa'), { Ez 29:10 }
    (Id: 21205; De: 'babilônia'; Para: 'Babilônia'), { Ez 29:18 }
    (Id: 21206; De: 'babilônia'; Para: 'Babilônia'), { Ez 29:19 }
    (Id: 21218; De: 'babilônia'; Para: 'Babilônia'), { Ez 30:10 }
    (Id: 21232; De: 'babilônia'; Para: 'Babilônia'), { Ez 30:24 }
    (Id: 21233; De: 'babilônia'; Para: 'Babilônia'), { Ez 30:25 }
    (Id: 21263; De: 'babilônia'; Para: 'Babilônia'), { Ez 32:11 }
    (Id: 21421; De: 'houve- res'; Para: 'houveres'), { Ez 37:20 }
    (Id: 21426; De: 'eteridnte'; Para: 'eternamente'), { Ez 37:25 }
    (Id: 21465; De: 'memo-rável'; Para: 'memorável'), { Ez 39:13 }
    (Id: 21661; De: 'sacerdo- tes'; Para: 'sacerdotes'), { Ez 46:2 }
    (Id: 21742; De: 'babilônia'; Para: 'Babilônia'), { Dn 1:1 }
    (Id: 21766; De: 'eteridnte'; Para: 'eternamente'), { Dn 2:4 }
    (Id: 21774; De: 'babilônia'; Para: 'Babilônia'), { Dn 2:12 }
    (Id: 21776; De: 'babilônia'; Para: 'Babilônia'), { Dn 2:14 }
    (Id: 21786; De: 'babilônia'; Para: 'Babilônia'), { Dn 2:24 }
    (Id: 21810; De: 'babilônia'; Para: 'Babilônia'), { Dn 2:48 }
    (Id: 21811; De: 'babilônia'; Para: 'Babilônia'), { Dn 2:49 }
    (Id: 21812; De: 'babilônia'; Para: 'Babilônia'), { Dn 3:1 }
    (Id: 21813; De: 'capitàes'; Para: 'capitães'), { Dn 3:2 }
    (Id: 21814; De: 'capitàes'; Para: 'capitães'), { Dn 3:3 }
    (Id: 21820; De: 'eteridnte'; Para: 'eternamente'), { Dn 3:9 }
    (Id: 21823; De: 'babilônia'; Para: 'Babilônia'), { Dn 3:12 }
    (Id: 21838; De: 'capitàes'; Para: 'capitães'), { Dn 3:27 }
    (Id: 21841; De: 'babilônia'; Para: 'Babilônia'), { Dn 3:30 }
    (Id: 21847; De: 'babilônia'; Para: 'Babilônia'), { Dn 4:6 }
    (Id: 21870; De: 'babilônia'; Para: 'Babilônia'), { Dn 4:29 }
    (Id: 21871; De: 'babilônia'; Para: 'Babilônia'), { Dn 4:30 }
    (Id: 21885; De: 'babilônia'; Para: 'Babilônia'), { Dn 5:7 }
    (Id: 21916; De: 'capitàes'; Para: 'capitães'), { Dn 6:7 }
    (Id: 21938; De: 'babilônia'; Para: 'Babilônia'), { Dn 7:1 }
    (Id: 21980; De: 'apresen- tou'; Para: 'apresentou'), { Dn 8:15 }
    (Id: 22088; De: 'eteridnte'; Para: 'eternamente'), { Dn 12:3 }
    (Id: 22092; De: 'eteridnte'; Para: 'eternamente'), { Dn 12:7 }
    (Id: 22170; De: 'irme-ei'; Para: 'ir-me-ei'), { Os 5:14 }
    (Id: 22234; De: 'Bete-«ven'; Para: 'Bete-Áven'), { Os 10:5 }
    (Id: 22379; De: 'eteridnte'; Para: 'eternamente'), { Am 1:11 }
    (Id: 22435; De: 'sete-estrêlo e o órion'; Para: 'Sete-estrelo e o Órion'), { Am 5:8 }
    (Id: 22470; De: 'full-versionmente'; Para: 'completamente'), { Am 7:2 }
    (Id: 22519; De: 'destruído! )'; Para: 'destruído!)'), { Ob 1:5 }
    (Id: 22541; De: 'chegou- se'; Para: 'chegou-se'), { Jn 1:6 }
    (Id: 22545; De: 'enche-ram'; Para: 'encheram'), { Jn 1:10 }
    (Id: 22634; De: 'babilônia'; Para: 'Babilônia'), { Mq 4:10 }
    (Id: 22712; De: 'provi-sões'; Para: 'provisões'), { Na 2:9 }
    (Id: 22733; De: 'capitàes'; Para: 'capitães'), { Na 3:17 }
    (Id: 22758; De: 'quando? )'; Para: 'quando?)'), { Hc 2:6 }
    (Id: 22759; De: 'extorquiadores'; Para: 'extorquidores'), { Hc 2:7 }
    (Id: 22781; De: 'Selá. )'; Para: 'Selá.)'), { Hc 3:9 }
    (Id: 22838; De: 'regozija- te'; Para: 'regozija-te'), { Sf 3:14 }
    (Id: 22910; De: 'babilônia'; Para: 'Babilônia'), { Zc 2:7 }
    (Id: 22961; De: 'babilônia'; Para: 'Babilônia'), { Zc 6:10 }
    (Id: 23026; De: 'fá-los- ei'; Para: 'fá-los-ei'), { Zc 10:6 }
    (Id: 23049; De: 'full-versionmente'; Para: 'completamente'), { Zc 11:17 }
    (Id: 23075; De: 'pele- jou'; Para: 'pelejou'), { Zc 14:3 }
    (Id: 23159; De: 'babilônia'; Para: 'Babilônia'), { Mt 1:11 }
    (Id: 23160; De: 'babilônia'; Para: 'Babilônia'), { Mt 1:12 }
    (Id: 23165; De: 'babilônia'; Para: 'Babilônia'), { Mt 1:17 }
    (Id: 23179; De: 'Judá,De'; Para: 'Judá, De'), { Mt 2:6 }
    (Id: 23179; De: 'Judá;porque'; Para: 'Judá; porque'), { Mt 2:6 }
    (Id: 23183; De: 'regoziram-se'; Para: 'regozijaram-se'), { Mt 2:10 }
    (Id: 23199; De: 'disse:Voz'; Para: 'disse: Voz'), { Mt 3:3 }
    (Id: 23199; De: 'deserto:Preparai'; Para: 'deserto: Preparai'), { Mt 3:3 }
    (Id: 23199; De: 'Senhor,Endireitai'; Para: 'Senhor, Endireitai'), { Mt 3:3 }
    (Id: 23229; De: 'morte,A'; Para: 'morte, A'), { Mt 4:16 }
    (Id: 23396; De: 'nào vim'; Para: 'não vim'), { Mt 9:13 }
    (Id: 23473; De: 'escrito:Eis'; Para: 'escrito: Eis'), { Mt 11:10 }
    (Id: 23473; De: 'anjo,que'; Para: 'anjo, que'), { Mt 11:10 }
    (Id: 23511; De: 'escolhi,o'; Para: 'escolhi, o'), { Mt 12:18 }
    (Id: 23511; De: 'compraz;porei'; Para: 'compraz; porei'), { Mt 12:18 }
    (Id: 23511; De: 'espírito,e'; Para: 'espírito, e'), { Mt 12:18 }
    (Id: 23512; De: 'clamará,Nem'; Para: 'clamará, Nem'), { Mt 12:19 }
    (Id: 23513; De: 'quebrada,enão'; Para: 'quebrada, e não'), { Mt 12:20 }
    (Id: 23513; De: 'fumega,até'; Para: 'fumega, até'), { Mt 12:20 }
    (Id: 23557; De: 'diz:Ouvindo'; Para: 'diz: Ouvindo'), { Mt 13:14 }
    (Id: 23557; De: 'compreendereis,e'; Para: 'compreendereis, e'), { Mt 13:14 }
    (Id: 23558; De: 'endurecido,E'; Para: 'endurecido, E'), { Mt 13:15 }
    (Id: 23558; De: 'ouvidos,E'; Para: 'ouvidos, E'), { Mt 13:15 }
    (Id: 23558; De: 'olhos;Para'; Para: 'olhos; Para'), { Mt 13:15 }
    (Id: 23558; De: 'olhos,E'; Para: 'olhos, E'), { Mt 13:15 }
    (Id: 23558; De: 'ouvidos,e'; Para: 'ouvidos, e'), { Mt 13:15 }
    (Id: 23558; De: 'coração,e'; Para: 'coração, e'), { Mt 13:15 }
    (Id: 23558; De: 'convertam,e'; Para: 'convertam, e'), { Mt 13:15 }
    (Id: 23621; De: 'saciaramse'; Para: 'saciaram-se'), { Mt 14:20 }
    (Id: 23626; De: 'andan-do'; Para: 'andando'), { Mt 14:25 }
    (Id: 23627; De: 'an-dando'; Para: 'andando'), { Mt 14:26 }
    (Id: 23721; De: 'Trazeimo'; Para: 'Trazei-mo'), { Mt 17:17 }
    (Id: 23767; De: 'dirigiu- se'; Para: 'dirigiu-se'), { Mt 19:1 }
    (Id: 23802; De: 'perguntou- lhes'; Para: 'perguntou-lhes'), { Mt 20:6 }
    (Id: 23835; De: 'vem,Manso'; Para: 'vem, Manso'), { Mt 21:5 }
    (Id: 23835; De: 'jumenta,E'; Para: 'jumenta, E'), { Mt 21:5 }
    (Id: 23872; De: 'Escrituras:A'; Para: 'Escrituras: A'), { Mt 21:42 }
    (Id: 23872; De: 'rejeitaram,essa'; Para: 'rejeitaram, essa'), { Mt 21:42 }
    (Id: 23872; De: 'ângulo;pelo'; Para: 'ângulo; pelo'), { Mt 21:42 }
    (Id: 23872; De: 'isto,E é'; Para: 'isto, E é'), { Mt 21:42 }
    (Id: 23920; De: 'Senhor:Assenta-te'; Para: 'Senhor: Assenta-te'), { Mt 22:44 }
    (Id: 23920; De: 'direita,Até'; Para: 'direita, Até'), { Mt 22:44 }
    (Id: 23946; De: 'engulis'; Para: 'engolis'), { Mt 23:24 }
    (Id: 23970; De: 'matar-vosão'; Para: 'matar-vos-ão'), { Mt 24:9 }
    (Id: 23971; De: 'odiarào'; Para: 'odiarão'), { Mt 24:10 }
    (Id: 24118; De: 'falsas, nào'; Para: 'falsas, não'), { Mt 26:60 }
    (Id: 24170; De: 'este e³ jesus, o rei dos judeus'; Para: 'ESTE É JESUS, O REI DOS JUDEUS'), { Mt 27:37 }
    (Id: 24294; De: 'securaria'; Para: 'se curaria'), { Mc 3:2 }
    (Id: 24307; De: 'poderde'; Para: 'poder de'), { Mc 3:15 }
    (Id: 24337; De: 'osque estavam'; Para: 'os que estavam'), { Mc 4:10 }
    (Id: 24357; De: 'assemelhare-mos'; Para: 'assemelharemos'), { Mc 4:30 }
    (Id: 24403; De: 'tuafilha'; Para: 'tua filha'), { Mc 5:35 }
    (Id: 24415; De: 'suapátria'; Para: 'sua pátria'), { Mc 6:4 }
    (Id: 24473; De: 'escrito:Este'; Para: 'escrito: Este'), { Mc 7:6 }
    (Id: 24473; De: 'lábios,Mas'; Para: 'lábios, Mas'), { Mc 7:6 }
    (Id: 24474; De: 'honram,Ensinando'; Para: 'honram, Ensinando'), { Mc 7:7 }
    (Id: 24515; De: 'pedindolhe'; Para: 'pedindo-lhe'), { Mc 8:11 }
    (Id: 24545; De: 'tornaram- se'; Para: 'tornaram-se'), { Mc 9:3 }
    (Id: 24624; De: 'atemorizados.  E'; Para: 'atemorizados. E'), { Mc 10:32 }
    (Id: 24687; De: 'Escritura:A'; Para: 'Escritura: A'), { Mc 12:10 }
    (Id: 24687; De: 'rejeitaram,Esta'; Para: 'rejeitaram, Esta'), { Mc 12:10 }
    (Id: 24713; De: 'Santo:O'; Para: 'Santo: O'), { Mc 12:36 }
    (Id: 24713; De: 'Senhor:Assenta-te'; Para: 'Senhor: Assenta-te'), { Mc 12:36 }
    (Id: 24729; De: 'coisas sào'; Para: 'coisas são'), { Mc 13:8 }
    (Id: 24741; De: 'eleitosque'; Para: 'eleitos que'), { Mc 13:20 }
    (Id: 24761; De: 'betânia'; Para: 'Betânia'), { Mc 14:3 }
    (Id: 24799; De: 'hora.  Eis'; Para: 'hora. Eis'), { Mc 14:41 }
    (Id: 24810; De: 'nu. Jesus perante o Sinédrio. Negação de Pedro'; Para: 'nu.'), { Mc 14:52 }
    (Id: 24824; De: 'noátrio'; Para: 'no átrio'), { Mc 14:66 }
    (Id: 24830; De: 'negarás.  E'; Para: 'negarás. E'), { Mc 14:72 }
    (Id: 24837; De: 'amotinado- res'; Para: 'amotinadores'), { Mc 15:7 }
    (Id: 24852; De: 'doGólgota'; Para: 'do Gólgota'), { Mc 15:22 }
    (Id: 24880; De: 'Quemnos'; Para: 'Quem nos'), { Mc 16:3 }
    (Id: 24892; De: 'omundo,'; Para: 'o mundo,'), { Mc 16:15 }
    (Id: 24895; De: 'porãoas'; Para: 'porão as'), { Mc 16:18 }
    (Id: 24899; De: 'oprincípio'; Para: 'o princípio'), { Lc 1:2 }
    (Id: 24930; De: 'eteridnte'; Para: 'eternamente'), { Lc 1:33 }
    (Id: 25218; De: 'seusdiscípulos'; Para: 'seus discípulos'), { Lc 7:19 }
    (Id: 25263; De: 'pordiante'; Para: 'por diante'), { Lc 8:14 }
    (Id: 25278; De: 'guardavamno'; Para: 'guardavam-no'), { Lc 8:29 }
    (Id: 25327; De: 'edos escribas,'; Para: 'e dos escribas,'), { Lc 9:22 }
    (Id: 25356; De: 'full-versionndo-se'; Para: 'completando-se'), { Lc 9:51 }
    (Id: 25437; De: 'bemaventurados'; Para: 'bem-aventurados'), { Lc 11:28 }
    (Id: 25760; De: 'minas. )'; Para: 'minas.)'), { Lc 19:25 }
    (Id: 25814; De: 'nào deixaram'; Para: 'não deixaram'), { Lc 20:31 }
    (Id: 26045; De: 'betânia'; Para: 'Betânia'), { Lc 24:50 }
    (Id: 26074; De: 'devós está'; Para: 'de vós está'), { Jo 1:26 }
    (Id: 26132; De: 'étodo aquele'; Para: 'é todo aquele'), { Jo 3:8 }
    (Id: 26521; De: '«quele a'; Para: 'Àquele a'), { Jo 10:36 }
    (Id: 26528; De: 'betânia'; Para: 'Betânia'), { Jo 11:1 }
    (Id: 26545; De: 'estádios. )'; Para: 'estádios.)'), { Jo 11:18 }
    (Id: 26585; De: 'betânia'; Para: 'Betânia'), { Jo 12:1 }
    (Id: 26623; De: 'entào Isaías'; Para: 'então Isaías'), { Jo 12:39 }
    (Id: 26776; De: 'full-version'; Para: 'completa'), { Jo 17:13 }
    (Id: 26894; De: '«queles'; Para: 'Àqueles'), { Jo 20:23 }
    (Id: 26940; De: 'irmào de'; Para: 'irmão de'), { At 1:13 }
    (Id: 26962; De: 'e Asia,#'; Para: 'e Ásia,#'), { At 2:9 }
    (Id: 26987; De: 'diz:Disse'; Para: 'diz: Disse'), { At 2:34 }
    (Id: 26987; De: 'Senhor:Assenta-te'; Para: 'Senhor: Assenta-te'), { At 2:34 }
    (Id: 27052; De: 'terra,E'; Para: 'terra, E'), { At 4:26 }
    (Id: 27052; De: 'uma,Contra'; Para: 'uma, Contra'), { At 4:26 }
    (Id: 27062; De: 'Barnabé(que'; Para: 'Barnabé (que'), { At 4:36 }
    (Id: 27114; De: 'Asia, e'; Para: 'Ásia, e'), { At 6:9 }
    (Id: 27122; De: 'mesopotâmia'; Para: 'Mesopotâmia'), { At 7:2 }
    (Id: 27150; De: 'full-versiondos'; Para: 'completados'), { At 7:30 }
    (Id: 27163; De: 'Moloque,E'; Para: 'Moloque, E'), { At 7:43 }
    (Id: 27163; De: 'adorar.Transportar-vos-ei'; Para: 'adorar. Transportar-vos-ei'), { At 7:43 }
    (Id: 27169; De: 'trono,e'; Para: 'trono, e'), { At 7:49 }
    (Id: 27169; De: 'pés.Que'; Para: 'pés. Que'), { At 7:49 }
    (Id: 27169; De: 'Senhor,Ou'; Para: 'Senhor, Ou'), { At 7:49 }
    (Id: 27391; De: 'full-versionva'; Para: 'completava'), { At 13:25 }
    (Id: 27404; De: 'irmàos,'; Para: 'irmãos,'), { At 13:38 }
    (Id: 27407; De: 'desaparecei;porque'; Para: 'desaparecei; porque'), { At 13:41 }
    (Id: 27407; De: 'dias,ora'; Para: 'dias, ora'), { At 13:41 }
    (Id: 27413; De: 'mandou:eu'; Para: 'mandou: eu'), { At 13:47 }
    (Id: 27413; De: 'gentios,a'; Para: 'gentios, a'), { At 13:47 }
    (Id: 27462; De: 'voltarei,e'; Para: 'voltarei, e'), { At 15:16 }
    (Id: 27463; De: 'Senhor,e'; Para: 'Senhor, e'), { At 15:17 }
    (Id: 27463; De: 'invocado,diz'; Para: 'invocado, diz'), { At 15:17 }
    (Id: 27464; De: 'Conhecidas sào'; Para: 'Conhecidas são'), { At 15:18 }
    (Id: 27568; De: 'chamado chamado'; Para: 'chamado'), { At 18:7 }
    (Id: 27587; De: 'Aqüila,'; Para: 'Áqüila,'), { At 18:26 }
    (Id: 27631; De: 'macedônia'; Para: 'Macedônia'), { At 20:1 }
    (Id: 27633; De: 'macedônia'; Para: 'Macedônia'), { At 20:3 }
    (Id: 27639; De: 'E?utico'; Para: 'Êutico'), { At 20:9 }
    (Id: 27709; De: 'irmàos e'; Para: 'irmãos e'), { At 22:1 }
    (Id: 27738; De: 'o principais'; Para: 'os principais'), { At 22:30 }
    (Id: 27862; De: 'humaidnte'; Para: 'humanamente'), { At 27:3 }
    (Id: 27867; De: 'consteando-a'; Para: 'costeando-a'), { At 27:8 }
    (Id: 27867; De: 'chamando'; Para: 'chamado'), { At 27:8 }
    (Id: 27910; De: 'benigidnte'; Para: 'benignamente'), { At 28:7 }
    (Id: 27919; De: 'capitào'; Para: 'capitão'), { At 28:16 }
    (Id: 27929; De: 'Dizendo:Vai'; Para: 'Dizendo: Vai'), { At 28:26 }
    (Id: 27929; De: 'dize:De'; Para: 'dize: De'), { At 28:26 }
    (Id: 27929; De: 'entendereis;E'; Para: 'entendereis; E'), { At 28:26 }
    (Id: 27930; De: 'endurecido,e'; Para: 'endurecido, e'), { At 28:27 }
    (Id: 27930; De: 'pesadamente,e'; Para: 'pesadamente, e'), { At 28:27 }
    (Id: 27930; De: 'olhos,para'; Para: 'olhos, para'), { At 28:27 }
    (Id: 27930; De: 'vejam,Nem'; Para: 'vejam, Nem'), { At 28:27 }
    (Id: 27930; De: 'ouçam,Nem'; Para: 'ouçam, Nem'), { At 28:27 }
    (Id: 27930; De: 'entendam,E'; Para: 'entendam, E'), { At 28:27 }
    (Id: 27930; De: 'convertam,E'; Para: 'convertam, E'), { At 28:27 }
    (Id: 27959; De: 'eteridnte'; Para: 'eternamente'), { Rm 1:25 }
    (Id: 27999; De: 'escrito:Para'; Para: 'escrito: Para'), { Rm 3:4 }
    (Id: 27999; De: 'palavras,E'; Para: 'palavras, E'), { Rm 3:4 }
    (Id: 28000; De: 'homem. )'; Para: 'homem.)'), { Rm 3:5 }
    (Id: 28005; De: 'escrito:Não'; Para: 'escrito: Não'), { Rm 3:10 }
    (Id: 28006; De: 'entenda;Não'; Para: 'entenda; Não'), { Rm 3:11 }
    (Id: 28007; De: 'inúteis.Não'; Para: 'inúteis. Não'), { Rm 3:12 }
    (Id: 28008; De: 'aberto;Com'; Para: 'aberto; Com'), { Rm 3:13 }
    (Id: 28008; De: 'enganosamente;Peçonha'; Para: 'enganosamente; Peçonha'), { Rm 3:13 }
    (Id: 28033; De: 'perdoadas,E'; Para: 'perdoadas, E'), { Rm 4:7 }
    (Id: 28045; De: 'nào atentou'; Para: 'não atentou'), { Rm 4:19 }
    (Id: 28156; De: 'escrito:Por'; Para: 'escrito: Por'), { Rm 8:36 }
    (Id: 28156; De: 'dia;Somos'; Para: 'dia; Somos'), { Rm 8:36 }
    (Id: 28164; De: 'eteridnte'; Para: 'eternamente'), { Rm 9:5 }
    (Id: 28184; De: 'Oséias:Chamarei'; Para: 'Oséias: Chamarei'), { Rm 9:25 }
    (Id: 28184; De: 'povo;E amada'; Para: 'povo; E amada'), { Rm 9:25 }
    (Id: 28185; De: 'dito:Vós'; Para: 'dito: Vós'), { Rm 9:26 }
    (Id: 28185; De: 'povo;Aí'; Para: 'povo; Aí'), { Rm 9:26 }
    (Id: 28187; De: 'full-versionrá'; Para: 'completará'), { Rm 9:28 }
    (Id: 28188; De: 'Isaías:Se'; Para: 'Isaías: Se'), { Rm 9:29 }
    (Id: 28188; De: 'descendência,Teríamos'; Para: 'descendência, Teríamos'), { Rm 9:29 }
    (Id: 28192; De: 'escrito:Eis'; Para: 'escrito: Eis'), { Rm 9:33 }
    (Id: 28192; De: 'escândalo;E'; Para: 'escândalo; E'), { Rm 9:33 }
    (Id: 28198; De: 'Cristo. )'; Para: 'Cristo.)'), { Rm 10:6 }
    (Id: 28199; De: 'Cristo. )'; Para: 'Cristo.)'), { Rm 10:7 }
    (Id: 28210; De: 'deles,E'; Para: 'deles, E'), { Rm 10:18 }
    (Id: 28211; De: 'Moisés:Eu'; Para: 'Moisés: Eu'), { Rm 10:19 }
    (Id: 28211; De: 'povo,Com'; Para: 'povo, Com'), { Rm 10:19 }
    (Id: 28212; De: 'diz:Fui'; Para: 'diz: Fui'), { Rm 10:20 }
    (Id: 28212; De: 'buscavam,Fui'; Para: 'buscavam, Fui'), { Rm 10:20 }
    (Id: 28213; De: 'diz:Todo'; Para: 'diz: Todo'), { Rm 10:21 }
    (Id: 28249; De: 'eteridnte'; Para: 'eternamente'), { Rm 11:36 }
    (Id: 28295; De: 'escrito:Como'; Para: 'escrito: Como'), { Rm 14:11 }
    (Id: 28295; De: 'mim,E toda'; Para: 'mim, E toda'), { Rm 14:11 }
    (Id: 28316; De: 'escrito:Portanto'; Para: 'escrito: Portanto'), { Rm 15:9 }
    (Id: 28316; De: 'gentios,E'; Para: 'gentios, E'), { Rm 15:9 }
    (Id: 28317; De: 'diz:Alegrai-vos'; Para: 'diz: Alegrai-vos'), { Rm 15:10 }
    (Id: 28318; De: 'vez:Louvai'; Para: 'vez: Louvai'), { Rm 15:11 }
    (Id: 28318; De: 'gentios,E'; Para: 'gentios, E'), { Rm 15:11 }
    (Id: 28319; De: 'Isaías:Uma'; Para: 'Isaías: Uma'), { Rm 15:12 }
    (Id: 28319; De: 'haverá,E'; Para: 'haverá, E'), { Rm 15:12 }
    (Id: 28319; De: 'gentios,Os'; Para: 'gentios, Os'), { Rm 15:12 }
    (Id: 28328; De: 'escrito:Aqueles'; Para: 'escrito: Aqueles'), { Rm 15:21 }
    (Id: 28328; De: 'verão,E'; Para: 'verão, E'), { Rm 15:21 }
    (Id: 28333; De: 'macedônia'; Para: 'Macedônia'), { Rm 15:26 }
    (Id: 28345; De: 'Acáia em'; Para: 'Acaia em'), { Rm 16:5 }
    (Id: 28407; De: 'escrito:As'; Para: 'escrito: As'), { 1Co 2:9 }
    (Id: 28407; De: 'ouviu,e'; Para: 'ouviu, e'), { 1Co 2:9 }
    (Id: 28407; De: 'homem,são'; Para: 'homem, são'), { 1Co 2:9 }
    (Id: 28527; De: 'indigidnte'; Para: 'indignamente'), { 1Co 7:36 }
    (Id: 28631; De: 'indigidnte'; Para: 'indignamente'), { 1Co 11:27 }
    (Id: 28633; De: 'indigidnte'; Para: 'indignamente'), { 1Co 11:29 }
    (Id: 28785; De: 'macedônia (porque'; Para: 'Macedônia (porque'), { 1Co 16:5 }
    (Id: 28785; De: 'macedônia)'; Para: 'Macedônia)'), { 1Co 16:5 }
    (Id: 28799; De: 'áqüila e'; Para: 'Áqüila e'), { 1Co 16:19 }
    (Id: 28813; De: 'tínha- mos'; Para: 'tínhamos'), { 2Co 1:9 }
    (Id: 28820; De: 'macedônia'; Para: 'Macedônia'), { 2Co 1:16 }
    (Id: 28839; De: 'seus ardís.#'; Para: 'seus ardis.#'), { 2Co 2:11 }
    (Id: 28841; De: 'macedônia'; Para: 'Macedônia'), { 2Co 2:13 }
    (Id: 28904; De: 'diz:Ouvi-te'; Para: 'diz: Ouvi-te'), { 2Co 6:2 }
    (Id: 28904; De: 'salvação;eis'; Para: 'salvação; eis'), { 2Co 6:2 }
    (Id: 28919; De: 'Senhor;E'; Para: 'Senhor; E'), { 2Co 6:17 }
    (Id: 28919; De: 'imundo,E'; Para: 'imundo, E'), { 2Co 6:17 }
    (Id: 28920; De: 'Pai,E vós'; Para: 'Pai, E vós'), { 2Co 6:18 }
    (Id: 28925; De: 'macedônia'; Para: 'Macedônia'), { 2Co 7:5 }
    (Id: 28937; De: 'macedônia'; Para: 'Macedônia'), { 2Co 8:1 }
    (Id: 28947; De: 'full-versioni'; Para: 'completai'), { 2Co 8:11 }
    (Id: 28969; De: 'escrito:Espalhou'; Para: 'escrito: Espalhou'), { 2Co 9:9 }
    (Id: 28969; De: 'pobres;a'; Para: 'pobres; a'), { 2Co 9:9 }
    (Id: 29002; De: 'macedônia'; Para: 'Macedônia'), { 2Co 11:9 }
    (Id: 29024; De: 'eteridnte'; Para: 'eternamente'), { 2Co 11:31 }
    (Id: 29284; De: 'diz:Subindo'; Para: 'diz: Subindo'), { Ef 4:8 }
    (Id: 29284; De: 'cativeiro,e'; Para: 'cativeiro, e'), { Ef 4:8 }
    (Id: 29285; De: 'isto?ele subiu?que'; Para: 'isto — ele subiu — que'), { Ef 4:9 }
    (Id: 29289; De: 'full-version'; Para: 'completa'), { Ef 4:13 }
    (Id: 29392; De: 'digidnte'; Para: 'dignamente'), { Fp 1:27 }
    (Id: 29397; De: 'full-versioni'; Para: 'Completai'), { Fp 2:2 }
    (Id: 29404; De: 'soberaidnte'; Para: 'soberanamente'), { Fp 2:9 }
    (Id: 29461; De: 'macedônia'; Para: 'Macedônia'), { Fp 4:15 }
    (Id: 29462; De: 'tessalônica'; Para: 'Tessalônica'), { Fp 4:16 }
    (Id: 29479; De: 'digidnte'; Para: 'dignamente'), { Cl 1:10 }
    (Id: 29571; De: 'macedônia'; Para: 'Macedônia'), { 1Ts 1:7 }
    (Id: 29572; De: 'macedônia'; Para: 'Macedônia'), { 1Ts 1:8 }
    (Id: 29586; De: 'digidnte'; Para: 'dignamente'), { 1Ts 2:12 }
    (Id: 29617; De: 'macedônia'; Para: 'Macedônia'), { 1Ts 4:10 }
    (Id: 29648; De: 'pleidnte'; Para: 'plenamente'), { 1Ts 5:23 }
    (Id: 29698; De: 'maneira.O'; Para: 'maneira. O'), { 2Ts 3:16 }
    (Id: 29703; De: 'macedônia'; Para: 'Macedônia'), { 1Tm 1:3 }
    (Id: 29740; De: 'Deus? )'; Para: 'Deus?)'), { 1Tm 3:5 }
    (Id: 29873; De: 'diviidnte'; Para: 'divinamente'), { 2Tm 3:16 }
    (Id: 29888; De: 'causoume'; Para: 'causou-me'), { 2Tm 4:14 }
    (Id: 29895; De: 'E?ubulo'; Para: 'Êubulo'), { 2Tm 4:21 }
    (Id: 29922; De: 'oridnto'; Para: 'ornamento'), { Tt 2:10 }
    (Id: 29937; De: 'hereje,'; Para: 'herege,'), { Tt 3:10 }
    (Id: 29973; De: 'diz:E todos'; Para: 'diz: E todos'), { Hb 1:6 }
    (Id: 29976; De: 'ungiuCom'; Para: 'ungiu Com'), { Hb 1:9 }
    (Id: 29987; De: 'dizendo:Que'; Para: 'dizendo: Que'), { Hb 2:6 }
    (Id: 29987; De: 'lembres?Ou'; Para: 'lembres? Ou'), { Hb 2:6 }
    (Id: 29988; De: 'anjos,De'; Para: 'anjos, De'), { Hb 2:7 }
    (Id: 29988; De: 'coroaste,E'; Para: 'coroaste, E'), { Hb 2:7 }
    (Id: 29989; De: 'pés.Ora'; Para: 'pés. Ora'), { Hb 2:8 }
    (Id: 29993; De: 'Dizendo:Anunciarei'; Para: 'Dizendo: Anunciarei'), { Hb 2:12 }
    (Id: 29993; De: 'irmãos,Cantar-te-ei'; Para: 'irmãos, Cantar-te-ei'), { Hb 2:12 }
    (Id: 30007; De: 'corações,Como'; Para: 'corações, Como'), { Hb 3:8 }
    (Id: 30008; De: 'provaram,E'; Para: 'provaram, E'), { Hb 3:9 }
    (Id: 30021; De: 'disse:Assim'; Para: 'disse: Assim'), { Hb 4:3 }
    (Id: 30023; De: 'lugar:Não'; Para: 'lugar: Não'), { Hb 4:5 }
    (Id: 30036; De: 'teridnte'; Para: 'ternamente'), { Hb 5:2 }
    (Id: 30039; De: 'Filho,Hoje'; Para: 'Filho, Hoje'), { Hb 5:5 }
    (Id: 30040; De: 'eteridnte'; Para: 'eternamente'), { Hb 5:6 }
    (Id: 30059; De: 'full-version'; Para: 'completa'), { Hb 6:11 }
    (Id: 30068; De: 'eteridnte'; Para: 'eternamente'), { Hb 6:20 }
    (Id: 30085; De: 'eteridnte'; Para: 'eternamente'), { Hb 7:17 }
    (Id: 30089; De: 'eteridnte'; Para: 'eternamente'), { Hb 7:21 }
    (Id: 30089; De: 'Melquisedeque,#'; Para: 'Melquisedeque),#'), { Hb 7:21 }
    (Id: 30092; De: 'eteridnte'; Para: 'eternamente'), { Hb 7:24 }
    (Id: 30101; De: 'diviidnte'; Para: 'divinamente'), { Hb 8:5 }
    (Id: 30105; De: 'Egito;Como'; Para: 'Egito; Como'), { Hb 8:9 }
    (Id: 30105; De: 'aliança,Eu'; Para: 'aliança, Eu'), { Hb 8:9 }
    (Id: 30106; De: 'diasFarei'; Para: 'dias Farei'), { Hb 8:10 }
    (Id: 30144; De: 'venho(No'; Para: 'venho (No'), { Hb 10:7 }
    (Id: 30144; De: 'mim),Para'; Para: 'mim), Para'), { Hb 10:7 }
    (Id: 30153; De: 'Senhor:Porei'; Para: 'Senhor: Porei'), { Hb 10:16 }
    (Id: 30153; De: 'corações,E'; Para: 'corações, E'), { Hb 10:16 }
    (Id: 30183; De: 'diviidnte'; Para: 'divinamente'), { Hb 11:7 }
    (Id: 30222; De: 'ama,E açoita'; Para: 'ama, E açoita'), { Hb 12:6 }
    (Id: 30253; De: 'eteridnte'; Para: 'eternamente'), { Hb 13:8 }
    (Id: 30313; De: 'nào lhes'; Para: 'não lhes'), { Tg 2:16 }
    (Id: 30402; De: 'erva,e toda'; Para: 'erva, e toda'), { 1Pe 1:24 }
    (Id: 30402; De: 'erva.Secou-se'; Para: 'erva. Secou-se'), { 1Pe 1:24 }
    (Id: 30403; De: 'sempre.E'; Para: 'sempre. E'), { 1Pe 1:25 }
    (Id: 30408; De: 'Vòs também,'; Para: 'Vós também,'), { 1Pe 2:5 }
    (Id: 30408; De: 'sacerdòcio'; Para: 'sacerdócio'), { 1Pe 2:5 }
    (Id: 30409; De: 'contém:Eis'; Para: 'contém: Eis'), { 1Pe 2:6 }
    (Id: 30409; De: 'preciosa;e'; Para: 'preciosa; e'), { 1Pe 2:6 }
    (Id: 30410; De: 'vòs, os'; Para: 'vós, os'), { 1Pe 2:7 }
    (Id: 30410; De: 'rebeldes,a'; Para: 'rebeldes, a'), { 1Pe 2:7 }
    (Id: 30410; De: 'reprovaram,essa'; Para: 'reprovaram, essa'), { 1Pe 2:7 }
    (Id: 30411; De: 'escândalo,para'; Para: 'escândalo, para'), { 1Pe 2:8 }
    (Id: 30412; De: 'vòs sois'; Para: 'vós sois'), { 1Pe 2:9 }
    (Id: 30412; De: 'sacerdòcio'; Para: 'sacerdócio'), { 1Pe 2:9 }
    (Id: 30442; De: 'bemaventurados'; Para: 'bem-aventurados'), { 1Pe 3:14 }
    (Id: 30482; De: 'babilônia'; Para: 'Babilônia'), { 1Pe 5:13 }
    (Id: 30521; De: 'eteridnte'; Para: 'eternamente'), { 2Pe 2:17 }
    (Id: 30528; De: 'apòstolos'; Para: 'apóstolos'), { 2Pe 3:2 }
    (Id: 30618; De: 'nòs devemos'; Para: 'nós devemos'), { 1Jo 4:11 }
    (Id: 30690; De: 'eteridnte'; Para: 'eternamente'), { Jd 1:13 }
    (Id: 30809; De: 'full-versionsse'; Para: 'completasse'), { Ap 6:11 }
    (Id: 30820; De: 'Rúbem, doze'; Para: 'Rúben, doze'), { Ap 7:5 }
    (Id: 30870; De: 'e nào o'; Para: 'e não o'), { Ap 10:4 }
    (Id: 30960; De: 'derramaisobre'; Para: 'derramai sobre'), { Ap 16:1 }
    (Id: 30978; De: 'babilônia'; Para: 'Babilônia'), { Ap 16:19 }
    (Id: 30985; De: 'babilônia'; Para: 'Babilônia'), { Ap 17:5 }
    (Id: 30996; De: 'odiarào'; Para: 'odiarão'), { Ap 17:16 }
    (Id: 31019; De: 'babilônia'; Para: 'Babilônia'), { Ap 18:21 }
    (Id: 31031; De: 'Bemaventurados'; Para: 'Bem-aventurados') { Ap 19:9 }
  );

function CorrigirTextoBiblia(AConexao: TIB_Connection; out ATrechos: Integer; out AErro: string): Boolean;
var
  Trans: TIB_Transaction;
  DSQL: TIB_DSQL;
  I: Integer;
begin
  Result := False;
  ATrechos := 0;
  AErro := '';
  Trans := TIB_Transaction.Create(nil);
  DSQL := TIB_DSQL.Create(nil);
  try
    try
      Trans.IB_Connection := AConexao;
      Trans.Isolation := tiCommitted;
      DSQL.IB_Connection := AConexao;
      DSQL.IB_Transaction := Trans;
      DSQL.SQL.Text :=
        'UPDATE BIBLIA_VERSICULOS SET TEXTO = REPLACE(REPLACE(TEXTO || ''#'', ' +
        'CAST(:P_DE AS VARCHAR(200)), CAST(:P_PARA AS VARCHAR(200))), ''#'', '''') ' +
        'WHERE ID_VERSICULO = :P_ID AND POSITION(CAST(:P_ACHAR AS VARCHAR(200)) IN TEXTO || ''#'') > 0';
      Trans.StartTransaction;
      DSQL.Prepare;
      for I := Low(CORRECOES) to High(CORRECOES) do
      begin
        DSQL.ParamByName('P_DE').AsString := CORRECOES[I].De;
        DSQL.ParamByName('P_PARA').AsString := CORRECOES[I].Para;
        DSQL.ParamByName('P_ID').AsInteger := CORRECOES[I].Id;
        DSQL.ParamByName('P_ACHAR').AsString := CORRECOES[I].De;
        DSQL.Execute;
        Inc(ATrechos, DSQL.RowsAffected);
      end;
      Trans.Commit;
      Result := True;
    except
      on E: Exception do
      begin
        AErro := E.Message;
        ATrechos := 0;
        if Trans.InTransaction then
          Trans.Rollback;
      end;
    end;
  finally
    DSQL.Free;
    Trans.Free;
  end;
end;

end.
