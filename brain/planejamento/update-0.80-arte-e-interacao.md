# Update 0.80 — Arte, interface e feedback de ação

## Origem

O jogador pediu para seguir as imagens anexadas como direção visual: cenário de floresta top-down com cores verdes vivas e sprites de pixel art legíveis; inventário em grade arrastável; ícones pequenos e distintos; personagem com ferramenta visível na mão; e resposta animada ao coletar e atacar. A arte atual ainda lê como blocos e listas, apesar de já haver peças de pixel art e suporte de arrastar e soltar.

## Direção pesquisada

- As capturas do usuário são a referência principal de composição, contraste, enquadramento e organização do inventário. Criar sprites originais e usar uma paleta própria; não extrair nem reutilizar sprites protegidos das franquias mostradas.
- A página oficial de [Forager, da HopFrog](https://hopfrogsa.net/forager/) e a [página do jogo na Steam](https://store.steampowered.com/app/751780/Forager/) confirmam o ciclo de exploração 2D, coleta, combate e construção. Aplicar esse ciclo como referência de resposta visual: ferramenta acompanha o ataque, alvo reage, item coletado salta até o jogador.
- A [documentação do Godot sobre Control](https://docs.godotengine.org/en/stable/classes/class_control.html) orienta o uso dos eventos de drag-and-drop da interface; manter filtros de textura adequados a pixel art.
- A Wiki Fandom do Forager foi consultada, mas respondeu HTTP 402 às leituras diretas. Não atribuir a ela detalhes de frames ou funcionamento que não puderam ser verificados. A pose da ferramenta e os impactos seguem a captura enviada pelo usuário.

## Objetivo

Revisar a apresentação central do jogo em um pacote: mundo, jogador, criaturas, itens, coleta/combate e janelas de jogo. A identidade continua verde e industrial, com terreno natural mais rico, personagens de silhueta clara, destaques coloridos e interface consistente em desktop e toque.

## Escopo

### Cenário e sprites

- Substituir as formas que hoje parecem marcadores por texturas originais em pixel art de resolução baixa e filtragem nítida. Usar variações controladas, sombra, contorno e detalhes de luz para grama, areia, água, pedra, árvores, minérios e construções.
- Usar a primeira captura como guia de paleta: verdes em mais de um valor, folhas com volume, água azul legível, madeira e terra quentes, contorno escuro e detalhes de cor. Suavizar encontros de terreno sem cobrir a leitura da grade ou das máquinas.
- Desenhar o avatar como pessoa top-down (cabeça, cabelo/chapéu, roupa, braços e pernas), com direções e quadros de caminhada discerníveis. A câmera mostra o corpo em tamanho legível sem ocultar o tile de interação.
- Diferenciar cada família atual de criaturas pela forma e pelos detalhes — corpo, face, pernas, placas, orelhas, asas ou cauda — além da cor. Alvos hostis devem ser maiores e visualmente destacados dos recursos e dos animais passivos.
- Dar volume visual a árvores e objetos grandes com copa, tronco, sombra ou base ocupando vários tiles visuais, preservando a célula lógica única usada para colisão, coleta e saves.

### Itens, inventário e janelas

- Redesenhar os ícones dos itens em pixel art pequena, com silhuetas próprias e contorno de alto contraste. Madeira, minério, lingote, ferramenta, componente, comida, consumível e item orbital não podem depender apenas de mudar de cor.
- Fazer o inventário abrir como janela central, nunca como lista: personagem/equipamento à esquerda; grade de mochila de nove colunas; receitas e resultado em grade própria; hotbar persistente embaixo. Usar slots, ícones e quantidades, com estados claros de vazio, seleção, hover, arraste e resultado fabricável.
- Manter drag-and-drop real de pilhas, troca, junção e divisão por clique direito. No celular, selecionar e soltar em outro slot, com botão de dividir e alvos grandes; não depender de hover.
- Aplicar o mesmo acabamento de painel, cabeçalho, foco, botão de fechar e tipografia às janelas de NPC, receitas, oficina, mercado e diálogo. A janela do NPC exibe retrato, nome, espécie, função, relação, pedido e ações disponíveis.
- Manter o painel técnico exclusivamente em F3 no desktop e oculto no celular. Preservar a identidade verde do jogo e reservar acentos vivos para itens, estados e ações.

### Coleta, ferramenta e combate

- Mostrar a ferramenta selecionada na mão do avatar, posicionada conforme a direção e a pose. O uso deve fazer um arco curto de ataque e terminar próximo ao alvo, em vez de trocar apenas o ícone ou disparar uma ação invisível.
- Dar resposta visual a cada ação: alvo balança/recua, pisca branco por poucos quadros, parte superior/cabeça reage quando existir; recursos mostram rachadura ou sacudida; drops saltam, brilham brevemente e podem ser coletados.
- Usar partículas pixeladas pequenas, sombra e animação curta sem bloquear o tile. Manter resposta legível tanto para mineração quanto para ataques; valores de dano e regras existentes não mudam neste pacote.
- Garantir que a esteira seja fabricada pela receita normal e não seja entregue no inventário de um novo jogo. Começar sem máquinas e componentes; permitir coleta manual de recursos básicos para criar a primeira ferramenta e a primeira bancada.

### Compatibilidade e limites

- Gerar os sprites por código e reaproveitar as texturas compactas do projeto; sem novos sons nem chamadas de geração de imagem. Não alterar arquivos de save nem a lógica das receitas fora da remoção de itens industriais gratuitos no jogo novo.
- Saves existentes conservam inventário, posição, progresso e configurações. O estado transitório de tremor, flash e animação não é salvo.
- Manter scripts abaixo de 400 linhas, extraindo classes pequenas para arte, slots e efeitos quando necessário.
- A excursão de superfície já documentada foi movida para 0.81; este pacote concentra a atualização visual sem misturar novos sistemas de exploração.

## Verificação

- Executar a suíte completa do projeto e cobrir inicialização sem esteira grátis, receitas de esteira, leitura de ícones, seleção da ferramenta, coleta e combate com feedback.
- Testar mover, trocar, juntar e dividir pilhas por mouse e por toque; conferir hotbar persistente e janelas de inventário, fabricação e NPC.
- Abrir o jogo em janela e conferir escala, contraste, distância de câmera, poses e legibilidade sobre os biomas. Se a área de trabalho visual do ambiente estiver indisponível, anexar uma captura gerada pelo próprio jogo e registrar o limite.
- Confirmar que F3 continua abrindo o painel de desenvolvimento no desktop e que o painel permanece oculto no mobile.
- Importar o projeto, validar o save antigo e executar exports Android, Web e Windows no workflow de GitHub Actions; aguardar Pages verde.

## Critérios de saída

- O avatar tem forma humana reconhecível e usa a ferramenta visivelmente; as criaturas atuais são reconhecidas pela silhueta, não só por um ponto colorido.
- Terreno, árvore, recurso e construção têm texturas pequenas, vivas e legíveis, coerentes com as capturas de referência.
- O inventário e as janelas de interação apresentam conteúdo por slots e controles arrastáveis, sem substituir a mochila por uma lista.
- Coleta e ataque mostram reação breve e clara; a esteira exige craft e um novo save começa sem itens industriais gratuitos.
- Testes, exports e Pages passam antes do update seguinte.
