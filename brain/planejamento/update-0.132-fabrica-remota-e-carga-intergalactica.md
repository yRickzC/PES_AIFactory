# Update 0.132 — Produção remota rastreável e carga intergaláctica

## Lacuna confirmada

O cargueiro do 0.116 percorre a rota correta, atende o estaleiro e persiste entrega/interceptação. Porém, `_queue_intergalactic_shipment` acrescenta quatro placas ao estoque a cada ciclo sem consumir minério nem passar por uma fundição. Isso representa uma produção presumida, não uma fábrica remota simulada.

## Objetivo

Fazer a remessa intergaláctica depender de uma linha remota de mineração e fundição com minério finito, buffer e estoque de placas. O cargueiro leva somente o que a fábrica realmente processou; a rota, o estaleiro e os resultados de interceptação continuam coerentes.

## Escopo

1. Representar na origem orbital uma mina de ferro, um buffer de minério, uma fundidora e o estoque de placas resultante, com estado determinístico por seed.
2. Processar a cadeia existente `iron_ore → smelter → iron_plate` em ciclos do mundo. A produção deve consumir minério finito, respeitar capacidades e parar quando a fonte acabar ou o estaleiro não tiver demanda.
3. Gerar manifestos somente a partir do estoque fundido. Carga parcial é permitida; ciclo sem placa disponível gera remessa vazia e não cria evento de cargueiro carregado.
4. Preservar conservação de itens entre minério extraído, placa fundida, reserva de origem, remessa em trânsito, entrega e interceptação. Sincronizar mais de uma vez não pode produzir, entregar ou interceptar a mesma unidade novamente.
5. Persistir a mina, buffers, estoque, remessas e contadores. Saves anteriores mantêm entregas e remessas já em trânsito, mas não recebem minério ou placas retroativamente.
6. Ajustar manifesto, histórico, estaleiro e testes para distinguir minério restante, produção acumulada, placas em estoque e unidades encaminhadas.
7. Adicionar regressões para ciclo normal, extração/fundição, estoque sem demanda, esgotamento, remessa parcial, entrega única, interceptação e save/load.
8. Manter os scripts GDScript tocados abaixo de 400 linhas e repetir a suíte, exports Android/Web/Windows e publicação Pages.

## Decisões

- Reusar a remessa e a cadeia curta já existentes; não criar minérios, receitas ou moedas novos.
- A fábrica de origem é uma instalação NPC orbital que trabalha fora de tela. A produção é limitada por um depósito de minério finito e permanece legível no manifesto/registro.
- Manter a rota física e seus IDs para que remessas existentes continuem válidas em saves antigos.
- O jogo permanece offline e single-player; o cargueiro e a fábrica são entidades do mundo controladas pelo jogo.

## Critérios de saída

- Cada placa transportada corresponde a uma placa fundida a partir de uma unidade de minério contabilizada.
- Sem minério, sem demanda ou sem estoque, não parte cargueiro com carga.
- Entrega e interceptação removem a carga do trânsito exatamente uma vez; sincronização repetida não duplica produção nem recompensa.
- Save/load preserva o estado da fonte, remessas ativas e resultados anteriores sem inventar estoque.
- Suíte local e Actions passam; Android, Web e Windows exportam; Pages publica `/`, `/wiki/` e `/jogo/` com HTTP 200.

## Implementação local

- [x] Extrair a instalação NPC por ciclo: até quatro unidades de minério por lote, buffer e fundição 1:1; a jazida finita e os contadores são determinísticos por seed.
- [x] Carregar manifestos apenas do estoque fundido e exibir minério restante, produção acumulada, reserva e demanda na interface de rotas.
- [x] Salvar a instalação dentro do estado da carga; saves anteriores descartam a reserva presumida ainda na origem, preservam remessas existentes e não repetem produção antiga.
- [x] Atualizar o save para v62 e cobrir produção, exaustão, lote parcial, entrega, interceptação, save/load e migração.
- [x] As 62 verificações locais passaram no Godot 4.7.2; `game_module_53.gd` e `ship_route_ui.gd` continuam com 399 linhas cada.
- [x] Actions `50808354334` confirmou smoke, as 62 verificações, exports Android/Web/Windows e publicação de Pages.

## Registro de execução

A produção presumida de quatro placas por ciclo foi substituída por mineração de depósito finito, buffer de minério e fundição 1:1. A carga parcial acompanha a produção disponível; entrega/interceptação consomem o manifesto uma vez. A produção e o estado do estaleiro aparecem no painel de rotas. Actions `50808354334` aprovou os testes, os três exports e publicou Pages; portal, wiki e jogo retornaram HTTP 200.
