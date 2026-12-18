# Update 0.17 — Estiradora de fio de cobre

## Origem e decisão

- A prioridade recebida do usuário é desenvolver a fábrica com cadeias úteis e desafio de logística, sem receitas artificiais de dezenas de etapas.
- O Update 0.2 já oferece fundição automática para placas, mas a placa volta direto ao inventário; fio de cobre e circuito ainda são craft manual.
- **Proposta do assistente:** ligar fundição, transporte e um processamento intermediário em uma linha curta. A placa de cobre já tem destino em fio, circuito e postes; não é necessário criar item novo.

## Objetivo

Montar a primeira rota física completa para transformar minério em fio útil: entrada de minério → fundidora → esteira de placa → estiradora → dois fios de cobre.

## Escopo fechado

### Saída da fundidora

- Quando uma esteira vazia estiver na direção da fundidora, a placa processada vai para a carga dessa esteira.
- Sem esteira na saída, manter o comportamento existente e entregar a placa ao inventário.
- Se houver uma esteira ocupada, manter a unidade de minério no `ore_buffer` e segurar o temporizador em 2,2 segundos; o lote só consome o minério quando a placa tem destino.
- A saída pela esteira serve às placas de cobre e ferro. O carbono continua usando a equivalência atual para placa de cobre.
- O bônus atual de trabalhador na fundidora continua multiplicando o tempo de processamento; não altera custo ou rendimento.

### Estiradora de fio

- Adicionar a construção `wire_mill`, custo de 2 placas de ferro e 1 circuito.
- Um cinturão que aponta para a estiradora pode entregar uma placa de cobre quando a entrada interna estiver vazia.
- A estiradora guarda uma única placa no campo genérico `cargo`, processa em 1 segundo e gera dois fios de cobre no inventário.
- A estiradora só aceita `copper_plate`. Uma placa de ferro ou carga interna ocupada deixa o item anterior na esteira sem perda.
- O jogador continua podendo fabricar fios manualmente com `Q`; o circuito continua sendo craftado com fio e placa de ferro.

### Dados, interface e compatibilidade

- Usar `direction`, `ore_buffer`, `cargo` e `timer` que já existem nas construções. Não adicionar campos de save nem migrar v13.
- Incluir a estiradora na seleção e no custo exibido. `F8` seleciona a construção; a esteira deve apontar para ela.
- A linha usa os desenhos geométricos atuais e um símbolo simples de bobina. Sem geração de imagem ou áudio.
- O estado da fábrica informa quando a fundidora ou estiradora aguarda espaço/carga.

## Fora do escopo

- Automatizar montagem de circuitos ou substituir o crafting manual já disponível.
- Saída de fios da estiradora para uma segunda esteira, divisores, filtros ou braços mecânicos.
- Novas ligas, itens, receitas químicas, gases ou elementos da tabela periódica.
- Alimentação elétrica da fundidora ou estiradora.
- Alterar o rendimento do trabalhador ou a progressão das perfuradoras.

## Tarefas

### Documentação

- [x] Registrar o Update 0.16 estável (`69c3de1`/run #46 e correção `288edf0`/run #47).
- [x] Definir entrada, saída, bloqueio e utilidade do fio produzido.
- [x] Fazer o primeiro push desta versão apenas com documentação e confirmar Actions verde (`906ab9d`, run #48).

### Produção

- [x] Direcionar placas da fundidora à esteira e conservar inventário como fallback.
- [x] Bloquear a fundidora sem consumir minério quando a saída estiver ocupada.
- [x] Adicionar a estiradora e alimentar sua entrada com uma placa de cobre pela esteira.
- [x] Produzir exatamente dois fios após um segundo e conservar a carga se estiver ocupada ou incompatível.
- [x] Atualizar nome, custo, desenho, controle F8 e estado legível da fábrica.
- [x] Preservar o crafting manual e o bônus do ferreiro.

### Verificação e entrega

- [x] Testar placa no inventário sem esteira e placa em esteira direcionada.
- [x] Testar saída bloqueada da fundidora com minério e progresso preservados.
- [x] Testar conversão de placa de cobre em dois fios, carga ocupada e placa incompatível.
- [x] Testar save/load v13 com fundidora pausada, carga na esteira e placa dentro da estiradora.
- [x] Rodar Graphify, gameplay e smoke local em Godot 4.7.2.
- [x] Fazer o segundo push de código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages (`a2fa089`, run #49).

## Critérios de saída

- Sem esteira, fundidora e crafting manual mantêm seu comportamento atual.
- Com esteira, a placa sai da fundidora uma única vez e chega à estiradora sem duplicação.
- A estiradora transforma cada placa de cobre em exatamente dois fios; ferro ou uma entrada ocupada ficam na esteira.
- Um bloqueio conserva ore buffer, progresso e carga até a linha continuar.
- Save v13 conserva o estado da linha sem novos campos.
- O update só fica estável depois do gameplay local e do workflow completo de Android, Web, Windows e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.16, plano `95f96c9` (Actions run #45), feature `69c3de1` (run #46) e correção de estado `288edf0` (run #47) verdes.
- **Push documental:** `906ab9d` (Actions run #48 verde para gameplay, exports Android/Web/Windows, uploads e Pages).
- **Verificação local:** `graphify update .`, gameplay (`tests/verify_game.gd`) e smoke headless passaram em Godot 4.7.2.
- **Push de código:** `a2fa089`.
- **Actions do código:** run #49 verde; gameplay, exports Android/Web/Windows, uploads e Pages passaram.
