# Update 0.39 — Pilares sincronizados

## Objetivo

Deixar legível a ligação entre uma jazida que pode ser extraída na superfície e seu pilar subterrâneo. Os dois pontos representam a mesma reserva de minério: perfurar em cima reduz o que resta no pilar, e minerar o pilar reduz a reserva disponível para a máquina na superfície.

## Origem e decisão de escopo

**Visão do usuário:** o mundo possui camadas de superfície e caverna; veios de minério na superfície devem corresponder a pilares nas cavernas e permanecer sincronizados.

**Estado atual:** as camadas já compartilham `resources` e posição, então minerar cobre na caverna reduz a mesma jazida usada pela superfície. O minério ainda parece igual nas duas camadas e não há uma relação explícita de pilar por `deposit_id`.

**Decisão de implementação:** criar um mapa derivado de pilares subterrâneos a partir das jazidas de minério existentes. Ele aponta para o depósito original e não cria uma segunda reserva. A projeção horizontal permanece na mesma célula para manter a associação compreensível.

## Escopo fechado

- Criar um vínculo subterrâneo para cada jazida pertencente a `ORE_KINDS`, incluindo cobre, carbono, ferro, silício e alumínio.
- Vincular cada pilar ao mesmo `deposit_id` e à célula de origem da superfície; usar `resources` como única fonte de `remaining`.
- Mostrar minério como uma coluna vertical simples ao explorar a camada de caverna; manter a forma atual da jazida na superfície.
- Fazer mineração manual subterrânea resolver o vínculo e consumir uma unidade da reserva compartilhada. Perfuradoras continuam operando apenas na superfície e consomem essa mesma reserva.
- Recriar o mapa de vínculos após gerar um mundo e após carregar um save, sem duplicar minérios nem salvar estado redundante.
- Manter versão de save v30, porque o pilar é uma representação derivada e não acrescenta estado persistente.

## Fora deste pacote

- Criar uma segunda quantidade independente de minério ou permitir extrair duas vezes o mesmo veio.
- Alterar posição, quantidade ou custo das jazidas existentes.
- Gerar novas minas, corredores, entradas, minerais ou estruturas de dungeon.
- Adicionar imagens, áudio ou efeitos visuais complexos.

## Tarefas

### Documentação

- [x] Registrar o Update 0.38 estável: código `74ec3ea`, Actions run #91 verde.
- [x] Publicar este plano em `master` e esperar Actions verde antes de implementar: commit `ac4ce92`, run #92 verde.

### Produção

- [x] Derivar e reconstruir vínculos de pilar para cada depósito de minério ativo.
- [x] Desenhar o minério como coluna na camada subterrânea e preservar sua forma na superfície.
- [x] Fazer mineração subterrânea e extração de superfície atualizarem a mesma reserva pelo vínculo.
- [x] Manter a caverna navegável e respeitar as paredes da dungeon.

### Verificação e entrega

- [x] Testar que cada jazida tem um único vínculo com o mesmo `deposit_id` e a mesma célula horizontal.
- [x] Testar que a mineração manual em qualquer camada reduz a mesma reserva e entrega somente uma unidade; testar extração por perfuradora.
- [x] Testar saves v30, migração v29 e reconstrução determinística dos vínculos.
- [x] Rodar gameplay, smoke headless, `graphify update .` e `git diff --check` localmente.
- [ ] Fazer push do código e confirmar Actions verde para gameplay, exports Android/Web/Windows, uploads e Pages.

## Critérios de saída

- Cada jazida superficial de minério tem uma representação subterrânea ligada ao mesmo identificador.
- A coluna subterrânea se distingue da jazida superficial com geometria simples.
- Mineração manual e extração por máquina consomem uma reserva única sem duplicar recurso.
- Saves v30 carregam sem dados extras ou perda de estado.
- Gameplay, exports Android/Web/Windows, uploads e Pages passam no Actions.

## Registro de execução

- **Push documental:** commit `ac4ce92` em `master`; Actions run #92 verde antes da implementação.
- **Verificação local:** gameplay (`godot --headless --path . --script tests/verify_game.gd`), smoke (`godot --headless --path . --quit-after 2`), `graphify update .` e `git diff --check` aprovados.
- **Push de código:** pendente.
- **Actions do código:** pendente.
