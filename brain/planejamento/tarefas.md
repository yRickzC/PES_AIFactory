# Quadro de tarefas

O quadro acompanha tarefas pequenas, verificáveis e ligadas a uma versão. Não criar tarefa de código como concluída enquanto existir apenas documentação.

## Update documental inicial

- [x] Consolidar a visão de jogo recebida em documentos de planejamento.
- [x] Separar propostas e críticas do assistente da visão do usuário.
- [x] Definir primeiro pacote jogável e critérios de saída.
- [x] Registrar o fluxo de dois pushes por update: docs primeiro, implementação depois.

## Update 0.1 — Primeiro planeta jogável

### Design

- [x] Confirmar a pequena cadeia de produção e o objetivo final do protótipo no próprio GDD.
- [x] Fixar as ações de jogador e os controles de teclado/controle.
- [x] Escolher os poucos recursos do protótipo sem contradizer o catálogo de longo prazo.

### Programação

- [x] Ler a configuração de cena/projeto existente antes de substituir qualquer arquivo.
- [x] Implementar mundo procedural de superfície determinístico por seed.
- [x] Implementar movimentação, câmera, interação, inventário e HUD.
- [x] Implementar coleta manual e primeiro equipamento/máquina de extração.
- [x] Implementar um fluxo curto de processamento/receita e armazenamento.
- [x] Implementar a transição mínima para o subsolo e compartilhar a jazida.
- [x] Salvar seed e alterações essenciais para reabrir o protótipo.

### Arte e áudio

- [x] Usar formas, cores e ícones desenhados no próprio projeto para a primeira iteração.
- [x] Não gerar imagens nem áudio neste update.
- [x] Deixar som para depois; o feedback atual é visual.

### Verificação e entrega

- [x] Rodar importação e inicialização headless do Godot.
- [x] Rodar o smoke test de gameplay: mineradora → esteira → fundidora, save/load e jazida compartilhada.
- [x] Confirmar os exports Android, Web e Windows e o deploy Web no workflow #15; a máquina local não tem templates 4.7.2/SDK Android.
- [x] Atualizar o Graphify depois de alterações no código.
- [x] Fazer o segundo push do update em `master` e confirmar a conclusão do workflow.

## Update 0.2 — Circuito e materiais equivalentes

### Documentação

- [x] Escrever escopo, receitas, migração de save, controles e critérios de saída antes do código.
- [x] Fazer o primeiro push do update 0.2 em `master`.

### Produção

- [x] Ampliar a mineradora e a fundidora para aceitar minério de ferro, cobre e carbono.
- [x] Modelar uma família condutora: cobre ou carbono podem fornecer a entrada que vira placa de cobre/fio.
- [x] Produzir placa de ferro como uma cadeia distinta.
- [x] Adicionar receitas para fio de cobre e circuito, usando a placa condutora equivalente e ferro.
- [x] Criar um objetivo do protótipo que consome o circuito e dá utilidade a toda a cadeia.
- [x] Mostrar estoque e status suficiente para entender se uma máquina está sem minério, bloqueada ou processando.
- [x] Permitir desmontar uma construção com devolução parcial dos materiais para apoiar rearranjo da fábrica.
- [x] Migrar saves 0.1 sem apagar placas, máquinas ou seed.

### Verificação e entrega

- [x] Cobrir cobre e carbono como duas entradas equivalentes na produção de fio.
- [x] Cobrir ferro, produção de placa, fio, circuito, desmontagem e migração de save no smoke test.
- [x] Rodar importação e smoke test localmente com Godot 4.7.2.
- [x] Atualizar Graphify.
- [x] Fazer o segundo push de código em `master` e esperar Actions verde para Android/Web/Windows e Pages; commit `c0197b4`, run #17.

## Update 0.3 — Cavernas, combate e guardião

### Documentação

- [x] Fechar escopo de combate, sala procedural, recompensa, persistência e critérios de saída antes do código.
- [x] Fazer o primeiro push documental do update 0.3 em `master`.

### Produção

- [x] Gerar uma sala de dungeon reproduzível por seed e conectá-la à caverna.
- [x] Implementar lâmina, ataque direcional, esquiva, vida e HUD de combate.
- [x] Implementar guardião com investida, golpe em área, recuperação, segunda fase e reação leve a esquivas repetidas.
- [x] Abrir a saída e melhorar a habilidade da arma uma única vez ao vencer.
- [x] Persistir vida, dano/vitória do guardião e melhoria da arma; migrar saves 0.1 e 0.2.

### Verificação e entrega

- [x] Cobrir três layouts seedados, alcance/recarga de ataque, esquiva, padrões/adaptação, derrota, recompensa única, saves e migração 0.1/0.2.
- [x] Rodar importação e smoke test localmente com Godot 4.7.2.
- [x] Atualizar Graphify.
- [x] Fazer o segundo push de código em `master` e esperar Actions verde para Android/Web/Windows e Pages.

**Entrega estável:** commit `3b94e653997b5ae96da9a017424e8b2c35fd161b`; Actions run #19 passou em smoke test, exports Android/Web/Windows, uploads e Pages. Registro detalhado em [`update-0.3-cavernas-combate.md`](update-0.3-cavernas-combate.md).

## Update 0.4 — Vida selvagem e criaturas

### Documentação

- [x] Registrar a visão atualizada de criaturas ambientais, captura, catálogo e batalha em tempo real.
- [x] Fechar escopo, identidade por seed, regras de IA, persistência, critérios de saída e tarefas antes do código.
- [x] Fazer o primeiro push documental do update 0.4 em `master`.

### Produção

- [x] Gerar poucos templates compatíveis de criaturas, com identidade determinística e variação de espécie/indivíduo.
- [x] Simular criaturas passivas e predadoras com alimentação, descanso, detecção, perseguição e recuo.
- [x] Capturar criaturas, consultar catálogo e salvar a coleção sem duplicar identidades.
- [x] Permitir uma batalha automática em tempo real entre criatura aliada e criatura selvagem, com ações e habilidades próprias.
- [x] Dar à batalha uma recompensa de vínculo que destrave uma habilidade simples, sem criar itens sem uso.
- [x] Preservar conteúdo e identidade ao salvar, carregar e migrar saves 0.1–0.3.

### Verificação e entrega

- [x] Cobrir geração determinística, predação, captura/catálogo, batalhas, vínculo, save em batalha e migrações 0.1–0.3 no smoke test.
- [x] Rodar importação e smoke test localmente com Godot 4.7.2.
- [x] Atualizar Graphify.
- [x] Fazer o segundo push de código em `master` e esperar Actions verde para Android/Web/Windows e Pages.

**Entrega estável:** código em `ebd98338d5a8625a7522887ac5c41d5c78dc7281`; Actions run #21 passou em smoke test, exports Android/Web/Windows, uploads e Pages. Registro em [`update-0.4-vida-selvagem.md`](update-0.4-vida-selvagem.md).

## Update 0.5 — Vila viva, ofícios e relações

### Documentação

- [x] Registrar rotinas, relações, pedidos, negociação, escolhas cooperativas/hostis e persistência.
- [x] Separar a vila viva da expansão e defesa urbana, previstas para 0.6.
- [x] Fazer o primeiro push documental do update 0.5 em `master`.

### Produção

