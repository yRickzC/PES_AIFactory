# Update 0.14 — Energia industrial básica

## Origem e decisão

- A visão pede que energia, terreno, distância e gargalos criem decisões na fábrica. O Update 0.13 trouxe a primeira linha de petróleo, mas bomba extratora e refinaria ainda funcionam sem energia.
- Carbono é um recurso finito já acessível no planeta inicial, e o combustível refinado tem uma densidade de energia maior. Isso permite provar geração e consumo sem inventar outro minério, combustível ou receita química.
- Eletrificar todas as máquinas agora alteraria a fábrica antiga, exigiria recalibrar o começo do jogo e criaria dependência de energia antes de validar a nova rede. Esta fatia aplica energia somente às duas máquinas do novo processo de petróleo; as máquinas anteriores ficam mecânicas até um pacote de migração próprio.

## Objetivo

Fazer o jogador posicionar e abastecer um gerador, conduzir energia por postes e manter a extração e o refino ativos sem descartar petróleo nem apagar o progresso quando a rede fica sem carga.

## Escopo fechado

### Gerador e combustível

- O gerador (`power_generator`) é construído em uma célula livre da superfície. Custo inicial planejado: 3 placas de ferro e 1 circuito.
- Um gerador com carga disponível fornece até 2 unidades de potência e tem um buffer de 6 unidades de carga. O buffer começa vazio.
- `E` perto do gerador transfere uma unidade de carbono do inventário para a carga, valendo 1 unidade. Combustível refinado vale 3 unidades.
- Combustível refinado é usado primeiro quando há 3 vagas livres. Com 1 ou 2 vagas, carbono é preferido; sem carbono, o combustível refinado completa o buffer e a energia que excede o limite é perdida.
- Enquanto o gerador fornece energia a pelo menos um consumidor, queima 1 unidade de carga a cada 60 segundos. Um gerador parado ou sem consumidores conectados não queima combustível.
- O gerador não recebe combustível automaticamente do inventário. A interação local explicita abastecimento e permite planejar visitas a cada máquina.

### Rede e capacidade

- Postes (`power_pole`) são colocados em células livres e custam 2 fios de cobre e 1 madeira. `F3` seleciona gerador e `F4` seleciona poste.
- Geradores e postes conectam-se quando a distância Manhattan entre eles é de até 4 tiles. Uma bomba ou refinaria conecta-se à rede quando fica a até 2 tiles Manhattan de qualquer gerador ou poste da rede.
- Cada bomba extratora e cada refinaria consome 1 unidade de potência. Um gerador pode manter as duas ativas ao mesmo tempo; geradores conectados somam capacidade.
- Quando uma rede recebe mais demanda que capacidade, consumidores são atendidos numa ordem estável por posição da célula. A interface mostra capacidade, demanda e máquinas sem energia.
- Se um consumidor estiver ao alcance de duas redes desconectadas, ele pertence à rede com condutor mais próximo; empate usa a ordem estável das redes. Isso evita que uma máquina conte como carga em duas redes.
- Não há bateria, perda em cabo, tensão, curto-circuito, prioridade configurável, energia para a vila ou rede entre planetas.

### Comportamento das máquinas

- Somente `pumpjack` e `refinery` exigem energia nesta atualização. Mineradoras de minério, esteiras, fundidoras, canteiros, tubos de fluido e tanques mantêm o comportamento anterior.
- Sem energia, bomba e refinaria pausam seus timers: jazida, carga no tubo, petróleo do tanque, buffer no inventário e progresso parcial de refino permanecem intactos.
- Ao reconectar energia, a máquina continua do mesmo ponto. Desmontar gerador ou poste não desmonta nem apaga carga de outra máquina; a rede é calculada a partir das peças existentes.
- A indicação no mapa usa formas geométricas e uma marca simples de estado. O HUD mostra combustível no gerador, capacidade consumida e consumidores desconectados.

### Save e migração

