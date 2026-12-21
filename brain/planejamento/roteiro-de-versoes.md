# Roadmap de versões

O roadmap transforma uma visão de muitos anos em pacotes com saída verificável. As versões futuras são intenção e podem ser reordenadas quando os protótipos mostrarem o que funciona. Nenhuma versão deve absorver escopo infinito.

## Update 0.1 — Primeiro planeta jogável

**Objetivo:** provar o ciclo básico de movimento, coleta, fabricação e exploração em uma área procedural pequena.

- Mundo de superfície 2D top-down com seed reproduzível.
- Movimento, câmera, interação e HUD claros.
- Recursos iniciais limitados; coleta manual e uma máquina simples de extração.
- Um encadeamento curto de fabricação e logística visível.
- Uma entrada para uma área subterrânea simples ou uma demonstração de como depósitos de superfície e subterrâneos se relacionam.
- Objetivo curto para o jogador concluir a sessão e voltar a jogar; não depende de conteúdo espacial.
- Sem multiplayer online, arte/áudio gerados ou simulação de centenas de entidades.

**Critério de saída:** projeto abre e inicia; o jogador consegue se mover, coletar, fabricar algo útil e completar o pequeno objetivo; o save ou a seed não contradiz a geração. Build/deploy do workflow existente fica verde para os alvos que o projeto já exporta.

## Update 0.2 — Fábrica útil

**Objetivo:** tornar automação e recursos locais em um ciclo que convide a otimizar.

- Mais de uma família de minério de início e receitas equivalentes.
- Minerador, transporte, transformação e armazenamento com fluxo observável.
- Zonas de mineração e transformação; gargalos reais de distância e throughput.
- Itens iniciais com usos em construção, produção, ferramenta ou comércio.
- Persistência para máquinas e recursos alterados.

**Critério de saída:** uma cadeia pode funcionar sem alimentação manual constante e o jogador tem motivo para redesenhar sua logística.

**Estado:** concluído e estável; entrega detalhada e evidências estão em [`update-0.2-fabrica-util.md`](update-0.2-fabrica-util.md).

## Update 0.3 — Cavernas, equipamentos e chefes

**Objetivo:** dar à exploração uma progressão comparável à indústria.

- Camada subterrânea persistente, escadas/transições e depósitos sincronizados.
- Mineração manual de veios subterrâneos e uma sala de dungeon modular com guardião.
- Ataque direcional, esquiva com janela de invulnerabilidade e habilidade de arma melhorável.
- Chefe com investida e golpe em área telegrafados; reage levemente a esquivas repetidas e vitória libera a sala e uma melhoria de arma.
- Regras para dungeon indestrutível até derrotar o guardião.

**Critério de saída:** explorar a caverna e automatizar a superfície são atividades diferentes, mas ambas progridem o personagem.

**Status:** estável. O smoke test, os exports Android/Web/Windows e o deploy Pages passaram no Actions run #19, com o código em `3b94e653997b5ae96da9a017424e8b2c35fd161b`.

## Update 0.4 — Vida selvagem e criaturas

**Objetivo:** provar geração de espécies e simulação ambiental antes dos NPCs de cidade.

- Gerador de criaturas a partir de templates e tags compatíveis.
- Criaturas pacíficas com alimentação/abrigo simples; predadores detectam, perseguem e abandonam alvos.
- Captura, catálogo de espécies e identidade estável por seed.
- Batalha observável de duas criaturas com ações próprias e habilidades limitadas.
- Sem catálogo enorme no início: medir variedade e balanceamento com poucas combinações.

**Status:** estável. Smoke test, exports Android/Web/Windows, uploads e deploy Pages passaram no Actions run #21; código em `ebd98338d5a8625a7522887ac5c41d5c78dc7281`.

## Update 0.5 — Vila viva, ofícios e relações

**Objetivo:** introduzir atores persistentes com rotinas e motivo para o jogador interagir.

- Um vilarejo seedado com moradores de nomes, profissões, casas e postos de trabalho persistentes.
- Rotina curta em um relógio comprimido; os moradores caminham entre casa, trabalho e ponto de encontro.
- Pedidos de recursos e uma troca profissional que usa itens existentes.
- Reputação coletiva e relação individual; ajudar abre o serviço do ferreiro, intimidar fecha confiança e serviço.
- **Status:** estável. Smoke local e Actions run #23 passaram em gameplay, exports Android/Web/Windows e deploy Pages; código `d15a79f28e3fa2491f79d6cbcf3dca42ee1f3037`.

## Update 0.6 — Expansão da vila e defesa

**Objetivo:** deixar o assentamento fisicamente ampliável e provar um evento de defesa que nasce de uma dungeon próxima.

- Construir segmentos de muralha e uma torre de vigia com itens já existentes, dentro do raio da vila.
- Um ataque ligado a uma dungeon próxima tem aviso, origem, participantes, janela de resposta e resultado persistente.
- Moradores procuram abrigo; o jogador e as defesas locais podem repelir o grupo ou reduzir o dano à cidade.
- Preservar a rota cooperativa e as consequências sociais da intimidação. Sistema amplo de governo e trabalho forçado fica para um pacote próprio.
- **Status:** estável; Actions run #25 passou em gameplay, exports Android/Web/Windows, uploads e Pages. Código em `2c72337`.

## Update 0.7 — Veículos e logística de mundo

**Objetivo:** dar uma etapa intermediária entre caminhar e montar uma nave.

- Veículo terrestre útil por uma faixa longa de progressão.
- Um veículo terrestre com combustível finito e alcance legível; o jogador precisa decidir entre reservar carbono para a fábrica ou usá-lo em deslocamentos.
- Trem e transporte pesado ficam para depois de testar a utilidade do veículo individual e existir uma necessidade de carga em distâncias maiores.
- Compradores, vendedores e recursos raros que tornam transporte útil.
- Condições planetárias que mudam onde máquinas e fundações funcionam.

**Status:** estável. O push documental passou no Actions run #26; o código `453f730` passou gameplay, exports Android/Web/Windows, uploads e Pages no run #27.

## Update 0.8 — Companheiros e equipamento

**Objetivo:** aprofundar a rota de criaturas sem tornar a fábrica obrigatória para quem prefere aventura.

- Dar três afinidades originais às famílias de criaturas existentes, com vantagem pequena e legível no combate.
- Converter vitórias em níveis: o vínculo nível 2 desbloqueia a habilidade existente; o nível 3 demonstra uma evolução de uma etapa.
- Adicionar um amuleto de vínculo equipável e um tônico de cura feito com recursos que já existem.
- Permitir o uso do tônico durante batalhas em tempo real, sem pausa, com recarga e cura limitada à vida máxima.
- Preservar batalhas automáticas, identidade da espécie e progressão de saves; a fábrica dá acesso ao amuleto, mas não bloqueia a rota de aventura.

Plano e tarefas: [`update-0.8-companheiros-equipamento.md`](update-0.8-companheiros-equipamento.md).

**Status:** estável. Código `b4361ca`; Actions run #29 passou smoke, exports Android/Web/Windows, uploads e Pages. O push documental `f3ba77a` também passou no run #28.

## Update 0.9 — Trabalho, rotas e autonomia dos moradores

- Dar ao ferreiro um contrato cooperativo para operar uma fundidora construída pelo jogador, depois que o jogador completar o pedido dele.
- Fazer o morador caminhar até a máquina na fase de trabalho; produção fica 50% mais rápida só enquanto ele está no posto e não está fugindo de uma invasão.
- Permitir contratar e dispensar o trabalhador perto dele; uma máquina e um funcionário nesta primeira fatia.
- Preservar o veículo terrestre como opção de transporte; manter trens e logística de carga para um pacote posterior.
- Deixar trabalho forçado, fuga e sabotagem para uma versão futura, após o contrato cooperativo funcionar e ser testado.

Plano e tarefas: [`update-0.9-trabalho-e-autonomia.md`](update-0.9-trabalho-e-autonomia.md).

- **Status:** estável; código `ab2a772`, Actions run #31 verde. Inclui save v9 e migração v8.

## Update 0.10 — Cultivo e comida de campo

- Adicionar um canteiro, uma cultura plantável, crescimento que persiste no save e colheita renovável.
- Dar utilidade imediata à comida com cura pequena do jogador e custo claro em sementes.
- Manter a lavoura manual e pequena; contratação de fazendeiro, automação, irrigação e várias culturas aguardam teste do ciclo básico.
- Usar apresentação geométrica, sem geração externa de imagem ou som.

Plano e tarefas: [`update-0.10-cultivo-e-comida.md`](update-0.10-cultivo-e-comida.md).

- **Status:** estável; código `f1fa819`, Actions run #33 verde para gameplay, exports/uploads Android/Web/Windows e Pages.

## Update 0.11 — Fazendeiro cooperativo

- Contratar o fazendeiro já presente na vila para cuidar de um canteiro construído pelo jogador.
- Aproveitar o contrato social e a rotina de trabalho existentes; o fazendeiro planta e colhe apenas quando chega ao posto durante o expediente.
- Reusar a semente, a cultura, o crescimento e o save v10 do Update 0.10. Não introduzir culturas, receitas ou uma nova versão de save sem necessidade.
- Manter uma pessoa por canteiro; não simular salários, coerção, irrigação ou cadeias agrícolas neste pacote.

Plano e tarefas: [`update-0.11-fazendeiro-cooperativo.md`](update-0.11-fazendeiro-cooperativo.md).

