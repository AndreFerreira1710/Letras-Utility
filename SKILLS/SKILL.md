---
name: letras-utility-standards
description: Catálogo unificado de skills e diretrizes de desenvolvimento para o projeto Letras Utility (Delphi 7 + Firebird 2.5).
---

# Catálogo de Skills e Padrões de Projeto - Letras Utility

Todas as diretrizes e padrões oficiais do projeto estão organizados nesta pasta:

1. [**Padronização IBO (IB Objects)**](file:///d:/Projects/Letras%20Utility/SKILLS/ibo-standardization.md)
   - Conexão mestre única via `dmDados.cnMestre` e `dmDados.IB_Transaction1`.
   - Configuração declarativa nos componentes DFM (`FieldsDisplayLabel`, `FieldsDisplayWidth`, `FieldsVisible`, `KeyLinks`, `KeyRelation`, `GeneratorLinks`, `RequestLive`).
   - Eliminação de código procedural no `FormShow`.

2. [**Modernização Visual e Estilos Web (UI/UX)**](file:///d:/Projects/Letras%20Utility/SKILLS/ui-modernization.md)
   - Tema oficial adotado: **Modern SaaS Clean** (estética Tailwind / Linear / Stripe).
   - Tipografia oficial: **Fonte Inter** (carregamento dinâmico via `AddFontResourceEx` a partir da pasta `FONTS\`).
   - Paleta de cores: Fundo Slate 50 (`#F8FAFC`), Cards brancos com bordas suaves (`#E2E8F0`), Azul Royal primário (`#2563EB`).
   - Abas estilo navegador moderno via `uAbas.pas` com botão `[x]` e atalho `Ctrl+W`.
   - Tabelas e grids (`TIB_Grid`) estilizados via `uTemaModerno.pas` com cabeçalho limpo, altura de linha confortável e destaque translúcido na linha selecionada (`CurrentRowColor`).
