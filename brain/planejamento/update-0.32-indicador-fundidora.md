# Update 0.32 — Indicador de receita da fundidora

## Objetivo

Deixar visível o modo de cada fundidora no mapa para que o jogador consiga conferir e organizar várias linhas de produção sem depender do status global.

## Origem e escolha de escopo

O Update 0.31 tornou cada fundidora configurável, mas `E` só informa o modo depois da troca e o HUD geral seleciona um status de fábrica. Com várias fundidoras, isso esconde a configuração das outras linhas. Um selo pequeno por máquina resolve a leitura usando o estado já salvo.

O selo será explícito e legível: `AUTO`, `Cu`, `Fe` ou `AÇO`, com fundo escuro e texto contrastante. O HUD explicará que `E` alterna as opções. A simulação e o save permanecem iguais.

## Escopo fechado

- Desenhar em cada fundidora um selo compacto correspondente a `automatic`, `copper_plate`, `iron_plate` ou `steel_plate`.
- Usar um rótulo de texto curto junto a cores distintas; a cor não será o único sinal do modo.
- Manter o indicador dentro do azulejo e fora da direção de saída da máquina.
- Acrescentar ao HUD a sequência de modos usada pela tecla `E`.
- Reutilizar os valores existentes do save v26; não criar migração.

## Fora deste pacote

- Não alterar tempos, ingredientes, saídas, custos ou prioridade automática.
- Não adicionar painéis de configuração, novos itens, prédios, imagens geradas ou sons.
- Não resolver ainda a inspeção detalhada de todas as máquinas na interface global.

## Tarefas

### Documentação

- [x] Registrar a proposta do assistente e concluir o Update 0.31 estável no Brain.
- [x] Publicar este planejamento em `master` e confirmar Actions verde antes de iniciar código.

### Produção

- [x] Criar uma função que converta cada modo no selo curto `AUTO`, `Cu`, `Fe` ou `AÇO`.
- [x] Desenhar o selo sobre todas as fundidoras visíveis, com fundo e contraste legíveis.
- [x] Acrescentar ao HUD o lembrete de alternância com `E`.

### Verificação e entrega

- [x] Testar os quatro rótulos e a normalização do modo desconhecido para `AUTO`.
- [x] Testar rótulo, tamanho e orientação nas quatro direções; o selo precisa caber no azulejo sem cobrir o centro ou a seta de saída.
- [x] Confirmar que saída, direção, receitas e save v26 continuam iguais.
- [x] Rodar gameplay, smoke headless, `graphify update .` e `git diff --check` localmente.
- [ ] Publicar o push de código e confirmar Actions verde para gameplay, exports Android/Web/Windows, uploads e Pages.

## Critérios de saída

- Cada fundidora mostra o modo que realmente está persistido nela.
- Os rótulos têm texto e contraste, cabem no azulejo e não escondem a direção da saída.
- `E` percorre os mesmos quatro modos e o HUD explica a sequência.
- Save v26 e receitas de produção mantêm o comportamento do Update 0.31.
- Os pushes documental e de código terminam verdes no Actions.

## Registro de execução

- **Estabilidade anterior:** Update 0.31, documentação `a36d6a4`/run #76 e código `7675846`/run #77 verdes.
- **Push documental:** `4dfb456` / Actions #78 verde.
- **Verificação local:** gameplay (`godot --headless --path . --script tests/verify_game.gd`), startup headless (`godot --headless --path . --quit`), `graphify update .` e `git diff --check` aprovados.
- **Push de código:** `fcce576`.
- **Actions do código:** run #79 verde; gameplay, exports Android/Web/Windows, uploads e Pages aprovados.
