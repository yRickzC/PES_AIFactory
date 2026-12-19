# Update 0.83 — Reforma visual: personagens, mundo e interface

## Origem e pesquisa

O jogador apontou que a arte e as telas ainda não comunicam bem o que é cenário, personagem, criatura ou item. As quatro imagens anexadas definem a direção desta revisão: floresta top-down verde e viva; mochila em grade com drag-and-drop; ícones pequenos, coloridos e distintos; e ação com sprites legíveis no mundo. O último exemplo também pede a ferramenta visível na mão.

Consulta direta à [página oficial de Forager](https://hopfrogsa.net/forager/) confirmou exploração, coleta, fabricação, bases, personagens e inimigos. A [página de Forager na Steam](https://store.steampowered.com/app/751780/Forager/) foi consultada como referência complementar do ciclo reunir recursos → criar itens → construir. As páginas [Forager Wiki: Tools](https://forager.fandom.com/wiki/Tools) e [Forager Wiki: Mining](https://forager.fandom.com/wiki/Mining) recusaram a leitura neste ambiente com HTTP 402; por isso, esta especificação não atribui à wiki detalhes de quadros ou animações. O comportamento visual específico será validado contra as capturas anexadas e descrito como interpretação própria.

Usar as imagens como referências de composição, escala e paleta, não copiar sprites, nomes, ícones ou telas de franquias comerciais. Produzir pixel art original por código, sem geração de imagem ou áudio.

## Objetivo

Fazer um passe visual coerente que deixe imediatamente reconhecíveis o jogador, as criaturas, NPCs, ferramentas, recursos, construções e controles. A identidade verde industrial continua presente nos painéis; o mundo e os itens ganham verdes, azuis e acentos quentes mais vivos.

## Escopo

### Mundo e cenários

- Rever a paleta e os tiles para que grama, trilha, água, pedra, areia, lava e cavernas tenham texturas pixeladas próprias, sombras curtas, realces e variação determinística; remover grandes áreas de cor lisa que parecem blocos de debug.
- Suavizar as fronteiras de bioma com transição por temperatura e mistura gradual dos tons, preservando a leitura de rios, penhascos, trilhas e locais de construção.
- Desenhar árvores, rochas e recursos como sprites de mundo com copa, tronco/base e sombra visíveis em várias células visuais, mantendo a célula lógica original de colisão, extração e save.
- Dar leitura distinta às construções da fábrica: estrutura, entrada/saída, direção da esteira e item transportado ficam visíveis sem depender só de cor.

### Jogador, NPCs e criaturas

- Redesenhar o jogador como figura humana top-down de tamanho suficiente no enquadramento, com cabeça, cabelo/chapéu, torso, mãos, pernas, roupa e quatro direções reconhecíveis. Caminhada e ação alteram a pose, sem flutuação decorativa contínua.
- Mostrar a ferramenta ou item escolhido preso à mão durante a caminhada e na pose de uso; girar o braço e a ferramenta em direção ao alvo e manter a leitura do item no toque.
- Diferenciar NPCs por espécie, roupa e ofício, com silhuetas e acessórios que não sejam somente uma troca de paleta.
- Aumentar e redesenhar as famílias de criaturas para que cada espécie tenha corpo, cabeça, olhos, apêndices e postura próprios. Criaturas hostis devem se destacar do terreno e dos recursos mesmo sem barra de vida.
- Em cada golpe, fazer o alvo reagir com flash branco curto, recuo, tremor local e animação de cabeça/corpo quando houver cabeça; recursos e árvores sacodem e mostram rachaduras/fragmentos. Drops saltam e são atraídos para a mochila. Não mudar regras nem valores de dano/coleta.

### Itens e inventário

- Dar a cada família de item uma silhueta legível em 16×16 ou 24×24 pixels: madeira, pedra, minérios, lingotes, ferramentas, comida, consumíveis, circuitos e máquinas. Paleta e detalhes distinguem subtipos; não usar um ícone genérico apenas recolorido.
- Abrir a mochila como janela central de slots: retrato/equipamento, grade de nove colunas, fabricação 2×2 e resultado separados, atalhos persistentes e quantidades pequenas nos cantos. Arrastar move, troca ou combina pilhas; toque seleciona origem e destino e oferece divisão explícita.
- Mostrar nome, quantidade, receita/custo e estado do item em tooltip ou painel contextual curto. Não exibir a mochila como uma lista de nomes e contagens.
- Padronizar janelas de NPC, mercado, receitas e oficinas com título, retrato/ícone, ações agrupadas, foco legível, botão de fechar e cores de estado. A conversa exibe identidade, espécie, ofício, relação, pedido e ações válidas do morador.
- Manter painel de diagnóstico somente em F3 no desktop; nunca mostrar no toque. Manter controles móveis com alvos grandes e sem estados que dependam de hover.

### Coleta e início

- Confirmar que o jogador nasce sem itens industriais gratuitos. Correias e máquinas são craftáveis por receitas normais; madeira, pedra, coleta e bancada formam o caminho inicial. Saves existentes preservam os recursos e atalhos.
- Testar a sequência de início pelo jogo e pelo smoke test: coletar manualmente, fabricar ferramenta/bancada e fabricar a primeira correia; não conceder a correia no inventário de um mundo novo.

## Limites

- Não incluir novos sistemas de progressão, criaturas, receitas ou som. Manter dano, economia, seed, colisões e conteúdo dos saves.
- Reaproveitar desenhos procedurais do projeto e filtrar as texturas como pixel art nítida. Não copiar pixels dos exemplos e não incluir arquivos de áudio/imagem pesados.
- Scripts editados devem permanecer com no máximo 400 linhas. Extrair arte, estados e componentes para arquivos pequenos quando o limite se aproximar.

## Tarefas e saída

1. Capturar ou gerar uma folha de conferência das texturas do mundo, itens, jogador, NPCs e criaturas para revisar contorno, contraste, escala e silhueta antes de fechar o passe.
2. Aplicar a direção visual aos tiles, árvores, jogador, criaturas, construções e ícones, preservando o tamanho visual legível e as posições de colisão atuais.
3. Polir os slots e estados da mochila e a janela de NPC, mantendo drag-and-drop e navegação por toque.
4. Completar feedback local de ferramenta, alvo, árvore, recurso e drop com efeitos curtos, sem alterar regras de gameplay.
5. Executar importação Godot e a suíte de gameplay; verificar texturas por folha de sprites e abrir a janela do jogo se a área de trabalho estiver disponível. Não registrar inspeção manual se o display estiver bloqueado.
6. Atualizar Graphify, revisar que cada GDScript alterado tem até 400 linhas, publicar o código na `master` e aguardar gameplay, Android, Web, Windows e Pages verdes.

## Critérios de saída

- Um jogador entende no primeiro olhar onde está, quem controla, quais entidades são hostis e que recurso pode coletar.
- Personagem e criaturas têm silhuetas grandes e próprias; a ferramenta acompanha a mão e as ações têm resposta visível.
- Mundo, itens e construções usam texturas pixeladas coloridas e distinguíveis, com árvores maiores que uma única célula visual.
- Mochila e janelas são organizadas por slots e ações, aceitam mouse/toque e não caem de volta para uma lista.
- Mundo novo começa sem correia gratuita; a primeira correia é produzida pela cadeia de coleta/craft.
- Testes, exports para Android/Web/Windows, publicação Pages e Graphify passam; arquivos editados ficam abaixo de 400 linhas.

## Registro de implementação

- Código `ee443ec` foi enviado para `master`. A suíte `tests/verify_game.gd` passou localmente; Actions `50540487960` passou smoke test, exports Android/Web/Windows e deploy Pages, que respondeu HTTP 200.
- Uma folha renderizada diretamente das texturas foi inspecionada. O painel do jogo não teve inspeção manual: o controle do desktop falhou no ambiente e não há display local. Os testes automatizados cobrem a janela em grade, 9 colunas, os ícones, o início vazio e o craft da esteira.
