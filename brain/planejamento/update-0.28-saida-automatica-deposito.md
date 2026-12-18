# Update 0.28 — Saída automática do depósito

## Origem e objetivo

O Update 0.20 introduziu o depósito de carga, que recebe itens por esteiras e permite ao jogador recolher tudo com `E`. Hoje ele é apenas um destino da linha. Este pacote fecha o ciclo mais útil: o depósito também pode devolver itens guardados a uma esteira para abastecer outra máquina ou linha.

O Update 0.27 está estável no código `fbc3f36`, Actions run #69. Esta proposta mantém a fábrica no foco e reutiliza a construção e a direção que já existem.

## Escopo fechado

- Usar o `storage_depot` existente, selecionado com `F10`; não criar outra máquina nem alterar seu custo ou capacidade de 20 itens.
- Manter a entrada atual: esteiras podem depositar itens por qualquer lado, e itens não aceitos ou que excedam a capacidade continuam na esteira.
- Usar a direção atual do depósito, ajustada com `R`, como única saída. Só uma esteira na célula indicada pela seta, apontada para fora do depósito, pode receber a carga.
- Quando a saída estiver alinhada e vazia, transferir um item guardado para ela. Aceitar esteira comum ou rápida; a velocidade da linha continua sendo controlada pela própria esteira.
- Escolher o item percorrendo `STORAGE_ITEM_KINDS` em ordem circular a partir de `storage_output_next_item`. Após cada transferência concluída, avançar a preferência para depois do tipo enviado. Pular tipos sem estoque.
- Remover o item do depósito somente quando a esteira aceitar a transferência. Sem saída, com saída desalinhada ou ocupada, conservar estoque e preferência.
- Manter `E` perto do depósito para recolher todo o conteúdo e preservar a restituição dos itens ao desmontar.
- Mostrar a seta de saída no desenho e o estado de envio ou bloqueio na mensagem da fábrica.
- Salvar a preferência circular em save v23. Saves v22 ou anteriores iniciam no primeiro tipo e preservam direção, itens, capacidade e outros dados.
- Não gerar imagens ou áudio e não adicionar materiais, receitas ou itens.

## Fluxo da saída

1. Ler o índice circular salvo e procurar o primeiro item com estoque, avançando pela lista quando um tipo estiver vazio.
2. Verificar se existe uma esteira comum ou rápida na direção da seta, apontada para longe do depósito e sem carga.
3. Se ambos os passos forem válidos, colocar uma unidade na esteira, diminuir o estoque desse item e salvar o índice seguinte.
4. Se não houver item elegível ou a saída não puder receber a carga, não alterar o conteúdo nem a preferência.

A porta é opt-in pela conexão frontal: um depósito sem uma esteira de saída compatível continua funcionando como antes. A preferência circular evita que um tipo reposto continuamente deixe todos os outros esperando para sempre. Não há filtro configurável neste pacote.

## Fora deste pacote

- Filtros de entrada ou seleção manual do tipo de saída.
- Aumento do tamanho do depósito, várias portas de saída ou uma fila adicional de carga.
- Novas receitas, materiais, geração procedural, combate, cidade ou espaço.
- Imagens ou sons gerados.

## Tarefas

### Documentação

- [x] Registrar a proposta, a origem, o limite sem filtro e o comportamento opt-in.
- [x] Fechar custo, capacidade, entrada atual, saída circular, controles e migração.
- [ ] Fazer o primeiro push documental e confirmar Actions verde.

### Produção

- [ ] Desenhar a seta de saída do depósito e explicar `R`/`E` na interface.
- [ ] Implementar a saída pela esteira frontal com escolha circular e sem perda em bloqueios.
- [ ] Preservar entrada por qualquer lado, coleta manual e desmontagem.
- [ ] Salvar a preferência em v23 e migrar v22 ou anteriores para o primeiro tipo sem apagar estoque.
- [ ] Exibir envio e bloqueio do depósito no estado da fábrica.

### Verificação e entrega

- [ ] Testar saída pela direção, esteira comum e rápida, seleção circular e ausência de starvation.
- [ ] Testar ausência de saída, saída desalinhada/ocupada e liberação sem consumir estoque ou avançar a preferência.
- [ ] Testar recebimento em todos os lados, coleta manual e desmontagem com estoque.
- [ ] Testar save v23 e migração v22 preservando direção, conteúdo e os demais buffers da fábrica.
- [ ] Rodar Graphify, gameplay, smoke e `git diff --check`.
- [ ] Fazer o segundo push de código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages.

## Critérios de saída

- [ ] O depósito envia apenas para uma esteira vazia e alinhada na direção da seta.
- [ ] Cada transferência remove exatamente uma unidade do estoque; bloqueios não removem nem duplicam itens.
- [ ] A escolha circular visita os tipos com estoque e dá passagem a itens menos frequentes.
- [ ] Entrada por qualquer lado, coleta com `E`, capacidade e desmontagem continuam funcionando.
- [ ] Save v23 conserva a próxima preferência; saves v22 ou anteriores preservam o estado antigo do depósito e começam pelo primeiro tipo.
- [ ] Os pushes documental e de código terminam verdes no Actions, incluindo exports e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.27, código `fbc3f36`, Actions run #69 verde.
- **Push documental:** pendente.
- **Verificação local:** pendente.
- **Push de código:** pendente.
- **Actions do código:** pendente.
