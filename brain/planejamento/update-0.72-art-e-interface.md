# Update 0.72 — Reforço de arte e interface

## Origem

O usuário avaliou a reforma visual do Update 0.70 e pediu uma nova atualização concentrada em arte, inventário e usabilidade. As quatro imagens anexadas continuam sendo a referência principal: floresta top-down em pixel art com verdes vivos; mochila organizada em slots e bancada 2×2; ícones pequenos e coloridos de itens; e um mundo em que personagem, criaturas, HUD e ações têm leitura clara.

O usuário especificou que personagens e entidades devem se distinguir pela silhueta e pelo tamanho. A ferramenta precisa ficar visivelmente na mão do jogador. Golpes e coleta precisam ter movimento, tremor do alvo e flash claro de impacto, como no ciclo de ataque/coleta de Forager. O inventário deve abrir como janela e permitir arrastar, soltar, trocar e dividir pilhas. Diálogo com NPC deve abrir uma janela própria. A identidade verde pode permanecer na moldura e na interface, enquanto mundo e itens ganham cores mais vivas.

O jogador também reafirmou que um mundo novo começa sem itens e que esteiras devem ser fabricadas a partir de recursos coletados. A cidade planejada anteriormente foi preservada para o Update 0.73, após esta revisão visual ficar estável.

## Pesquisa e limites das referências

