# Update 0.101 — Acessório de salto vetorial

## Origem

A visão inicial pede acessórios que mudem mobilidade, incluindo salto mais alto e salto duplo. O plano 0.75 excluiu saltos por a câmera ser top-down, e as botas e o Amuleto de Impulso cobrem velocidade e esquiva, mas não cobrem travessia por salto. O jogo precisa oferecer uma adaptação jogável desse requisito sem virar um platformer.

## Objetivo

Adicionar uma opção de mobilidade que atravesse trechos de água na superfície e permita um segundo impulso no ar. O personagem faz um arco visual curto; a navegação continua em plano top-down.

## Escopo fechado

- Adicionar um amuleto de salto ao slot de acessório, com receita de materiais já existentes, nome e ícone pixel art 16×16.
- Um salto atravessa uma célula de água e pousa numa célula caminhável. Um segundo acionamento durante o primeiro arco pode estender o trajeto por mais um trecho de água.
- Calcular e validar o pouso antes de iniciar cada impulso. O segundo impulso só funciona uma vez por salto e só quando há uma nova faixa de água com pouso seguro à frente.
- Desenhar o personagem subindo e descendo, com a sombra no chão; continuar a animação do item na mão junto do personagem.
- Disponibilizar `Alt` no desktop e um botão de salto por ícone no mobile. Mostrar tooltip/nome acessível e só exibir a ação touch quando o acessório estiver equipado.
- Não permitir usar o salto em batalha de criaturas, duelo PvP, veículo, caverna, lava, árvores, paredes, portões de dungeon ou fora do mapa.
- Recusar saltos sem pouso seguro e preservar o equipamento/inventário em todos os casos.
- Usar o slot, save, mochila e crafting existentes; saves v58 sem o novo item continuam válidos.

## Verificação

- Testar receita, compatibilidade do slot, ícone, equipar/desequipar, save atual e leitura de save v58.
- Testar sem acessório, atravessar um trecho de água, usar o segundo impulso no ar, rejeitar segundo impulso em água sem pouso e não atravessar terreno perigoso/estruturas.
- Testar o atalho desktop e o botão touch em 390×844, incluindo o estado escondido antes de equipar o acessório.
- Rodar a suíte completa e os exports Android, Web e Windows; aguardar o deploy de Pages.
- Abrir o jogo publicado em desktop 1280×720 e mobile 390×844 e confirmar que a ação, o inventário e a hotbar não se sobrepõem.
- Manter cada GDScript editado com no máximo 400 linhas.

## Fora deste pacote

- Pulo vertical de plataforma, queda em abismos ou alteração de altura do mapa.
- Saltar sobre lava, flora sólida, paredes, guardiões ou bloqueios de combate.
- Alterar a esquiva, o Amuleto de Impulso, o movimento de veículos ou a mobilidade no PvP.
- Declarar a matriz geral de cobertura ou a versão 1.0 concluídas.

## Estado

Estável em `master` no commit `26b00e2`. A suíte completa local e o Actions `50604682544` passaram gameplay smoke, exports Android/Web/Windows e Pages. A publicação respondeu sem erros JavaScript em desktop 1280×720 e mobile 390×844; a mochila e as configurações abriram e permaneceram dentro da tela.
