# Roteiro de teste do take (Matérias Separadas)

Rodar antes e depois de cada etapa da separação do motor de take (`uFormMaterias.pas` → `uMateriaTake.pas`).
Marcar cada item como OK ou anotar o que mudou. Se algo mudar de comportamento, a etapa volta antes de seguir.

Preparação: uma lista com pelo menos 1 vídeo local, 1 vídeo na rede (pasta compartilhada), 1 imagem, 1 Web Browser com vídeo, 1 captura (câmera ou NDI) e 1 áudio. Telão em um segundo monitor, se houver.

## Take básico
1. **Cut**: vídeo no Preview → Cut. Vai para o Program na hora, toca do ponto do Preview, o Preview continua com o mesmo item.
2. **Fade**: outro item no Preview → Fade. Transição suave, áudio cruza (com "Fade áudio" marcado), o Program mostra o item novo.
3. **Matéria certa**: clique em um item da lista sem mandar para o Preview e dê Cut. Deve ir o item do **Preview**, não o selecionado na lista.
4. **Duplo clique / Enter** na lista: manda o item para o Program pelo mesmo caminho do Cut.

## T-Bar
5. Arraste a T-Bar de 0 até 100: a transição acompanha a barra, os volumes cruzam, no fim o Preview vira Program.
6. Arraste até a metade e volte a 0: o Program original fica, sem pulo de imagem nem de áudio.
7. Faça um segundo take pela T-Bar (sentido invertido): funciona igual.
8. Durante a T-Bar parcial, clique em Cut: a T-Bar zera e o Cut acontece normalmente.

## FTB
9. FTB liga: fade para preto e áudio desce. FTB desliga: volta imagem e áudio no volume anterior.

## Tipos de conteúdo
10. Imagem, Web Browser (com vídeo tocando) e captura: Cut e Fade funcionam e o monitor do Program mostra o conteúdo.
11. **Rede**: vídeo da rede que ainda não está no cache → Cut. Não congela; aparece o aviso de take pendente e o take acontece quando o cache termina (ou expira após 20 s).

## Saída
12. Com vídeo tocando no telão, desligue o fullscreen (botão e Esc): continua no monitor do Program sem voltar o vídeo. Ligue de novo: volta ao telão do mesmo ponto.
13. Espelho do Program: o monitor do Program acompanha o telão sem travar a interface.

## Automação e comandos
14. **Auto-next / playlist**: ao terminar um vídeo com auto-next, entra o próximo item sozinho.
15. **Comando remoto** (celular/web): Cut e transição pelo controle remoto funcionam e o estado na tela remota acompanha.

## Fechamento
16. Feche o programa com algo no ar: fecha sem travar e sem erro.
