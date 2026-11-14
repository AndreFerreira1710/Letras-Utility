unit uWebLabel;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls,
  uWebButton;

type
  TWebLabelStyle = (
    wlsAuto,
    wlsCustom,
    wlsTitle,
    wlsSubtitle,
    wlsBody,
    wlsMuted,
    wlsPrimary,
    wlsAmber,
    wlsSuccess,
    wlsDanger
  );

  TWebLabel = class(StdCtrls.TLabel)
  private
    FLabelStyle: TWebLabelStyle;
    procedure SetLabelStyle(const Value: TWebLabelStyle);
    procedure ApplyLabelStyle;
  protected
    procedure Loaded; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property LabelStyle: TWebLabelStyle read FLabelStyle write SetLabelStyle default wlsAuto;
    property Transparent default True;
  end;

procedure Register;

implementation

constructor TWebLabel.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Transparent := True;
  ShowAccelChar := False;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  FLabelStyle := wlsAuto;
end;

procedure TWebLabel.Loaded;
begin
  inherited Loaded;
  Font.Name := ObterNomeFonte;
  Transparent := True;
  ShowAccelChar := False;
  ApplyLabelStyle;
end;

procedure TWebLabel.SetLabelStyle(const Value: TWebLabelStyle);
begin
  if FLabelStyle <> Value then
  begin
    FLabelStyle := Value;
    ApplyLabelStyle;
    Invalidate;
  end;
end;

procedure TWebLabel.ApplyLabelStyle;
var
  N: string;
begin
  Font.Name := ObterNomeFonte;
  Transparent := True;

  case FLabelStyle of
    wlsCustom:
      Exit;
    wlsTitle:
      Font.Color := CLR_TXT_TITULO;
    wlsSubtitle, wlsMuted:
      Font.Color := CLR_TXT_MUTED;
    wlsBody:
      Font.Color := CLR_TXT_CORPO;
    wlsPrimary:
      Font.Color := CLR_PRIMARIA;
    wlsAmber:
      Font.Color := CLR_AMBER_DARK;
    wlsSuccess:
      Font.Color := CLR_SUCESSO;
    wlsDanger:
      Font.Color := CLR_PERIGO;
    wlsAuto:
      begin
        N := UpperCase(Name);
        if (N = 'LBLHEADERPREVIEW') or (N = 'LBLHEADERPROGRAM') or
           (N = 'LBLTEMPOVIDEO') or (N = 'LBLCLOCKSTUDIO') then
        begin
          { Mantem as cores de destaque do painel vMix (Branco / Verde LED) }
        end
        else if (Pos('ICONBIBLIA', N) > 0) or (Pos('TITULOBIBLIA', N) > 0) then
          Font.Color := CLR_AMBER_DARK
        else if (Pos('TITULO', N) > 0) and (Pos('SUB', N) = 0) and (Pos('TILE', N) = 0) then
          Font.Color := CLR_TXT_TITULO
        else if (Pos('SUB', N) > 0) or (Pos('DESC', N) > 0) or (Pos('PERFIL', N) > 0) then
          Font.Color := CLR_TXT_MUTED
        else if (Pos('TAGDEDICATORIA', N) > 0) or (Pos('ICONHINOS', N) > 0) or
                (Pos('TITULOHINOS', N) > 0) or (Pos('PREVIEW', N) > 0) then
          Font.Color := CLR_PRIMARIA;
      end;
  end;
end;

procedure Register;
begin
  RegisterComponents('Letras Web SaaS', [TWebLabel]);
end;

initialization
  if Classes.GetClass('TWebLabel') = nil then
    Classes.RegisterClass(TWebLabel);

end.