- [x] Gerar um vilarejo seedado com quatro NPCs, identidades únicas, profissões, casas e postos de trabalho.
- [x] Simular rotinas determinísticas em um ciclo diário curto.
- [x] Implementar pedidos de recursos, reputação coletiva, relação individual e intimidação com consequências.
- [x] Desbloquear uma troca útil do ferreiro sem criar recurso sem função.
- [x] Persistir relógio, vila, rotina, pedidos, relações, serviço e migração dos saves 0.1–0.4.

### Verificação e entrega

- [x] Cobrir geração, rotinas, pedidos, escolhas, reputação, serviço e migração no smoke test.
- [x] Rodar importação e smoke test localmente com Godot 4.7.2.
- [x] Atualizar Graphify e conferir o diff.
- [x] Fazer o segundo push de código em `master` e esperar Actions verde para Android/Web/Windows e Pages.

**Entrega estável:** commit `d15a79f28e3fa2491f79d6cbcf3dca42ee1f3037`; Actions run #23 verde para smoke, Android, Web, Windows e Pages.

## Update 0.6 — Expansão da vila e defesa

### Documentação

- [x] Fechar estruturas, causa/alcance do ataque, resposta defensiva, migração de save e limites de escopo.
- [x] Publicar [`update-0.6-cidade-e-defesa.md`](update-0.6-cidade-e-defesa.md) em `master` antes do código.

### Produção

- [x] Construir muralhas e torre de vigia com materiais existentes.
- [x] Ligar evento de invasão persistente à dungeon ativa próxima.
- [x] Permitir vencer/absorver ataque com defesa e preservar moradores/serviços.
- [x] Atualizar save para v6 e migrar saves 0.1–0.5.

### Verificação e entrega

- [x] Cobrir posicionamento, condições da dungeon, aviso, vitória/derrota e migrações.
- [x] Rodar importação, smoke e Graphify local.
- [x] Fazer o segundo push de código e confirmar Actions para Android/Web/Windows e Pages.

**Entrega estável:** código em `2c72337`; Actions run #25 passou em gameplay, exports Android/Web/Windows, uploads e Pages.

## Update 0.7 — Veículo terrestre e combustível

### Documentação

- [x] Ligar o veículo ao roadmap de exploração e transporte.
- [x] Definir veículo, custo, combustível, controles, persistência e limites do pacote.
- [x] Publicar [`update-0.7-veiculo-e-combustivel.md`](update-0.7-veiculo-e-combustivel.md) em `master` antes do código.

### Produção

- [x] Implementar construção e estado persistente de um único rastreador.
- [x] Integrar direção ao movimento e impedir uso dentro de cavernas.
- [x] Abastecer com carbono e consumir somente durante deslocamento.
- [x] Mostrar estado/combustível no HUD com formas primitivas.
- [x] Atualizar save para v7 e migrar saves 0.1–0.6.

### Verificação e entrega

- [x] Cobrir construção, controle pelas teclas, abastecimento, consumo, posição/timer de save, estacionamento e migrações.
- [x] Rodar Graphify, revisar diff, importar e executar smoke local.
- [x] Fazer o segundo push de código em `master` e confirmar Actions verde; `453f730`, run #27.

## Update 0.8 — Companheiros, equipamento e consumíveis

### Documentação

- [x] Registrar a visão do usuário e separar as escolhas de escopo propostas pelo assistente.
- [x] Publicar [`update-0.8-companheiros-equipamento.md`](update-0.8-companheiros-equipamento.md) em `master` antes de alterar código.
- [x] Atualizar o roadmap e o Brain com a evidência estável do 0.7.

### Produção

- [x] Adicionar três afinidades com um ciclo pequeno de vantagem, tipos visíveis no HUD e níveis derivados das vitórias.
- [x] Fazer vínculo nível 2 desbloquear habilidade e nível 3 aplicar uma evolução persistente, sem trocar a identidade da espécie.
- [x] Criar e equipar amuleto de vínculo com bônus de dano persistente.
- [x] Criar tônico de recuperação e permitir uso em batalha sem pausar, com cura limitada e recarga persistente.
- [x] Atualizar saves para v8, incluindo migração de v7 e preservação do veículo e das criaturas.

### Verificação e entrega

- [x] Cobrir afinidades, níveis, evolução, equipamento, tônico, recarga e save durante batalha.
- [x] Cobrir migração v7 para v8 e compatibilidade com saves anteriores.
- [x] Rodar Graphify, importar o projeto, executar a suíte e fazer smoke local.
- [x] Fazer o segundo push de código em `master` e confirmar Actions verde para Android, Web, Windows e Pages; `b4361ca`, run #29.

## Update 0.9 — Trabalho e autonomia dos moradores

### Documentação

- [x] Registrar a visão do usuário e identificar a menor fatia jogável de trabalho de moradores.
- [x] Separar a cooperação imediata da rota futura de trabalho forçado e suas consequências.
- [x] Publicar [`update-0.9-trabalho-e-autonomia.md`](update-0.9-trabalho-e-autonomia.md) em `master` antes de alterar código.
- [x] Registrar a estabilidade do Update 0.8: código `b4361ca`, Actions run #29 verde.

### Produção

- [x] Permitir que o ferreiro com pedido concluído seja contratado perto de uma fundidora do jogador.
- [x] Fazer o trabalhador caminhar até o posto durante a fase de trabalho e melhorar a velocidade da fundidora em 50% enquanto estiver trabalhando.
- [x] Pausar o bônus durante descanso, hostilidade ou abrigo de invasão; dispensar ao desmontar a máquina.
- [x] Persistir a associação do trabalhador e atualizar saves para v9 com migração de v8.

### Verificação e entrega

- [x] Cobrir contratação, bloqueios de reputação/relação, rotina, bônus único, hostilidade e desmontagem.
- [x] Cobrir save v9 e migração v8 sem perder vila, veículo, criaturas ou fábrica.
- [x] Rodar Graphify, importação Godot, suíte de gameplay e smoke local.
- [x] Fazer o segundo push de código `ab2a772` em `master` e confirmar Actions run #31 verde para Android, Web, Windows e Pages.

## Update 0.10 — Cultivo e comida de campo

### Documentação

- [x] Registrar o ciclo manual de plantio, crescimento, colheita e uso da comida.
- [x] Separar a decisão do assistente de deixar automação agrícola para uma versão posterior.
- [x] Publicar [`update-0.10-cultivo-e-comida.md`](update-0.10-cultivo-e-comida.md) em `master` antes do código.
- [x] Registrar o Update 0.9 como estável: código `ab2a772`, Actions run #31 verde.

### Produção

- [x] Adicionar canteiro, controles de plantio/colheita e uma fruta solar.
- [x] Adicionar semente renovável, progresso de crescimento e persistência v10.
- [x] Usar a comida para uma cura útil e limitada.

### Verificação e entrega

