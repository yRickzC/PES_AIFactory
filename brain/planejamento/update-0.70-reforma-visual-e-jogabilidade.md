# Update 0.70 — Reforma visual, interfaces e começo do zero

## Origem

O usuário pediu para substituir a arte genérica por sprites pixel art legíveis e variados, seguindo as quatro imagens anexadas como direção visual: cenário top-down de Pokémon Emerald, inventário em slots como Minecraft, ícones coloridos como Stardew Valley e a tela viva de Forager. Personagens e criaturas precisam ter silhuetas próprias e tamanho suficiente para serem reconhecidos. A cor verde continua sendo parte da identidade, com cores mais saturadas no mundo e nos itens.

Também pediu animação de ferramenta na mão, golpe visível, reação de dano com tremor e flash, objetos interativos, inventário em grade arrastável e uma janela própria ao falar com NPCs. Um mundo novo deve começar sem itens gratuitos; os recursos iniciais e as esteiras devem ser obtidos por coleta e fabricação. O pacote deve agrupar vários ajustes em vez de publicar micro-atualizações. Não gerar imagens nem áudio.

## Pesquisa e referências

- As quatro imagens anexadas pelo usuário são a principal referência aprovada. São guia de composição, saturação, escala e leitura; nenhum sprite de jogo comercial será copiado para o produto.
- A página oficial [HopFrog — Forager](https://hopfrogsa.net/forager/) descreve exploração top-down, coleta, fabricação, defesa de bases, personagens e inimigos. A página e uma animação oficial de gameplay foram abertas: o quadro observado usa gramado verde vivo, água azul, contornos escuros e objetos/saques com silhuetas claras.
- [Forager na Steam](https://store.steampowered.com/app/751780/Forager/) reforça o ciclo de reunir recursos, fabricar itens e estruturas e construir a base a partir do nada.
- A busca na web encontrou [Forager Wiki — Fandom](https://forager.fandom.com/wiki/Forager_Wiki), cuja descrição indexada chama o jogo de sandbox top-down com coleta, construção e batalhas. As páginas da wiki foram solicitadas diretamente, mas o host respondeu HTTP 402 neste ambiente; portanto este plano não atribui à wiki detalhes de animação que não puderam ser confirmados.
- A pesquisa já registrada em [Update 0.54](update-0.54-inventario-e-biomas-v2.md) cobre a grade Minecraft, ícones de itens, referências de pixel art, silhuetas pequenas e o arraste nativo do Godot. A documentação de [SpriteFrames](https://docs.godotengine.org/en/stable/classes/class_spriteframes.html) e [Tween](https://docs.godotengine.org/en/stable/classes/class_tween.html) foi consultada para animações curtas e feedback de impacto.

## Objetivo

Fazer a leitura visual e o primeiro minuto de jogo parecerem intencionais: terreno colorido e detalhado, personagem/entidades reconhecíveis, ações com resposta visual, interfaces de jogo com slots e janelas próprias, e progressão inicial que parte de inventário vazio sem deixar o jogador sem um caminho de coleta e fabricação.

## Direção de arte

- Definir uma paleta consistente: grama em verdes claros e médios, sombras verde-petróleo, água azul viva, madeira quente, pedra com variações frias e itens com cores próprias. Manter contorno escuro seletivo e realces pequenos em vez de usar blocos lisos ou gradientes borrados.
- Refazer por pixel art procedural própria os tiles, árvores, rochas, minérios, máquinas, itens e personagens que hoje se confundem. Usar variação determinística por seed para a repetição de tiles não parecer uma malha única.
- Dar ao jogador corpo, cabeça, roupa, mãos, pernas e orientação legíveis. Animar caminhada, parada e uso de ferramenta em quatro direções; desenhar a ferramenta/item selecionado junto à mão durante a ação.
- Dar a NPCs e criaturas formas, proporções, cores e marcas diferentes. Tamanho e rosto devem comunicar espécie e papel à distância; diferenças não podem depender somente de uma troca de cor.
- Fazer o primeiro golpe contra criatura, recurso ou estrutura produzir um feedback breve: pose de golpe, clarão branco, tremor local, pequeno recuo e faíscas/fragmentos coloridos. Encerrar o efeito sem alterar a quantidade de dano ou recursos já definida pela lógica do jogo.
- Manter a arte leve e feita no projeto, sem baixar/copiar sprites de Forager, Pokémon, Minecraft ou Stardew Valley e sem usar geração de imagem/áudio.

## Inventário, fabricação e NPCs

- Refazer a mochila como uma janela central de slots: personagem/equipamentos à esquerda; grade 2×2 de fabricação e resultado à direita; mochila em grade de nove colunas e barra rápida de nove slots abaixo. Usar fundo verde claro/quente, moldura e contornos de alto contraste, ícones coloridos e quantidades visíveis.
- Arrastar e soltar deve mover, trocar ou juntar pilhas; no touch, tocar para pegar/soltar e manter ação visível para dividir. A lista de contagens não pode ser o corpo do inventário. Preservar atalhos, quantidades e layout salvos; painel técnico permanece exclusivo de F3 no desktop.
- Criar uma janela de conversa para interação com morador: retrato pixel art, nome/espécie, profissão, relacionamento e opções disponíveis para aquele NPC. Reaproveitar ações existentes de rumor, mercado, contratação e relacionamento; manter fechamento claro por botão, toque e Escape.
- Mundo novo começa com inventário vazio (incluindo madeira, pedra e semente inicial). Saves existentes preservam os itens que já guardaram. Garantir recursos básicos acessíveis perto do ponto inicial e confirmar uma rota jogável de coleta manual até a primeira receita.
- Esteiras e máquinas continuam sendo fabricadas pelos custos/receitas do jogo; não conceder esteira grátis nem ocultar o custo da receita. Manter madeira + pedra como receita inicial de esteira e apresentar custo/ação de fabricação no fluxo visual.

## Agrupamento desta versão

O salto de 0.63 para 0.70 agrupa um pacote grande de apresentação e início de jogo. As entregas intermediárias 0.64–0.69 não serão publicadas como micro-updates separados; bugs encontrados durante a implementação continuam sendo corrigidos dentro do mesmo pacote.

## Fora deste pacote

- Novos planetas, chefes, espécies, minigames, narrativa ou sistemas de som.
- Refazer regras de dano, economia, receitas de progressão avançada ou comportamento de cidades além do que a nova janela precisa para expor ações já existentes.
- Copiar os pixels das imagens de referência ou adicionar arquivos de arte/áudio pesados.

## Regras de implementação

- Preservar builds Android, Web e Windows; inventário e diálogos precisam funcionar com teclado/mouse e toque.
- Manter compatibilidade dos saves existentes. Se o formato mudar, implementar migração e preservar todos os itens e atalhos.
- Deixar cada script alterado com no máximo 400 linhas, dividindo apresentação e comportamento em componentes quando necessário.
- Atualizar o Graphify depois das mudanças de código e executar importação Godot, suíte de gameplay e exports de CI.
- Abrir o jogo e conferir as telas visualmente se o desktop/browser do ambiente permitir; registrar a limitação caso o renderer/browser não esteja disponível, sem substituir essa verificação por uma afirmação de que foi feita.

## Tarefas

### Documentação

- [x] Consolidar as novas referências, críticas de arte/UI, exigência de inventário vazio e pacote maior.
- [x] Registrar a pesquisa acessível e a resposta HTTP 402 da wiki para não atribuir observações não verificadas.
- [x] Publicar o plano em `master` antes de implementar.

### Produção

- [x] Atualizar paletas e sprites próprios do mundo, itens, máquinas, personagem, NPCs e criaturas.
- [x] Animar caminhada e uso de ferramenta na mão do jogador, com retorno de dano em alvos e objetos.
- [x] Reorganizar o inventário com grade, fabricação 2×2, retrato/equipamento, drag-and-drop e controles touch.
- [x] Adicionar janela de conversa para NPCs conectada às interações existentes.
- [x] Começar mundos novos sem itens gratuitos e manter saves antigos intactos; verificar uma rota inicial de coleta até fabricar a primeira esteira.
- [x] Manter scripts editados abaixo de 400 linhas e atualizar Graphify.

### Verificação e entrega

- [x] Testar inventário vazio em mundo novo e preservação de itens em save existente.
- [x] Cobrir em testes headless fabricação/coleta inicial, receita de esteira, movimentação de slots, divisão de pilhas e atalhos de hotbar.
- [x] Testar que conversa de NPC expõe ações corretas e pode ser aberta/fechada sem travar movimento.
- [x] Testar reações de dano e coleta sem alterar dano, quantidades ou determinismo do mundo.
- [x] Rodar importação Godot e suíte completa (`tests/verify_game.gd`).
- [ ] Inspecionar o jogo visualmente no desktop e em viewport mobile; este workspace não oferece sessão gráfica/display para abrir a janela do jogo.
- [ ] Conferir o pipeline Android/Web/Windows/Pages depois do segundo push e corrigir falhas antes de avançar.

### Registro de implementação

- Implementação local concluída; importação Godot e suíte completa passaram em modo headless, incluindo os testes de 0.70.
- Os testes cobrem operações de inventário e interfaces por código, mas a inspeção visual de mouse/touch ainda precisa de uma sessão gráfica.
- O pipeline remoto fica pendente até o push do código.

## Critérios de saída

- A tela do jogo usa cores vivas e sprites legíveis; jogador, NPCs, criaturas, itens e máquinas não parecem pontos/bloquinhos intercambiáveis.
- O jogador anima a ação e mostra a ferramenta na mão; alvos reagem com flash/tremor/recuo curto.
- O inventário é uma janela visual de slots, com fabricação e arraste, e conversa com NPC abre um painel próprio.
- Um novo mundo começa sem itens no inventário, mas oferece recursos próximos para iniciar coleta e fabricar uma esteira; saves antigos mantêm o conteúdo.
- Mouse, teclado, touch, Android, Web, Windows, Graphify e CI continuam funcionando; scripts GDScript editados ficam até 400 linhas.
