# Update 0.138 — Manifesto persistente da nave do jogador

## Lacuna confirmada

A nave tem porão com capacidade limitada, transfere itens entre inventário e carga, viaja entre órbitas e pode processar materiais em fundição/hidroponia. O manifesto e o histórico existentes descrevem cargueiros NPC; a carga da própria nave não conserva a origem de cada lote nem distingue entrega de processamento a bordo.

## Objetivo

Registrar a cadeia real da carga do jogador: onde foi embarcada, em qual corpo foi entregue ou onde a nave a consumiu em processamento orbital. Manter quantidades, massa e capacidade coerentes com o porão atual.

## Escopo

1. Criar lotes de manifesto ao carregar itens na oficina: item, corpo de origem, nome legível e quantidade.
2. Ao descarregar uma unidade, concluir um lote do mesmo item com corpo e nome de destino.
3. Ao consumir material na fundição orbital ou hidroponia, concluir o lote como processado e registrar o corpo atual e o produto real.
4. Persistir lotes ativos e um histórico curto no projeto da nave; saves antigos carregam sem lotes presumidos.
5. Mostrar resumo curto do manifesto e do último destino na interface de carga da oficina.
6. Preservar capacidade, massa, combustível de retorno e transferências de carga já existentes; não criar rede entre jogadores.
7. Cobrir embarque, viagem, descarga, processamento a bordo, save/load, repetição e carga legada em regressão.

## Fora deste pacote

- Automatizar rotas sem a nave do jogador.
- Transformar o inventário global em estoques planetários ou pousar a nave.
- Gerar novos itens, pagamentos ou recompensas por simplesmente registrar o manifesto.

## Critérios de saída

- Lotes carregados apontam para um corpo de origem válido e não excedem os itens no porão.
- Descarga ou processamento fecha cada lote uma vez, com destino e resultado reais.
- Save/load mantém manifesto ativo e histórico sem duplicar nem mudar a carga existente.
- A interface mostra a rota em desktop e mobile, com texto curto e rolagem legível.
- Suíte, exports Android/Web/Windows e Pages passam; scripts alterados continuam abaixo de 400 linhas.

## Tarefas

- [x] Registrar lotes e histórico ao carregar, descarregar e processar itens.
- [x] Persistir manifesto no projeto da nave e validar saves sem manifesto.
- [x] Mostrar origem/último destino na oficina.
- [x] Cobrir viagem real entre dois corpos e os resultados de descarga/processamento; 68 verificações locais passaram.
- [x] Atualizar wiki e matriz com evidência observada.
- [x] Validar o pacote no workflow e no Pages: Actions #343 passou 68 verificações, exportou Android/Web/Windows e publicou Pages.

## Resultado estável

Em `master` no commit `2252936`. Além da suíte local, a revisão Web confirmou inventário e configurações em touch 390×844, painel F3 em desktop 1280×720 e zero erros JavaScript. O painel F3 ainda mostra um número antigo (`0.79`); isso fica corrigido e verificado no fechamento 1.0.