- [x] Testar custo, plantio, maturidade, colheita, cura, desmontagem e ausência de duplicação.
- [x] Migrar v9 para v10 preservando veículo, fábrica, vila, criaturas e relações.
- [x] Rodar Graphify, importação Godot, suíte de gameplay e smoke local.
- [x] Fazer o segundo push de código em `master` e confirmar Actions verde para Android, Web, Windows e Pages (commit `f1fa819`, run #33).

## Update 0.11 — Fazendeiro cooperativo

### Documentação

- [x] Registrar a automação agrícola como continuação do cultivo manual estável do 0.10.
- [x] Reusar o fazendeiro, o contrato social, a rotina e a célula de trabalho persistidos pelo sistema atual.
- [x] Publicar [`update-0.11-fazendeiro-cooperativo.md`](update-0.11-fazendeiro-cooperativo.md) em `master` antes do código.
- [x] Registrar o Update 0.10 como estável: código `f1fa819`, Actions run #33 verde.
- [x] Atualizar o Graphify após consolidar o Brain.

### Produção

- [x] Permitir contratar ou dispensar o fazendeiro com `P` quando os requisitos sociais forem atendidos.
- [x] Atribuir um fazendeiro a um canteiro livre, acessível e próximo.
- [x] Plantar e colher automaticamente somente quando o fazendeiro estiver trabalhando no canteiro.
- [x] Reusar a semente, os itens de colheita e o progresso persistente da versão atual.

### Verificação e entrega

- [x] Testar vínculo com o canteiro, horário, alcance, acesso, semente insuficiente e colheita única.
- [x] Testar dispensa, hostilidade, ameaça, abrigo e desmontagem para que nenhum contrato órfão permaneça.
- [x] Confirmar save v10, migração anterior, teste de gameplay, smoke e Graphify.
- [x] Fazer o segundo push de código em `master` e confirmar Actions verde para Android, Web, Windows e Pages (código `259dd23`, run #35).

## Backlog depois de 0.6

- [x] 0.7 — veículo terrestre e logística intermediária.
- [x] 0.8 — progressão de criaturas com tipos, níveis, evolução, acessórios e consumíveis utilizáveis pelo jogador durante as batalhas em tempo real.
- [x] 0.9 — contratar um morador para operar uma máquina existente pela rota cooperativa.
- [x] 0.10 — adicionar o primeiro ciclo de agricultura manual com comida útil; estável em `f1fa819`, Actions run #33.
- [x] 0.11 — contratar o fazendeiro da vila para manter um canteiro; estável em `259dd23`, Actions run #35.
- [x] 0.12 — abrir um mercado local com o comerciante existente; estável em `4c31808`, Actions run #37. Plano: [`update-0.12-mercado-local.md`](update-0.12-mercado-local.md).
- [x] 0.13 — criar o primeiro circuito fluido com petróleo, refinaria e combustível refinado; estável em `6f711d3`, Actions run #39. Plano `c297f90`: [`update-0.13-petroleo-e-combustivel.md`](update-0.13-petroleo-e-combustivel.md).
- [x] 0.14 — alimentar bomba extratora e refinaria com uma rede elétrica curta; estável em `9fded5c`, Actions run #41. Plano `fa3d29f`: [`update-0.14-energia-industrial.md`](update-0.14-energia-industrial.md).
- [x] 0.15 — transportar combustível refinado pela esteira até o gerador; estável em `9825601`, Actions run #44. Plano: [`update-0.15-combustivel-automatizado.md`](update-0.15-combustivel-automatizado.md).
- [x] 0.16 — introduzir mineração elétrica de superfície usando a rede existente, sem substituir perfuradoras mecânicas; estável em `288edf0`, Actions run #47. Plano: [`update-0.16-mineracao-eletrica.md`](update-0.16-mineracao-eletrica.md).
- [x] 0.17 — levar placas da fundidora por esteira até uma estiradora de fio de cobre; estável em `a2fa089`, Actions run #49. Plano: [`update-0.17-estiradora-fio-cobre.md`](update-0.17-estiradora-fio-cobre.md).
- [x] 0.18 — enviar os fios pendentes da estiradora por esteira, com retenção e save v14; estável em `acec947`, Actions run #51. Plano: [`update-0.18-saida-de-fios.md`](update-0.18-saida-de-fios.md).
- [x] 0.19 — montar circuitos automaticamente com dois fios e uma placa de ferro recebidos por esteira; estável em `a57d27a`, Actions run #53. Plano: [`update-0.19-montadora-de-circuitos.md`](update-0.19-montadora-de-circuitos.md).
- [x] 0.20 — reunir saídas de esteira em um depósito local de 20 itens que o jogador recolhe com `E`; estável em `7ef1908`, Actions run #55. Plano: [`update-0.20-deposito-de-carga.md`](update-0.20-deposito-de-carga.md).
- [x] 0.21 — enviar os circuitos da montadora pela esteira até o depósito, com fila e bloqueio sem perda; estável em `6ace460`, Actions run #57; plano: [`update-0.21-saida-de-circuitos.md`](update-0.21-saida-de-circuitos.md).
- [x] 0.22 — distribuir cargas de uma esteira entre duas saídas laterais, com alternância e buffer sem perdas; estável em `c585ad8`, Actions run #59; plano: [`update-0.22-distribuidor-de-correias.md`](update-0.22-distribuidor-de-correias.md).
- [x] 0.23 — combinar duas entradas de esteira em uma saída, com alternância e buffer sem perdas; estável em `d12a41c`, Actions run #61; plano: [`update-0.23-combinador-de-correias.md`](update-0.23-combinador-de-correias.md).
- [x] 0.24 — dar uma opção de maior vazão às linhas com uma esteira rápida de custo industrial; estável em `28181d6`, Actions run #63; plano: [`update-0.24-esteira-rapida.md`](update-0.24-esteira-rapida.md).
- [x] 0.25 — encaminhar um item-alvo pela lateral esquerda do distribuidor e os outros pela direita; estável em `a095457`, Actions run #65. Plano: [`update-0.25-distribuidor-por-item.md`](update-0.25-distribuidor-por-item.md).
- [x] 0.26 — permitir alternância ou prioridade de entrada no combinador sem perder a carga; estável em `f1a88d6`, Actions run #67. Plano: [`update-0.26-prioridade-do-combinador.md`](update-0.26-prioridade-do-combinador.md).
- [x] 0.27 — cruzar uma linha horizontal e uma vertical sem misturar suas cargas; estável no código `fbc3f36`, Actions run #69 verde. Plano: [`update-0.27-cruzamento-de-esteiras.md`](update-0.27-cruzamento-de-esteiras.md).
- [x] 0.28 — exportar automaticamente os itens guardados no depósito pela seta, com preferência circular sem perdas; estável no código `ebd1f08`, Actions run #71 verde. Plano: [`update-0.28-saida-automatica-deposito.md`](update-0.28-saida-automatica-deposito.md).
- [x] 0.29 — filtrar a saída automática do depósito por um tipo presente no estoque, mantendo o round-robin quando o filtro estiver desligado; estável no código `4497e03`, Actions run #73 verde. Plano `9112d9c`: [`update-0.29-filtro-deposito.md`](update-0.29-filtro-deposito.md).
- [x] 0.30 — produzir uma chapa de aço com ferro e carbono e usá-la na perfuradora avançada; estável no código `b8dc5b8`, Actions run #75 verde. Plano `5441965`: [`update-0.30-liga-de-aco.md`](update-0.30-liga-de-aco.md).
- [x] 0.31 — selecionar explicitamente a receita da fundidora e manter o modo automático como padrão; estável no código `7675846`, Actions run #77 verde. Plano `a36d6a4`: [`update-0.31-receita-fundidora.md`](update-0.31-receita-fundidora.md).
- [x] 0.32 — identificar visualmente o modo em cada fundidora para facilitar a leitura de linhas paralelas; estável no código `fcce576`, Actions run #79 verde. Plano `4dfb456`: [`update-0.32-indicador-fundidora.md`](update-0.32-indicador-fundidora.md).
- [x] 0.33 — introduzir floresta, deserto e terras altas com distribuições regionais dos recursos existentes; estável no código `b09e890`, Actions run #81. Documentação `f8bb4a5`, run #80. [`update-0.33-biomas-regionais.md`](update-0.33-biomas-regionais.md).
- [x] 0.34 — direcionar a geração dos sete animais existentes por preferência de habitat, conservando a IA, os encontros e o save atual; estável no código `52e6786`, Actions run #83. Plano `b1282d7`, run #82. [`update-0.34-habitats-regionais.md`](update-0.34-habitats-regionais.md).
- [x] 0.35 — ligar dois depósitos por uma rota ferroviária reta com carga real, buffers locais, combustível finito e um único trem; rastreador permanece transporte exploratório. Estável no código `d6f4ca2`, Actions run #85. [`update-0.35-trem-de-carga.md`](update-0.35-trem-de-carga.md).
- [x] 0.36 — gerar identidade legível e aparência simples para espécies inteligentes dos moradores, estável por seed e persistente em save v28. Estável no código `d63ffd1`, Actions run #87; plano `481f1c0`, run #86. [`update-0.36-especies-inteligentes.md`](update-0.36-especies-inteligentes.md).
- [x] 0.37 — iniciar a cadeia de elementos químicos com silício extraível, wafer processado e aplicação útil na perfuradora avançada; persistir o minério em save v29. Código `cdec09e`, Actions #89 verde; plano `764526a`, Actions #88. [`update-0.37-silicio-e-wafer.md`](update-0.37-silicio-e-wafer.md).
- [x] 0.38 — acrescentar alumínio como próximo elemento industrial útil: extração determinística, placa processada e uso na esteira rápida; persistir em save v30. Código `74ec3ea`, Actions #91 verde; plano `d20c7b2`, Actions #90. [`update-0.38-aluminio-industrial.md`](update-0.38-aluminio-industrial.md).
- [x] 0.39 — mostrar pilares de minério na caverna vinculados às jazidas de superfície pelo mesmo identificador e quantidade; mineração e perfuração atualizam a reserva compartilhada. Estável no código `d828432`, Actions #93; plano `ac4ce92`, Actions #92. [`update-0.39-pilares-sincronizados.md`](update-0.39-pilares-sincronizados.md).
- [x] 0.40 — cadastrar e integrar os 118 elementos com IDs estáveis, depósitos seedados, produtos de fundição, catálogo, logística e mercado; migrar saves v30→v31 sem perda. Estável: documentação `8a9264b`/Actions #94; código `a10a51d`/Actions #95, gameplay, exports Android/Web/Windows e Pages verdes: [`update-0.40-catalogo-periodico.md`](update-0.40-catalogo-periodico.md).
- [x] 0.41 — combinar 2 minérios de níquel e 2 de cromo em 1 nichrome na fundidora, usar a liga na perfuradora avançada e integrar com mercado, depósito, esteira e trem; migrar v31→v32. Estável: plano `56f04ab`/Actions #96; código `63c1ef7`/Actions #97, gameplay, exports Android/Web/Windows e Pages verdes: [`update-0.41-liga-de-niquel-cromo.md`](update-0.41-liga-de-niquel-cromo.md).
- [x] 0.42 — fazer a estiradora converter barra de níquel em fios, aceitar cobre/níquel em circuitos e migrar fila tipada do save v32→v33. Estável: plano `d082ab7`/Actions #98; código `8eafb16`/Actions #99, gameplay, exports Android/Web/Windows e Pages verdes. [`update-0.42-fio-de-niquel-e-circuitos.md`](update-0.42-fio-de-niquel-e-circuitos.md).
- [x] 0.43 — fundir 2 minérios de cobre e 1 de estanho em bronze e usar duas barras no custo da locomotiva; migrar saves v33→v34. Estável: plano `6d86d49`/Actions #100; código `49167b4`/Actions #101, gameplay, exports Android/Web/Windows e Pages verdes. [`update-0.43-bronze-para-locomotivas.md`](update-0.43-bronze-para-locomotivas.md).
- [x] 0.44 — gerar lava por seed, bloquear caminhada e máquinas sem uma fundação refratária, permitir mineração em depósitos sob lava e migrar saves v34→v35. Estável: plano `2c12bbd`/Actions #102; código `363594b`/Actions #103, gameplay, exports Android/Web/Windows e Pages verdes. [`update-0.44-bioma-vulcanico-fundacao.md`](update-0.44-bioma-vulcanico-fundacao.md).
- [x] 0.45 — gerar região fria por seed e adicionar aquecedores elétricos que mantêm fábricas e logística em operação; saves existentes permanecem compatíveis. Estável: plano `c5270de`/Actions #104; código `50d3f87`/Actions #105, gameplay, exports Android/Web/Windows e Pages verdes. [`update-0.45-frio-e-aquecedores.md`](update-0.45-frio-e-aquecedores.md).
- [x] 0.46 — construir uma base de lançamento, lançar um satélite de levantamento e liberar a visão aérea do planeta; migrar o desbloqueio orbital em save v36. Plano `30d3753`/Actions #106 e código `dc5c74f`/Actions #107 verdes em gameplay, exports Android/Web/Windows e Pages: [`update-0.46-satelite-orbital.md`](update-0.46-satelite-orbital.md).
- [x] 0.47 — dividir os scripts em módulos de até 400 linhas; adicionar joystick, botões touch, inventário/hotbar, debug opcional, pixel art 16×16 e árvores com copa sobreposta. Código `bac960d`, Actions #110 verde para gameplay, exports Android/Web/Windows e Pages: [`update-0.47-jogabilidade-mobile-ui.md`](update-0.47-jogabilidade-mobile-ui.md).
- [x] 0.48 — abrir uma oficina touch após o satélite; montar casco, computador, motores e tanques numa grade conectada, alternar deck lógico/visual, calcular massa/empuxo/capacidade, abastecer e lançar apenas com configuração viável. Estável: plano `b70c4a9`/Actions #111 e código `6a93002`/Actions #112 verdes em gameplay, exports Android/Web/Windows e Pages. Escopo em [`update-0.48-nave-modular.md`](update-0.48-nave-modular.md).
- [x] 0.49 — gerar um sistema orbital local por seed e permitir viagens entre órbitas com combustível calculado por distância, massa e empuxo; exigir reserva para retorno, sem pouso ou risco de encalhe. Estável: plano `598a499`/Actions #113 e código `11cbdaa`/Actions #114 verdes em gameplay, Android/Web/Windows e Pages. Escopo em [`update-0.49-rotas-orbitais.md`](update-0.49-rotas-orbitais.md).
- [x] 0.50 — polir a experiência touch existente, mochila/ajuda, hotbar sem sobreposição e distinguir rocha/lava em pixel art 16×16 sem duplicar recursos do 0.47. Estável: plano `5367cff`/Actions #116 e código `59f030a`/Actions #117 verdes em gameplay, Android/Web/Windows e Pages. Escopo em [`update-0.50-interface-mobile-legivel.md`](update-0.50-interface-mobile-legivel.md).
- [x] 0.51 — primeira rota local de cargueiro com origem que produz, destino com necessidade, manifesto e registro de viagem investigável; manter a rota seedada e coerente com o mapa 0.49. Estável: plano `75d0b15`/Actions #118 e ajuste de identidade `a254263`/Actions #119; código `1e50b04`/Actions #120 verdes em gameplay, Android/Web/Windows e Pages. Escopo em [`update-0.51-rede-de-cargueiros.md`](update-0.51-rede-de-cargueiros.md).
- [x] 0.52 — abrir comércio orbital no destino do cargueiro: vender placas por demanda limitada, comprar combustível com estoque finito, transferir combustível aos tanques e salvar o mercado em v40; remover `PES` do identificador Android. Estável: plano `4f7059c`, código `671f6d2`, Actions #122 verdes em gameplay, Android/Web/Windows e Pages. Escopo em [`update-0.52-entreposto-orbital.md`](update-0.52-entreposto-orbital.md).
- [x] 0.53 — justificar o estoque de combustível do entreposto por uma remessa orbital seedada: refinaria do planeta inicial → `dry_orbit`; só a chegada do cargueiro abastece o estoque finito, sem marcador animado no mapa. Salvar v41 e migrar v40 sem perder saldo. Estável: plano `76dbbca`, código `c51b29e`, Actions #124 verdes em gameplay, Android/Web/Windows e Pages. Escopo em [`update-0.53-rede-de-abastecimento-orbital.md`](update-0.53-rede-de-abastecimento-orbital.md).
- [x] 0.54 — implementar inventário em slots arrastáveis e save v42, painel de desenvolvedor F3 no desktop, câmera 1,3× mais próxima, biomas V2 com temperatura/umidade e personagem pixel art estático sem animações cosméticas. Estável: código `dd3c1ac`, Actions #126 verde em gameplay, Android, Web, Windows e Pages. Plano e referências públicas em [`update-0.54-inventario-e-biomas-v2.md`](update-0.54-inventario-e-biomas-v2.md).
- [x] 0.55 — depois do pedido de pedra, o explorador oferece pista determinística para a dungeon real; derrotar o guardião e voltar paga créditos/reputação/relação uma vez, salvo em v43. Estável: plano `4082775`, código `a679b22`, Actions #128 verdes em gameplay, Android/Web/Windows e Pages. Plano: [`update-0.55-rumor-do-explorador.md`](update-0.55-rumor-do-explorador.md).
- [x] 0.56 — máquinas e logística param acima do limite de calor até um cooler ligado cobrir até quatro células; cooler usa placas de alumínio/aço e circuito, selecionável por Shift+F2 ou hotbar touch, salva como construção existente e deixa a versão do save em v43. Estável: plano `85a1260`/Actions #129 e código `5e81287`/Actions #130 verdes em gameplay, Android/Web/Windows e Pages. Plano: [`update-0.56-resfriamento-industrial.md`](update-0.56-resfriamento-industrial.md).
- [x] 0.57 — quando frio ou calor extremo pausa estruturas, HUD normal informa quantas e se precisa de aquecedor/resfriador; alerta compacto em desktop/touch, sem substituir a tela de dev F3 nem aparecer quando a fábrica opera. Sem mudança de save. Estável: plano `dd9f439`/Actions #131 e código `b139dee`/Actions #132 verdes em gameplay, Android/Web/Windows e Pages. Plano: [`update-0.57-alerta-termico-hud.md`](update-0.57-alerta-termico-hud.md).
- [x] 0.58 — ferreiro cooperativo contratado abastece sua fundidora com minérios de receita guardados em depósito adjacente durante o expediente; preservar produção +50%, capacidade/buffers e save v43, com feedback de status claro. Estável: plano `72d2a83`/Actions #133 e código `cab28c7`/Actions #134 verdes em gameplay, Android/Web/Windows e Pages. Plano: [`update-0.58-ferreiro-abastece-fundidora.md`](update-0.58-ferreiro-abastece-fundidora.md).
- [x] 0.59 — construir marcos urbanos em locais seguros fora dos distritos existentes e liberar um raio de construção para paredes e torres; reutilizar o mapa de cidade e save v43. Estável: plano `f2034df`/Actions #135 e código `a32891b`/Actions #136 verdes em gameplay, exports Android/Web/Windows e Pages. Plano: [`update-0.59-marco-urbano.md`](update-0.59-marco-urbano.md).
- [x] 0.60 — permitir que dungeons próximas ataquem distritos urbanos e fazer as muralhas/torres do distrito alvo definirem a defesa local; manter save v43 e dar destino padrão da vila aos saves antigos. Estável: plano `cefd901`/Actions #137 e código `baa7c9f`/Actions #138 verdes em gameplay, exports Android/Web/Windows e Pages. Plano: [`update-0.60-defesa-distritos.md`](update-0.60-defesa-distritos.md).
- [x] 0.61 — usar o lingote periódico de urânio como combustível de seis cargas no gerador; permitir abastecimento manual e por correia sem exceder a capacidade; manter save v43. Plano `bf65738`/Actions #139 e código `3ab3b91`/Actions #140 verdes em gameplay, exports Android/Web/Windows e Pages. [`update-0.61-uranio-combustivel.md`](update-0.61-uranio-combustivel.md).
- [x] 0.62 — colocar uma jazida subterrânea de 6–10 minérios de urânio por seed na saída da dungeon, liberada após o guardião; permitir mineração, fundição e abastecimento do gerador; preservar o saldo em save v43. Estável: plano `fa14ab1`/Actions #141 e código `1dd4205`/Actions #142 verdes em gameplay, exports Android/Web/Windows e Pages. [`update-0.62-veio-de-uranio-na-dungeon.md`](update-0.62-veio-de-uranio-na-dungeon.md).
- [x] 0.63 — instalar porões conectados de 24 unidades, transferir itens pelo painel touch antes ou durante a órbita, e contabilizar o peso no empuxo/combustível das rotas; persistir em save v43. Estável: plano `524117d`/Actions #143 e código `ef367be`/Actions #144 verdes em gameplay, exports Android/Web/Windows e Pages; importação Godot e suíte completa passaram. [`update-0.63-porao-de-carga.md`](update-0.63-porao-de-carga.md).
- [x] 0.70 — pacote grande de reforma de arte, personagens/entidades distintas, animação de ferramentas e dano, inventário de slots e janela de NPC, início de mundo sem itens gratuitos e fabricação inicial de esteira. Estável em `master`: código `9287169`, Actions #146 verde em gameplay, Android/Web/Windows e Pages; importação e suíte completa passaram localmente. Inspeção visual ainda depende de sessão gráfica. Plano: [`update-0.70-reforma-visual-e-jogabilidade.md`](update-0.70-reforma-visual-e-jogabilidade.md).
- [x] 0.71 — registrar e apresentar eventos orgânicos derivados de caçadas reais, raids de dungeon e cargueiros com rota/manifesto existentes; persistir causa, local, participantes, objetivo, janela de resposta, risco/recompensa e resultado. Estável em `master`: código `a4dfcff`, Actions #148 verde em smoke, Android/Web/Windows e Pages; importação e suíte completa passaram localmente. Inspeção manual da janela gráfica segue sem evidência nesta sessão. Plano: [`update-0.71-eventos-organicos.md`](update-0.71-eventos-organicos.md).
- [x] 0.72 — revisar arte, personagens, criaturas, itens, animações de impacto, inventário drag-and-drop, janelas de NPC e começo sem itens grátis; estável em `a4bab4a`, Actions #151. Plano: [`update-0.72-art-e-interface.md`](update-0.72-art-e-interface.md).
- [x] 0.73 — expandir a cidade com moradias funcionais e moradores procedurais; estável em `511598f`, Actions #153. Plano: [`update-0.73-cidade-em-expansao.md`](update-0.73-cidade-em-expansao.md).
- [x] 0.74 — mostrar contratos de fazendeiros e ferreiros na janela de NPC, com estados, requisitos, contratar/dispensar por toque e teclado; estável em `ed52ef4`, Actions #155. Plano: [`update-0.74-contratos-painel-npc.md`](update-0.74-contratos-painel-npc.md).
- [x] 0.75 — fabricar e equipar botas e broche pela mochila, por arraste no desktop ou toque no mobile; migrar save v43 para v44. Estável em `b81a559`, Actions #157. Plano: [`update-0.75-acessorios-equipaveis.md`](update-0.75-acessorios-equipaveis.md).
- [x] 0.76 — recrutar um ferreiro da vila para alojamento na nave e automatizar uma fundição orbital de minério de ferro/carbono para aço; save v45. Estável em `fa6c222`, Actions #159. Plano: [`update-0.76-tripulacao-e-fundicao-orbital.md`](update-0.76-tripulacao-e-fundicao-orbital.md).
- [x] 0.77 — ampliar a tripulação para dois ofícios, recrutar fazendeiro e produzir comida/sementes em hidroponia orbital, com limite de porão e save v46. Estável em `53c9218`, Actions #161 verdes em gameplay, Android/Web/Windows e Pages; importação e suíte completa passaram. Plano: [`update-0.77-hidroponia-e-tripulacao.md`](update-0.77-hidroponia-e-tripulacao.md).
- [x] 0.78 — adicionar interceptação manual de cargueiro com canhão e cápsula de abordagem, gasto de munição/combustível, saque limitado pelo porão, consequência no destino e save v47. Estável em `master`: código `cab4ca7`, Actions #163 verdes em gameplay, exports Android/Web/Windows e Pages; importação e suíte completa passaram localmente. Plano: [`update-0.78-interceptacao-cargueiro.md`](update-0.78-interceptacao-cargueiro.md).
- [x] 0.79 — equipar um scanner orbital, reconhecer o ambiente e as assinaturas minerais dos cinco corpos por seed, gastar combustível sem consumir a reserva de retorno e salvar descobertas em v48. Estável em `master`: código `b95ada5`, Actions #165 verdes em smoke, Android, Web, Windows e Pages; suíte completa passou localmente. Plano: [`update-0.79-levantamento-orbital.md`](update-0.79-levantamento-orbital.md).
- [x] 0.80 — refazer pixel art, inventário e janela de NPC, ferramenta na mão e feedback de impacto, mantendo F3 no desktop e início sem correias. Estável em `a805b98`, Actions run `50530645377` passou gameplay, Android/Web/Windows e Pages. Plano: [`update-0.80-arte-e-interacao.md`](update-0.80-arte-e-interacao.md).
- [x] 0.81 — retroajustar naves antigas na doca inicial e explorar três superfícies procedurais via cápsula, minerar assinaturas e salvar esgotamento/retorno em v49, sem pousar a nave principal. Estável em `01d25cc`, Actions run `50533209623` passou gameplay, Android/Web/Windows e Pages. Plano: [`update-0.81-expedicao-de-superficie.md`](update-0.81-expedicao-de-superficie.md).
- [x] 0.82 — gerar fauna determinística por corpo, reutilizar IA/captura/batalha em tempo real, expor ações na UI da cápsula e salvar habitats por corpo em v50. Estável em `3712384`, Actions run `50536431619` passou gameplay, Android/Web/Windows e Pages. Plano: [`update-0.82-ecologia-superficies.md`](update-0.82-ecologia-superficies.md).
- [x] 0.83 — revisar sprites do jogador, NPCs, fauna, terreno, itens e painéis; preservar a grade de mochila, animações e início vazio com craft da primeira esteira. Suíte completa passou localmente e Actions `50540487960` passou gameplay, exports Android/Web/Windows e Pages. Código `ee443ec`. A inspeção da janela completa segue pendente pela indisponibilidade da sessão gráfica. Plano: [`update-0.83-reforma-visual.md`](update-0.83-reforma-visual.md).
- [x] 0.84 — conectar as três superfícies orbitais a cavernas procedurais, veios compartilhados, controles acessíveis e save v51. Estável em `master`: commit `e2253db`; Actions `50541809115` passou gameplay, Android, Web, Windows e Pages. Plano: [`update-0.84-cavernas-orbitais.md`](update-0.84-cavernas-orbitais.md).
- [x] 0.85 — adicionar ruína opcional e guardião às cavernas orbitais; liberar depósito útil do corpo e persistir cofre/guardião em save v52. Estável em `master`: código `7f9b329`, suíte local completa e Actions #179 verde em gameplay, Android, Web, Windows e Pages. Plano: [`update-0.85-ruina-guardiao-orbital.md`](update-0.85-ruina-guardiao-orbital.md).
- [x] 0.86 — minijogo de memória no entreposto ligado a manifesto/rumor real, com combustível por remessa e save v53. Estável em `21d9616`, Actions #181 passou smoke, Android, Web, Windows e Pages. Plano: [`update-0.86-memoria-do-manifesto.md`](update-0.86-memoria-do-manifesto.md).
- [x] 0.87–0.88 — registro histórico de sessões e combate entre instâncias, implementados após interpretar entidades humanoides como jogadores conectados. Não fazem parte do escopo offline. Código `1370f72` / `7a78a81`.
- [x] 0.89 — coerção de trabalhadores, fuga/sabotagem e consequências sociais; save v54. Actions #187 passou smoke, Android, Web, Windows e Pages. Código `d347c2d`. Plano: [`update-0.89-trabalho-coercivo-e-consequencias.md`](update-0.89-trabalho-coercivo-e-consequencias.md).
- [x] 0.90 — análise espectral útil para os 118 produtos periódicos, correias/depósitos, matriz de nave e save v55. Suíte local completa e Actions #189 passaram. Código `a740b13`. Plano: [`update-0.90-analise-espectral-e-usos-periodicos.md`](update-0.90-analise-espectral-e-usos-periodicos.md).
- [x] 0.91 — auditoria visual desktop/mobile, F3, mochila/janelas, arte, controles touch, nome e ícones. Estável; Actions `50569889942` passou smoke, Android, Web, Windows e Pages; desktop e toque emulado 390×844 foram verificados. Plano: [`update-0.91-auditoria-visual-e-1.0.md`](update-0.91-auditoria-visual-e-1.0.md).
- [x] 0.92 — mochila arrastável, fabricação em lista/grade, armadura de cabeça/peito/pernas, três acessórios, bônus, migração v55→v56 e contraste/legibilidade mobile. Suíte local, Actions `50574184614` e Pages passaram; código `5def05a`; interface conferida em 1280×720 e 390×844. Plano: [`update-0.92-armaduras-e-acessorios.md`](update-0.92-armaduras-e-acessorios.md).
- [x] 0.93 — quatro rotas industriais para os 118 elementos, destinos no casco, combustível, gerador e scanner, transporte por correias/depósitos e save v57. Suíte completa local; Actions `50576757794` passou smoke, Android, Web, Windows e Pages. Código `f51f96c`. Plano: [`update-0.93-uso-industrial-dos-elementos.md`](update-0.93-uso-industrial-dos-elementos.md).
- [x] 0.94 — substituir a grade de seleção e a prévia 2×2 por lista rolável de receitas com custos, estado de materiais e fabricação por linha; mochila drag-and-drop e seis slots de equipamento preservados. Código `9934974`; suíte local e Actions `50578270663` passaram; UI conferida em desktop 1280×720 e mobile 390×844 sem erro JavaScript. Plano: [`update-0.94-receitas-em-lista.md`](update-0.94-receitas-em-lista.md).
- [x] 0.95 — segunda arma craftável com habilidade distinta e resposta limitada do guardião a esquivas repetidas. Estável no código `340ddd2`, Actions `50581701682`; [`update-0.95-armas-e-habilidades.md`](update-0.95-armas-e-habilidades.md).
- [x] 0.96–0.97 — registro histórico de equipamento usado no combate entre instâncias; o combate offline com entidades do jogo continua sendo a cobertura desejada. Códigos `019dce5` / `34b7a14`.
- [ ] Antes de 1.0 — concluir cidades, relações, profissões, trabalho na fábrica e rotas morais de coerção, fuga e sabotagem.
- [ ] Antes de 1.0 — ampliar o mundo procedural para planetas e luas habitáveis/inóspitos, biomas e camadas sincronizadas com veios equivalentes de superfície e caverna.
- [ ] Antes de 1.0 — incluir clima térmico por planeta; máquinas incompatíveis devem parar até serem protegidas ou aquecidas por uma rede de aquecedores.
- [ ] Antes de 1.0 — evoluir a fauna procedural com espécies catalogadas, regras de geração, caça/abrigo/fuga e tomada de decisão; ampliar captura, combate em tempo real, equipamentos e progressão de criaturas.
- [ ] Antes de 1.0 — completar aventura e RPG: mais dungeons e chefes, padrões adaptativos, combate de armas e habilidades, equipamento e progressão em vários tiers.
- [ ] Antes de 1.0 — ampliar a indústria com equivalência de minérios, subprodutos e cadeias úteis para todos os elementos pedidos; incluir transporte terrestre escalonado, trem e lançamentos de foguete.
- [x] Antes de 1.0 — etapa espacial, combustível/peso, outros planetas e luas, espécies, comércio e cargueiros com rotas justificadas; implementado em updates anteriores e catalogado no roteiro. A auditoria 1.0 ainda confirma a cobertura ponta a ponta.
- [x] Antes de 1.0 — eventos dinâmicos, causas e consequências, minijogos e encontros de exploração; implementado em updates anteriores e catalogado no roteiro. A auditoria 1.0 ainda confirma a cobertura ponta a ponta.
- [x] Antes de 1.0 — catálogo químico com 118 elementos e usos industriais; confirmação de que a experiência é offline e não requer jogadores remotos.
- [ ] 1.0 — completar a matriz de cobertura, passar os testes finais e fechar como estável todo o escopo do usuário. Não iniciar propostas próprias antes deste marco; depois de fechá-lo, as ideias do assistente começam a partir da 1.0.

## Gaps verificados após o 0.99

**Correção de escopo:** o jogo é offline e single-player. As linhas de sessões PvP nos registros 0.87–0.118 documentam uma interpretação anterior e não são requisitos ou critérios de 1.0. A auditoria considera combate contra NPCs e adversários controlados pelo jogo; não exige rede, lobby ou WSS.

- [x] Catálogo com 118 elementos: números atômicos 1–118, fontes, IDs brutos/processados, inventário, armazenamento e conversão genérica na fundidora são cobertos por testes. A auditoria 1.0 ainda verifica uso e progressão de ponta a ponta.
- [x] Ruína e guardião nas cavernas orbitais: estável no 0.85, com recompensa e save v52 por corpo.
- [x] Minijogo em entreposto ligado a cargueiro real, rumor e recompensa útil: estável no 0.86, com save v53.
- [x] Registro histórico 0.87–0.88: duas instâncias e combate entre jogadores foram implementados por interpretação incorreta; não contam como requisito de produto nem como prova de combate offline.
- [x] Rotas morais de NPCs e cidades: coerção, fuga/sabotagem e consequências sociais estáveis no 0.89.
- [x] Uso industrial dos elementos: todos os 118 produtos aceitos pela análise espectral, amostras das quatro classes de fonte processadas, dados usados na matriz da nave no 0.90.
- [x] Escopo offline registrado para 1.0: sem multiplayer ou PvP entre jogadores; avaliar NPCs e adversários simulados pelo jogo.
- [x] Auditoria Web em desktop 1280×720 e mobile com toque emulado 390×844: status, controles, mochila 9×3, hotbar e ações cabem; Actions `50569889942` publicou todos os exports.
- [x] Equipar armaduras de cabeça/peito/pernas e três acessórios com drag-and-drop e seleção por toque, efeitos úteis, migração v55→v56 e testes de slots, atributos e salvamento no 0.92.
- [x] Uso industrial das saídas periódicas por quatro famílias de origem: liga estrutural, combustível, célula isotópica e malha de ressonância, com consumidores reais no casco, gerador, scanner e na logística (0.93).
- [x] Interface de fabricação em lista, independente da mochila drag-and-drop e dos slots de armadura/acessório (0.94).
- [x] Duas armas com ataques e habilidades distintos, martelo craftável, adaptação limitada e esquivável do Guardião, e migração v57→v58 (0.95).
- [x] Histórico 0.96–0.97 — espada, martelo e armaduras integrados ao combate entre instâncias; esses testes não substituem validação contra NPCs/adversários offline.
- [x] Fechar opções defensivas de cabeça, peito e pernas com receitas de cobre/ferro e regressão da mochila arrastável e da fabricação em lista (0.98); código `edff1fe`, Actions `50589737691` passou smoke, Android, Web, Windows e Pages.
- [x] 0.99 — adicionar um acessório que acelera a recarga da esquiva no combate offline, preservando velocidade, mineração e defesa; quaisquer menções a PvP no registro são históricas. Código `c78fa7d8`, Actions `50591456579` passou smoke, Android, Web, Windows e Pages.
- [x] 0.100 — mochila com 36 espaços, ícones no HUD, configurações persistentes de áudio/escala/sensibilidade e hotbar móvel visível nos extremos de escala. Suíte local e Actions `50600309242` passaram; exports Android/Web/Windows e Pages foram publicados; UI revisada em 1280×720 e 390×844. Código `527a0a8`.
- [x] 0.101 — amuleto de salto vetorial com arco, segundo impulso sobre água, `Alt` no desktop e ação touch por ícone. Suíte local e Actions `50604682544` passaram smoke, exports Android/Web/Windows e Pages; desktop/mobile publicados conferidos. Código `26b00e2`.
- [x] 0.102 — ícones pixel art para ações e construções, rótulos curtos, tooltips completos e layout compacto sem sobreposição. 38 checks locais e Actions `50607774568` passaram smoke, Android/Web/Windows e Pages; publicada conferida em desktop, 390×844 e 480×320. Código final `54318ac`.
- [x] 0.103 — acrescentar ícones e tooltips aos painéis de NPC, banca e eventos. Suíte local (39 verificações) e Actions `50609656328` passaram; publicada inspecionada em 1280×720, 390×844 e 480×320. Código `2ebd2a9`.
- [x] 0.104 — ícones pixel art e tooltips para áudio, escala da interface, joystick e reset; gravação e restauração dos cinco ajustes verificadas. Suíte local (39 verificações) e Actions `50612004193` passaram; exports Android/Web/Windows e Pages; inspeção publicada em 1280×720, 390×844 e 480×320. Código `8fe3bfd`.
- [x] 0.105 — painel de expedição mostra biomas e temperatura local com rolagem em tela baixa; Actions `50614543808` passou smoke, Android/Web/Windows e Pages. Código `bd8b7ce`.
- [x] 0.106 — registro histórico de interface responsiva para sala entre instâncias; fora do escopo offline. Código `d9f06d5`.
- [x] 0.107 — fábricas persistentes nas superfícies orbitais com energia, processamento, clima e fundação refratária; suíte completa e Actions `50621156518` passaram smoke, Android/Web/Windows e Pages. Código `f06a602`.
- [x] 0.108 — ajuste independente de tamanho dos botões táteis, mochila orientada a ícones e auditoria visual publicada. 43 verificações locais e Actions `50624761709` passaram; exports Android/Web/Windows e Pages. Código `0d4dee5`.
- [x] 0.109 — corrigir escala Web em viewport compacto/de alta densidade, instruções de mouse/toque e modais. Código `256a1d0`; 43 verificações, Actions `50634743633`, exports Android/Web/Windows e Pages passaram; drag-and-drop desktop, toque, receitas, escala/reset e modais conferidos ao vivo em três viewports. [Plano](update-0.109-interface-compacta-e-mochila-toque.md).
- [x] 0.110 — compactar status inicial e feedback no mobile e adicionar ícones pixel art aos seis slots vazios de equipamento. 44 verificações passaram; Actions `50638844753`, exports Android/Web/Windows e Pages passaram; revisão publicada desktop/toque/compacto sem erro JavaScript. Código `329fecc`. [Plano](update-0.110-status-mobile-e-icones-de-equipamento.md).
- [x] 0.111 — adaptar os botões do diálogo de NPC a touch de 320 px e revisar diálogo, banca e eventos em desktop e mobile. Suíte local e Actions `50643291852` passaram smoke, Android/Web/Windows e Pages; UI publicada conferida em retrato 320×568/390×844, landscape compacto e desktop. Código `86e5a54`. [Plano](update-0.111-dialogo-npc-touch-estreito.md).
- [x] 0.112 — corrigir navegação, status e receitas em telas baixas e fechar o corte da mochila em 320×568. Suíte completa e Actions 50660128419 passaram; UI publicada testada também a 140%, 390×844, 480×320 e desktop. [Plano](update-0.112-legibilidade-mobile-e-configuracao.md).
- [x] 0.113 — pesquisar e aplicar usabilidade de ícones, alvos de 48 px, reflow da mochila, escala de UI e configurações compactas. Suíte completa e Actions 50660128419 passaram; publicação conferida em 320×568 a 140%, 390×844, 480×320 e 1280×720. Código 47f0a4f. [Plano](update-0.113-auditoria-usabilidade.md).
- [x] 0.114 — oferecer uma primeira nave pela rota de aventura ao derrotar o Guardião, preservar a rota industrial e validar combustível, save e navegação orbital. 47 grupos locais e Actions `50664488502` passaram; exports Android/Web/Windows e Pages publicados. UI revisada ao vivo em desktop, retrato e landscape touch. Código `072c5f2`. [Plano](update-0.114-nave-de-resgate.md).
- [x] 0.115 — conectar duas galáxias procedurais por uma rota de buraco negro e permitir viagem/expedição com combustível e reserva de retorno. 48 grupos locais; Actions `50668850900` passou smoke, exports Android/Web/Windows e Pages. Código `a596b18`. [Plano](update-0.115-galaxias-e-buraco-negro.md).
- [x] 0.116 — levar uma carga industrial real à segunda galáxia pela rota de buraco negro e persistir manifesto, entrega e resultado de interceptação. 49 grupos passaram no Godot 4.4.1; Actions `50681576144` publicou Android/Web/Windows e Pages. [Plano](update-0.116-cargueiro-intergalactico.md).
- [x] 0.117 — fazer os 12 atalhos de construção caberem em uma grade touch responsiva, sem barra lateral cortada ou gesto de rolagem sem indicação. Manter ícones, rótulos curtos e tooltips; provar acesso e ausência de sobreposição em 320×568, 390×844 e 480×320, sem alterar a barra desktop. 49 grupos locais e Actions `50685607505` passaram; Android/Web/Windows e Pages publicados. Código `beb09fe`. [Plano](update-0.117-grade-de-construcao-mobile.md).
- [x] 0.118 — substituir o bloco de ajuda touch por dez cartões de ícones e rótulos curtos, com alvos de 44 px. 49 grupos locais e Actions `50699519912` passaram; exports Android/Web/Windows e Pages publicados; inspeção sem erros JavaScript em quatro viewports. Código `69766e2`. [Plano](update-0.118-ajuda-touch-por-icones.md).
- [x] 0.119 — mostrar nome, custo e instrução de posicionamento ao selecionar uma construção no touch. 50 grupos locais e Actions `50712747592` passaram; Android/Web/Windows e Pages publicados; UI revisada em 320×568, 390×844 e 480×320 sem erros JavaScript. Código `f1dc583`. [Plano](update-0.119-feedback-construcao-touch.md).
- [x] 0.120 — provar a rota da primeira partida vazia até a produção de cobre por uma linha automatizada, com coleta e fabricação reais. 51 grupos locais; Actions #300 (`50715909593`) passou smoke, exports Android/Web/Windows e Pages; revisão publicada em 1280×720 e 320×568, 390×844, 480×320 sem erros JavaScript. Código `dd50b52`. [Plano](update-0.120-primeira-linha-industrial.md).
- [x] 0.121 — estender a partida vazia da primeira placa de cobre ao primeiro circuito automatizado e usá-lo num divisor de correias. 52 verificações locais passaram; Actions #302 (`50720260762`) publicou Android/Web/Windows e Pages; Web revisado em desktop e três viewports touch, sem erros JavaScript. Código `c8e7552`. [Plano](update-0.121-primeiro-circuito.md).
- [x] 0.122 — fechar a rota da partida vazia até o primeiro lançamento orbital. As 53 verificações locais passaram com coleta, produção de aço/alumínio/silício, combustível, plataforma, save e levantamento; não houve itens injetados nem chamada direta da função de lançamento. Actions #306 passou smoke, exports Android/Web/Windows e Pages. [Plano](update-0.122-primeiro-lancamento-orbital.md).
- [x] 0.123 — manter os 12 rótulos de construção visíveis numa faixa touch que responde a toque e deslize; revisar inventário/configurações por toque e F3 no desktop. 54 verificações passaram; Actions #309 (`50732341717`) publicou Android, Web, Windows e Pages. Revisão publicada em 320×568, 390×844, 480×320 e 1280×720; `/wiki/` e o link de jogo respondem. Código `d217913`. [Plano](update-0.123-legibilidade-mobile-e-auditoria.md).
- [x] 0.124 — equipar a nave recuperada com scanner, cápsula e combustível para uma expedição lunar; provar levantamento, descida, mineração, subida, volta à base e migração da antiga nave de resgate. 55 verificações locais e Actions #311 (`50736823871`) passaram; Android, Web, Windows e Pages publicados. Código `def20ce`. [Plano](update-0.124-capsula-de-resgate.md).
- [ ] 0.125 — permitir que correias abasteçam depósitos locais usados para montar os módulos da nave na oficina orbital, conectando diretamente a fábrica ao estaleiro. [Plano](update-0.125-estaleiro-abastecido.md).
- [ ] Atualizar e consolidar a wiki HTML já existente em `brain/Docs` com o GDD e a progressão até 1.0; manter a página para jogar o build Web e revisar o conjunto ao vivo na publicação final.
- [ ] Verificar a cobertura ponta a ponta restante da visão offline (progressão, cidades, indústria, espaço, eventos e entidades controladas pelo jogo) e abrir novos 0.x se algum requisito ainda não tiver evidência estável.
