# Update 0.25 — Distribuidor por item

## Origem e objetivo

Os Updates 0.22 a 0.24 acrescentaram uma bifurcação, sua junção e uma opção de maior vazão. O próximo ganho prático para organizar a fábrica é rotear um material específico de cada vez, sem criar uma receita ou construção sem utilidade.

## Escopo fechado

- Configurar o distribuidor existente `belt_splitter`; não criar outra construção nem alterar seu custo.
- Usar `E` perto do distribuidor para copiar o tipo de carga válida que está na esteira traseira.
- Se o item recebido já for o filtro atual, alternar para sem filtro. Se a entrada estiver vazia, limpar um filtro ativo.
- A carga capturada permanece na correia e segue o fluxo normal depois da interação.
- Só mudar o filtro quando o buffer interno do distribuidor estiver vazio. Se houver uma carga pendente, manter o filtro e explicar que o buffer deve esvaziar primeiro.
- O item igual ao filtro sempre usa a saída esquerda; todos os outros itens válidos usam a saída direita.
- Sem filtro, manter exatamente a alternância atual do Update 0.22.
- Em modo filtrado, se a saída atribuída não for uma esteira alinhada e vazia, reter o item e bloquear a entrada; não fazer fallback para o lado oposto.
- Mostrar no estado da fábrica o filtro atual, o modo alternado ou a saída específica que está bloqueando a carga.
- Persistir `splitter_filter_item` em save v20. Ao carregar v19 ou menos, usar filtro vazio e preservar orientação, carga, preferência de saída e demais buffers.

## Interação e roteamento

- A interação usa o alcance local já usado por depósitos e outros objetos próximos.
- A carga que configura o filtro precisa estar numa esteira traseira válida, apontada para o distribuidor, e pertencer aos tipos reconhecidos pela fábrica.
- Com filtro `copper_ore`, por exemplo, cobre sai pela esquerda e os demais tipos vão à direita. A regra usa a lista de itens existente; nenhum item é consumido nem criado.
- Rotacionar o distribuidor continua rotacionando traseira, esquerda e direita em conjunto; o filtro acompanha a orientação sem trocar de tipo.
- Se a carga usada na configuração for desconhecida ou a esteira estiver desalinhada, não mudar o filtro.

## Fora deste pacote

- Itens de filtro, receitas, custo novo, várias condições de filtro ou filas maiores.
- Escolha em menu, teclado adicional, alteração do buffer unitário ou mudança do roteamento atual sem filtro.
- Regras para fluidos ou para o combinador do Update 0.23.

## Tarefas

### Documentação

- [x] Registrar origem, controles, lados, bloqueios, save e migração.
- [x] Fazer o primeiro push documental `b4cfbf2`; Actions run #64 passou.

### Produção

- [x] Encontrar e selecionar o distribuidor próximo na interação `E`.
- [x] Capturar, substituir ou limpar o filtro pela carga da entrada traseira, sem consumir a carga.
- [x] Roteamento filtrado: alvo à esquerda, restante à direita; conservar alternância sem filtro.
- [x] Reter e exibir estado correto quando o destino fixo estiver ausente, desalinhado ou ocupado.
- [x] Salvar `splitter_filter_item` em v20 e migrar v19 com filtro vazio, preservando campos anteriores.

### Verificação e entrega

- [x] Testar interação `E`, filtro válido, troca, limpeza, entrada desalinhada e buffer ocupado durante tentativa de configuração.
- [x] Testar itens correspondentes e diferentes, saída ausente/desalinhada/ocupada, retomada sem perda e alternância original sem filtro.
- [x] Testar rotação nas quatro direções, desmontagem, save/load v20 e migração v19 mantendo splitter, combinador e outros buffers.
- [x] Rodar Graphify, gameplay, smoke e `git diff --check` localmente.
- [x] Fazer o segundo push do código `a095457` e confirmar Actions run #65 verde para gameplay, Android, Web, Windows, uploads e Pages.

## Critérios de saída

- [x] A configuração usa somente um item real na entrada, sem tirá-lo da correia.
- [x] O item-alvo sempre segue à esquerda e os outros tipos válidos à direita; ausência de destino nunca desvia carga.
- [x] Sem filtro, o distribuidor mantém sua alternância original.
- [x] Save v20 conserva o filtro; migração v19 começa sem filtro e mantém o restante do estado fabril.
- [x] Os pushes documental e de código terminam verdes no Actions, incluindo deploy Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.24, código `28181d6`, Actions run #63 verde.
- **Push documental:** `b4cfbf2`, Actions run #64 verde para gameplay, exports Android/Web/Windows, uploads e Pages.
- **Verificação local:** suíte `tests/verify_game.gd`, smoke headless, Graphify e `git diff --check` passaram.
- **Push de código:** `a095457`, branch `master`.
- **Actions do código:** run #65 verde em gameplay, exports Android/Web/Windows, uploads e deploy Pages.
- **Status:** estável.