- Avançar save v12 para v13.
- Persistir carga restante e timer de queima do gerador. Conexões e máquinas alimentadas são recalculadas ao carregar, não salvas como estado duplicado.
- Ao carregar, carga fica entre 0 e 6, o timer entre 0 e 59,999 segundos, direção de construção cardinal e células da rede válidas.
- Save v12 migra para v13 sem geradores ou postes e preserva jazidas, tubos, tanques, máquinas, combustível, veículo, vila e mercado.

## Fora do escopo

- Alimentar mineradoras, fundidoras, esteiras, lavouras, torres, veículos, NPCs ou naves.
- Baterias, acumuladores, energia armazenada em postes, tensão, perdas, danos, apagões de combate ou prioridade manual.
- Geradores a gás, solar, geotérmica, nuclear ou alimentados diretamente por líquidos.
- Abastecimento automático por esteira, trabalhador ou robô; comércio de energia e geração interplanetária.
- Eletrificar a progressão inicial antes de validar este circuito curto.
- Arte, sons ou imagens gerados externamente.

## Tarefas

### Documentação

- [x] Registrar Update 0.13 estável: plano `c297f90`/run #38 e código `6f711d3`/run #39.
- [x] Fechar escopo, combustível, demanda, alcance, ordenação de capacidade, save v13 e critérios de teste.
- [x] Fazer o primeiro push desta versão apenas com documentação e confirmar Actions verde (`fa3d29f`, run #40).

### Produção

- [x] Construir e abastecer geradores com carbono e combustível refinado, respeitando capacidade e energia por item.
- [x] Calcular redes estáveis de geradores e postes e conectar consumidores próximos.
- [x] Pausar bomba e refinaria sem energia, preservando timers e recursos, e retomar sem duplicação.
- [x] Mostrar carga, capacidade, demanda e consumidores não atendidos no HUD e no mapa.
- [x] Salvar carga/timer em v13 e migrar save v12 sem remover petróleo, construções ou sistemas existentes.

### Verificação e entrega

- [x] Testar abastecimento com carbono e refinado, capacidade de 6, queima a cada 60 segundos e ausência de consumo sem carga atendida.
- [x] Testar conexão direta, extensão por postes, desconexão por distância, duas máquinas atendidas e sobrecarga com ordem determinística.
- [x] Testar bomba/refinaria sem energia, preservação de jazida/carga/timer e retomada ao reconectar.
- [x] Testar save v13, valores fora de limite e migração de save v12 com uma linha de petróleo já instalada.
- [x] Rodar Graphify, importação Godot, gameplay e smoke local.
- [x] Fazer o segundo push de código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages (`9fded5c`, run #41).

## Critérios de saída

- Uma rede simples de gerador e postes consegue alimentar uma bomba e uma refinaria, e uma rede desconectada deixa as máquinas inativas.
- Cada gerador abastecido tem 2 unidades de capacidade; excesso de demanda não produz energia nem alterna consumidores aleatoriamente.
- Carbono mantém a rede por 60 segundos por unidade; combustível refinado fornece 3 unidades de tempo e o timer só avança com consumidores alimentados.
- Falta de energia pausa a produção sem consumir jazida, fluido, inventário ou progresso de refino.
- Um save v12 migra para v13 sem perder a fábrica de petróleo e recebe zero geradores novos.
- A versão só fica estável depois dos testes locais e do workflow completo de Android, Web, Windows e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.13, plano `c297f90` (Actions run #38) e código `6f711d3` (Actions run #39) verdes.
- **Push documental:** `fa3d29f` em `master`; Actions run #40 verde em gameplay, Android, Web, Windows, uploads e Pages.
- **Verificação local:** Graphify atualizado; importação Godot, `tests/verify_game.gd` e smoke headless passaram. Os testes cobrem abastecimento, faixa, sobrecarga determinística, pausa, save v13 e migração v12.
- **Push de código:** `9fded5c` em `master`.
- **Actions do código:** run #41 verde; gameplay, Android, Web, Windows, uploads e Pages concluídos.
- **Resultado:** Update 0.14 estável; energia alimenta a linha de petróleo e respeita alcance, capacidade, combustível e saves existentes.
