# Update 0.8 — Companheiros, equipamento e consumíveis

## Origem e escolhas

### Visão do usuário

As criaturas capturadas devem ter tipos, habilidades, níveis, evolução e equipamento. As batalhas entre elas acontecem em tempo real e continuam visíveis; o jogador não ataca diretamente, mas pode usar poções e consumíveis para ajudar o próprio companheiro. A coleção deve funcionar como uma rota de aventura e continuar útil sem exigir uma fábrica avançada.

### Propostas do assistente para este pacote

- Entregar uma amostra pequena e completa: três afinidades, três níveis possíveis, uma evolução, um acessório e um consumível. A variedade grande de espécies, tipos e ramos evolutivos fica para depois de testar esta base.
- Usar as vitórias já registradas como experiência, em vez de acrescentar outra moeda de progressão.
- Manter o combate automático. O jogador toma uma decisão de suporte por vez, e a batalha não pausa enquanto ele age.
- Dar ao acessório uma rota de fabricação e ao tônico uma receita de campo. Assim, as duas rotas de jogo têm uma entrada de progressão.

## Estado atual observado

- As famílias existentes são `grazer`, `skitter` e `stalker`; os atributos são gerados a partir da família e da seed.
- A captura já grava as criaturas no catálogo. O companheiro luta automaticamente e cada vitória concede um ponto em `bond_xp`; duas vitórias desbloqueiam a habilidade da família.
- A batalha ativa guarda vida, posições e temporizadores e já faz parte do save v7.
- O bio-selo atual é feito com 1 madeira e 1 pedra. O rastreador e a migração v7 foram estabilizados no update anterior.
- O Graphify indexa o Brain, mas o extrator instalado não suporta os arquivos GDScript. Para esta fatia, consultas Graphify orientam a navegação documental e os pontos de código são conferidos diretamente.

## Escopo fechado

### Afinidades e progressão

- Associar `grazer` a **Flora**, `skitter` a **Vento** e `stalker` a **Mineral**. Usar o ciclo Flora > Mineral > Vento > Flora.
- Um ataque com vantagem recebe +1 de dano. A regra vale para ambos os lados e não empilha mais de uma vantagem por golpe.
- Exibir afinidade, nível, habilidade e estado de evolução no HUD do companheiro selecionado.
- Reaproveitar `bond_xp`: nível 1 antes de duas vitórias; nível 2 a partir de duas, mantendo o desbloqueio atual de habilidade; nível 3 a partir de quatro vitórias.
- Ao alcançar o nível 3, evoluir uma única vez: somar 2 à vida máxima e à vida atual, até o limite. Manter ID, seed, nome e afinidade da espécie. Mostrar a forma evoluída com uma borda geométrica simples, sem exigir nova arte.

### Amuleto de vínculo

- Receita: 1 circuito + 1 placa de ferro; fabricar com `J` fora de uma batalha.
- `U` equipa ou desequipa o amuleto no companheiro selecionado, apenas fora de batalha. Equipar consome um amuleto; desequipar devolve um.
- O amuleto soma +1 ao dano normal e à habilidade do companheiro. Cada criatura tem o próprio slot e o efeito é salvo.
- A fabricação é um bônus da rota industrial, sem bloquear capturas, progressão por vitórias ou uso do tônico.

### Tônico de recuperação

- Receita de campo: 1 bio-selo + 1 madeira; fabricar com `Y` fora de uma batalha.
- `H` consome um tônico em uma batalha ativa e recupera 2 HP, sem exceder a vida máxima do companheiro.
- A batalha continua avançando. Usar o tônico inicia uma recarga de 4 segundos; sem item, com vida cheia ou durante recarga, a ação informa por que não foi usada e não consome item.
- Não introduzir coleta de plantas, nova bancada, efeitos temporários ou geração de som/imagem.

### HUD, controles e save

- Reaproveitar as teclas sem uso no mapa atual: `J` fabricar amuleto, `U` equipar, `Y` fabricar tônico e `H` usar durante batalha. Mostrar os controles e as quantidades disponíveis na interface.
- Salvar quantidade dos itens, afinidade derivada da família, equipamento, estágio evolutivo, vida máxima/atual e recarga da batalha.
- Atualizar o formato para save v8. Um save v7 deve carregar sem perder inventário, posição/combustível do veículo, catálogo, vínculo ou uma batalha em andamento; itens novos começam em zero e os dados ausentes recebem valores compatíveis.
- Uma criatura antiga com quatro ou mais vitórias recebe a evolução ao carregar, sem acumular vida máxima duas vezes. Salvar e carregar novamente deve preservar o mesmo estágio.

## Fora deste pacote

- Árvore com múltiplas evoluções, raridade, reprodução, troca ou armazenamento amplo de equipe.
- Dezenas de afinidades, tabelas de dano complexas, status, poções com efeitos múltiplos e equipamentos com atributos aleatórios.
- Nova inteligência de combate ou combate controlado diretamente pelo jogador.
- Acesso ao espaço, PvP, geração ilimitada de espécies e arte externa.

## Tarefas

### Documentação

- [x] Atualizar roadmap, ideias do assistente e quadro de tarefas antes de programar.
- [x] Fazer o primeiro push documental em `master` antes da produção.

### Produção

- [x] Implementar afinidades, regra de vantagem, níveis e evolução idempotente.
- [x] Implementar receita, inventário, slot e bônus do amuleto.
- [x] Implementar receita, uso em combate, cura limitada e recarga do tônico.
- [x] Atualizar HUD, save v8 e migração compatível com saves anteriores.

### Critérios de saída

- [x] Testar cada afinidade contra sua vantagem, sem bônus acumulado, e ataques sem vantagem.
- [x] Testar níveis 1–3, desbloqueio de habilidade, evolução única e vida máxima/atual.
- [x] Testar criar, equipar e desequipar amuleto; confirmar o efeito no ataque normal e na habilidade.
- [x] Testar fabricar/usar tônico, cura máxima, ausência de item e recarga sem pausar o combate.
- [x] Salvar/carregar com itens, acessório equipado, evolução e batalha/recarga ativa.
- [x] Migrar fixtures v7 e versões anteriores sem perder rastreador, criaturas ou progresso.
- [x] Rodar importação Godot, suíte de verificação, smoke local e Graphify.
- [ ] Fazer o segundo push de código em `master`; confirmar Actions verde para smoke, Android, Web, Windows, uploads e Pages.

## Registro de execução

- **Push documental:** `f3ba77a`; Actions run #28 verde (smoke, exports Android/Web/Windows, uploads e Pages).
- **Push de código:** `b4361ca`.
- **Actions:** run #29 verde (smoke, exports Android/Web/Windows, uploads e Pages).
- **Commit estável:** `b4361ca`.
