# Update 0.13 — Petróleo e combustível refinado

## Origem e decisão

- A visão do jogo pede uma fábrica com logística significativa, fontes de combustível variadas e processos de petróleo. A infraestrutura atual já cobre mineração de minério sólido, esteiras, fundição, veículo e combustível de carbono.
- O caderno de sistemas condiciona petróleo e química à existência de armazenamento e transporte de fluidos. Esta atualização prova essa base com um único fluido e uma cadeia curta.
- A fábrica precisa produzir algo útil ao jogador desde o primeiro circuito. O produto escolhido é combustível para o rastreador; comércio espacial, foguetes e química ficam para depois.

## Objetivo

Criar uma jazida finita de petróleo bruto e permitir automatizar a conversão de petróleo em combustível refinado por uma rede legível de bomba, tubo, tanque e refinaria. O combustível refinado complementa o carbono e oferece maior densidade energética para o veículo existente.

## Escopo fechado

### Geração e extração

- Petróleo bruto é um recurso de superfície próprio (`crude_oil`), fora da lista de minérios que podem ser minerados à mão e da sincronização de veios metálicos com cavernas.
- O mundo seedado recebe ao menos uma jazida alcançável em uma faixa próxima, mas fora da clareira e das jazidas de início. Sua posição, quantidade e campos adicionais variam com a seed; a geração não usa uma coordenada fixa de mapa.
- A jazida é finita. Um poço desenhado em tons escuros a diferencia visualmente sem arte externa.
- Só uma bomba extratora (`pumpjack`) colocada sobre uma jazida ativa pode remover petróleo. A extração espera por espaço livre na saída; nenhum recurso é consumido enquanto o próximo tubo não aceitar a carga.
- A bomba produz uma unidade a cada 3 segundos.

### Transporte e armazenamento

- Tubos direcionais (`fluid_pipe`) carregam apenas petróleo bruto e guardam uma unidade por célula. `R` gira a direção; a carga avança após 0,8 segundo quando o destino aceita o fluido.
- Um tubo envia apenas para o próximo tubo ou para um tanque que esteja à frente. Não há ramificação, pressão, válvula, bombeamento intermediário, prioridade de rota ou simulação de vazão contínua.
- Tanques (`oil_tank`) armazenam até 8 unidades. Um tanque cheio bloqueia a entrada e mantém a unidade no tubo anterior, aplicando contrapressão simples sem descartar carga.
- O circuito automatizado mínimo é bomba extratora → um ou mais tubos direcionais → tanque → refinaria adjacente. Não é necessário manter um buffer em cada máquina.

### Refino e uso do combustível

- A refinaria (`refinery`) procura um tanque cardinalmente adjacente. Quando o tanque tem ao menos 2 unidades, consome duas e produz uma unidade de combustível refinado após 6 segundos.
- A refinaria pode processar petróleo bruto do inventário quando não há um tanque adjacente com duas unidades. Isso dá uso recuperável a cargas retiradas de tubos ou tanques desmontados; a rota automatizada ainda depende da bomba, dos tubos e do tanque.
- Perto do rastreador, `E` abastece primeiro com combustível refinado quando houver espaço para pelo menos 2 pontos; uma unidade dá até 3 pontos de combustível (capacidade total do rastreador: 4). Carbono continua disponível e dá 1 ponto por unidade. Se só restar uma vaga, carbono é preferido quando disponível; sem carbono, o refinado pode completar a vaga restante.
- O consumo durante movimento e o comportamento existente do rastreador continuam iguais. A interface passa a mostrar energia atual e o tipo de combustível usado no abastecimento.
- O combustível não é vendido no mercado local nesta versão e não permite abastecer à distância.

### Construção e controles

| Tecla | Construção | Custo inicial planejado |
|---|---|---|
| `9` | Bomba extratora | 2 placas de ferro, 1 circuito |
| `0` | Tubo de fluido | 1 placa de ferro, 1 placa de cobre |
| `F1` | Tanque de petróleo | 3 placas de ferro, 2 pedras |
| `F2` | Refinaria | 4 placas de ferro, 2 circuitos |

- Clique esquerdo coloca a máquina selecionada, clique direito desmonta, `Esc` cancela e `R` gira a direção como nas máquinas atuais.
- Os novos desenhos usam formas e cores do próprio Godot. Não há geração de imagem ou áudio nesta versão.
- Desmontar tubo ou tanque devolve todo o petróleo armazenado ao inventário; a máquina também recupera metade de seus materiais conforme a regra existente.

### Save e migração

