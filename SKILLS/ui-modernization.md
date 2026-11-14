# Skill: Pacote de Componentes Visuais `LetrasWebSaaS.dpk` (Delphi 7 Component Palette)

## Objetivo
Padronizar e aplicar a identidade visual **Option 1: Modern SaaS Clean** (inspirada em *Tailwind CSS, Linear e Stripe*) diretamente pela **Paleta de Componentes do Delphi 7** (aba **`Letras Web SaaS`**), sem depender de units auxiliares de estilização procedural (`uTemaModerno.pas` foi 100% eliminada).

---

## 1. Pacote de Componentes `_DEPENDENCIAS\LetrasWebSaaS.dpk`

Todos os 10 componentes visuais estão registrados na paleta **`Letras Web SaaS`** do Delphi 7 através do pacote `_DEPENDENCIAS\LetrasWebSaaS.dpk`:

| Subpasta | Unit | Componente(s) na Paleta (`Letras Web SaaS`) | Propriedades Publicadas no Object Inspector |
|---|---|---|---|
| `_DEPENDENCIAS\WebButton\` | `uWebButton.pas` | `TWebButton` | `ButtonStyle` (`wbsPrimary`, `wbsSecondary`, `wbsDanger`, `wbsSuccess`, `wbsDark`, `wbsGhostBlue`), `CornerRadius` (default `8`). Contém também as constantes de cores `CLR_*`, `ObterNomeFonte`, `DrawSmoothRoundRect` e `CarregarImagemGdiPlus`. |
| `_DEPENDENCIAS\WebLabel\` | `uWebLabel.pas` | `TWebLabel` | `LabelStyle` (`wlsDefault`, `wlsTitle`, `wlsSectionHeader`, `wlsBadge`, `wlsMuted`), `Transparent` (default `True`). |
| `_DEPENDENCIAS\WebPanel\` | `uWebPanel.pas` | `TWebPanel` | `PanelRole` (`wprCard`, `wprHeader`, `wprToolbar`, `wprDedicatoria`, `wprFlat`), `CardBadge` (`wcbNone`, `wcbBlue`, `wcbAmber`, `wcbEmerald`, `wcbViolet`, `wcbSlate`), `CornerRadius` (default `12`). Desenha automaticamente molduras arredondadas (`6px` radius) ao redor de `TCustomEdit` filhos (`TWebEdit`, `TWebMemo`, `TWebIBEdit`, `TWebIBMemo`). |
| `_DEPENDENCIAS\WebInput\` | `uWebInput.pas` | `TWebEdit`, `TWebMemo`, `TWebComboBox`, `TWebIBEdit`, `TWebIBMemo` | Campos de entrada padrão e data-aware (IBObjects) com `BorderStyle := bsNone` (emoldurados pelo `TWebPanel` pai) e `TWebComboBox` com pintura flat e chevron `▾`. |
| `_DEPENDENCIAS\WebGrid\` | `uWebGrid.pas` | `TWebGrid` | Tabela de dados data-aware (`TIB_Grid` descendant) estilo Web Data Table: cabeçalho flat `#F1F5F9`, linhas zebradas (`#FFFFFF`/`#F8FAFC`), seleção de linha inteira uniforme (`#DBEAFE` com texto `#1E3A8A` e barra lateral `#2563EB`), pill badges automáticos e auto-expansão de colunas em 100% da largura. |
| `_DEPENDENCIAS\WebTabBar\` | `uWebTabBar.pas` | `TWebTabBar` | `PageControl: TPageControl`, `AllowCloseTabs: Boolean`, `OnTabClose`, `OnTabChange`. Sincroniza automaticamente em `Loaded` com o `TPageControl` vinculado, ocultando as abas nativas e exibindo abas modernas com indicador superior `#2563EB`. |

---

## 2. Instalação na Barra Superior do Delphi 7

Para instalar ou atualizar os componentes na barra superior (Component Palette) do Delphi 7:
1. Execute `_DEPENDENCIAS\Instalar_Pacote_Delphi7.bat` (compila `LetrasWebSaaS.dpk`, copia `.bpl`/`.dcp` para `Projects\Bpl` e registra o pacote e Search Paths no Registro do Delphi 7), **ou**
2. Abra `_DEPENDENCIAS\LetrasWebSaaS.dpk` no Delphi 7, clique em **Compile** e em seguida em **Install**.

---

## 3. Como Criar uma Nova Tela (`TForm`) no Delphi 7

Não é necessária nenhuma unit auxiliar para estilizar a tela:
1. No Form Designer, defina `Color := 16579320` (`#F8FAFC` / `CLR_APP_BG`) e `Font.Name := 'Inter'` (ou `'Segoe UI'`).
2. Na aba **`Letras Web SaaS`** da barra superior do Delphi 7, arraste diretamente para o formulário:
   - `TWebPanel` para cabeçalhos (`PanelRole := wprHeader`), barras de filtro (`wprToolbar`) ou cards (`wprCard`).
   - `TWebLabel` para títulos (`LabelStyle := wlsTitle`), cabeçalhos de seção (`wlsSectionHeader`) ou textos auxiliares (`wlsMuted`).
   - `TWebEdit`, `TWebMemo`, `TWebComboBox`, `TWebIBEdit`, `TWebIBMemo` dentro de um `TWebPanel` (o `TWebPanel` desenha a borda arredondada automaticamente ao redor dos inputs).
   - `TWebButton` configurando a cor desejada pela propriedade `ButtonStyle` no Object Inspector.
   - `TWebGrid` conectado ao `TIB_DataSource` para tabelas já formatadas no padrão Web Data Table.
   - `TWebTabBar` apontando sua propriedade `PageControl` para um `TPageControl` da tela.
