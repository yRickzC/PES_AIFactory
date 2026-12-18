# Update 0.29 — Filtro de saída do depósito

## Origem e objetivo

O Update 0.28 deu ao depósito uma saída automática justa, mas uma correia ligada a ele ainda recebe todos os tipos guardados. Este pacote permite direcionar um depósito para uma linha especializada sem adicionar itens ou receitas.

## Escopo fechado

- Configurar o `storage_depot` existente; não criar outra construção nem mudar custo, capacidade ou entrada.
- Pressionar `M` perto do depósito para escolher o próximo tipo distinto presente em `stored_items`, respeitando a ordem de `STORAGE_ITEM_KINDS`. Após o último tipo, voltar para `Sem filtro`.
- A configuração não remove nem cria cargas. A entrada por esteira e a coleta de tudo com `E` permanecem iguais.
- Com filtro ativo, a saída automática só envia esse tipo. Outros itens ficam guardados.
- Se o estoque do tipo filtrado chegar a zero, conservar o filtro e os demais itens; mostrar que a saída aguarda reposição. A interação `M` ainda permite avançar para outro tipo disponível ou desligar o filtro.
- Sem filtro, conservar o round-robin justo do Update 0.28.
- Mostrar o filtro no status da fábrica e usar um marcador geométrico no depósito para diferenciar `Sem filtro` de um tipo escolhido.
- Persistir `storage_output_filter` em save v24. Saves v23 ou anteriores carregam sem filtro e preservam estoque, direção e preferência circular.
- Sem imagens nem sons gerados.

## Regras de interação e casos-limite

- Com filtro desligado e estoque `{wood: 2, iron_plate: 1}`, `M` seleciona `wood`, a próxima pressão seleciona `iron_plate` e a seguinte desliga o filtro.
- Se o filtro salvo não tiver estoque, a saída não envia outro item. Pressionar `M` escolhe o próximo tipo disponível; se não houver estoque, limpa o filtro.
- Se o depósito não tiver itens, `M` não cria configuração e informa que é preciso guardar um item primeiro.
- A esteira de saída continua precisando estar vazia, alinhada e na direção da seta. Bloqueios não alteram estoque, filtro nem preferência circular.
- `E` sempre recolhe todo o conteúdo, independentemente do filtro.

## Fora deste pacote

- Filtros por vários tipos, prioridades, receitas ou condições de quantidade.
- Escolha de tipos que não estejam armazenados no depósito.
- Mudanças no distribuidor, nas esteiras, no custo ou na capacidade de armazenamento.
- Novos materiais, arte gerada ou áudio.

## Tarefas

### Documentação

- [x] Registrar a proposta e o limite de filtro para tipos já armazenados.
- [x] Fechar controle, roteamento, estados sem estoque, save e migração.
- [x] Fazer o primeiro push documental `9112d9c` e confirmar Actions run #72 verde.

### Produção

- [x] Configurar e desligar o filtro com `M` sem consumir itens.
- [x] Exportar somente o tipo configurado; reter os demais sem perdas.
- [x] Manter filtro ativo quando o estoque filtrado zerar e informar espera por reposição.
- [x] Preservar a saída round-robin sem filtro, entrada, coleta `E`, capacidade e desmontagem.
- [x] Exibir o filtro na fábrica e no marcador do depósito.
- [x] Salvar o filtro em v24 e migrar v23 ou anterior para sem filtro.

### Verificação e entrega

- [x] Testar filtros com um e vários tipos em estoque, avanço, retorno a sem filtro e depósito vazio.
- [x] Testar filtro sem estoque, bloqueios e retomada após reposição sem transferir tipo errado.
- [x] Testar a saída round-robin sem filtro e as regressões de entrada, coleta e desmontagem.
- [x] Testar save v24, migração v23 e preservação da direção, preferência circular e buffers anteriores.
- [x] Rodar Graphify, gameplay, smoke e `git diff --check` localmente.
- [x] Fazer o segundo push de código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages.

## Critérios de saída

- [x] Só itens do tipo filtrado saem enquanto o filtro está ativo.
- [x] A ausência de estoque filtrado não descarrega outro material nem apaga o filtro.
- [x] Sem filtro, o round-robin do Update 0.28 permanece justo.
- [x] `E`, entrada por correias, capacidade, desmontagem e saves anteriores continuam preservados.
- [x] Os pushes documental e de código terminam verdes no Actions, incluindo exports e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.28, documentação `581d2e0`/Actions run #70 e código `ebd1f08`/Actions run #71 verdes.
- **Push documental:** `9112d9c`, Actions run #72 verde após repetir a execução; a primeira tentativa falhou por conexão de rede do runner durante o checkout.
- **Verificação local:** gameplay smoke, inicialização headless, `graphify update .` e `git diff --check` passaram.
- **Push de código:** commit remoto `4497e03`; o push HTTPS falhou temporariamente com HTTP 503, então o mesmo tree foi enviado via GitHub Git Data API e a branch avançou com compare-and-swap.
- **Actions do código:** run #73 verde para gameplay smoke, exports Android/Web/Windows, uploads e Pages.
