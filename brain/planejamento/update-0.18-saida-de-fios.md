# Update 0.18 — Saída de fios pela esteira

## Origem e decisão

- O usuário priorizou uma fábrica interessante pela logística e quer que itens importantes tenham uso real.
- O Update 0.17 já leva uma placa de cobre pela esteira até a estiradora, mas guarda os dois fios prontos diretamente no inventário.
- **Proposta do assistente:** deixar a estiradora também alimentar uma correia de saída, uma unidade por vez. Isso cria o próximo bloco logístico para uma futura montagem automática de circuitos sem incluir uma máquina de montagem agora.

## Objetivo

Completar uma linha simples de cobre: minério → fundidora → placa pela esteira → estiradora → dois fios pela esteira, permitindo conectar a próxima máquina em uma versão futura.

## Escopo fechado

### Saída da estiradora

- A placa continua entrando pela correia e sendo processada em um segundo, como no Update 0.17.
- Com uma esteira na direção indicada pela estiradora, guardar duas unidades de fio em um buffer de saída e transferir uma unidade por vaga livre da correia.
- O limite de ritmo é o próprio intervalo da esteira; o fio não pode aparecer duplicado no inventário e na correia.
- Se a correia estiver ocupada, preservar a quantidade pendente. Retomar a transferência quando a correia esvaziar.
- Sem esteira de saída, entregar os dois fios ao inventário, preservando o comportamento atual.
- Enquanto houver fio pendente, não aceitar outra placa na entrada; a carga da esteira anterior permanece parada sem perda.
- `R` continua definindo a direção de saída e a estiradora mostra uma seta legível. A correia de entrada continua podendo apontar de qualquer lado.

### Save, remoção e compatibilidade

- Salvar o inteiro `wire_output` nos dados da máquina e elevar o formato para v14.
- Ao carregar save v13, tratar `wire_output` ausente como zero; preservar carga e progresso de placa da estiradora e todos os edifícios atuais.
- Ao desmontar uma estiradora, devolver ao inventário os fios ainda no buffer, além da placa de entrada já devolvida pelo campo genérico `cargo`.
- Não adicionar itens nem receitas; manter o crafting manual `Q`.

### Interface

- Manter F8 para selecionar a estiradora e exibir custo atual.
- Mostrar quando há fio esperando vaga na saída ou quando a máquina aguarda nova placa.
- Usar formas geométricas existentes; sem geração de imagem ou áudio.

## Fora do escopo

- Montadora automática de circuitos, divisores, filtros ou múltiplas saídas.
- Novos fios, ligas, itens, receitas químicas ou elementos.
- Mudanças na capacidade das esteiras ou na velocidade da fundidora/estiradora.
- Novos consumidores elétricos ou redes logísticas entre planetas.

## Tarefas

### Documentação

- [x] Registrar o Update 0.17 estável (`a2fa089`, Actions run #49).
- [x] Definir entrega por unidade, fallback, bloqueio, remoção e save v14.
- [x] Fazer o primeiro push desta versão apenas com documentação e confirmar Actions verde (`d7f078c`, run #50).

### Produção

- [x] Adicionar e persistir o buffer `wire_output`; migrar save v13 para v14.
- [x] Entregar fios em sequência pela correia de saída sem duplicar ou perder unidades.
- [x] Manter fios no inventário se não houver correia e reter carga se ela estiver cheia.
- [x] Bloquear nova entrada enquanto houver fio pendente.
- [x] Devolver o buffer de fios ao desmontar a estiradora; atualizar seta e status da máquina.
- [x] Preservar crafting manual e linhas mecânicas já existentes.

### Verificação e entrega

- [x] Testar saída para inventário e duas transferências pela correia, respeitando slots disponíveis.
- [x] Testar correia cheia, entrada parada e retomada automática sem duplicação.
- [x] Testar desmontagem com fios pendentes.
- [x] Testar save v13 e save/load v14 com saída parcialmente concluída.
- [x] Rodar Graphify, gameplay e smoke local em Godot 4.7.2.
- [x] Fazer o segundo push de código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages (`acec947`, run #51).

## Critérios de saída

- Uma placa processada rende exatamente dois fios, cada um entregue uma única vez.
- Sem correia de saída, os dois fios continuam indo ao inventário.
- Correia ocupada conserva a fila e impede uma nova entrada até o espaço ficar livre.
- Desmontagem não destrói unidades pendentes.
- Save v13 migra para v14 sem perder linha existente; save v14 retoma o buffer corretamente.
- O update só fica estável depois do gameplay local e do workflow completo de Android, Web, Windows e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.17, plano `906ab9d` (Actions run #48) e código `a2fa089` (run #49) verdes.
- **Push documental:** `d7f078c` (Actions run #50 verde para gameplay, exports Android/Web/Windows, uploads e Pages).
- **Verificação local:** `graphify update .`, gameplay (`tests/verify_game.gd`) e smoke headless passaram em Godot 4.7.2.
- **Push de código:** `acec947`.
- **Actions do código:** run #51 verde; gameplay, exports Android/Web/Windows, uploads e Pages passaram.
