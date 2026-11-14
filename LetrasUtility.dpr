program LetrasUtility;

{$APPTYPE GUI}

uses
  Windows,
  SysUtils,
  Forms,
  Controls,
  uCriptografia in 'uCriptografia.pas',
  uDirectShowPlayer in 'uDirectShowPlayer.pas',
  udmDados in 'udmDados.pas' {dmDados: TDataModule},
  uFormLogin in 'uFormLogin.pas' {FormLogin},
  uFormPrincipal in 'uFormPrincipal.pas' {FormPrincipal},
  uFormHinos in 'uFormHinos.pas' {FormHinos},
  uFormBibliaMens in 'uFormBibliaMens.pas' {FormBibliaMens},
  uFormEditorBiblia in 'uFormEditorBiblia.pas' {FormEditorBiblia},
  uFormGeradorHino in 'uFormGeradorHino.pas' {FormGeradorHino},
  uFormBuscaLetraWeb in 'uFormBuscaLetraWeb.pas' {FormBuscaLetraWeb},
  uFormMaterias in 'uFormMaterias.pas' {FormMaterias},
  uFormExibicao in 'uFormExibicao.pas' {FormExibicao},
  uFormDestaques in 'uFormDestaques.pas' {FormDestaques},
  uFormCadDestaque in 'uFormCadDestaque.pas' {FormCadDestaque},
  uFormSnippetsCultos in 'uFormSnippetsCultos.pas' {FormSnippetsCultos},
  uFormConfiguracoes in 'uFormConfiguracoes.pas' {FormConfiguracoes},
  uWebIcons in '_DEPENDENCIAS\WebButton\uWebIcons.pas',
  uWebButton in '_DEPENDENCIAS\WebButton\uWebButton.pas',
  uWebLabel in '_DEPENDENCIAS\WebLabel\uWebLabel.pas',
  uWebPanel in '_DEPENDENCIAS\WebPanel\uWebPanel.pas',
  uWebTabBar in '_DEPENDENCIAS\WebTabBar\uWebTabBar.pas',
  uWebGrid in '_DEPENDENCIAS\WebGrid\uWebGrid.pas',
  uWebListBox in '_DEPENDENCIAS\WebGrid\uWebListBox.pas',
  uWebCheckListBox in '_DEPENDENCIAS\WebGrid\uWebCheckListBox.pas',
  uWebIBDate in '_DEPENDENCIAS\WebInput\uWebIBDate.pas',
  uWebInput in '_DEPENDENCIAS\WebInput\uWebInput.pas',
  uWebToggle in '_DEPENDENCIAS\WebInput\uWebToggle.pas',
  uWebTrackBar in '_DEPENDENCIAS\WebInput\uWebTrackBar.pas',
  uWebRadioGroup in '_DEPENDENCIAS\WebInput\uWebRadioGroup.pas',
  uAbas in 'uAbas.pas',
  uTransicao in 'uTransicao.pas',
  uFormAguarde in 'uFormAguarde.pas',
  uWebDialog in 'uWebDialog.pas',
  uFormImpressaoHino in 'uFormImpressaoHino.pas' {FormImpressaoHino},
  uHinoSlideEngine in 'uHinoSlideEngine.pas',
  uFormApresentadorHino in 'uFormApresentadorHino.pas' {FormApresentadorHino},
  uFormEditorHino in 'uFormEditorHino.pas' {FormEditorHino},
  uAtualizaRelease in 'uAtualizaRelease.pas',
  uImportadorMensagens in 'uImportadorMensagens.pas',
  uFormSelecaoParagrafosMsg in 'uFormSelecaoParagrafosMsg.pas' {FormSelecaoParagrafosMsg},
  uFormFiltroHinariosDtSearch in 'uFormFiltroHinariosDtSearch.pas' {FormFiltroHinariosDtSearch},
  uDestaquesCst in 'uDestaquesCst.pas' {FDestaquesCst},
  uVMixContracts in 'uVMixContracts.pas',
  uAudioMixer in 'uAudioMixer.pas',
  uCaptureDevice in 'uCaptureDevice.pas',
  uGtTitler in 'uGtTitler.pas',
  uStreamRecorder in 'uStreamRecorder.pas',
  uNdiOmtBridge in 'uNdiOmtBridge.pas',
  uWebController in 'uWebController.pas',
  uShortcutsMidi in 'uShortcutsMidi.pas',
  uPtzControl in 'uPtzControl.pas',
  uVMixDialogs in 'uVMixDialogs.pas',
  uProjectionManager in 'uProjectionManager.pas',
  uTextoUtils in 'uTextoUtils.pas',
  uDtSearchEngine in 'uDtSearchEngine.pas',
  uHinoParser in 'uHinoParser.pas',
  uFormAgendaCulto in 'uFormAgendaCulto.pas' {FormAgendaCulto};

{$R *.res}

var
  LoginOk: Boolean;
begin
  Application.Initialize;
  Application.Title := 'Letras Utility - Somente Crer';
  Application.CreateForm(TdmDados, dmDados);
  FormLogin := TFormLogin.Create(nil);
  try
    LoginOk := (FormLogin.ShowModal = mrOk);
  finally
    FreeAndNil(FormLogin);
  end;

  if LoginOk then
  begin
    // Releases ja foram verificadas em ConectarBanco antes do login; garante datasets operacionais abertos
    if (dmDados <> nil) and dmDados.cnMestre.Connected then
      dmDados.AbrirDatasetsOperacionais;

    Application.CreateForm(TFormPrincipal, FormPrincipal);
    Application.Run;
  end;
end.
