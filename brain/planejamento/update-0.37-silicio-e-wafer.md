# Update 0.37 — Silício e wafer

## Objetivo

Adicionar a primeira etapa da progressão de elementos químicos: extrair silício, processá-lo em um wafer na fundidora e usar o produto em uma máquina já existente. A cadeia deve continuar curta e legível.

## Origem e decisão de escopo

**Visão do usuário:** a indústria deve usar os elementos da tabela periódica, ter equivalências e subprodutos úteis, e não exigir uma cadeia excessiva para fabricar itens básicos. A fábrica é a primeira parte a aprofundar.

**Decisão de recorte:** o silício abre uma linha eletrônica útil para a perfuradora avançada. Este update cobre somente uma família; os demais elementos e receitas continuam como escopo do usuário antes de 1.0. A escolha de iniciar por silício é uma decisão de implementação, não um pedido por wafer especificamente.

## Escopo fechado

- Gerar depósitos de `silicon_ore` de forma determinística em regiões não iniciais do planeta, respeitando água, vila, construções e depósitos já existentes.
- Permitir extrair o minério pelas perfuradoras e pela mineração manual existente.
- Adicionar o modo de fundidora `silicon_wafer`: uma unidade de minério produz um wafer, sem subproduto descartado.
- Tornar o wafer útil: incluir uma unidade no custo de construção da perfuradora avançada. Máquinas já construídas continuam funcionando.
- Integrar os dois itens à interface, inventário, transporte por esteiras, depósito, filtro, trem e saves.
- Avançar o save para v29. Ao migrar v28 ou anteriores, inserir depósitos novos gerados pela seed apenas em células livres e preservar o estado de recursos e construções já salvo.
- Não mexer na receita básica de circuito, no equilíbrio dos outros custos nem no ponto inicial garantido.

## Fora deste pacote

- Catálogo jogável com os 118 elementos, extração de todas as famílias ou tabela de progressão química completa.
- Nova máquina, eletricidade ou receita de vários estágios para transformar silício em wafer.
- Sincronização entre jazidas de superfície e pilares da caverna; permanece como requisito anterior a 1.0.
- Outros planetas, pesquisa, foguetes ou receitas de pós-espaço.

## Tarefas

### Documentação

- [x] Registrar o Update 0.36 estável: código `d63ffd1`, Actions run #87 verde.
- [x] Publicar este plano em `master` e esperar Actions verde antes de implementar: commit `764526a`, run #88 verde.

### Produção

- [x] Gerar depósitos determinísticos de silício sem alterar a clareira inicial ou cobrir recursos existentes.
- [x] Ligar extração, fundição em wafer e leitura visual da receita no HUD.
- [x] Usar o wafer na perfuradora avançada e permitir transportar/filtrar/guardar o item.
- [x] Salvar v29 e migrar v28 sem perder recursos, construções, inventário ou trilhos.

### Verificação e entrega

- [x] Confirmar repetibilidade dos depósitos por seed e presença dos itens nas rotas de fabricação e logística.
- [x] Confirmar fundição direta e automática, custo atualizado da perfuradora avançada e funcionamento de máquinas existentes.
- [x] Confirmar save v29 e migração v28 preservando mudanças do jogador e adicionando somente depósitos novos em células livres.
- [x] Rodar gameplay, smoke headless, `graphify update .` e `git diff --check` localmente.
- [x] Fazer push do código e confirmar Actions verde para gameplay, exports Android/Web/Windows, uploads e Pages: commit `cdec09e`, run #89.

## Critérios de saída

- O silício é um recurso determinístico e extraível fora da área inicial.
- A cadeia minério → wafer tem uma única transformação e o wafer tem uso em construção.
- Uma linha de fundidora, esteira, depósito ou trem consegue levar o wafer sem perda.
- Saves v28 continuam carregando o mundo e recebem apenas depósitos de silício em células livres.
- O pacote fica estável no Actions antes de iniciar a próxima versão.

## Registro de execução

- **Push documental:** commit `764526a` em `master`; Actions run #88 verde antes da implementação.
- **Verificação local:** gameplay (`godot --headless --path . --script tests/verify_game.gd`), smoke (`godot --headless --path . --quit-after 2`), `graphify update .` e `git diff --check` aprovados.
- **Push de código:** commit `cdec09e` em `master`.
- **Actions do código:** run #89 verde, com smoke, exports Android/Web/Windows, uploads e Pages.

- **Estabilidade anterior:** Update 0.36, plano `481f1c0`/Actions #86 e código `d63ffd1`/Actions #87 verdes.
- **Push documental:** pendente.
- **Verificação local:** pendente.
- **Push de código:** pendente.
- **Actions do código:** pendente.
