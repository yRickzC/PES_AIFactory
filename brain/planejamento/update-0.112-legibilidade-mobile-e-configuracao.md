# Update 0.112 — Legibilidade mobile e configuração

## Origem

Na revisão manual da página publicada em 320×568, 390×844, 480×320 e desktop 1280×720, ícones e controles estavam presentes, mas textos do HUD, da barra de construção e das ações perdiam leitura no retrato estreito. As configurações de áudio separado, escala da interface, sensibilidade do joystick e tamanho dos botões já existem e persistem; a próxima revisão deve provar que são legíveis e fáceis de ajustar durante uma partida.

## Pesquisa de usabilidade

- [Game Accessibility Guidelines — lista completa](https://gameaccessibilityguidelines.com/full-list/) recomenda controles virtuais grandes e espaçados, interface redimensionável, ajuste de sensibilidade, controles independentes para música e efeitos, ajuda contextual e informação reforçada visualmente.
- [Nielsen Norman Group — Icon Usability](https://www.nngroup.com/articles/icon-usability/) recomenda consistência e rótulos ou ajuda quando um ícone não tem significado óbvio. A aplicação será ícone + nome curto para ações de jogo; tooltips e ajuda mantêm o significado completo.
- A inspeção confirma ícones na navegação, mochila em grade arrastável e configurações de áudio/UI/toque. O gap é a leitura em retrato estreito, não a falta desses recursos.

## Objetivo

Fazer o jogador identificar a vida, o próximo passo e as ações principais sem decifrar texto miúdo; permitir ajustar tamanho de UI, botões, joystick e volumes sem sair do fluxo de jogo.

## Escopo

- Em retrato touch abaixo de 360 px, reorganizar navegação em um bloco 2×2 e reservar largura real para o status e a dica de ação; preservar a faixa única em touch largo, desktop e landscape compacto.
- Aumentar a tipografia touch do HUD, da barra de construção, das ações e dos rótulos de configuração; manter ícones, nomes curtos e tooltips em ações ambíguas.
- Fazer a barra de construção usar botões de toque de pelo menos 44 px, com largura suficiente para distinguir os nomes curtos e rolagem horizontal.
- Garantir que a aba de receitas da mochila mostre a lista vertical inteira e botões de fabricação utilizáveis; a inspeção publicada mostrou que a lista tinha zero altura e só a prévia da receita selecionada aparecia.
- Em retrato touch estreito, manter o cabeçalho, equipamento, fabricação e a grade da mochila dentro da largura útil; o smoke publicado em 320×568 encontrou conteúdo horizontal cortado na janela de inventário.
- Manter botões de navegação com pelo menos 44×44 px, ações touch com altura mínima de 44 px e sliders/reset com alvos touch de 44 px.
- Validar que escala da interface e tamanho de botões mudam a apresentação em tempo real, que sensibilidade e volumes têm resposta e que os valores sobrevivem ao fechar/reabrir configurações.
- Exercitar o começo de uma sessão: colher recurso, selecionar e posicionar construção, abrir/fechar mochila e configurações; confirmar que o estado principal não fica escondido pelo HUD.
- Não remover rótulos úteis, não alterar progressão, receitas, salvamento ou regras de combate.

## Tarefas

### Documentação

- [x] Registrar os achados da revisão em 320×568 e a pesquisa de diretrizes.
- [x] Publicar este plano antes de editar código.

### Produção

- [x] Ajustar a disposição dos quatro ícones de navegação no retrato estreito e a largura da placa de estado.
- [x] Aumentar tipografia e alvos da barra de construção, HUD, ações e controles de configuração.
- [x] Preservar tooltip/ajuda e nomes curtos onde só o ícone não explica a ação.
- [x] Corrigir a área rolável da lista de receitas, mantendo as 19 receitas e botões de fabricação.
- [ ] Reorganizar cabeçalho e resumo da mochila em 320/360 px; empilhar equipamento e prévia de fabricação para preservar os 36 slots e os controles de fechar/receitas.
- [x] Acrescentar regressão para 320×568, 360×640, 390×844 e 480×320, incluindo limites e não sobreposição.
- [x] Confirmar ajuste ao vivo de escala da interface, tamanho dos botões, joystick e áudio persistente.

### Verificação e entrega

- [x] Rodar a suíte local e executar `graphify update .`.
- [ ] Usar a versão Web publicada como jogador nos quatro tamanhos; abrir mochila/opções, percorrer a lista de receitas, testar colheita e fechar painéis sem corte ou rolagem horizontal.
- [ ] Confirmar gameplay smoke, Android, Web, Windows e Pages no Actions, sem erros JavaScript.
- [ ] Registrar screenshots e achados sem versionar capturas geradas.

## Critério para passar

No retrato estreito os quatro atalhos do topo têm alvos de 44×44 px, o status e os rótulos cabem sem corte, e a navegação não disputa o espaço do HUD. Os ajustes de áudio, escala, joystick e botões são encontráveis, operáveis por toque e persistentes. A versão fecha depois da suíte, dos exports e da inspeção visual da página publicada.

## Registro local

Implementado localmente: o retrato abaixo de 360 px usa duas linhas de atalhos e uma placa de estado mais larga; HUD, ações, barra de construção e configurações têm tipografia maior, com alvos de construção de 72×44 px. A inspeção de 0.112 achou que a aba de receitas mostrava a prévia, mas não a lista; a página agora preenche o espaço vertical e rola os 19 itens com seus botões. A suíte completa atualizada passou os 46 grupos. A inspeção Web publicada após essa correção e o Actions estão pendentes. O export Web local não está disponível porque esta máquina não tem os templates de exportação Godot 4.7.2.

A primeira execução do Actions `50646002770` passou pelos grupos 1–45 e parou no grupo 46 porque o teste comparava exatamente um `float` do slider no Godot 4.4.1. A asserção passou a usar tolerância numérica; a verificação isolada 0.112 passou localmente. No teste publicado com emulação touch, o retrato 320×568 revelou que a janela da mochila ainda expande além da largura e corta controles e slots; a correção entra neste mesmo update antes de fechar o 0.112.
