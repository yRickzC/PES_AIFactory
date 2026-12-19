# Update 0.54 — Inventário, painel de desenvolvedor e biomas V2

## Origem e pesquisa

- O usuário pediu que o painel de dados deixe de aparecer no jogo normal e seja alternado por F3 somente no desktop; celular não mostra o painel.
- O inventário precisa ser uma grade interativa como a de Minecraft: mover, trocar, dividir e combinar pilhas arrastando os itens. Uma lista simples não atende.
- Também pediu câmera mais próxima, transição de biomas menos abrupta com temperatura, personagem legível em pixel art e uma UI mais clara. A paleta atual das texturas deve continuar como base.
- A instrução “não quero a animação” fica registrada como: sem animações cosméticas novas de interface ou do personagem. O mapa orbital do 0.53 também fica sem marcadores móveis de cargueiros.

### Referências públicas consultadas

- [Minecraft Wiki — Inventory](https://minecraft.wiki/w/Inventory): referência de estrutura com personagem/equipamento, grade, crafting e hotbar. A página descreve arrastar pilhas com o botão esquerdo para distribuir quantidades e com o direito para colocar uma unidade por slot; teclas numéricas trocam slots com a hotbar. [Imagem do inventário](https://minecraft.wiki/images/thumb/Inventory.png/350px-Inventory.png).
- [Minecraft Wiki — Biome](https://minecraft.wiki/w/Biome): trata bioma como região com temperatura e umidade próprias e separação de ambientes como floresta, deserto e oceano; a classificação é determinada na geração do mundo.
- [Red Blob Games — Making maps with noise functions](https://www.redblobgames.com/maps/terrain-from-noise/): tutorial de geração usando campos independentes de elevação e umidade; a seção de clima deriva temperatura de altitude e latitude e compara mapas de classificação discreta com gradientes suaves. [Mapa discreto](https://www.redblobgames.com/maps/terrain-from-noise/images/biome-lookup-discrete.png) e [mapa suave](https://www.redblobgames.com/maps/terrain-from-noise/images/biome-lookup-smooth.png).
- [Pixel Joint Forum — The Pixel Art Tutorial](https://pixeljoint.com/forum/forum_posts.asp?TID=11299) e [Derek Yu — Pixel Art Tutorial: Basics](https://www.derekyu.com/makegames/pixelart.html): referências para construir formas legíveis com poucos pixels, silhueta, volume, paleta limitada e contorno seletivo.
- [Bulbapedia — Brendan (game)](https://bulbapedia.bulbagarden.net/wiki/Brendan_(game)) e [sprite sheet de Pokémon Emerald](https://archives.bulbagarden.net/media/upload/e/e6/Spr_E_Brendan.png): exemplo visual de personagem pequeno com cabeça, roupa, braços e pernas distinguíveis. Serve como referência de leitura e proporção, sem reutilizar o sprite no jogo.
- [Godot — Control](https://docs.godotengine.org/en/stable/classes/class_control.html): documenta `_get_drag_data`, `_can_drop_data` e `_drop_data` para a interação de arrastar e soltar em controles.

As capturas de inventário, mapas de bioma discreto/suave e sprite de Emerald foram abertas e inspecionadas durante a pesquisa. Não gerar nem importar arte protegida para o produto; usar os links como referência visual.

## Objetivo

Fazer a tela normal do jogo mostrar somente as informações necessárias para jogar. Melhorar o inventário por slots e a leitura do personagem e do terreno, preservando compatibilidade com desktop, web e touch.

## Escopo fechado

- Deixar o painel de desenvolvedor fechado por padrão e alterná-lo com F3 apenas em desktop. O conteúdo pode incluir seed, coordenadas, camada, bioma, relógio e dados técnicos já existentes.
- Não criar painel de debug em celular. A tecla F3 não deve abrir nem deixar resíduos de UI em touch.
- Substituir a lista por uma mochila com grade de nove colunas, hotbar de nove slots e painel de personagem/equipamento. A grade pode rolar para acomodar o catálogo sem cortar a busca por itens.
- Permitir selecionar, arrastar, soltar, trocar e combinar pilhas. No desktop, suportar divisão de pilha, distribuição por vários slots e atalho de troca com a hotbar. No touch, permitir tocar para pegar/soltar e arrastar; oferecer um controle visível para dividir pilhas sem depender de botão direito.
- Manter as quantidades agregadas usadas por receitas e construções como fonte da verdade, espelhando-as nas pilhas visuais. Salvar a ordem/divisão de slots para preservar o arranjo do jogador; separar os botões de construção/crafting da mochila se ocuparem a hotbar atual.
- Melhorar contraste, espaçamento, contagem de itens e realce do slot selecionado. Usar ícones/texturas pixel art existentes quando disponíveis e manter adaptação para tela estreita.
- Aproximar a câmera do jogador mantendo o ponto de ancoragem no personagem e sem esconder avisos ou controles móveis.
- Criar a geração de biomas V2 com campos determinísticos de temperatura e umidade, combinados com altitude. A temperatura deve partir do clima do planeta e variar com altitude e posição; a umidade pode variar independentemente para que desertos, florestas e regiões frias não virem faixas rígidas.
- Suavizar fronteiras de grama, areia e terreno seco com valores de transição e detalhes de borda. Usar o bioma de maior peso para recursos, clima e fauna, evitando que a suavização mude a lógica das jazidas existentes.
- Refazer o jogador como personagem pixel art estático, com cabeça, tronco, braços e pernas legíveis, silhueta própria e escala coerente com os tiles. Manter a direção de cores já aprovada; não usar uma bola como corpo.
- Não adicionar animações cosméticas à UI ou ao sprite neste update.

## Fora deste pacote

- Novos itens, receitas, espécies ou biomas que ampliem a progressão.
- Alterar preços, inventário salvo ou capacidade de pilhas sem necessidade comprovada pelo modelo atual.
- Reescrever o sistema de geração de planetas ou mudar o clima industrial além do necessário para classificar biomas.
- Gerar imagens ou sons por modelo. As referências pesquisadas não serão copiadas para o produto.

## Regras de implementação

- Preservar comandos touch e teclado; a hotbar de nove slots deve selecionar itens de forma consistente em mouse, números 1–9 e toque.
- Manter quantidades, receitas e saves existentes. Persistir a disposição de slots em campo compatível; se for necessário alterar a versão do save, acrescentar migração que preserve todos os itens e atalhos.
- Usar a seed do mundo para temperatura, umidade e bordas; gerar o mesmo mapa com a mesma seed.
- Manter os campos de temperatura, umidade e classificação separados da escolha de arte do tile. A suavização visual não pode deslocar recursos, água, lava ou paredes.
- Detectar desktop antes de tratar F3; esconder o painel em exportações mobile e em qualquer viewport touch.
- Dividir scripts e verificações em arquivos de até 400 linhas e executar `graphify update .` depois das mudanças de código.

## Documentação

- [x] Consolidar os pedidos do jogador e as observações das referências consultadas no Brain.
- [x] Publicar este plano antes de começar a implementação.

## Produção

- [x] Alternar o painel de desenvolvedor com F3 somente em desktop e confirmar que inicia fechado.
- [x] Construir a mochila em slots com seleção, arraste, troca, combinação, divisão e controles de toque.
- [x] Aproximar a câmera e reorganizar a barra de construções sem adicionar animações cosméticas.
- [x] Implementar temperatura/umidade e transições graduais da geração de biomas V2, mantendo determinismo.
- [x] Redesenhar o personagem pixel art estático para que cabeça, tronco, braços e pernas sejam distinguíveis.
- [x] Preservar os saves existentes com save v42 e manter os arquivos alterados abaixo de 400 linhas.

## Verificação e entrega

- [x] Testar o painel inicialmente fechado, alternância F3 no desktop e bloqueio em ambiente touch.
- [x] Testar a grade, contagem agregada, movimentação, troca, combinação, divisão, persistência e migração v41.
- [x] Confirmar a grade de toque, a divisão visível e a barra rápida de nove slots.
- [x] Verificar zoom 1,3× e o sprite estático de personagem para superfície e caverna.
- [x] Confirmar determinismo de temperatura/umidade, biomas, recursos e mistura visual das bordas.
- [x] Rodar importação Godot, suíte de gameplay, verificações de save e `graphify update .` localmente.
- [ ] Fazer push do código em `master` e aguardar os exports Android/Web/Windows e Pages no Actions.

## Critérios de saída

- Jogadores não veem dados de desenvolvedor durante o jogo normal; F3 mostra os dados somente em desktop.
- A mochila apresenta slots manipuláveis em vez de linhas de texto e funciona com mouse e toque.
- A câmera enquadra o jogador mais perto, e o sprite parece um personagem mesmo sem animação.
- A geração combina temperatura, umidade e altitude e apresenta transições graduais que continuam determinísticas.
- Saves antigos, jogo em Android/Web/Windows e Pages passam no workflow.

## Registro de implementação

- O inventário mantém o dicionário de itens existente como fonte de verdade e guarda a disposição visual separada no save v42. Saves v41 mantêm todas as quantidades e começam com a grade padrão.
- A grade mostra nove slots de barra rápida e o restante da mochila; pilhas podem ser movidas, trocadas, combinadas e divididas. O desktop usa arrastar/soltar e botão direito; touch usa seleção por toque e botão Dividir.
- A câmera usa zoom 1,3×; o sprite é desenhado estaticamente com formas pixel art. Não foram geradas imagens ou sons.
- A verificação visual pelo desktop compartilhado não ficou disponível nesta sessão; os estados de UI, os slots, F3, zoom, clima e save foram cobertos pela suíte headless local.
- O teste local `godot --headless --path . --script tests/verify_game.gd` passou. Os exports e Pages aguardam o Actions do commit de código.
