# Update 0.21 — Saída de circuitos pela esteira

## Origem e decisão

- A montadora do Update 0.19 automatiza a receita de circuitos, e o depósito do Update 0.20 recolhe itens que chegam pela esteira.
- **Proposta do assistente:** conectar esses sistemas com uma saída opcional da montadora. A configuração atual sem esteira continua depositando circuitos no inventário.
- Manter apenas uma unidade de saída pendente para o fluxo ser legível e impedir produção invisível quando a linha está bloqueada.

## Objetivo

Permitir que uma montadora envie circuitos à esteira e ao depósito, sem descartar o produto se a correia de saída estiver ocupada.

## Escopo fechado

### Saída e bloqueio

- Usar a direção da montadora (`R`) para identificar uma esteira de saída.
- Ao concluir uma receita, colocar um circuito numa esteira vazia; sem esteira, manter a saída atual para o inventário.
- Se a esteira estiver ocupada, guardar um `circuit_output` pendente de uma unidade e aguardar que ela esvazie.
- Enquanto houver circuito pendente, não aceitar fios ou placas adicionais pela entrada.
- Quando a esteira liberar espaço, enviar primeiro o circuito pendente; o depósito do Update 0.20 pode armazená-lo para retirada com `E`.
- Ao desmontar, devolver um circuito pendente e os ingredientes que ainda estiverem no buffer de entrada.

### Save e interface

- Persistir `circuit_output` em save v17; saves v16 carregam com a saída pendente vazia e preservam os buffers de entrada existentes.
- Exibir no estado da fábrica a espera por saída, a fila pendente e o processamento da receita.
- Reusar a geometria existente; sem geração de imagem ou áudio.

## Fora do escopo

- Mais de um circuito pendente, filtros, divisão de correia, novas receitas ou alterações de custo.
- Construções automáticas de edifícios ou novas máquinas consumidoras de circuitos.
- Remover a saída direta para o inventário quando não houver esteira.

## Tarefas

### Documentação

- [x] Registrar o Update 0.20 estável (`7ef1908`, Actions run #55).
- [x] Definir saída opcional, fila unitária, bloqueio, depósito e migração.
- [ ] Fazer o primeiro push desta versão apenas com documentação e confirmar Actions verde.

### Produção

- [ ] Enviar circuitos pela esteira de saída e manter o fallback para o inventário.
- [ ] Aguardar saída ocupada com uma unidade pendente e interromper novas entradas.
- [ ] Retomar a saída para o belt e permitir coleta pelo depósito.
- [ ] Persistir `circuit_output` em v17 e migrar saves v16 com saída vazia.
- [ ] Devolver a saída pendente e entradas armazenadas ao desmontar.

### Verificação e entrega

- [ ] Testar saída livre, saída bloqueada, retenção e retomada após liberar a correia.
- [ ] Testar bloqueio da entrada enquanto há uma saída pendente.
- [ ] Testar fallback sem esteira, coleta pelo depósito, desmontagem e save/load v17.
- [ ] Testar migração v16 preservando `input_buffer` e demais dados da montadora.
- [ ] Rodar Graphify, gameplay e smoke local.
- [ ] Fazer o segundo push do código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages.

## Critérios de saída

- A montadora nunca perde um circuito se a esteira estiver ocupada.
- Uma unidade pendente bloqueia nova produção e é enviada antes de aceitar mais insumos.
- Sem correia de saída, o inventário continua recebendo circuitos automaticamente.
- Saves v16 preservam a entrada da montadora e carregam sem circuito pendente.
- O update só fica estável depois do gameplay local e do workflow completo de Android, Web, Windows e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.20, plano `9627131` (Actions run #54) e código `7ef1908` (run #55) verdes.
- **Push documental:** pendente.
- **Verificação local:** pendente.
- **Push de código:** pendente.
- **Actions do código:** pendente.
