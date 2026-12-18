# Update 0.24 — Esteira rápida

## Origem e objetivo

O usuário pediu esteiras mais rápidas como parte da progressão industrial. Os updates 0.22 e 0.23 agora permitem dividir e reunir linhas; uma alternativa de maior vazão ajuda quando uma linha simples fica congestionada. A proposta usa materiais existentes e preserva a correia comum para linhas baratas.

## Escopo fechado

- Acrescentar a construção `fast_belt`, chamada **Esteira rápida**, selecionada com `Shift+2`; `R` mantém a rotação.
- Cobrar duas placas de ferro e um circuito. Não criar item, receita ou desbloqueio separado.
- Mover uma unidade a cada 0,35 s, contra 0,65 s da esteira comum, mantendo a mesma capacidade de uma unidade.
- Aceitar itens de máquinas, esteiras comuns e rápidas; ambas as categorias de esteira podem alimentar qualquer uma das duas categorias.
- Reter a unidade quando a célula de saída não existe, não contém receptor compatível ou está ocupada; conservar as curvas de 90° permitidas pela esteira comum.
- Mostrar direção, carga e cor que diferencie a esteira rápida no mapa; incluir custo e controle no HUD.
- Reusar campos genéricos existentes de direção, carga e temporizador. Manter save v19, sem migração de esquema.

## Regras de vazão

- Uma esteira rápida conserva exatamente uma unidade em movimento. Velocidade não aumenta o buffer.
- Cada tile verifica a saída com o intervalo da própria esteira; a esteira seguinte também mantém seu intervalo próprio.
- Um passo não pode pular tiles ou duplicar carga, mesmo quando recebe um `delta` maior que o intervalo.
- Uma saída pode receber de uma esteira rápida ou comum somente quando estiver vazia; mineradoras, fundidoras, estiradoras e montadoras também podem descarregar nos dois tipos.
- A esteira comum continua barata e funcional. A rápida custa materiais industriais e aumenta a vazão das linhas críticas, sem remover utilidade da comum.

## Fora deste pacote

- Esteiras rápidas filtradas, subterrâneas, empilhadas, com mais buffer ou em variantes de máquina.
- Qualquer item novo, receita, sistema de pesquisa, automação espacial ou alteração aos distribuidores/combinadores.
- Construção em massa, blueprint ou mudança da velocidade da esteira comum.

## Tarefas

### Documentação

- [x] Registrar origem, custo, vazão, limites e ausência de migração.
- [x] Fazer o primeiro push documental e confirmar Actions verde.

### Produção

- [x] Implementar seleção `Shift+2`, custo, nome, orientação e desenho distinto.
- [x] Usar intervalo de 0,35 s e integrar a esteira rápida às entradas e saídas de produtores, distribuidores, combinadores e tipos de esteira.
- [x] Manter a carga unitária e o bloqueio recuperável em saída ausente ou ocupada.
- [x] Reusar direção, carga e temporizador para carregar/salvar sem alterar v19.

### Verificação e entrega

- [x] Testar hotkey, custo, rotação e diferença de intervalo em relação à esteira comum.
- [x] Testar saída de máquina, transferência comum↔rápida, bloqueio, retomada, desmontagem e save/load v19.
- [x] Rodar Graphify, suíte de gameplay, smoke e `git diff --check`.
- [ ] Fazer o segundo push do código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages.

## Critérios de saída

- [x] Uma linha rápida move carga cerca de 1,85 vezes mais rápido que a comum sem aumentar a capacidade do tile.
- [x] Máquinas e correias comuns e rápidas conectam-se entre si sem deixar de produzir.
- [x] A carga não some com congestionamento nem na desmontagem; orientação e carga sobrevivem a save/load.
- [x] A esteira comum continua construída com madeira e pedra; a rápida exige placas de ferro e circuito.
- [ ] O push documental e o de código terminam verdes no Actions, incluindo deploy Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.23, código `d12a41c`, Actions run #61 verde.
- **Push documental:** `e7f7596`, Actions run #62 verde.
- **Verificação local:** `godot --headless --path . --script tests/verify_game.gd`, smoke `godot --headless --path . --quit-after 2`, Graphify e `git diff --check` passaram.
- **Push de código:** `28181d6`, enviado para `master`.
- **Actions do código:** run #63 verde; gameplay, Android, Web, Windows, uploads e Pages concluídos.
