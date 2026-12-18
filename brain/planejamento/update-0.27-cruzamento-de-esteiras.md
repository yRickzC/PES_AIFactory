# Update 0.27 — Cruzamento de esteiras

## Origem e objetivo

Proposta do assistente para resolver um limite espacial que cresce à medida que a fábrica ganha splitters e combinadores: linhas horizontais e verticais precisam atravessar a mesma área sem se misturar nem obrigar o jogador a refazer toda a rota.

O cruzamento deve ser uma peça logística útil, sem virar depósito ou caminho alternativo para misturar linhas. Ele cria dois canais independentes e preserva a direção de cada item.

## Escopo fechado

- Adicionar o edifício simétrico `belt_crossing`, de um tile, com um canal horizontal e um canal vertical separados.
- Selecionar com `Shift+3`; a tecla `3` sem Shift continua selecionando a fundidora. O edifício custa duas placas de ferro e um circuito.
- Não requer orientação: cada canal pode enviar carga em qualquer direção do próprio eixo, conforme a esteira de entrada que a alimentou.
- O canal horizontal aceita somente dos tiles oeste/leste; o vertical aceita somente dos tiles norte/sul. Cada correia precisa apontar para dentro do cruzamento.
- Cada canal tem capacidade de uma carga. Ao receber, guardar também a direção da correia de entrada; a carga sai pelo tile oposto, seguindo em linha reta.
- Uma carga já guardada tenta sair em um passo de simulação posterior. Se não sair, aquele canal fica ocupado e não aceita outra carga.
- Se os dois lados de um eixo oferecerem itens válidos, usar a preferência daquele canal e alternar após cada item aceito. Cada eixo tem sua própria preferência.
- Itens não reconhecidos e correias desalinhadas permanecem na esteira; cruzamento não consome nem muda o eixo de nenhuma carga rejeitada.
- Saída ausente, desalinhada ou ocupada segura apenas o canal correspondente; o canal perpendicular continua processando.
- Ao desmontar, devolver toda a carga retida nos dois canais e a fração padrão do custo de construção.
- Mostrar cargas e bloqueios de cada eixo no estado da fábrica com formas e cores simples. Sem arte ou áudio gerados.
- Persistir `cross_horizontal_cargo`, `cross_horizontal_direction`, `cross_horizontal_next_input`, `cross_vertical_cargo`, `cross_vertical_direction` e `cross_vertical_next_input` em save v22.
- Carregar saves v21 ou anteriores com os canais vazios, preservando outros edifícios, cargas e preferências existentes.

## Fluxo dos canais

- No eixo horizontal, lado `0` significa oeste e lado `1` significa leste; no vertical, `0` significa norte e `1` significa sul.
- Ao receber uma carga pela direção oeste ou norte, a saída fica a leste ou sul, respectivamente. Entrada pelos lados opostos inverte a direção do fluxo.
- Um canal ocupado só tenta enviar sua própria carga. Ele não captura nova carga no mesmo passo em que libera o buffer.
- Dois canais podem manter e enviar cargas no mesmo tile. Bloqueio, direção e alternância são independentes para horizontal e vertical.
- O cruzamento não vira, não altera velocidade da esteira e não aceita conexão diagonal.

## Fora deste pacote

- Transferência entre os eixos, curva, saída lateral, múltiplos itens por canal ou buffer de estoque.
- Cruzamento de tubos, energia, trens ou fluidos.
- Novas matérias-primas, receitas, níveis de velocidade, imagens ou sons.

## Tarefas

### Documentação

- [x] Registrar origem como proposta do assistente, utilidade, arbitragem e limite de um item por eixo.
- [ ] Fazer o primeiro push documental em `master` e confirmar Actions verde antes de alterar código.
- [x] Registrar estável o Update 0.26: código `f1a88d6`, Actions run #67 verde.

### Produção

- [ ] Adicionar `belt_crossing`, custo, controle `Shift+3`, nome e instrução de uso.
- [ ] Desenhar as duas vias com geometria simples e distinguir as cargas sem gerar assets.
- [ ] Implementar buffers, direções e alternância separadas por eixo.
- [ ] Conservar cargas de entrada inválidas ou desalinhadas; bloquear somente o canal cuja saída não pode receber.
- [ ] Devolver ambas as cargas ao desmontar e mostrar estado/bloqueio dos dois eixos.
- [ ] Salvar os seis campos de canal em v22 e migrar saves v21 com os novos canais vazios.

### Verificação e entrega

- [ ] Testar seleção, construção, custo, fluxo horizontal/vertical nos dois sentidos e ausência de rotação.
- [ ] Testar canais simultâneos, cada bloqueio isolado, saída desalinhada, buffer ocupado e liberação sem perda.
- [ ] Testar duas entradas do mesmo eixo e alternância independente nos dois eixos.
- [ ] Testar save v22, migração v21 com os buffers antigos preservados e desmontagem com ambas as cargas retidas.
- [ ] Rodar Graphify, gameplay, smoke e `git diff --check`.
- [ ] Fazer o segundo push do código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages.

## Critérios de saída

- [ ] As vias horizontal e vertical movimentam cargas sem misturá-las.
- [ ] O item conserva a direção do lado de entrada e só sai pelo lado oposto do mesmo eixo.
- [ ] Cada buffer segura no máximo um item; a preferência alterna separadamente em cada eixo.
- [ ] Saída bloqueada paralisa só o eixo afetado; entrada inválida e congestionamento nunca descartam carga.
- [ ] Save v22 conserva cargas, direções e preferências; saves v21 ou anteriores abrem sem dados novos e preservam a fábrica existente.
- [ ] Os pushes documental e de código terminam verdes no Actions, incluindo exports e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.26, código `f1a88d6`, Actions run #67 verde.
- **Push documental:** pendente.
- **Verificação local:** pendente.
- **Push de código:** pendente.
- **Actions do código:** pendente.
