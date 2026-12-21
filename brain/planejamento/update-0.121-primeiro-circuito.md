# Update 0.121 — Do primeiro cobre ao primeiro circuito

## Origem

O 0.120 provou que uma partida vazia consegue chegar à primeira placa de cobre. A visão do usuário pede fábricas cujos produtos tenham finalidade e progresso industrial acessível desde o planeta inicial. A matriz 1.0 ainda não comprova a primeira etapa eletrônica sem materiais injetados por teste.

## Objetivo

Levar a rota de uma partida nova da primeira placa de cobre até um circuito automatizado, com o primeiro circuito manual servindo para fabricar a montadora de circuitos existente.

## Escopo do jogador

1. Começar com inventário, equipamento e máquinas vazios.
2. Reaproveitar a clareira, o depósito de cobre e a primeira cadeia industrial do 0.120.
3. Encontrar e minerar um veio inicial de ferro, sem receber minério ou placa grátis.
4. Produzir placas de cobre e ferro e fabricar fios de cobre pelas receitas existentes.
5. Fazer os circuitos de bootstrap pela receita manual e usá-los para construir a estiradora de fio e a montadora.
6. Alimentar a montadora com esteiras, ver um circuito automatizado e manter o produto disponível para as receitas existentes.

## Decisões

- Tornar um veio de ferro acessível e visível perto do início apenas se a simulação de uma partida nova provar que a geração atual bloqueia a rota.
- Manter a receita existente do circuito: dois fios de cobre e uma placa de ferro.
- Usar os circuitos de bootstrap nas construções existentes da estiradora e da montadora; não criar árvore de pesquisa ou receita paralela.
- Manter buffers, esteiras e consumo exato. Insumos não aceitos devem permanecer na esteira e saves não podem duplicar materiais.
- Não adicionar tutorial obrigatório, multiplayer, história, imagem ou áudio.

## Verificação e entrega

- [x] Provar o início vazio sem alterar inventário ou máquinas pelo teste `verify_module_82.gd`.
- [x] Colher madeira, pedra, cobre e ferro e processar os materiais pela partida.
- [x] Construir linhas de cobre e ferro, estiradora e montadora com os custos reais.
- [x] Fabricar circuitos de bootstrap, gastá-los na estiradora e na montadora e produzir outro circuito automaticamente.
- [x] Usar o circuito produzido para construir um divisor de correias; o circuito não foi injetado no inventário.
- [x] Manter a regressão de buffers e save da montadora na suíte completa. A prova nova de partida vazia termina no circuito e no consumidor; não simula salvamento no meio dessa mesma partida.
- [x] Passar as 52 verificações locais, atualizar Graphify e passar Actions run #302 (`50720260762`) com smoke, Android/Web/Windows e Pages.
- [x] Revisar o Web publicado: HTTP 200, canvas presente e sem erros JavaScript em 1280×720, 320×568, 390×844 e 480×320.

## Registro de execução

- Código estável em `c8e7552fe2804a6a46a231e0de3de53447abbd84`.
- A clareira inicial foi ampliada para a coleta real de madeira e pedra; cobre, ferro e carbono continuam no mundo e o inventário começa vazio.
- A rota fabrica placas para financiar a estiradora e a montadora, passa fios/placa pela linha e usa a saída em um divisor.
- Revisão visual: a tela desktop mantém a barra e hotbar visíveis. Em 320×568, os controles cabem, mas rótulos pequenos perdem nitidez; verificar a legibilidade mobile na auditoria final da UI.

## Critério para passar

Uma nova partida consegue alcançar um circuito automatizado pela coleta, fabricação e logística que o jogador já usa, sem recursos entregues por teste. A rota conserva os custos e o comportamento das máquinas existentes, e os circuitos de bootstrap têm uso industrial real.
