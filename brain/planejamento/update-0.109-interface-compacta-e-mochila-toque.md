# Update 0.109 — Interface compacta e mochila ao toque

## Origem e inspeção

O 0.108 adicionou ajuste separado de tamanho dos botões táteis e ícones acessíveis na mochila. A suíte local passou com 43 verificações, e Actions `50624761709` publicou Android, Web e Windows e atualizou Pages.

Na auditoria visual da versão publicada, abri configurações e mochila em desktop 1280×720, mobile 390×844 e janela compacta 480×320. Não houve erro JavaScript. Em 480×320 os painéis ficaram reduzidos demais, embora o layout interno calcule espaço suficiente. Em 390×844 a mochila usa uma área pequena para seus slots. No inventário móvel, sem seleção ativa, a instrução ainda dizia “Clique e arraste · botão direito divide uma pilha”; o toque já permite escolher e mover entre slots, e o botão “Dividir” divide uma unidade.

Depois da primeira correção de escala publicada, a janela de 480×320 ficou legível, mas a janela da mochila cortou a grade e a hotbar abaixo da área visível; seu X também ficou parcialmente sob o botão de camada do jogo. O 0.109 passa a incluir rolagem para o conteúdo inteiro da mochila e uma largura compacta que mantém o X livre.

Na inspeção seguinte, confirmei que a navegação já usa ícones e que configurações já separa volume geral, música, efeitos, escala da interface, sensibilidade do joystick e tamanho dos botões táteis. Os ajustes têm persistência. Também encontrei controles do HUD, joystick e botões de ação ainda visíveis por trás das janelas; eles competem por espaço e deixam dois caminhos para fechar mochila/configurações. A continuação do 0.109 esconde o HUD de jogo enquanto um painel modal está aberto e deixa o botão de fechar de cada janela como controle visível.

Depois do deploy dessa correção, a nova inspeção visual encontrou mais um botão fora do `GameUI`: o atalho da Sala PvP permanece no canto superior direito e encosta no X em 480×320. O 0.109 também deve esconder esse atalho durante modais e restaurá-lo ao fechar.

A primeira tentativa de acompanhar a janela modal por processamento contínuo passou no teste isolado, mas a publicação continuou mostrando o atalho e aceitou abrir a Sala PvP sobre configurações. O ajuste final precisa propagar transições reais do `GameUI` por sinal e testar esse caminho integrado.

## Pesquisa e evidência

O navegador abriu uma busca no Google, que mostrou uma barreira automática de tráfego. As fontes primárias abaixo foram abertas diretamente:

- [Game Accessibility Guidelines — lista completa](https://gameaccessibilityguidelines.com/full-list/): recomenda controles simples e reconfiguráveis, interfaces redimensionáveis e reorganizáveis, acesso por um único método de entrada e volume separado para música/ambiente e efeitos.
- [Game Accessibility Guidelines — controles virtuais grandes e espaçados](https://gameaccessibilityguidelines.com/ensure-interactive-elements-virtual-controls-are-large-and-well-spaced-particularly-on-small-or-touch-screens/): indica 0,96 cm como mínimo recomendado para alvos de toque em telefones; distância entre alvos também importa.
- [Game Accessibility Guidelines — sensibilidade configurável](https://gameaccessibilityguidelines.com/include-an-option-to-adjust-the-sensitivity-of-controls/): a resposta precisa ser ajustável para diferentes jogadores e dispositivos.
- [Godot — Audio buses](https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html): buses independentes dão controle separado de música e efeitos.

Decisão deste pacote: preservar ferramentas familiares para arrastar e soltar, oferecer seleção por toque como alternativa, corrigir a instrução em cada tipo de entrada e dimensionar a interface pela área CSS real do navegador. Os rótulos ficam curtos; ícones de navegação mantêm nomes em tooltip.

## Objetivo

Deixar os painéis e alvos de toque legíveis em telas pequenas sem perder a mochila arrastável, a divisão de pilhas e os ajustes de áudio e controles já entregues.

## Escopo fechado

- Normalizar o fator de escala entre a resolução interna Godot e a área CSS do navegador, incluindo telas de alta densidade e janelas Web compactas.
- Ajustar o viewport dos painéis para que mochila e configurações usem a área útil em 1280×720, 390×844 e 480×320; manter controles dentro da tela e separados.
- Em tela compacta, liberar o X das janelas e permitir rolar o conteúdo completo da mochila até os slots e a hotbar.
- Mostrar instrução de toque quando o jogo usa toque e instrução de mouse no desktop; manter tooltips de item corretos nos dois modos.
- Ocultar status, atalhos, hotbar, joystick, ações e Sala PvP durante a mochila, configurações, ajuda, eventos ou diálogos modais; restaurar tudo ao fechar a janela.
- Confirmar seleção por toque, movimentação entre espaços, arrastar e soltar e divisão de pilha no inventário; preservar os ícones e valores configuráveis do 0.108.
- Não adicionar novas receitas, sistemas de áudio ou ações de jogo neste update.

## Tarefas

### Documentação

- [x] Registrar a inspeção real do 0.108 e a evidência de Actions.
- [x] Anotar recomendações das fontes de acessibilidade e a decisão de layout.
- [x] Publicar o plano antes de editar código.

### Produção

- [x] Calcular escala usando a área do navegador e a resolução interna, sem alterar janelas desktop que já correspondem ao viewport.
- [x] Corrigir instruções de mouse/toque e verificar as ações da mochila.
- [x] Ampliar testes de geometria, interação e configurações em tamanhos mínimo, padrão e máximo.
- [x] Cobrir em regressão que mochila/configurações escondem e restauram o HUD principal.
- [x] Propagar por sinal as transições modal e cobrir o fluxo integrado com o atalho PvP.

### Verificação e entrega

- [x] Executar a suíte local: as 43 verificações passaram.
- [x] Inspecionar a versão publicada em 1280×720, 390×844 com toque emulado e 480×320; as três páginas abriram sem erro JavaScript.
- [x] Ajustar a escala da interface até 135% e restaurar para 100%; os controles responderam e o reset foi confirmado visualmente.
- [x] Colher pedra por toque, abrir a mochila, mover a pilha por seleção de dois slots e abrir receitas; no desktop, arrastar a pilha para outro slot também funcionou.
- [x] Confirmar na build publicada que mochila/configurações escondem HUD e atalho PvP, inclusive no viewport 480×320.
- [x] Fazer exports Android, Web e Windows e confirmar Pages no Actions `50634743633`.
- [x] Atualizar a matriz de 1.0; registrar o próximo gap encontrado no teste com toque.

## Estado

Estável no código `256a1d0`; Actions `50634743633` passou smoke, exports Android/Web/Windows e deploy Pages. A página `https://yrickzc.github.io/PES_AIFactory/` foi aberta em desktop, toque móvel e compacto. O sinal modal esconde/restaura o HUD e a Sala PvP; clique no atalho enquanto mochila/configurações estavam abertas não abriu outro painel. Colheita, arraste desktop, movimentação por toque, receitas, ajuste/reset de escala e ausência de erros JavaScript foram conferidos. O teste também encontrou status truncado no topo do mobile e espaços de equipamento vazios sem ícones; esses gaps seguem no 0.110. A pesquisa de usabilidade e áudio está registrada acima com fontes primárias. O jogo continua abaixo da 1.0.
