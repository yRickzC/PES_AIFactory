# Update 0.133 — Jogo Web jogável em retrato

## Lacuna confirmada

A inspeção da página publicada em 390×844 mostrou o HUD de desktop espremido no topo, a barra de construção cortada depois de poucos botões, o mundo afastado demais e nenhum controle direcional visível. O jogo carrega sem erro JavaScript, mas essa tela não oferece uma partida mobile clara.

## Objetivo

Fazer o jogo Web funcionar como jogo touch em retrato: câmera próxima, comandos acessíveis, HUD legível e ações alcançáveis sem depender de teclas físicas.

## Escopo

1. Revisar a interface real em desktop 1280×720, mobile 390×844 e retrato estreito 320×568.
2. Exibir joystick virtual e ações de toque enquanto o dispositivo aceita toque; manter movimento, ataque/interação e construção disponíveis sem teclado.
3. Reorganizar status e ações de construção em retrato para não reduzir texto a poucos pixels nem cortar comandos. Usar navegação compacta/rolável ou páginas de ferramentas quando necessário.
4. Definir zoom mobile próximo ao jogador, independente do tamanho do mundo, sem quebrar o zoom e a escala configurável no desktop.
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

- [ ] Inspecionar os quatro tamanhos/orientações e reproduzir os defeitos observados na build publicada.
- [ ] Implementar os ajustes de escala e layout touch e cobri-los com regressões.
- [ ] Validar novamente a build local e a publicação após o workflow.
