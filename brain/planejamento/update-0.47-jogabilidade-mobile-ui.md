# Update 0.47 — Jogabilidade mobile e leitura visual

## Objetivo

Atender à prioridade mais recente do usuário: tornar o jogo entendível e jogável na tela de toque e melhorar a leitura de mundo/objetos. O teclado permanece disponível no desktop, a interface de depuração fica separada da interface de jogo e a implementação respeita arquivos curtos.

## Origem e escolhas de escopo

O usuário pediu joystick virtual e ações de toque no mobile, inventário e interface compreensíveis, gráficos pixel art pequenos, árvores que ocupem mais área visual que o tronco e revisão de outros objetos que hoje são blocos sem leitura clara. Também pediu que arquivos de código e teste tenham no máximo 300–400 linhas. Esta prioridade substitui temporariamente a oficina da nave, agora planejada no Update 0.48.

O usuário enviou uma captura do protótipo como diagnóstico da HUD atual. Ainda não anexou imagens de referência da arte final; esta entrega usa paleta e silhuetas próprias e de baixo custo, sem copiar sprites de Pokémon. Novas referências visuais poderão ajustar as formas depois.

## Escopo fechado

### Estrutura

- Dividir o script de jogo e o smoke test atuais em componentes pequenos, sem mudar resultados do jogo nem formato de save.
- Manter cada arquivo de código/teste reestruturado entre 300 e 400 linhas no máximo; separar componentes por responsabilidade em vez de continuar crescendo o monólito.
- Manter o mesmo ponto de entrada em `main.tscn` e os exports Android, Web e Windows no workflow existente.

### Controles e interface de jogo

- No Android/tela touch, mostrar um joystick virtual à esquerda e botões de ação à direita; ajustar posição e tamanho à proporção e área segura da tela.
- Direção do joystick e botões virtuais acionam as mesmas ações de mover, interagir, atacar, esquivar e usar habilidade disponíveis no teclado. O jogador não precisa alcançar teclado físico.
- Exibir HUD de jogo compacto com vida, itens recolhidos, hotbar e indicação contextual da interação próxima.
- Abrir inventário compreensível que liste item e quantidade, com seleção direta para construção/craft já existente; não introduzir receitas novas neste pacote.
- Manter painel de debug opcional, fechado por padrão e acessível por tecla no desktop, sem cobrir o mundo durante o jogo normal.
- Conservar mouse/teclado no desktop e garantir que fechar qualquer painel retorne ao jogo sem movimento preso.

### Leitura visual

- Criar pequeno conjunto próprio de tiles/sprites pixel art 16×16 com paletas consistentes e variações derivadas do seed, sem gerar imagens nem sons.
- Dar silhueta e contraste distintos para grama, rocha/montanha, água e lava. Lava não pode ser confundida com montanha; detalhes e contornos ajudam a reconhecer recursos e construções.
- Desenhar árvores com copa de múltiplos tiles ou sprite maior que a célula do tronco. Só o tronco bloqueia movimento; o jogador pode passar atrás da copa, que é desenhada em camada de profundidade pelo Y do tronco.
- Aplicar o mesmo critério de legibilidade ao restante do cenário: forma, contorno e sombra além da cor plana, sem criar dezenas de itens ou assets.
- Usar ilustração provisória de baixo custo até o usuário fornecer referências visuais adicionais; deixar a paleta isolada para revisão futura.

## Tarefas

### Documentação

- [x] Promover toque, interface, arte legível e limite de arquivo a prioridade antes da nave modular.
- [x] Fazer o push documental revisado do Update 0.47 em `master`; Actions #109 passou.

### Produção

- [x] Dividir o código Godot e os testes atuais em arquivos pequenos e validar cenas, saves e chamadas de teste.
- [x] Criar controles touch reutilizáveis, joystick analógico virtual e botões de ação que disparem os mesmos métodos do teclado.
- [x] Montar HUD de jogo e inventário/hotbar com nomes, quantidades, seleção e retorno simples ao jogo.
- [x] Isolar o painel atual de depuração e torná-lo opcional.
- [x] Implementar tiles/sprites 16×16 para terreno e objetos prioritários, com árvores de copa ampla e colisão limitada ao tronco.
- [x] Rever escala, contraste, sorting e prompts em resoluções Android, Web e Windows.

### Verificação e entrega

- [x] Cobrir joystick analógico, botões touch, abertura/fechamento do inventário, atualização das contagens, coleta/construção e save/load.
- [x] Cobrir colisão no tronco, passagem pela área da copa, variação por seed e leitura distinta entre os terrenos.
- [x] Confirmar que cada arquivo `.gd` de código/teste reestruturado fica com até 400 linhas.
- [x] Rodar importação Godot, gameplay smoke e inicialização headless.
- [x] Atualizar Graphify após alterações de código; o grafo rastreado não precisou de mudanças.
- [x] Fazer o push de código em `master` e confirmar gameplay, exports Android/Web/Windows e Pages verdes (código `bac960d`, Actions #110).

## Critérios de saída

- O jogo inicia sem teclado físico e permite mover, interagir e atacar por toque no export Android.
- A quantidade visível no inventário acompanha o estado real e saves antigos continuam compatíveis.
- A interface padrão deixa o mundo visível; debug só aparece quando chamado.
- Copas são visivelmente maiores que os troncos, o personagem pode passar atrás delas e não atravessa os troncos.
- Água, lava, montanhas e grama têm padrões legíveis além de cores lisas; os elementos centrais usam pixel art 16×16 própria.
- Nenhum arquivo `.gd` de código/teste adicionado ou reestruturado no pacote excede 400 linhas.

## Referências consultadas

- [Godot InputEventScreenDrag](https://docs.godotengine.org/en/stable/classes/class_inputeventscreendrag.html) e [TouchScreenButton](https://docs.godotengine.org/en/stable/classes/class_touchscreenbutton.html): eventos de toque e botões de ação no engine.
- [Godotneers G.U.I.D.E. — Virtual Joysticks](https://github.com/godotneers/G.U.I.D.E/blob/f498b9dbc98911b5992c3de49955adcc469f842a/docs/_docs/usage/06_virtual_joysticks.md): joystick e botões como UI sobreposta em `CanvasLayer`, posicionados com anchors para diferentes telas.
- [Pixel Hearth — pixel art characters and objects](https://github.com/TheInkSpots/pixel-hearth-godot/blob/f61250912b8d903d282757d8eb9f778efe85a13f/doc/pixel_art_characters_objects.md): ícones 16×16 e pivô no centro inferior para ordenar objetos de alturas diferentes pelo Y do chão.
- [Brackenridge Farm — 2D world production plan](https://github.com/MilanRabrenovic/brackenridge-farm/blob/4b8e69fab31bca66a72e03a54ca1960ec8256171/docs/2D_WORLD_PRODUCTION_PLAN.md): copa sem colisão e footprint de colisão pequeno no tronco; o jogador passa sob a folhagem.

## Registro de execução

- Documentação publicada em `68a32ca`; Actions #109 passou.
- Implementação publicada em `bac960d`; Actions #110 passou em gameplay, exports Android/Web/Windows, uploads e deploy do GitHub Pages.