- **Status:** estável. Plano `709c8fe` (Actions run #34) e código `259dd23` (Actions run #35) verdes em gameplay, Android, Web, Windows, uploads e Pages.

## Update 0.12 — Mercado local

- Liberar a banca do comerciante depois de concluir seu pedido e alcançar relação suficiente.
- Usar créditos persistentes, preços fixos e diferença entre compra e venda; a comida e os produtos industriais passam a ter um uso econômico.
- Pausar a simulação enquanto a interface estiver aberta e migrar saves v10 para v11 sem perder a partida.

Plano: [`update-0.12-mercado-local.md`](update-0.12-mercado-local.md).

- **Status:** estável. Plano `b42e876` (Actions run #36) e código `4c31808` (Actions run #37) verdes para gameplay, Android, Web, Windows, uploads e Pages.

## Update 0.13 — Petróleo e combustível refinado

- Introduzir um primeiro recurso fluido procedural: petróleo bruto em jazidas de superfície finitas, que não podem ser mineradas à mão.
- Fechar uma linha industrial pequena: bomba extratora → tubos direcionais → tanque → refinaria → combustível refinado.
- Fazer o combustível refinado abastecer o rastreador com mais energia por unidade que o carbono, sem remover o combustível de carbono já existente.
- Persistir jazidas, conteúdo dos tubos e tanques, timers e inventário; migrar saves v11 para v12 com os novos itens zerados.
- Usar desenhos geométricos existentes e manter química, pressão e redes ramificadas para versões futuras.

Plano: [`update-0.13-petroleo-e-combustivel.md`](update-0.13-petroleo-e-combustivel.md).

- **Status:** estável. Plano `c297f90` (Actions run #38) e código `6f711d3` (Actions run #39) passaram em gameplay, Android, Web, Windows, uploads e Pages.

## Update 0.14 — Energia industrial básica

- Introduzir o primeiro gerador e postes para conduzir energia em uma rede curta e legível.
- Abastecer o gerador com carbono ou combustível refinado; combustível refinado mantém a rede por mais tempo.
- Exigir energia apenas da bomba extratora e da refinaria nesta primeira fatia. Máquinas mecânicas anteriores continuam operando como antes.
- Usar alcance, capacidade do gerador e posição dos postes para criar gargalos sem bateria, tensão, perda em cabos ou gerenciamento manual de prioridade.
- Persistir carga e timer do gerador; saves v12 continuam com a fábrica existente e nenhum gerador novo.

Plano: [`update-0.14-energia-industrial.md`](update-0.14-energia-industrial.md).

- **Status:** estável. Plano `fa3d29f` (Actions run #40) e código `9fded5c` (Actions run #41) passaram em gameplay, Android, Web, Windows, uploads e Pages.

## Update 0.15 — Combustível em esteira e gerador automático

- Permitir à refinaria entregar combustível refinado numa esteira à frente, mantendo a saída no inventário quando não houver esteira.
- Transportar combustível refinado e carbono pelas esteiras até um gerador, convertendo os itens em carga sem duplicação ou perda quando o buffer não tiver espaço.
- Se a esteira de saída estiver bloqueada, a refinaria espera com insumos e progresso preservados até conseguir transferir o produto.
- Fechar o ciclo petróleo → combustível refinado → energia sem introduzir novas receitas, máquinas ou campos de save.

Plano: [`update-0.15-combustivel-automatizado.md`](update-0.15-combustivel-automatizado.md).

- **Status:** estável. Plano `6d92b17` (Actions run #42), consolidação da visão `6826e79` (run #43) e código `9825601` (run #44) passaram em gameplay, Android, Web, Windows, uploads e Pages.

## Update 0.16 — Mineração elétrica de superfície

- Adicionar uma perfuradora elétrica para depósitos minerais da superfície, alimentada pela rede existente e com saída para uma esteira direcionada.
- Manter as perfuradoras mecânicas como opção barata e funcional sem eletricidade.
- Preservar depósito e progresso quando a máquina estiver sem energia ou sua esteira de saída estiver ocupada.
- Usar prioridade determinística da rede e indicador existente de consumidores sem energia; manter save v13 sem novos campos.

Plano: [`update-0.16-mineracao-eletrica.md`](update-0.16-mineracao-eletrica.md).

- **Status:** estável. Plano `95f96c9` (Actions run #45), código `69c3de1` (run #46) e correção de apresentação `288edf0` (run #47) passaram em gameplay, Android, Web, Windows, uploads e Pages.

## Update 0.17 — Estiradora de fio de cobre

- Permitir que a fundidora direcione uma placa de cobre ou ferro à esteira à frente; sem esteira, manter a saída atual no inventário.
- Se a esteira estiver ocupada, conservar o minério na fila e o progresso concluído da fundidora.
- Adicionar uma estiradora que recebe uma placa de cobre por esteira e produz dois fios de cobre, insumo que já serve para circuitos e postes.
- Conservar placa e progresso se a estiradora estiver cheia ou receber material que não processa; saves permanecem em v13.

Plano: [`update-0.17-estiradora-fio-cobre.md`](update-0.17-estiradora-fio-cobre.md).

- **Status:** estável. Plano `906ab9d` (Actions run #48) e código `a2fa089` (run #49) passaram em gameplay, exports Android/Web/Windows, uploads e Pages.

## Update 0.18 — Saída de fios pela esteira

- Permitir que a estiradora envie os dois fios produzidos a uma esteira vazia na direção de saída; entregar um fio por vaga, respeitando o ritmo da correia.
- Sem correia à frente, manter os dois fios no inventário, como no 0.17.
- Persistir em save v14 a quantidade de fios aguardando saída; uma correia ocupada pausa a expedição e não perde material.
- Impedir nova entrada de placa enquanto a estiradora ainda tiver fios pendentes, e migrar saves v13 com fila nova vazia.

Plano: [`update-0.18-saida-de-fios.md`](update-0.18-saida-de-fios.md).

- **Status:** estável. Plano `d7f078c` (Actions run #50) e código `acec947` (run #51) passaram em gameplay, exports Android/Web/Windows, uploads e Pages.

## Update 0.19 — Montadora de circuitos

- Adicionar uma montadora que recebe por esteira dois fios de cobre e uma placa de ferro, usando a receita manual de circuito que já existe.
- Guardar os insumos até completar a receita; item incompatível ou buffer cheio continua na esteira, sem consumo parcial.
- Processar um circuito em tempo fixo e entregar o resultado ao inventário; manter `C` como rota manual.
- Persistir o buffer de ingredientes em save v15 e migrar save v14 com entradas vazias.

Plano: [`update-0.19-montadora-de-circuitos.md`](update-0.19-montadora-de-circuitos.md).

- **Status:** estável. Plano `0748b72` (Actions run #52) e código `a57d27a` (run #53) verdes para gameplay, Android, Web, Windows, Pages e quatro artefatos.

## Update 0.20 — Depósito de carga

- Adicionar um depósito local que recebe por esteira até 20 itens registrados no inventário.
- O jogador recolhe todo o conteúdo com `E` quando está perto; uma correia bloqueada por incompatibilidade ou depósito cheio conserva a carga.
- Salvar o conteúdo em v16, restaurar ao carregar e devolver itens ao desmontar o depósito.
- Não adicionar novas receitas ou itens; fazer um coletor útil para saídas das linhas atuais.

Plano: [`update-0.20-deposito-de-carga.md`](update-0.20-deposito-de-carga.md).

- **Status:** estável. Plano `9627131` (Actions run #54) e código `7ef1908` (run #55) verdes para gameplay, Android, Web, Windows, Pages e quatro artefatos.

## Update 0.21 — Saída de circuitos pela esteira

- A montadora pode enviar um circuito pronto pela esteira que aponta para a saída; sem esteira, continua entregando no inventário.
- Se a saída está ocupada, guardar um circuito pendente e bloquear novas entradas até liberar o espaço.
- A saída conecta a linha de circuitos ao depósito do Update 0.20, para coleta local pelo jogador.
- Persistir a unidade pendente em save v17 e migrar save v16 com saída vazia.

Plano: [`update-0.21-saida-de-circuitos.md`](update-0.21-saida-de-circuitos.md).

- **Status:** estável. O push documental `0b15dbb` passou no Actions run #56; o código `6ace460` passou gameplay, exports Android/Web/Windows e Pages no run #57.

## Update 0.22 — Distribuidor de correias

**Objetivo:** acrescentar uma decisão de roteamento física à fábrica sem multiplicar receitas ou materiais.

- Uma junção de um tile recebe uma esteira pela traseira e distribui a carga entre duas saídas laterais.
- Alternar as saídas após cada entrega; se a preferida estiver ausente ou bloqueada, tentar a outra.
- Manter somente um item no buffer local. Se as duas saídas não aceitarem carga, guardar o item e deixar a esteira de entrada esperando.
- Reusar itens existentes. Construção custa duas placas de ferro e um circuito; `F11` seleciona, `R` gira, com save v18.
- Sem filtros, receitas ou itens novos nesta versão.

Plano: [`update-0.22-distribuidor-de-correias.md`](update-0.22-distribuidor-de-correias.md).

- **Status:** estável. O push documental `c6d96f6` passou no Actions run #58; o código `c585ad8` passou gameplay, exports Android/Web/Windows e Pages no run #59.

## Update 0.23 — Combinador de correias

**Objetivo:** combinar duas linhas de materiais numa única saída, completando as bifurcações logísticas introduzidas no 0.22.

- Um combinador de um tile recebe esteiras pelas laterais e envia uma carga por vez à esteira que aponta para a frente.
- Alternar entre as duas entradas quando ambas têm carga; quando a entrada preferida estiver vazia, usar a outra.
- Um buffer unitário aguarda a saída livre e bloqueia ambas as entradas enquanto estiver ocupado.
- A direção aponta para a esteira de saída. Reusar itens existentes; custo de duas placas de ferro e um circuito, `F12` seleciona, `R` gira, save v19.
- Sem filtros, filas grandes, receitas ou itens novos.

Plano: [`update-0.23-combinador-de-correias.md`](update-0.23-combinador-de-correias.md).

- **Status:** estável. A documentação `68c6a05` passou no run #60; o código `d12a41c` passou gameplay, exports Android/Web/Windows, uploads e Pages no run #61.

## Update 0.24 — Esteira rápida

**Objetivo:** oferecer mais vazão às linhas congestionadas usando uma esteira mais cara, sem acrescentar materiais ou receitas.

- Uma esteira rápida mantém o buffer unitário, a orientação e as regras de carga da esteira comum.
- Move carga em cerca de metade do intervalo da esteira comum, sem descartar item quando a saída fica ocupada.
- Requer duas placas de ferro e um circuito; `Shift+2` seleciona e `R` gira.
- Reusa os dados genéricos de construção e carga, mantendo o save v19.
- Sem variantes rápidas de máquinas, distribuidores ou combinadores neste pacote.

Plano: [`update-0.24-esteira-rapida.md`](update-0.24-esteira-rapida.md).

- **Status:** estável. O plano `e7f7596` passou no run #62; o código `28181d6` passou gameplay, exports Android/Web/Windows, uploads e Pages no run #63.

## Update 0.25 — Distribuidor por item

**Objetivo:** deixar o jogador orientar cargas por tipo, aproveitando as linhas separadas sem introduzir itens ou receitas.

- Configurar o distribuidor existente com uma carga válida que esteja na esteira traseira; a interação próxima usa `E`.
- O item configurado sai sempre pelo lado esquerdo; itens válidos diferentes saem pelo lado direito.
- Se o filtro estiver vazio, preservar o roteamento alternado do Update 0.22.
- O filtro bloqueia ambos os lados da máquina quando a saída correta estiver ausente, desalinhada ou ocupada; nunca enviar o item ao lado errado.
- Persistir o filtro em save v20; save v19 começa sem filtro e conserva preferência, buffers e cargas anteriores.
- Sem novo item, receita, construção separada ou interface ampla de configuração.

Plano: [`update-0.25-distribuidor-por-item.md`](update-0.25-distribuidor-por-item.md).

- **Status:** estável. O plano `b4cfbf2` passou no run #64; o código `a095457` passou gameplay, exports Android/Web/Windows, uploads e Pages no run #65.

## Update 0.26 — Prioridade no combinador

**Objetivo:** dar controle sobre qual linha alimenta primeiro um combinador, sem remover a alternância justa já disponível.

- Ciclar com `E` entre alternância, prioridade à entrada esquerda e prioridade à entrada direita.
- Em modo prioritário, aceitar primeiro a entrada selecionada quando ela tiver item válido e alinhado; usar a outra entrada quando a prioritária estiver vazia ou inválida.
- Preservar o buffer unitário, a saída frontal e a alternância existentes.
- Mostrar o modo atual no estado da fábrica; prioridade fixa pode deixar a outra linha esperando enquanto a escolhida estiver continuamente abastecida, e alternância permanece como modo inicial.
- Salvar `merger_input_priority` no save v21; saves v20 ou anteriores iniciam em alternância e preservam buffers e preferência existentes.
- Sem construção, receita, item, custo ou painel novo.

Plano: [`update-0.26-prioridade-do-combinador.md`](update-0.26-prioridade-do-combinador.md).

- **Status:** estável. O plano `f8bb8f2` passou no run #66; o código `f1a88d6` passou gameplay, exports Android/Web/Windows, uploads e Pages no run #67.

## Update 0.27 — Cruzamento de esteiras

**Objetivo:** cruzar duas linhas perpendiculares para permitir layouts industriais compactos sem misturar cargas nem bloquear a outra linha.

- Um edifício de um tile contém um canal horizontal e um vertical independentes.
- Cada canal mantém uma carga e a direção da esteira que a alimentou; continua em linha reta e não transfere itens entre eixos.
- Cada lado do eixo pode fornecer itens; se os dois lados estiverem carregados, alternar a entrada escolhida.
- Se a saída de um eixo estiver ausente, desalinhada ou ocupada, reter só aquele item; o outro eixo continua funcionando.
- Selecionar com `Shift+3`; custo de duas placas de ferro e um circuito. Não precisa girar.
- Persistir carga, direção e arbitragem dos dois canais em save v22; save v21 inicia canais vazios.
- Sem imagem ou áudio gerados e sem novas receitas ou materiais.

Plano: [`update-0.27-cruzamento-de-esteiras.md`](update-0.27-cruzamento-de-esteiras.md).

- **Estabilidade:** plano `5ff24ae` aprovado no run #68; código `fbc3f36` aprovado no run #69 com gameplay, exports Android/Web/Windows, uploads e Pages verdes.

## Update 0.28 — Saída automática do depósito

**Objetivo:** permitir que uma fábrica retire automaticamente materiais armazenados e os devolva à rede de esteiras.

- O depósito continua recebendo itens por qualquer lado e o jogador ainda pode recolher todo o conteúdo com `E`.
- A direção escolhida com `R` antes da colocação indica a única saída automática: uma esteira alinhada e vazia na frente do depósito recebe um item armazenado.
- A saída percorre os tipos em ordem circular e pula itens ausentes; o próximo tipo é salvo para evitar que itens menos frequentes fiquem presos atrás dos mais comuns.
- Esteira ausente, desalinhada ou ocupada não altera o conteúdo nem a preferência do depósito.
- Save v23 conserva a próxima preferência; v22 ou anterior começa pelo primeiro tipo e mantém os itens existentes.
- Sem novos materiais, imagens ou áudio.

Plano: [`update-0.28-saida-automatica-deposito.md`](update-0.28-saida-automatica-deposito.md).

- **Status:** Update 0.28 estável; plano `581d2e0` (run #70) e código `ebd1f08` (run #71) passaram em gameplay, exports Android/Web/Windows, uploads e Pages.

## Update 0.29 — Filtro de saída do depósito

**Objetivo:** direcionar a saída automática do depósito para um tipo guardado, sem alterar a coleta manual nem a alternância justa quando não há filtro.

- `M` perto do depósito percorre os tipos distintos presentes no estoque, seguindo `STORAGE_ITEM_KINDS`, e então volta para `Sem filtro`.
- Com filtro ativo, só o item escolhido sai; outros itens ficam guardados. Se o tipo acabar, o filtro continua configurado e aguarda reposição.
- Sem filtro, conservar o round-robin do Update 0.28. `E` continua recolhendo todo o conteúdo.
- Save v24 persiste o filtro; v23 ou anterior carrega sem filtro e mantém estoque, direção e preferência circular.
- Sem novos itens, receitas, imagens ou sons.

Plano: [`update-0.29-filtro-deposito.md`](update-0.29-filtro-deposito.md).

- **Status:** estável; documentação `9112d9c` passou no run #72 e código `4497e03` passou no run #73 com gameplay, exports Android/Web/Windows, uploads e Pages.

## Update 0.30 — Liga de aço

**Objetivo:** acrescentar uma receita curta com dois minérios e dar um uso imediato à liga na progressão industrial.

- Uma fundidora com `iron_ore` e `carbon_ore` disponíveis produz uma `steel_plate` por ciclo de 2,2 s.
- A liga consome um minério de ferro e um minério de carbono; minério excedente não é consumido. Sem o par, as receitas atuais de chapa de cobre e ferro continuam funcionando.
- Quando as duas entradas estão presentes, a fundidora prioriza aço. Linhas separadas permitem produzir aço, chapa de ferro e chapa de cobre em paralelo; a escolha nasce da logística, sem menu novo.
- A `steel_plate` é adicionada ao final de `STORAGE_ITEM_KINDS`, com nome, inventário, esteiras e save v25; saves v24 iniciam sem unidades de aço.
- A perfuradora avançada passa a custar 1 circuito, 1 chapa de ferro, 1 chapa de aço e 4 pedras. A liga tem uso concreto desde a primeira versão.
- Sem novos prédios, som, imagens geradas, química longa ou elementos sem uso.

Plano: [`update-0.30-liga-de-aco.md`](update-0.30-liga-de-aco.md).

- **Status:** estável; documentação `5441965` passou no run #74 e código `b8dc5b8` passou no run #75 com gameplay, exports Android/Web/Windows, uploads e Pages.

## Update 0.31 — Seleção de receita da fundidora

**Objetivo:** deixar explícito qual material cada fundidora produz, preservando o modo automático que usa o aço quando há ferro e carbono juntos.

- `E` perto da fundidora percorre `Automático → Chapa de cobre → Chapa de ferro → Aço → Automático` na máquina mais próxima.
- Automático mantém a regra atual: ferro + carbono no buffer priorizam aço; sem o par, seguem as receitas atuais.
- Chapa de cobre consome cobre ou carbono; chapa de ferro consome ferro; aço exige um ferro e um carbono. Modos específicos aguardam seus insumos, sem trocar silenciosamente para outra receita.
- Trocar o modo zera o tempo parcial do ciclo, mas não consome nem devolve minério.
- Status da fábrica e mensagem da interação mostram modo escolhido e produto; receita bloqueada conserva os insumos.
- Save v26 persiste o modo; saves v25 ou anteriores carregam em `Automático` e mantêm o restante do estado.
- Sem itens, construções, máquinas, imagens ou sons novos.

Plano: [`update-0.31-receita-fundidora.md`](update-0.31-receita-fundidora.md).

- **Status:** estável; documentação `a36d6a4` passou no Actions run #76 e código `7675846` passou no run #77 com gameplay, exports Android/Web/Windows, uploads e Pages.

## Update 0.32 — Indicador de receita da fundidora

**Objetivo:** permitir que o jogador leia a configuração de cada fundidora e organize linhas paralelas com menos tentativa e erro.

- Exibir em cada fundidora um selo pequeno com `AUTO`, `Cu`, `Fe` ou `AÇO`.
- Usar texto e fundo de alto contraste em uma área compacta do azulejo; não cobrir a direção de saída nem o centro da máquina.
- Explicar no HUD que `E` perto da fundidora percorre os quatro modos.
- Reutilizar o modo e o save v26 existentes; sem alterar receitas, tempos, recursos, custos ou compatibilidade.
- Sem imagens ou sons gerados.

Plano: [`update-0.32-indicador-fundidora.md`](update-0.32-indicador-fundidora.md).

- **Status:** estável; documentação `4dfb456` passou no Actions run #78 e código `fcce576` passou no run #79 com gameplay, exports Android/Web/Windows, uploads e Pages.

## Update 0.33 — Biomas e recursos regionais

**Objetivo:** transformar uma superfície procedural genérica em regiões reconhecíveis que dão motivos distintos para explorar e instalar linhas de mineração.

- Gerar três biomas pela seed: `Floresta`, `Deserto` e `Terras altas`.
- Garantir floresta e recursos iniciais junto ao ponto de entrada; outros setores variam em madeira, cobre/carbono, ferro e pedra.
- Recolorir grama e rocha com paletas por bioma e mostrar o nome da região no HUD.
- Manter a topologia atual do terreno, água, cavernas, vila e dungeon; sem itens, receitas ou assets novos.
- Derivar o mapa de biomas da seed ao carregar e conservar os recursos modificados nos dados de save v26; sem migração.
- Clima, habitabilidade, aquecimento de máquinas e fundações ficam para depois.

Plano: [`update-0.33-biomas-regionais.md`](update-0.33-biomas-regionais.md).

- **Status:** estável. Documentação `f8bb4a5`/Actions #80 e código `b09e890`/Actions #81 passaram gameplay, exports Android/Web/Windows e deploy Pages; save v26 foi mantido.

## Update 0.34 — Habitats regionais da fauna

**Objetivo:** dar função ecológica às regiões do planeta, ligando a distribuição dos animais aos biomas procedurais.

- Manter o elenco e a população atuais: três herbívoros, dois animais pequenos e dois predadores.
- Usar preferências de habitat por arquétipo para sortear células de surgimento entre floresta, deserto e terras altas, com busca limitada e alternativa segura quando o habitat preferido não tiver uma célula válida.
- Preservar variedade entre regiões e a sobreposição necessária para que predadores encontrem presas; indivíduos podem cruzar as fronteiras com a IA atual.
- Usar a seed para reproduzir posições, identidades e distribuição; não alterar rotinas, dieta, captura, batalha, itens ou save.
- Não adicionar animais, assets, som ou simulação de ambiente neste pacote.

Plano: [`update-0.34-habitats-regionais.md`](update-0.34-habitats-regionais.md).

- **Status:** estável. Documentação `b1282d7`/Actions #82 e código `52e6786`/Actions #83 passaram gameplay, exports Android/Web/Windows e deploy Pages, sem migração de save.

## Regra de versão dada pelo usuário

Os números 0.x continuam enquanto qualquer item da visão do usuário estiver faltando. **A 1.0 só fecha quando todo esse escopo offline estiver implementado e estável**, incluindo exploração espacial, logística entre planetas, catálogo químico completo, eventos e entidades controladas pelo jogo. Multiplayer e combate entre jogadores não fazem parte desse escopo. O antigo corte “planeta em 1.0, espaço em 2.0” não vale mais. As ideias próprias do assistente só começam depois de fechar a 1.0.

## Updates 0.35–0.39 — entregues

- **0.35 — Trem de carga entre depósitos:** linha reta entre dois depósitos, carga filtrada, combustível finito, persistência e migração v26→v27. Estável: documentação `39001ce`/Actions #84; código `d6f4ca2`/Actions #85. Plano: [`update-0.35-trem-de-carga.md`](update-0.35-trem-de-carga.md).
- **0.36 — Espécies inteligentes:** moradores com espécie, identidade por seed, aparência simples e save v28. Estável: documentação `481f1c0`/Actions #86; código `d63ffd1`/Actions #87. Plano: [`update-0.36-especies-inteligentes.md`](update-0.36-especies-inteligentes.md).
- **0.37 — Silício e wafer:** recurso por seed/bioma, processamento, logística e uso na perfuradora avançada; save v29. Estável: documentação `764526a`/Actions #88; código `cdec09e`/Actions #89. Plano: [`update-0.37-silicio-e-wafer.md`](update-0.37-silicio-e-wafer.md).
- **0.38 — Alumínio industrial:** minério, placa, logística e uso na esteira rápida; save v30. Estável: documentação `d20c7b2`/Actions #90; código `74ec3ea`/Actions #91. Plano: [`update-0.38-aluminio-industrial.md`](update-0.38-aluminio-industrial.md).
- **0.39 — Pilares sincronizados:** depósitos superficiais e pilares de caverna compartilham identidade e reserva; save v30 reconstrói os vínculos. Estável: documentação `ac4ce92`/Actions #92; código `d828432`/Actions #93. Plano: [`update-0.39-pilares-sincronizados.md`](update-0.39-pilares-sincronizados.md).

## Update 0.40 — Catálogo periódico de recursos

**Objetivo:** estabelecer a base de dados e a representação jogável de todos os 118 elementos químicos pedidos pelo usuário, preservando as cadeias existentes.

- Cada elemento recebe número atômico, símbolo, nome em português, classe/origem e ID persistente; o catálogo não depende de nomes traduzidos para salvar partidas.
- IDs atuais de cobre, carbono, ferro, silício e alumínio permanecem compatíveis com saves, construções, filtros e receitas já publicadas.
- A interface do catálogo permite consultar identidade, descoberta e origem dos recursos sem listar 118 entradas no HUD principal.
- Recursos e produtos químicos usam os sistemas existentes de inventário, mineração, esteira, depósito, fundidora e mercado; nenhum novo item fica sem uso inicial.
- A geração continua seedada e limitada por origem, região e abundância. Elementos que exigem síntese avançada ficam identificados como tais e recebem uma rota de obtenção planejada antes da 1.0.
- Saves atuais migram sem perda de recursos, cargas, receitas, construções ou descoberta; manter verificação de gameplay e exports Android/Web/Windows/Pages.

Plano: [`update-0.40-catalogo-periodico.md`](update-0.40-catalogo-periodico.md).

- **Estável:** catálogo jogável dos 118 elementos, depósitos seedados, fundição genérica, tela, comércio e migração v30→v31; gameplay, exports Android/Web/Windows e Pages passaram. Plano documental `8a9264b`/Actions #94; código `a10a51d`/Actions #95.

## Update 0.41 — Liga de níquel e cromo

**Objetivo:** transformar dois elementos do catálogo periódico em uma liga industrial com uso claro, expandindo a cadeia química e a logística sem criar uma receita longa.

- Usar 2 minérios de níquel e 2 minérios de cromo como insumos da fundidora para produzir 1 barra de nichrome (liga de níquel-cromo).
- Integrar a receita à seleção manual e automática da fundidora, preservando os modos e saves existentes.
- Dar à liga uma função prática como requisito unitário para construir uma perfuradora avançada nova, e permitir que ela percorra esteiras, depósitos, trens e mercado já existentes.
- No modo automático, escolher nichrome apenas quando ambos os minérios estiverem disponíveis; manter a saída e o buffer bloqueados sem perda se a receita não puder concluir.
- Manter buffers quando qualquer insumo ou saída estiver bloqueado; não consumir parcialmente materiais em uma tentativa sem espaço.
- Migrar saves v31 para v32 sem apagar inventário, receitas, cargas, construções ou progresso.
- Verificar gameplay e exports Android/Web/Windows/Pages.

Plano: [`update-0.41-liga-de-niquel-cromo.md`](update-0.41-liga-de-niquel-cromo.md).

- **Estável:** receita de nichrome na fundidora com 2 minérios de níquel e 2 de cromo, custo da perfuradora avançada, mercado/logística e save v32 com migração v31; gameplay, exports Android/Web/Windows e Pages passaram. Plano documental `56f04ab`/Actions #96; código `63c1ef7`/Actions #97.

## Update 0.42 — Fio de níquel e receita alternativa de circuito

**Objetivo:** permitir que a indústria converta níquel em um condutor e use fios de cobre e níquel como alternativas equivalentes para circuitos, ajudando partidas e planetas com distribuições diferentes de recursos.

- A estiradora mantém a receita de 1 placa de cobre → 2 fios de cobre e aceita também 1 barra de níquel → 2 fios de níquel.
- A montadora de circuitos e a receita manual aceitam 2 fios no total — cobre, níquel ou uma combinação — mais 1 placa de ferro.
- Fios de níquel são itens identificáveis de inventário e circulam na logística, no depósito, no trem e no mercado.
- A fila da estiradora guarda o tipo dos fios ainda não enviados; sem saída disponível, conserva quantidade e tipo.
- Saves v32 migram para v33 sem perda. Fios pendentes de saves antigos são tratados como fios de cobre, preservando a receita anterior.
- Verificar gameplay e exports Android/Web/Windows/Pages.

Plano: [`update-0.42-fio-de-niquel-e-circuitos.md`](update-0.42-fio-de-niquel-e-circuitos.md).

- **Estável:** estiradora de níquel, circuitos de cobre/níquel, logística/mercado e save v33 com migração v32; gameplay, exports Android/Web/Windows e Pages passaram. Plano `d082ab7`/Actions #98; código `8eafb16`/Actions #99.

## Update 0.43 — Bronze para locomotivas

**Objetivo:** dar uso industrial ao estanho do catálogo periódico com uma liga de bronze curta e necessária para construir a locomotiva de carga.

- A fundidora transforma 2 minérios de cobre e 1 minério de estanho em 1 barra de bronze, no modo automático ou selecionável.
- Duas barras de bronze entram no custo da locomotiva junto aos aços e circuitos já exigidos.
- Bronze circula por esteiras, depósitos, filtros, trem e mercado; receitas incompletas ou saídas bloqueadas não consomem material.
- Saves v33 migram para v34 sem perder inventário, construções ou rotas.

Plano: [`update-0.43-bronze-para-locomotivas.md`](update-0.43-bronze-para-locomotivas.md).

- **Estado:** estável; plano `6d86d49`/Actions #100 e código `49167b4`/Actions #101 verdes, gameplay, exports Android/Web/Windows e Pages passaram.

## Update 0.44 — Bioma vulcânico e fundação refratária

Plano: [`update-0.44-bioma-vulcanico-fundacao.md`](update-0.44-bioma-vulcanico-fundacao.md).

- **Estado:** estável; plano `2c12bbd`/Actions #102 e código `363594b`/Actions #103 verdes, gameplay, exports Android/Web/Windows e Pages passaram.
- **Escopo:** gerar terreno vulcânico por seed; lava bloqueia caminhada e máquinas até a construção de uma fundação refratária; fundações persistem sob máquinas e em saves v35.

## Update 0.45 — Frio ambiental e aquecedores

Plano: [`update-0.45-frio-e-aquecedores.md`](update-0.45-frio-e-aquecedores.md).

- **Estado:** estável; plano `c5270de`/Actions #104 e código `50d3f87`/Actions #105 verdes, gameplay, exports Android/Web/Windows e Pages passaram.
- **Escopo:** região congelada procedural; aquecedores usam a rede elétrica existente e mantêm máquinas e logística ativas dentro do seu alcance.

## Update 0.46 — Satélite orbital e visão do planeta

Plano: [`update-0.46-satelite-orbital.md`](update-0.46-satelite-orbital.md).

- **Estado:** estável; plano `30d3753`/Actions #106 e código `dc5c74f`/Actions #107 verdes, gameplay, exports Android/Web/Windows e Pages passaram.
- **Escopo:** base de lançamento industrial; satélite de levantamento libera a visão do planeta inteiro.

## Update 0.47 — Jogabilidade mobile e leitura visual

Plano: [`update-0.47-jogabilidade-mobile-ui.md`](update-0.47-jogabilidade-mobile-ui.md).

- **Estado:** estável. Documentação `68a32ca`/Actions #109 e código `bac960d`/Actions #110 verdes em gameplay, exports Android/Web/Windows e GitHub Pages.
- **Escopo:** joystick e ações de toque, HUD de jogo com inventário e hotbar, painel de debug opcional, terreno em pixel art 16×16 e árvores com copa maior que a colisão do tronco; código e testes divididos em arquivos de até 400 linhas.

## Update 0.48 — Nave modular e propulsão orbital

Plano: [`update-0.48-nave-modular.md`](update-0.48-nave-modular.md).

- **Estado:** estável. Plano `b70c4a9`/Actions #111 e código `6a93002`/Actions #112 verdes em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** montar uma nave em grade touch de até 128 módulos conectados; alternar deck lógico/visual; acompanhar massa, empuxo e combustível; lançar apenas projetos viáveis e manter a nave em órbita sem pouso.

## Update 0.49 — Rotas orbitais e sistema local

Plano: [`update-0.49-rotas-orbitais.md`](update-0.49-rotas-orbitais.md).

- **Estado:** estável em `master` (`11cbdaa`, Actions #114 verde); plano documental `598a499`, Actions #113 verde.
- **Escopo:** mapa local seedado, viagens entre órbitas procedurais, custo de combustível pela massa/empuxo, retorno sem encalhe e migração de save v37→v38; sem pouso em superfície.

## Update 0.50 — Interface mobile e leitura de jogo

Plano: [`update-0.50-interface-mobile-legivel.md`](update-0.50-interface-mobile-legivel.md).

- **Estado:** estável em `master` (`59f030a`, Actions #117 verde); plano documental `5367cff`, Actions #116 verde.
- **Escopo:** ajustar a UI touch existente para telas pequenas sem sobreposição, tornar mochila/ações e primeiro passo evidentes, recolher ajuda longa e debug na partida, e dar leitura distinta a montanha/rocha e lava com tiles pixel art 16×16. O joystick, inventário/hotbar, árvores de copa ampla e arte 16×16 já constam como entregues em 0.47; este update corrige gaps observáveis sem reconstruí-los.

## Update 0.51 — Rede local de cargueiros

Plano: [`update-0.51-rede-de-cargueiros.md`](update-0.51-rede-de-cargueiros.md).

- **Estado:** estável em `master` (`1e50b04`, Actions #120 verde); plano inicial `75d0b15` e ajuste de identidade `a254263`.
- **Escopo:** rota local seedada de placas de ferro ligadas a uma origem produtora e à demanda do estaleiro, posição e manifesto legíveis no mapa, histórico salvo v39, além de ícone pixel art e nome visível `AIFactory` nos builds Android e Windows. Combate/saque e rede entre galáxias continuam em atualizações seguintes.

## Update 0.52 — Entreposto orbital e comércio local

Plano: [`update-0.52-entreposto-orbital.md`](update-0.52-entreposto-orbital.md).

- **Estado:** estável em `master`; plano documental `4f7059c` e código `671f6d2`, Actions #122 verdes em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** tornar o destino do cargueiro um entreposto utilizável: vender placas de ferro ao estaleiro com limite diário, comprar combustível refinado de estoque finito, abastecer tanques enquanto a nave está em órbita, salvar o estado do mercado em v40 e remover `PES` do identificador Android do app.

## Update 0.53 — Rede de abastecimento orbital

Plano: [`update-0.53-rede-de-abastecimento-orbital.md`](update-0.53-rede-de-abastecimento-orbital.md).

- **Estado:** estável em `master`; código `c51b29e`, Actions #124 verdes em gameplay, Android/Web/Windows e Pages.
- **Escopo:** representar um cargueiro periódico de combustível refinado entre a refinaria do planeta inicial e o estaleiro orbital. A chegada física da remessa aumenta o estoque limitado; o saldo não reseta por dia e persiste em save v41. O mapa mantém o estado da rota em texto, sem ícones de cargueiro animados.

## Update 0.54 — Inventário, painel de desenvolvedor e biomas V2

Plano: [`update-0.54-inventario-e-biomas-v2.md`](update-0.54-inventario-e-biomas-v2.md).

- **Estado:** estável. Código `dd3c1ac`; Actions #126 passou em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** inventário em grade com arrastar, trocar, combinar e dividir pilhas em save v42; painel de dados escondido e alternado por F3 apenas em desktop sem touch; câmera 1,3× mais próxima; transições de biomas guiadas por temperatura/umidade; personagem estático mais legível em pixel art; UI refinada sem novas animações.

## Update 0.55 — Rumor do explorador

Plano: [`update-0.55-rumor-do-explorador.md`](update-0.55-rumor-do-explorador.md).

- **Estado:** estável. Código `a679b22`; Actions #128 passou em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** após concluir o pedido do explorador, aceitar uma pista determinística de bioma/direção/distância até a dungeon real, derrotar o guardião e voltar por créditos e reputação, com estado no save v43.

## Update 0.56 — Resfriamento industrial

Plano: [`update-0.56-resfriamento-industrial.md`](update-0.56-resfriamento-industrial.md).

- **Estado:** estável. Código `5e81287`; Actions #130 passou em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** em células com temperatura acima do limite industrial, máquinas e logística param até um cooler ligado cobrir seu alcance ortogonal de quatro células; pausas preservam carga e progresso. O cooler usa placas de alumínio, aço e circuito, consome uma vaga de energia e não para por temperatura. Acesso por Shift+F2 e hotbar touch; sem novo formato de save, mantendo v43.

## Update 0.57 — Alerta térmico na HUD

Plano: [`update-0.57-alerta-termico-hud.md`](update-0.57-alerta-termico-hud.md).

- **Estado:** estável. Código `b139dee`; Actions #132 passou em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** a HUD normal mostra um alerta curto só quando uma máquina ou carga está pausada por frio/calor, informa a quantidade de estruturas e a solução correta. Desktop e touch usam a mesma informação; o painel F3 continua reservado aos detalhes de desenvolvimento.

## Update 0.58 — Ferreiro abastece a fundidora

Plano: [`update-0.58-ferreiro-abastece-fundidora.md`](update-0.58-ferreiro-abastece-fundidora.md).

- **Estado:** estável. Código `cab28c7`; Actions #134 passou em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** um ferreiro cooperativo contratado e em expediente abastece a fundidora vinculada com minérios exigidos pela receita, retirados de um depósito ortogonalmente adjacente. O abastecimento respeita a receita selecionada, o espaço do buffer e os itens já suficientes; não altera a velocidade de +50% existente nem o save v43. Status da máquina e confirmação de contratação explicam a necessidade do depósito.

## Update 0.59 — Marco urbano

Plano: [`update-0.59-marco-urbano.md`](update-0.59-marco-urbano.md).

- **Estado:** estável. Plano `f2034df`/Actions #135 e código `a32891b`/Actions #136 verdes em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** construir um marco em terreno seguro fora dos distritos existentes para liberar um novo raio de construção; muralhas e torres existentes passam a aceitar esse raio. A construção fica registrada no mapa de edifícios da cidade e reutiliza o save v43.

## Update 0.60 — Defesa dos distritos

Plano: [`update-0.60-defesa-distritos.md`](update-0.60-defesa-distritos.md).

- **Estado:** estável. Plano `cefd901`/Actions #137 e código `baa7c9f`/Actions #138 verdes em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** uma dungeon próxima pode atacar o distrito urbano alcançável mais próximo; torres e muralhas locais passam a defender o alvo escolhido. Persistir o alvo em `village_raid` existente e manter compatibilidade com saves v43.

## Update 0.61 — Urânio como combustível

Plano: [`update-0.61-uranio-combustivel.md`](update-0.61-uranio-combustivel.md).

- **Estado:** estável. Plano `bf65738`/Actions #139 e código `3ab3b91`/Actions #140 passaram em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** lingote de urânio refinado na fundidora fornece seis cargas ao gerador existente; uso manual e por correia respeita a capacidade e mantém carbono/combustível refinado como alternativas.

## Update 0.62 — Veio de urânio na dungeon

Plano: [`update-0.62-veio-de-uranio-na-dungeon.md`](update-0.62-veio-de-uranio-na-dungeon.md).

- **Estado:** estável. Plano `fa14ab1`/Actions #141 e código `1dd4205`/Actions #142 passaram em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** uma jazida subterrânea determinística de 6–10 minérios fica na câmara de saída da dungeon. O jogador a acessa após derrotar o guardião, minera urânio e usa a fundidora e o gerador já existentes; save v43 permanece compatível.

## Update 0.63 — Porão de carga da nave

Plano: [`update-0.63-porao-de-carga.md`](update-0.63-porao-de-carga.md).

- **Estado:** estável em `master`; código `ef367be`, Actions #144 verdes em gameplay, exports Android/Web/Windows e Pages; importação Godot e suíte completa passaram. Plano `524117d`, Actions #143 verde.
- **Escopo:** instalar módulos de carga conectados, armazenar itens na nave, transferir unidades pelo painel da plataforma orbital antes ou durante voos, e incluir a carga na massa, empuxo e custo de combustível das rotas. Saves v43 existentes começam com porão vazio.

## Update 0.70 — Reforma visual, interfaces e começo do zero

Plano: [`update-0.70-reforma-visual-e-jogabilidade.md`](update-0.70-reforma-visual-e-jogabilidade.md).

- **Estado:** estável em `master`; código `9287169`, Actions #146 verdes em gameplay, exports Android/Web/Windows e Pages. Importação Godot e suíte completa passaram localmente; inspeção visual aguarda uma sessão gráfica.
- **Escopo:** pacote maior inspirado nas imagens do usuário e em referências pesquisadas. Refazer sprites e paleta, dar identidades a personagens/criaturas, animar ferramenta e reação ao impacto, reorganizar inventário/fabricação e diálogo de NPC, e iniciar mundos novos com inventário vazio sem apagar saves existentes.

## Update 0.71 — Eventos orgânicos e registros de ocorrência

Plano: [`update-0.71-eventos-organicos.md`](update-0.71-eventos-organicos.md).

- **Estado:** estável em `master`: código `a4dfcff`; Actions #148 verde para smoke test, exports Android/Web/Windows, uploads e Pages. A corrida de importação do #147 foi corrigida com `--import`; a suíte completa passou localmente. Revisão manual da janela gráfica sem evidência por falta de desktop nesta sessão.
- **Escopo:** conectar eventos legíveis a caçadas reais, raids de dungeon e cargueiros que já percorrem rotas/manifiestos válidos. Registrar causa, local, participantes, objetivo, janela de resposta, risco/recompensa e resultado, com save/load e painel de eventos.

## Update 0.72 — Reforço de arte e interface

Plano: [`update-0.72-art-e-interface.md`](update-0.72-art-e-interface.md).

- **Estado:** estável em `master`; código `a4bab4a`, Actions #151 verde em gameplay, exports Android/Web/Windows e Pages. Importação e suíte completa passaram localmente; abertura visual bloqueada por falta de X11/Wayland.
- **Escopo:** revisar o mundo, personagens, criaturas, itens e feedback de ação com as referências visuais do usuário; transformar a mochila numa grade claramente arrastável e reforçar a fabricação inicial, a leitura das janelas e a apresentação de NPCs.

## Update 0.73 — Cidade em expansão e novos moradores

Plano: [`update-0.73-cidade-em-expansao.md`](update-0.73-cidade-em-expansao.md).

- **Estado:** estável em `master`; código `511598f`, Actions #153 verde em gameplay, exports Android/Web/Windows e Pages. Importação e suíte completa passaram localmente; controle visual indisponível nesta sessão.
- **Escopo:** tornar moradias construídas no distrito urbano uma capacidade real; depois de um dia, casas vagas podem receber moradores procedurais com identidade, profissão, rotina e pedido existentes. Registrar a chegada como evento ligado à casa e ao morador.

## Update 0.74 — Contratos pela janela de NPC

Plano: [`update-0.74-contratos-painel-npc.md`](update-0.74-contratos-painel-npc.md).

- **Estado:** estável em `master`; código `ed52ef4`, Actions #155 passou gameplay, exports Android/Web/Windows e Pages. Importação e suíte completa passaram localmente; controle gráfico indisponível nesta sessão.
- **Escopo:** expor contratar/dispensar fazendeiros e ferreiros dentro da janela do morador, mostrar pré-requisitos e local de trabalho, e fazer o mesmo controle funcionar por mouse, toque e atalho existente.

## Update 0.75 — Acessórios equipáveis do jogador

Plano: [`update-0.75-acessorios-equipaveis.md`](update-0.75-acessorios-equipaveis.md).

- **Estado:** estável em `master`; código `b81a559`, Actions #157 verde em gameplay, exports Android/Web/Windows e Pages. Importação Godot e suíte completa passaram localmente.
- **Escopo:** tornar os espaços de pernas e acessório da mochila funcionais, com botas que aumentam a velocidade e um broche que reduz golpes fortes; permitir equipar por arrastar no desktop e por toque no mobile, fabricar pela mochila e preservar os itens no save.

## Update 0.76 — Tripulação e fundição orbital

Plano: [`update-0.76-tripulacao-e-fundicao-orbital.md`](update-0.76-tripulacao-e-fundicao-orbital.md).

- **Estado:** estável em `master`; código `fa6c222`, Actions #159 verde em gameplay, exports Android/Web/Windows e Pages. Importação e suíte completa passaram localmente.
- **Escopo:** instalar alojamento e fundição na nave, recrutar cooperativamente um ferreiro elegível e transformar minério de ferro e carbono da carga em placas de aço durante a órbita; salvar tripulação e progresso no save v45.

## Update 0.77 — Segundo ofício e hidroponia orbital

Plano: [`update-0.77-hidroponia-e-tripulacao.md`](update-0.77-hidroponia-e-tripulacao.md).

- **Estado:** estável em `master`; código `53c9218`, Actions #161 verde em gameplay, exports Android/Web/Windows e Pages; importação e suíte completa passaram localmente.
- **Escopo:** ampliar o alojamento a dois tripulantes, permitir embarcar um fazendeiro e automatizar uma hidroponia que transforma sementes em comida e sementes dentro da capacidade da carga; salvar o novo progresso em v46 e preservar tripulação v45.

## Update 0.78 — Interceptação e saque de cargueiro

Plano: [`update-0.78-interceptacao-cargueiro.md`](update-0.78-interceptacao-cargueiro.md).

- **Estado:** estável em `master`; código `cab4ca7`, Actions #163 verde em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** preparar canhão e cápsula de abordagem, desabilitar o cargueiro carregado da rota local com munição/combustível e recolher o manifesto respeitando o porão; registrar a perda no destino e salvar combate/saque em v47.

## Update 0.79 — Levantamento orbital procedural

Plano: [`update-0.79-levantamento-orbital.md`](update-0.79-levantamento-orbital.md).

- **Estado:** estável em `master`; código `b95ada5`, Actions #165 verde em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** instalar scanner na nave, reconhecer deterministicamente ambiente e assinaturas de recursos em cada corpo local, preservar a reserva de retorno e salvar descobertas em v48; nave continua em órbita.

## Update 0.80 — Arte, interface e feedback de ação

Plano: [`update-0.80-arte-e-interacao.md`](update-0.80-arte-e-interacao.md).

- **Estado:** estável em `master`, código `a805b98`, Actions run `50530645377` verde para gameplay, Android/Web/Windows e Pages.
- **Escopo:** revisar arte pixelada do mundo, avatar, criaturas e itens; transformar mochila e telas de NPC em janelas de slots claras; mostrar ferramenta na mão e feedback animado em coleta e combate; manter F3 no desktop e não dar correias/máquinas no início.

## Update 0.81 — Expedição de superfície por cápsula

Plano: [`update-0.81-expedicao-de-superficie.md`](update-0.81-expedicao-de-superficie.md).

- **Estado:** estável em `master`, código `01d25cc`, Actions run `50533209623` verde para gameplay, Android/Web/Windows e Pages.
- **Escopo:** retroajustar nave antiga na doca orbital inicial e descer por cápsula a três superfícies proceduralmente geradas, colher depósitos reconhecidos e retornar com combustível reservado; salvar jazidas por corpo em v49 e manter a nave principal na órbita.

## Update 0.82 — Fauna viva nas expedições

Plano: [`update-0.82-ecologia-superficies.md`](update-0.82-ecologia-superficies.md).

- **Estado:** estável em `master`, código `3712384`, Actions run `50536431619` verde para gameplay, Android/Web/Windows e Pages.
- **Escopo:** gerar fauna determinística por corpo, reutilizar IA/captura/batalha existentes, expor ações no painel da cápsula e salvar habitats por corpo em v50.

## Update 0.83 — Reforma visual: personagens, mundo e interface

Plano: [`update-0.83-reforma-visual.md`](update-0.83-reforma-visual.md).

- **Estado:** estável em `master`, código `ee443ec`, Actions `50540487960` verde para gameplay, Android/Web/Windows e Pages.
- **Escopo entregue:** aumentar jogador, NPCs e criaturas; reforçar variação e paleta de terreno, ícones de itens, janelas e animações de impacto; manter mochila em grade arrastável e exigir craft da primeira correia. A revisão da janela completa ficou pendente por indisponibilidade da sessão gráfica.

## Update 0.84 — Cavernas orbitais e veios sincronizados

Plano: [`update-0.84-cavernas-orbitais.md`](update-0.84-cavernas-orbitais.md).

- **Estado:** estável em `master` no commit `e2253db`; Actions run `50541809115` passou gameplay, Android, Web, Windows e Pages.
- **Escopo:** gerar uma caverna compacta por corpo, ligar salas e túneis à superfície, sincronizar a quantidade de veios minerais nas duas camadas, adicionar controles de subida/descida e salvar em v51.

## Update 0.85 — Ruína e guardião orbital

Plano: [`update-0.85-ruina-guardiao-orbital.md`](update-0.85-ruina-guardiao-orbital.md).

- **Estado:** estável em `master`; código `7f9b329`, save v52 e Actions run #179 passaram smoke test, exports Android/Web/Windows e Pages.
- **Escopo:** acrescentar uma ruína opcional às cavernas existentes, guardião com sinais de ataque e cofre que libera um elemento útil do corpo; salvar estado por corpo em v52.

## Update 0.86 — Memória do manifesto

Plano: [`update-0.86-memoria-do-manifesto.md`](update-0.86-memoria-do-manifesto.md). Ideia: [`../ideias-assistente/minijogo-memoria-do-manifesto.md`](../ideias-assistente/minijogo-memoria-do-manifesto.md).

- **Estado:** estável em `master`; código `21d9616`, save v53 e Actions run #181 passaram smoke test, exports Android/Web/Windows e Pages.
- **Escopo:** minijogo de memória no entreposto, ligado somente a um cargueiro real; vitória revela manifesto/rota, concede combustível útil uma vez por remessa e persiste em v53.

## Update 0.87 — Sessão PvP direta

**Registro histórico:** esta atualização nasceu de uma interpretação incorreta. A sessão entre jogadores não faz parte do jogo offline nem dos requisitos futuros da 1.0.

Plano: [`update-0.87-sessao-pvp-direta.md`](update-0.87-sessao-pvp-direta.md).

- **Estado:** estável em `master`; código `1370f72` e Actions run #183 passaram gameplay smoke, exports Android/Web/Windows e Pages.
- **Escopo:** provar uma sessão local de duas pessoas, com anfitrião autoritativo, conexão direta por endereço, mundo/seed identificados no handshake e presença/movimento remoto. Começar pela rede local; não incluir matchmaking ou serviço pago. Combate PvP, desconexão e retorno ficam para 0.88.

## Update 0.88 — Combate e retorno da sala PvP

**Registro histórico:** a sala e o combate entre instâncias foram retirados do escopo do produto; a 1.0 avalia combate local contra entidades do jogo.

Plano: [`update-0.88-combate-retorno-pvp.md`](update-0.88-combate-retorno-pvp.md).

- **Estado:** estável em `master`; código `7a78a81` e Actions #185 (`50555822544`) passaram gameplay smoke, exports Android/Web/Windows e Pages.
- **Escopo entregue:** duelo em tempo real com ataque e habilidade direcionais, esquiva, dano validado pelo anfitrião, vida por jogador, derrota sem perda de itens, reconexão temporária e expiração do estado. A rede real foi testada entre dois processos Godot em loopback; PvP Web HTTPS continua bloqueado por falta de host WSS confiável.

## Update 0.89 — Trabalho coercivo e consequências sociais

Plano: [`update-0.89-trabalho-coercivo-e-consequencias.md`](update-0.89-trabalho-coercivo-e-consequencias.md).

- **Estado:** estável em `master`; código `d347c2d` e Actions #187 passaram gameplay smoke, exports Android/Web/Windows e Pages.
- **Escopo entregue:** coerção de ferreiro/fazendeiro após intimidação, trabalho em posto compatível, dispensa, fuga e sabotagem após dois dias, consequências de reputação/integridade, interface de NPC, save v54 e migração v53.

## Update 0.90 — Análise espectral e usos periódicos

Plano: [`update-0.90-analise-espectral-e-usos-periodicos.md`](update-0.90-analise-espectral-e-usos-periodicos.md).

- **Estado:** estável em `master`; código `a740b13` e Actions #189 passaram suíte, smoke, exports Android/Web/Windows e Pages.
- **Escopo entregue:** modo de fundidora produz dado espectral para qualquer um dos 118 elementos; matriz na nave usa o produto para economizar combustível por trecho, sem criar 118 receitas.

## Caminho restante até 1.0

A 0.1–0.124 têm pacotes implementados. O Actions #311 (`50736823871`) publicou os exports e a wiki atualizados da 0.124; a auditoria ponta a ponta da visão do usuário continua. A 1.0 continua sendo o marco final e não será usada até todo o escopo offline estar implementado e estável. O catálogo contém os 118 elementos; mundo procedural, indústria, cidades, naves, expedições, fauna orbital, interface e eventos têm entregas anteriores, mas a cobertura completa ainda precisa ser provada. Se a auditoria achar um requisito sem evidência estável, ele volta a um pacote 0.x.

**Correção de escopo:** o jogo é offline e single-player. As implementações de sessão/PvP entre jogadores registradas nas versões 0.87–0.118 vieram de uma leitura equivocada do pedido por entidades que parecem jogadores. Essas notas permanecem como histórico do que foi publicado, mas multiplayer, rede, salas e combate entre jogadores não fazem parte do produto desejado nem bloqueiam a 1.0. Entidades humanoides ou com aparência de jogador são NPCs/adversários controlados pelo jogo.

- **0.85:** concluído e estável — dungeon opcional, guardião e recompensa nas cavernas orbitais.
- **0.86:** concluído e estável — minijogo original no entreposto, ligado a cargueiro real, rumor e combustível útil.
- **0.87:** histórico técnico — sala direta local para duas instâncias, implementada após uma interpretação incorreta de entidades humanoides como jogadores conectados; fora do escopo da 1.0.
- **0.88:** histórico técnico — combate entre instâncias e retorno de sala, pela mesma interpretação incorreta; fora do escopo da 1.0.
- **0.89:** concluído e estável — coerção, fuga/sabotagem, persistência v54 e interface desktop/mobile.
- **0.90:** concluído e estável — análise espectral para os 118 produtos, transporte por correias/depósitos, matriz de nave com economia de combustível, save v55 e migração v54. Suíte local e Actions #189 passaram; código `a740b13`.
- **0.91:** concluído e estável — HUD/joystick dimensionados para retrato, seis ações e hotbar sem corte, câmera mais próxima no mobile, inventário 9×3 e janela sem F3. Suíte local e Actions `50569889942` passaram; desktop e Web com toque emulado foram conferidos.
- **0.92:** concluído e estável — slots de cabeça, peito, pernas e três acessórios; drag-and-drop na mochila, seleção por toque, bônus e migração v55→v56. A mochila continua em grade e a fabricação em lista/grade. Suíte local e Actions `50574184614` passaram; UI publicada foi conferida em desktop e mobile 390×844; código `5def05a`.
- **0.93:** concluído e estável — quatro saídas industriais por classe, com consumidor real no casco, combustível, gerador e scanner; correias e depósitos aceitam as novas peças, análise espectral preservada e save v57 migra v56. Suíte completa local e Actions `50576757794` passaram smoke, Android, Web, Windows e Pages. Código `f51f96c`.
- **0.94:** concluído e estável — receitas em lista rolável com ingredientes, disponibilidade e ação de fabricação; mochila drag-and-drop e seis slots de equipamento permanecem independentes. Suíte local e Actions `50578270663` passaram; interface publicada revisada em desktop 1280×720 e mobile 390×844 sem erros JavaScript. Código `9934974`; [plano](update-0.94-receitas-em-lista.md).
- **0.95:** concluído e estável — martelo craftável com habilidade distinta, resposta limitada do guardião a esquivas repetidas e migração v57→v58. Suíte local e Actions `50581701682` passaram smoke, Android, Web, Windows e Pages; UI publicada conferida em desktop/mobile, sem erro JavaScript. Código `340ddd2`; [plano](update-0.95-armas-e-habilidades.md).
- **0.96:** histórico técnico — extensão do combate entre instâncias com espada e martelo; não é requisito da visão offline. [Registro](update-0.96-armas-no-pvp.md).
- **0.97:** histórico técnico — integração de armaduras ao combate entre instâncias; não é requisito da visão offline. [Registro](update-0.97-armaduras-no-pvp.md).
- **0.98:** concluído e estável — elmo de ferro, peitoral de cobre e grevas de cobre/ferro completam escolhas defensivas para cabeça, peito e pernas; as botas preservam a alternativa de mobilidade. Dez receitas de equipamento aparecem na lista; mochila arrastável e acessórios continuam separados. Actions `50589737691` passou smoke, Android, Web, Windows e Pages. Código `edff1fe`; [plano](update-0.98-progressao-de-armaduras.md).
- **0.99:** estável — Amuleto de Impulso reduz a recarga da esquiva no combate offline; qualquer integração de rede citada no registro é histórica e não faz parte do escopo. Código `c78fa7d8`; Actions `50591456579` passou smoke, exports Android/Web/Windows e Pages. UI publicada conferida no desktop e no mobile. [Plano](update-0.99-acessorio-de-impulso.md).
- **0.100:** estável — mochila com 36 espaços, HUD com ícones e tooltips, volumes separados, escala de controles e sensibilidade do joystick; preferências persistem. Suíte local e Actions `50600309242` passaram smoke, Android/Web/Windows e Pages. A interface foi conferida em 1280×720 e 390×844; os 36 slots ficam visíveis e a hotbar cabe a 140%. Código final `527a0a8`. [Plano](update-0.100-interface-e-configuracoes.md).
- **0.101:** estável — amuleto de salto vetorial com arco visual, um salto sobre água e segundo impulso no ar; `Alt` no desktop e ação por ícone no mobile. Suíte e Actions `50604682544` passaram smoke, exports Android/Web/Windows e Pages. Desktop e mobile publicados responderam sem erro JavaScript; inventário e configurações abriram e couberam na tela. Código `26b00e2`; [plano](update-0.101-salto-vetorial.md).
- **0.102:** estável — ícones pixel art nas ações touch e barra de construção, rótulos curtos e nomes/custos nos tooltips. Layout compacto separa status, construção, hotbar, joystick e ações em 480×320. Os 38 checks locais e Actions `50607774568` passaram smoke, Android/Web/Windows e Pages; publicação verificada sem erros JS em 1280×720, 390×844 e 480×320. Código final `54318ac`; [plano](update-0.102-icones-de-controle.md).
- **0.103:** estável — ícones e tooltips nos painéis de NPC, banca e eventos; Actions `50609656328` passou smoke, exports Android/Web/Windows e Pages; inspeção publicada em 1280×720, 390×844 e 480×320. Código `2ebd2a9`; [plano](update-0.103-paineis-contextuais.md).
- **0.104:** estável — ícones pixel art e tooltips para volumes, escala da interface, joystick e restaurar padrões; os cinco valores são gravados e restaurados. Actions `50612004193` passou smoke, Android/Web/Windows e Pages; UI publicada revisada em 1280×720, 390×844 e 480×320. Código `8fe3bfd`; [plano](update-0.104-icones-das-configuracoes.md).
- **0.105:** estável — o painel da expedição mostra temperatura e biomas com ícones e rolagem para telas baixas. Os 40 checks locais passaram; Actions `50614543808` passou smoke, Android, Web, Windows e Pages. A publicação respondeu em 200 em desktop e mobile touch, sem erros JavaScript. Código `bd8b7ce`; [plano](update-0.105-biomas-visiveis-na-expedicao.md).
- **0.106:** histórico técnico — ajustes de interface da sala entre instâncias; fora do escopo da visão offline. [Registro](update-0.106-pvp-escalavel-mobile.md).
- **0.107:** concluído e estável — fábricas persistentes nas superfícies orbitais aplicam clima local, energia, extração e processamento; lava exige fundação refratária. Suíte completa e Actions `50621156518` passaram smoke, Android/Web/Windows e Pages; publicação inspecionada em desktop, mobile e compacto. Código `f06a602`; [plano](update-0.107-fabrica-orbital-e-clima.md).
- **0.108:** concluído e estável — escala independente de botões táteis entre 80–125% e ícones com tooltips no cabeçalho e na troca de páginas da mochila. As 43 verificações locais passaram; Actions `50624761709` passou smoke, Android/Web/Windows e Pages. A inspeção abriu os painéis em desktop, mobile e compacto, e deixou achados de escala/ajuda de toque para 0.109. Código `0d4dee5`; [plano](update-0.108-botoes-toque-e-inventario-por-icones.md).
- **0.109:** concluído e estável — escala Web em viewport compacto/de alta densidade, dica correta de mouse/toque e rolagem completa da mochila; os ajustes de interface da sessão online listados no registro são históricos. As 43 verificações locais passaram; Actions `50634743633` publicou Android/Web/Windows e Pages. Teste vivo confirmou colheita e mudança de slots por toque, drag-and-drop desktop, receitas e escala 135%→100%, em desktop 1280×720, toque 390×844 e compacto 480×320, sem erro JavaScript. Código `256a1d0`; [plano](update-0.109-interface-compacta-e-mochila-toque.md).
- **0.110:** concluído e estável — HUD touch curto com vida/bioma, instrução clara e coleta `+1 pedra`; seis espaços vazios de equipamento recebem silhuetas 16×16 por categoria, com rótulo e tooltip. 44 verificações passaram; Actions `50638844753` passou smoke, Android/Web/Windows e Pages. UI publicada conferida em desktop 1280×720, toque 390×844 e compacto 480×320, sem erro JavaScript. Código `329fecc`; [plano](update-0.110-status-mobile-e-icones-de-equipamento.md).
- **0.111:** concluído e estável — ações da janela de NPC distribuídas de acordo com a largura, alvos touch de 44 px e revisão de mochila, configurações, banca e eventos. Suíte local e Actions `50643291852` passaram gameplay smoke, Android/Web/Windows e Pages; UI publicada conferida em desktop, retrato 320×568 e 390×844 e landscape 480×320. Código `86e5a54`. A revisão registrou legibilidade abaixo do ideal em retrato estreito, encaminhada ao 0.112. [Plano e execução](update-0.111-dialogo-npc-touch-estreito.md).
- **0.112:** concluído e estável junto à auditoria 0.113 — navegação estreita, HUD e tipografia mobile, 19 receitas roláveis e mochila sem corte em 320×568. Suíte completa e Actions 50660128419 passaram; UI publicada conferida em 320×568 a 140%, 390×844, 480×320 e desktop. [Plano](update-0.112-legibilidade-mobile-e-configuracao.md).
- **0.113:** concluído e estável — auditoria de usabilidade com quatro referências públicas, reflow da mochila/quickbar e configurações compactas a 140%. Suíte completa e Actions 50660128419 passaram smoke, exports Android/Web/Windows e Pages. Web publicada conferida em desktop, 390×844, 480×320 e 320×568 até escala máxima, sem erro JavaScript. Código 47f0a4f. [Plano](update-0.113-auditoria-usabilidade.md).
- **0.114:** concluído e estável — primeira nave de resgate pela rota do Guardião, com combustível finito, navegação orbital e compatibilidade com saves antigos. Suíte local (47 grupos) e Actions `50664488502` passaram smoke, exports Android/Web/Windows e Pages. UI publicada também foi revisada em desktop, retrato touch e landscape touch; configurações por ícone e ajuste de botões confirmados. Código `072c5f2`. [Plano](update-0.114-nave-de-resgate.md).
- **0.115:** concluído e estável — duas galáxias determinísticas ligadas por passagem de buraco negro, combustível finito, expedições e saves compatíveis. 48 grupos locais passaram; Actions `50668850900` passou gameplay smoke, exports Android/Web/Windows e Pages. UI publicada conferida em desktop, retrato e landscape; mochila e configurações responderam sem erros JS. Código `a596b18`. [Plano](update-0.115-galaxias-e-buraco-negro.md).
- **0.116:** concluído e estável — cargueiro industrial atravessa a rota física do buraco negro; a produção de 4 placas por ciclo atende o estaleiro da segunda galáxia até 12 unidades de demanda, com reparos, inspeção, interceptação e save persistentes. O mapa orbital escala com a tela; ações em duas colunas e resumo compacto mantêm os controles visíveis em 320×568, 390×844 e 480×320. 49 grupos locais passaram no Godot 4.4.1; Actions `50681576144` passou smoke, Android/Web/Windows e Pages. Publicação HTTP 200 em desktop e mobile, sem erros JavaScript; revisão visual abriu o pacote seguinte para a barra de construção mobile. Código `0c23895`. [Plano](update-0.116-cargueiro-intergalactico.md).
- **0.117:** concluído e estável — grade touch com os 12 atalhos visíveis em quatro colunas no retrato e seis no landscape curto; barra desktop permanece horizontal. 49 grupos locais passaram; Actions `50685607505` passou smoke, Android/Web/Windows e Pages. Publicação HTTP 200 em 1280×720, 390×844, 320×568 e 480×320, sem erros JavaScript. Código `beb09fe`. [Plano](update-0.117-grade-de-construcao-mobile.md).
- **0.118:** concluído e estável — ajuda mobile com dez ícones, rótulos de uma palavra e alvos de toque de 44 px. 49 grupos locais e Actions `50699519912` passaram; Android/Web/Windows e Pages publicados. UI conferida em 320×568, 390×844, 480×320 e desktop 1280×720; HTTP 200 e sem erros JavaScript. Código `69766e2`. [Plano](update-0.118-ajuda-touch-por-icones.md). A sessão entre jogadores descrita no histórico foi retirada do escopo do produto.
- **0.119:** estável — HUD touch mostra o nome, custo e instrução ao selecionar uma construção; mensagens de material e clima continuam prioritárias. 50 grupos locais, Actions `50712747592`, exports Android/Web/Windows e Pages passaram; revisão publicada em 320×568, 390×844 e 480×320, sem erros JavaScript. Código `f1dc583`. [Plano](update-0.119-feedback-construcao-touch.md).
- **0.120:** concluído e estável — partida vazia chega à primeira placa de cobre por coleta, fabricação touch e linha automatizada, sem materiais injetados. 51 grupos locais passaram; Actions #300 (`50715909593`) publicou Android/Web/Windows e Pages. Web revisado em 1280×720, 320×568, 390×844 e 480×320, HTTP 200 e sem erro JavaScript. Código `dd50b52`. [Plano](update-0.120-primeira-linha-industrial.md).
- **0.121:** concluído e estável — partida vazia produz o primeiro circuito automatizado e o usa num divisor. 52 verificações locais; Actions #302 passou smoke, Android/Web/Windows e Pages; Web revisado em desktop e três viewports touch. Código `c8e7552`. [Plano](update-0.121-primeiro-circuito.md).
- **0.122:** estável — a partida vazia minera e processa aço, alumínio, silício e petróleo, fabrica circuitos, constrói a plataforma e lança o satélite pela interação normal; save/reload funciona antes e depois. 53 verificações locais passaram; Actions #306 passou smoke, Android/Web/Windows e Pages. UI publicada revisada em desktop e três tamanhos touch; os rótulos dos atalhos de construção no touch precisam do ajuste encaminhado ao 0.123. Código `5d77d98`. [Plano](update-0.122-primeiro-lancamento-orbital.md).
- **0.123:** concluído e estável — faixa de construção touch de uma linha com rótulos, deslize e seleção por toque; inventário/configurações abrem e fecham; F3 permanece no desktop. 54 verificações locais e Actions #309 (`50732341717`) passaram smoke, Android, Web, Windows e Pages. Publicação conferida em 320×568, 390×844, 480×320 e 1280×720; `/wiki/` responde e tem sete páginas com links para o jogo. Código `d217913`. [Plano](update-0.123-legibilidade-mobile-e-auditoria.md).
- **0.124:** concluído e estável — a nave de resgate recebe scanner, cápsula e combustível para a rota Lua → levantamento → expedição → retorno. A camada e posição de origem persistem; a migração v60 só troca a geometria antiga de resgate. 55 verificações locais e Actions #311 (`50736823871`) passaram smoke, Android/Web/Windows e Pages. Código `def20ce`. [Plano](update-0.124-capsula-de-resgate.md).
- **0.125:** planejado — ligar produção e nave modular: depósitos de até três células da plataforma orbital alimentam a oficina e permitem instalar módulos com itens que chegaram por correia. Custos existentes e fontes no inventário permanecem válidos. [Plano](update-0.125-estaleiro-abastecido.md).
- **1.0:** marco final. Só será declarado depois que a matriz confirmar implementação e estabilidade de cada requisito do usuário, incluindo a wiki HTML com a página do build Web jogável.

Os números são pacotes de conteúdo, não prazo automático. Se a auditoria encontrar um gap real, ele ganha outro 0.x antes da 1.0; propostas próprias do assistente continuam bloqueadas até esse fechamento.

Matriz detalhada: [matriz de cobertura para 1.0](matriz-de-cobertura-1.0.md).

## Escopo do usuário que precisa estar estável antes da 1.0

- Planetas, luas e regiões procedurais habitáveis ou hostis; superfície e caverna com recursos relacionados; progressão de exploração e movimento.
- Temperatura ambiental que pode interromper máquinas incompatíveis, aquecedores para recuperar a operação e regras térmicas diferentes por planeta.
- Tabela periódica completa com fontes de obtenção, receitas úteis, alternativas de recursos, subprodutos e cadeias industriais sem itens inúteis.
- Combate em tempo real com armas, defesa, esquiva e habilidades; dungeons, chefes difíceis com padrões e adaptação limitada; criaturas procedurais, ecologia, captura e batalhas automáticas em tempo real.
- Equipamento do jogador com opções defensivas de cabeça, peito e pernas, além de vários acessórios que alteram velocidade, mineração, defesa e mobilidade por esquiva no mapa top-down.
- Espécies inteligentes, vilas, NPCs com rotinas/profissões/relações, comércio, trabalho em fábricas e nave, construção/expansão de cidades, conquista, coerção e defesa.
- Logística terrestre com veículos e trem, lançamentos industriais de foguetes, naves modulares com camadas lógica/visual, peso, propulsão, tripulação e combustível finito.
- Universo com galáxias, planetas e luas, postos/comunidades gerados, cargueiros com rotas justificadas e manifestos, comércio, abordagem, combate espacial, dungeons e eventos que tenham causa e destino coerentes.
- Eventos dinâmicos, minijogos, progressão por rotas de indústria/exploração/cidade/criaturas e NPCs/adversários simulados com aparência de jogador, tudo numa partida offline.

Só iniciar a etapa seguinte depois de a etapa atual passar no workflow. As entregas continuam em 0.x até todos os itens acima terem evidência de implementação e estabilidade; então o fechamento da 1.0 publica uma revisão de cobertura e os testes finais.
