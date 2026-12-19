# Update 0.50 — Interface mobile e leitura de jogo

## Objetivo

Deixar o jogo atual claro e jogável em celular pequeno e em desktop: mostrar sem dúvida como mover, colher, construir, abrir a mochila e lutar; impedir que a interface tape os próprios controles; melhorar a leitura de rocha/montanha e lava.

## Origem e escolhas de escopo

O usuário relatou que não sabe como jogar, não encontra o inventário e não entende o cenário. A imagem enviada identifica a build como 0.44. Desde então, o Update 0.47 já entregou joystick analógico, botões touch, mochila/hotbar, painel de debug recolhido, sprites pixel art 16×16 e árvore maior que um tile com colisão no tronco. Essa base será tratada como existente. Este update fecha os problemas de leitura e encaixe que ainda aparecem na experiência; não reimplementa os recursos já entregues.

Não gerar imagens nem sons. Usar as texturas 16×16 feitas no projeto e ajustar a UI/cena existente. Não mexer no save, na lógica de fábrica ou na progressão. Todo `.gd` novo ou alterado fica abaixo de 400 linhas.

## Escopo fechado

- Ajustar o layout de toque para retrato 320×480 e paisagem 480×320: joystick à esquerda, ações à direita, mochila e status sempre localizáveis, hotbar utilizável, margens seguras e nenhuma sobreposição de controles.
- Reorganizar os botões da hotbar para caber em largura pequena e deixar evidente qual ferramenta/construção está selecionada. Manter clique/toque no mundo para colher, interagir e posicionar.
- Mostrar uma instrução curta e dispensável para o primeiro minuto, incluindo movimento, toque no mundo, mochila e construção. Manter o painel de debug oculto na partida e acessível por atalho no desktop.
- Melhorar o contraste dos tiles de rocha/montanha e lava: silhuetas e padrões 16×16 imediatamente distintos, cores coerentes com os biomas e grade do mapa discreta durante o jogo normal.
- Preservar as copas de árvores sobre vários tiles, profundidade pelo tronco e passagem por trás da copa; só corrigir se a verificação da implementação atual revelar regressão.
- Testar o joystick com toque/mouse, soltar o movimento ao retirar o dedo, abrir/fechar a mochila, selecionar construção e agir no mundo em telas retrato/paisagem e desktop.

## Regras de implementação

- Reutilizar os caminhos de input já conectados ao teclado e as ações do mundo.
- Separar cálculo de layout ou controles em módulo próprio caso `game_ui.gd` se aproxime de 400 linhas.
- Não adicionar receitas, itens ou mecânicas de progressão neste update.
- Manter os exports Android, Web e Windows e o deploy Pages no workflow existente.

## Tarefas

### Documentação

- [x] Conferir o plano 0.47 e registrar quais componentes já existem para não duplicar joystick, mochila, arte ou árvores.
- [x] Registrar a crítica do usuário, a imagem 0.44 e os problemas corretivos de 0.50.
- [x] Publicar a documentação de 0.50 em `master` antes da implementação.

### Produção

- [x] Reorganizar os controles touch e a hotbar com layout adaptável para telas pequenas, sem áreas sobrepostas.
- [x] Deixar mochila, seleção de construção e primeiro passo de jogo mais fáceis de identificar.
- [x] Manter o painel longo de debug recolhido e tornar a ajuda curta, útil e dispensável.
- [x] Refinar tiles 16×16 de rocha/montanha e lava; reduzir linhas de grade que confundem o terreno.
- [x] Confirmar a árvore 64×64, copa em profundidade e colisão apenas no tronco; não repetir trabalho se continuar correto.
- [x] Atualizar o número de versão mostrado somente no painel opcional de debug para 0.50.
- [x] Manter scripts e testes `.gd` em até 400 linhas.

### Verificação e entrega

- [x] Cobrir layout sem sobreposição em 320×480, 480×320 e 1280×720; botões críticos dentro dos limites visíveis.
- [x] Cobrir ações touch/desktop, mochila, hotbar, ajuda e liberação do joystick.
- [x] Confirmar diferença visual de lava/rocha e leitura do tile em pixel art 16×16; confirmar copa/colisão da árvore.
- [x] Rodar importação Godot, gameplay smoke em 320×480 e 480×320, inicialização headless 1280×720 e `graphify update .`.
- [x] Fazer o segundo push de código em `master` (`59f030a`).
- [x] Confirmar Actions #117: gameplay, exports Android/Web/Windows e Pages verdes.

## Critérios de saída

- Uma pessoa consegue mover, colher, abrir a mochila e construir sem ler o painel de debug ou depender de teclado no celular.
- Controles, mochila, hotbar e texto de orientação não se sobrepõem em retrato ou paisagem; todas as ações principais têm área de toque alcançável.
- O joystick deixa o jogador parado ao encerrar o toque; toque nos controles não atravessa para o mundo.
- Rocha/montanha não se parece com lava; os dois terrenos têm padrões 16×16 reconhecíveis sem grade forte cobrindo o mapa.
- A árvore continua visualmente maior que o tile e permite passar atrás da copa.
- Todos os scripts e testes alterados têm até 400 linhas; workflow e deploy passam.

## Registro de execução

- Plano publicado em `5367cff`; Actions #116 passou em gameplay, Android, Web, Windows e Pages. O Update 0.47 já havia entregue os recursos básicos de joystick, inventário/hotbar, debug opcional, pixel art 16×16 e copa ampliada; 0.50 trata da legibilidade e ergonomia restantes.
- Gameplay completo passa em viewport 320×480 e 480×320; layout também cobre 1280×720. Os testes exercitam joystick/toque de ações, mochila, Ajuda, hotbar, pausa em painéis e diferença de textura lava/rocha 16×16.
- Importação Godot, smoke desktop headless e `graphify update .` passam; todos os `.gd` alterados ficam em até 400 linhas.
- Código publicado em `59f030a`; Actions #117 passou gameplay, exports Android/Web/Windows e deploy em Pages. Update 0.50 está estável.
