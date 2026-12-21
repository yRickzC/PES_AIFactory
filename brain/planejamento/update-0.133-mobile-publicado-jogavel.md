# Update 0.133 — Jogo Web jogável em retrato

## Lacuna confirmada

A primeira captura em 390×844 não ativou emulação touch; por isso, a ausência do joystick nela era um falso alarme. Com touch emulado, o joystick aparece. A revisão correta mostrou o estado que precisava de ajuste: os cinco atalhos do topo deixam só 100 px para o status em retrato, os rótulos e ícones das ações espremem o painel no canto e a câmera deixa o personagem pequeno na tela.

## Objetivo

Fazer o jogo Web funcionar como jogo touch em retrato: câmera próxima, comandos acessíveis, HUD legível e ações alcançáveis sem depender de teclas físicas.

## Escopo

1. Revisar a interface real em desktop 1280×720, mobile 390×844 e retrato estreito 320×568.
2. Detectar toque no Web por pontos de toque e ponteiro coarse, além dos recursos mobile nativos. Manter joystick e ações disponíveis sem teclado.
3. Reorganizar os atalhos superiores em duas colunas nos retratos estreitos, liberando largura para o status. Usar ícones com dicas de ação no painel de combate.
4. Aproximar a câmera touch em 20%, sem alterar zoom e escala do desktop.
5. Verificar inventário, mochila, configurações, ajuda e menus de contexto em retrato e paisagem; manter drag-and-drop e alvos touch confortáveis.
6. Adicionar regressões para visibilidade dos controles, limites do HUD, escala da câmera e abertura das janelas em diferentes viewports.
7. Manter cada script GDScript alterado com até 400 linhas; atualizar Graphify após a implementação.

## Critérios de saída

- Em 390×844 e 320×568, o jogador, a hotbar, joystick e ações principais são visíveis e utilizáveis, sem sobreposição que esconda o estado do jogo.
- A barra de construção permite alcançar cada categoria e ferramenta sem teclas de desktop.
- O mapa mantém escala próxima do personagem e não mostra uma fração excessiva do planeta.
- Inventário, configurações e ajuda abrem, permanecem dentro da tela e podem ser fechados com controles touch.
- Testes locais e Actions passam; Android, Web e Windows exportam; as páginas do jogo e da wiki publicadas respondem HTTP 200 e são revisadas visualmente.

## Registro de execução

- [x] Inspecionar a página publicada com Playwright em touch real emulado nos retratos 390×844, 320×568 e paisagem 844×390; confirmar joystick e reproduzir HUD estreito, ações apertadas e escala distante.
- [x] Implementar detecção touch no Web, atalhos superiores em duas colunas, ações somente com ícones, zoom mobile 20% maior e bootstrap de HUD separado para manter `game_module_17.gd` abaixo de 400 linhas.
- [x] As 63 verificações locais passaram; layout e alvos foram cobertos em 320×568 e 390×844.
- [x] Actions `50813966530` passou as 63 verificações, exportou Android/Web/Windows e publicou Pages.
- [x] A página `/jogo/` foi revisada em 1280×720, 390×844 e 320×568. O canvas abriu em todos os tamanhos e o navegador não registrou erros JavaScript.
