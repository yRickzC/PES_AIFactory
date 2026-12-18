# Update 0.30 — Liga de aço

**Origem:** proposta do assistente a partir da visão do usuário sobre uma indústria central, receitas curtas e logística como principal desafio.

## Objetivo

Introduzir uma liga de aço que use duas matérias-primas já existentes, tenha uso imediato na perfuradora avançada e obrigue a fábrica a escolher como encaminhar ferro e carbono.

## Escopo fechado

- A fundidora produz 1 `steel_plate` por 1 `iron_ore` + 1 `carbon_ore` em 2,2 s.
- A receita de aço só ocorre quando os dois minérios estão no buffer. Quando ambos estão disponíveis, ela tem prioridade; cada unidade consumida é contabilizada só depois que a saída pode aceitar o produto.
- Sem o par, as receitas atuais continuam: cobre ou carbono geram chapa de cobre; ferro gera chapa de ferro.
- Para manter mais de uma receita ativa ao mesmo tempo, o jogador divide as linhas entre fundidoras. Não há menu novo de modo; a organização das correias controla a produção.
- A perfuradora avançada passa a exigir 1 circuito, 1 chapa de ferro, 1 chapa de aço e 4 pedras.
- `steel_plate` é incluída no inventário, no nome exibido, na lista de itens de depósito e nas saídas das máquinas existentes.
- Save v25 persiste o inventário com aço; v24 ou anterior migra com estoque de aço igual a zero, sem perder os recursos existentes.
- A saída por correia e a saída manual da fundidora obedecem à mesma regra de retenção: se não houver espaço, nenhum dos minérios do ciclo é perdido.

## Regras da fundidora

1. Reservar uma chapa de aço só quando há ao menos um ferro e um carbono no buffer e existe espaço para receber o resultado.
2. Caso contrário, manter a seleção de minério atual e produzir a chapa equivalente conhecida.
3. Não usar carbono excedente como minério de aço; ele continua elegível para chapa de cobre depois que o ferro ou o carbono pareado for consumido.
4. Informar no status da máquina qual produto está sendo processado e quando a saída está bloqueada.
5. Não alterar a velocidade ou as receitas existentes quando a entrada mista não completa um par.

## Fora deste pacote

- Outra máquina de fundição, modo configurável ou prioridade manual de receita.
- Novos minérios, subprodutos, combustíveis, materiais da tabela periódica ou balanceamento de toda a árvore.
- Construções, combate, exploração, arte, áudio ou multiplayer.

## Tarefas

### Documentação

- [x] Registrar o pacote no Brain, concluir o estado estável do 0.29 e publicar o primeiro push documental em `master` (`5441965`).
- [x] Confirmar Actions verde antes de iniciar código (run #74).

### Produção

- [x] Adicionar `steel_plate` mantendo os índices existentes de `STORAGE_ITEM_KINDS`.
- [x] Implementar seleção do par de minérios e retenção sem perdas em saída bloqueada.
- [x] Atualizar custo da perfuradora avançada, HUD e contagens de inventário.
- [x] Persistir save v25 e migrar saves v24 ou anteriores.

### Verificação e entrega

- [x] Testar aço com entradas pareadas, sem consumir excedentes.
- [x] Testar separadamente as receitas antigas de cobre/carbono e ferro.
- [x] Testar saída por esteira bloqueada e saída por inventário sem perda de insumos.
- [x] Testar produção contínua de receitas diferentes em fundidoras separadas.
- [x] Testar a nova receita da perfuradora avançada e os saves v24/v25.
- [x] Rodar gameplay, smoke headless, `graphify update .` e `git diff --check` localmente.
- [x] Publicar o push de código e confirmar Actions verde para gameplay, exports Android/Web/Windows, uploads e Pages.

## Critérios de saída

- [x] A liga só consome um minério de ferro e um minério de carbono por unidade produzida.
- [x] Nenhum insumo é consumido se o destino não puder receber a chapa.
- [x] As receitas anteriores continuam disponíveis quando o par de aço não está no buffer.
- [x] A perfuradora avançada consome a nova liga e mantém todos os materiais visíveis na interface.
- [x] Um save anterior carrega sem aço e conserva seus dados; um save novo preserva aço após reiniciar.
- [x] O push de código termina verde no Actions, incluindo gameplay, exports Android/Web/Windows, uploads e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.29, documentação `9112d9c`/run #72 e código `4497e03`/run #73 verdes.
- **Push documental:** `5441965`, Actions run #74 verde.
- **Verificação local:** `godot --headless --path . --script tests/verify_game.gd` passou, com gameplay check completo; smoke headless, `graphify update .` e `git diff --check` também passaram.
- **Push de código:** `b8dc5b8`.
- **Actions do código:** run #75 verde para gameplay smoke, exports Android/Web/Windows, uploads e Pages.