- Avançar o formato atual de save v11 para v12.
- Persistir inventário de petróleo bruto e combustível refinado, jazidas e quantidade restante, conteúdo e timer de cada tubo, quantidade do tanque e timers da bomba/refinaria.
- Um save v11 migra para v12 com petróleo bruto e combustível refinado zerados, mantendo seed, posição, NPCs, mercado, fábrica, veículo e os demais estados.
- Corrigir valores fora do limite ao carregar: tanque de 0 a 8, tubo vazio ou com uma unidade válida, direção cardinal válida e timers da bomba, do tubo e da refinaria limitados ao período correto.

## Fora do escopo

- Mais fluidos, água, gás, química, ligas, subprodutos, queimadores ou usinas.
- Tubulações ramificadas, pressão, redes com prioridade, vazamento ou dano ambiental.
- Reservas infinitas, mineração manual de petróleo, petróleo subterrâneo ou sincronização petróleo/caverna.
- Combustível de naves, lançamento de foguetes, transporte entre planetas, trabalhadores na refinaria ou venda de combustível.
- Arte/áudio gerados externamente e ajustes no deploy fora dos exports existentes.

## Tarefas

### Documentação

- [x] Registrar o encerramento estável do Update 0.12 com os pushes e o Actions run #37.
- [x] Fechar escopo, decisões, riscos, save v12 e critérios de teste do primeiro circuito de petróleo.
- [x] Atualizar o roadmap, o caderno de sistemas e o quadro de tarefas.
- [x] Fazer o primeiro push desta versão apenas com documentação e confirmar Actions verde (`c297f90`, run #38).

### Produção

- [x] Gerar jazidas seedadas de petróleo em terreno válido e impedir extração manual.
- [x] Adicionar bomba extratora, tubos direcionais, tanque e refinaria com custo, colocação, HUD, desenho e desmontagem.
- [x] Implementar transferência discreta com backpressure e sem perda em destino cheio.
- [x] Criar combustível refinado e sua vantagem energética ao abastecer o rastreador, mantendo o carbono como fallback.
- [x] Salvar/carregar o circuito em v12 e migrar v11 para v12 sem perda de estado existente.

### Verificação e entrega

- [x] Testar que a mesma seed reproduz as jazidas e seeds diferentes podem mudar suas posições; confirmar ao menos uma descoberta inicial alcançável.
- [x] Testar que mão, mineradora de minério e máquinas não extratoras não removem petróleo; só a bomba sobre jazida ativa produz.
- [x] Testar bloqueio de saída, tubos direcionais, carga unitária, capacidade do tanque, parada cheia e retomada sem duplicar ou perder petróleo.
- [x] Testar receita 2:1, tempo de refino, consumo de tanque/inventário e desmontagem recuperando carga.
- [x] Testar combustível refinado até +3, limite de 4, preferência pelo carbono na última vaga e fallback quando não houver carbono.
- [x] Testar save v12, estado da linha após carregar, limites de dados inválidos e migração de save v11 sem apagar estado antigo.
- [x] Rodar Graphify, importação Godot, gameplay e smoke local.
- [x] Fazer o segundo push de código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages (código `6f711d3`, run #39).

## Critérios de saída

- Uma seed cria ao menos uma jazida de petróleo acessível sem fixar a mesma posição para todos os mundos.
- O jogador não coleta petróleo à mão nem com uma mineradora comum; a bomba extrai apenas com destino livre.
- A cadeia automatizada converte 2 unidades de petróleo em 1 combustível refinado e mostra a carga no mundo.
- Uma unidade refinada pode abastecer até 3 pontos de energia sem ultrapassar o limite de 4; o carbono continua funcionando como alternativa de 1 ponto.
- Tanques cheios e tubos ocupados param o fluxo sem consumir depósito nem descartar carga. Desmontar devolve fluido armazenado.
- Save v11 migra para v12 preservando a partida e introduzindo zero nas novas contagens.
- A versão só fica estável depois dos testes locais e do workflow completo de Android, Web, Windows e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.12, plano `b42e876` (Actions run #36) e código `4c31808` (Actions run #37) verdes.
- **Push documental:** `c297f90` em `master`.
- **Actions da documentação:** run #38 verde; gameplay, Android, Web, Windows, uploads e Pages concluídos.
- **Verificação local:** Graphify atualizado; importação, gameplay e smoke Godot passaram. A suíte cobre geração, fluxo, bloqueio, refino, combustível, desmontagem e saves.
- **Push de código:** `6f711d3` em `master`.
- **Actions do código:** run #39 verde; gameplay, Android, Web, Windows, uploads e Pages concluídos.
- **Resultado:** Update 0.13 estável; o primeiro processo de petróleo abastece o rastreador e mantém o fluxo bloqueado recuperável.