- As imagens anexadas pelo usuário orientam composição, contraste, escala de personagens, desenho de ícones e estrutura de inventário. São referência visual; os sprites implementados serão originais e não reproduzirão pixels de Pokémon, Minecraft, Stardew Valley ou Forager.
- A conexão com a internet está ativa neste Cloud environment. Consultei a página oficial do jogo na [Steam](https://store.steampowered.com/app/751780/Forager/) e seus screenshots públicos para observar a leitura de ferramentas na mão, silhueta do jogador, escala de recursos e resposta visual em ação. A [wiki Forager/Fandom](https://forager.fandom.com/wiki/Tools) respondeu HTTP 402 neste ambiente, então detalhes exclusivos daquela wiki não foram tratados como observados.
- A direção de leitura adotada para combate/coleta é a indicada pelo usuário e pelas referências: ação visível junto à mão, alvo que reage no ponto atingido, flash breve, tremor com retorno e feedback legível sem cobrir o mundo.

## Objetivo

Deixar a primeira tela e as ações principais imediatamente legíveis: paisagem tropical de pixel art, personagem reconhecível em movimento, criaturas com identidade própria, recursos e itens visualmente distintos, combate/coleta com resposta física curta, mochila em grade utilizável e janelas de NPC consistentes no desktop e no mobile.

## Escopo fechado

### Arte do mundo, personagem e criaturas

- Ajustar tiles de grama, água, areia, rocha e caverna a uma paleta vibrante e coerente. Variantes devem parecer vegetação, margem e terreno natural, sem ruído uniforme nem troca abrupta de bioma.
- Dar às árvores copa, tronco e sombra que ocupem mais que um único tile visual. A base/célula lógica continua determinística e coletável.
- Desenhar o jogador como pessoa em pixel art, com cabeça, roupa, braços, pernas, direção e passos legíveis. A seleção inicial de ferramenta/item aparece na mão; o golpe move a mão e a ferramenta em direção ao alvo.
- Ampliar a leitura das criaturas e diferenciar pelo menos os arquétipos existentes por corpo, rosto, pernas, placas, orelhas ou cauda, além da cor. Manter o tamanho adequado à câmera sem esconder a área de jogo.
- Aplicar ícones 16×16 próprios a materiais básicos, ferramentas, itens de aventura, comida e componentes industriais. Cada família deve ter silhueta e cores reconhecíveis; itens menos comuns ainda podem usar variação cromática derivada dos dados.
- Reaproveitar e refinar animação existente de caminhada e impacto; implementar tremor mais visível e flash branco breve para criaturas/recursos atingidos, além de partículas pixeladas leves quando couber.

### Inventário, fabricação e NPC

- Apresentar a mochila como janela central com retrato/equipamento, grade de nove colunas, hotbar fixa de nove slots, ícones e quantidades. A grade ocupa o centro do uso do inventário; contagem textual não substitui os slots.
- Mouse deve arrastar e soltar pilhas para mover, trocar ou juntar; clique direito divide uma unidade ou pilha. No toque, selecionar e soltar em outro slot, com controle visível de divisão e sem depender de hover.
- Melhorar estados visuais de slot vazio, selecionado, sob o cursor, item em arraste e fabricação possível/bloqueada. Manter contraste, foco e tamanhos de toque.
- A bancada mostra materiais e resultado de receitas. A esteira só aparece como item fabricável e continua exigindo os ingredientes definidos; fabricação e construção não concedem belt gratuito.
- A janela de NPC usa retrato de personagem, nome, espécie, função, relação, pedido e ações disponíveis. Conservar ações, regras e estado atual de diálogos/mercado; fechar por botão, Escape e toque.
- Manter o painel técnico restrito a F3 no desktop e oculto durante o jogo mobile.

### Coleta e começo de jogo

- Save novo continua com contagens zeradas. Os recursos de madeira e pedra próximos ao ponto inicial devem permitir coleta manual e a primeira fabricação sem ferramenta inicial ou recompensa grátis.
- Coletar, atacar e minerar inicia uma animação visível na direção do alvo. A reação de impacto altera somente apresentação; dano, quantidade, custos, inventário e RNG continuam determinísticos.
- Confirmar o ciclo real: coletar madeira/pedra, fabricar picareta ou esteira, posicionar a esteira e ver o item transportado sem desaparecer ou ser concedido por padrão.
- Saves já existentes mantêm itens, layout, atalhos e progressão. Nenhuma versão de save precisa mudar se as novas animações forem apenas temporárias.

## Regras de implementação

- Construir arte original por desenho procedural/código no projeto. Não usar geração de imagem/áudio nem copiar sprites comerciais.
- Manter o limite de 400 linhas por script editado; separar arte, interface e comportamento em componentes pequenos quando necessário.
- Preservar teclado/mouse, controles mobile, export Android/Web/Windows e acessibilidade de tamanhos e contraste.
- Atualizar o Graphify após as mudanças de código. Executar importação, suíte completa, e workflow de exports/deploy; tentar abrir a build para revisão visual e registrar claramente se a sessão gráfica continuar indisponível.

## Fora deste pacote

- Moradores adicionais e expansão de capacidade da cidade (Update 0.73 já documentado).
- Novas espécies com IA, chefes, planetas, equipamentos ou receitas de progressão que alterem balanceamento.
- Novos arquivos grandes de imagem, áudio ou vídeo.

## Tarefas

### Documentação

- [x] Registrar a crítica visual e as referências anexadas sem reabrir requisitos que já estão implementados.
- [x] Mover a expansão da cidade para o Update 0.73, preservando o plano existente.
- [x] Publicar este plano em `master` antes de começar o código.

### Produção

- [x] Revisar árvores, personagem, NPCs, criaturas, máquinas e edifícios com silhuetas mais legíveis e cores coerentes; o terreno continua em tiles 16×16.
- [x] Separar os ícones de itens do desenho de terreno e completar famílias reconhecíveis em 16×16, incluindo correias e suas junções.
- [x] Reforçar a pose e orientação da ferramenta na mão e a resposta visual de ataque/coleta, com animação, tremor, flash e partículas pixeladas.
- [x] Ajustar a mochila para que a grade seja o centro da janela; manter drag/drop, troca, junção, divisão e dimensionamento de toque.
- [x] Harmonizar a janela de NPC e os estados de fabricação com a moldura verde e o mundo de cores vivas.
- [x] Reconfirmar que jogo novo começa vazio e validar coleta manual, fabricação e posicionamento da esteira.
- [x] Atualizar Graphify e manter cada script alterado até 400 linhas.

### Verificação e entrega

- [x] Cobrir ícones, silhuetas, efeitos de impacto, drag-and-drop, dimensionamento touch, NPC, inventário vazio e ciclo inicial da esteira na suíte existente e no teste visual novo.
- [x] Rodar `godot --headless --path . --import` e a suíte completa de gameplay; tudo passou localmente.
- [x] Tentar abrir a build para revisão visual. O processo Godot registrou `X11 Display is not available` e falhou ao conectar ao Wayland; o controle de desktop também falhou ao iniciar. A revisão manual fica bloqueada pelo ambiente, sem afirmar que a janela foi inspecionada.
- [x] Fazer o push de código em `master` depois de corrigir falhas locais; Actions #151 passou em Android/Web/Windows e GitHub Pages.
- [x] Marcar o Update 0.72 estável e só então iniciar o plano de cidade do Update 0.73.

## Critérios de saída

- O jogador aparece como personagem pixelado com orientação e ferramenta/item visíveis na mão durante a ação.
- As entidades são grandes o suficiente para reconhecer e diferem por forma, marcas e animação, não só pela cor.
- Bater em criatura/recurso produz tremor e flash claros, desaparece em seguida e mantém a lógica de dano/colheita.
- Ícones de madeira, pedra, minério, comida, ferramenta, esteira e componentes industriais têm leitura distinta em 16×16.
- Inventário é uma janela de slots com drag-and-drop real no mouse e fluxo equivalente no toque; pilhas podem ser movidas, trocadas, juntadas e divididas.
- NPC abre uma janela legível com ações que correspondem ao estado existente.
- Save novo começa sem itens; recursos iniciais permitem fabricar a primeira esteira, e seu custo é cobrado uma vez antes da colocação.
- Saves existentes, controles mobile, F3 de desenvolvedor e exports Android/Web/Windows continuam compatíveis; importação, testes e workflow passam.
