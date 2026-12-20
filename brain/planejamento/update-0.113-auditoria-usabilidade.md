# Update 0.113 — auditoria de usabilidade e mochila touch

## Objetivo

Conferir o jogo como jogador em desktop, celular e tela compacta, aplicando referências públicas de usabilidade. Corrigir a mochila que escapava da tela em 320×568 e validar a escala máxima. A prioridade segue sendo leitura imediata: ícones reconhecíveis, alvos confortáveis, pouco texto permanente e dicas curtas quando o símbolo precisar de contexto.

## Pesquisa consultada

- [Game Accessibility Guidelines — Full list](https://gameaccessibilityguidelines.com/full-list/): controles virtuais grandes e espaçados, interface redimensionável, navegação pelos mesmos modos de entrada e volumes separados para música e efeitos.
- [Nielsen Norman Group — Icon Usability](https://www.nngroup.com/articles/icon-usability/): ícones economizam espaço, mas a familiaridade varia; símbolos convencionais, tooltip e rótulo curto ajudam a evitar ambiguidade.
- [Android Developers — Accessibility](https://developer.android.com/guide/topics/ui/accessibility/apps#touch-targets): recomenda área de toque de pelo menos 48 dp.
- [Xbox Accessibility Guideline 112](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/112): texto e interface devem crescer sem cortar conteúdo nem impor rolagem horizontal; controles devem funcionar em mais de um modo de entrada.

Aplicação ao projeto: manter ícones nos botões frequentes; fornecer tooltip/ajuda para descobrir o significado; deixar o nome longo para tooltip; não converter ações desconhecidas em ícone sem pista. Manter volumes Master/Music/SFX, escala da UI, sensibilidade do joystick e tamanho independente dos botões táteis já existentes e persistentes. Não duplicar essas configurações.

## Achado da revisão do jogo

Em 320×568, a janela da mochila passava da borda direita. A inspeção localizou a causa: a mochila construía a grade de nove colunas antes de receber a largura disponível do layout. Em escala de UI alta, a grade inicial mantinha um mínimo maior que a janela.

## Implementação

- Informar a largura disponível antes de montar a grade e calcular colunas de acordo com a janela.
- Usar slots de pelo menos 48 px em touch; em 320 px e escala de 140%, reflow para três colunas sem corte.
- Refluir a hotbar dentro da mochila touch, preservando slots visíveis e arraste/seleção por toque.
- Manter nove colunas no desktop e ações de receita compactas em layouts estreitos.
- Aumentar alvos dos botões de navegação e ações touch para 48 px.
- Manter as preferências de áudio, escala, joystick e tamanho tátil acessíveis e persistentes.

## Critérios de aceite

- Mochila e configurações cabem em retrato 320×568, inclusive com escala de UI em 140%; nenhum painel ou botão sai do viewport.
- Slots e controles de toque têm pelo menos 48 px nas telas estreitas; a mochila reflui sem perder drag-and-drop ou seleção por toque.
- Mochila preserva nove colunas em desktop; receitas continuam legíveis e roláveis em retrato e em 480×320 landscape.
- Master, Music e SFX podem ser alterados separadamente; escala da interface, sensibilidade do joystick e tamanho dos botões podem ser ajustados e persistem ao reiniciar.
- Testar desktop 1280×720, retrato 320×568 e 390×844, landscape 480×320 e escala máxima; abrir mochila e configurações e verificar ausência de erro JavaScript.
- Suíte completa local deve passar. A estabilidade publicada depende também dos exports e Pages do Actions.

## Estado da entrega

Concluído e estável no commit 47f0a4f. A suíte completa local passou; o Actions 50660128419 passou gameplay smoke, exports Android/Web/Windows e deploy Pages. Na Web publicada, inventário e configurações foram abertos em 320×568, 390×844, 480×320 e 1280×720. Em 320×568 a escala máxima de 140% mantém mochila e configurações dentro do viewport. Não houve erros JavaScript.
