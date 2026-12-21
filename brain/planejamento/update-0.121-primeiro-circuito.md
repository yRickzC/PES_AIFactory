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

- [ ] Provar o início vazio sem alterar inventário ou máquinas pelo teste.
- [ ] Colher e processar os materiais necessários a partir do mundo.
- [ ] Construir as linhas de cobre e ferro, o processador de fio e a montadora com os custos reais.
- [ ] Fabricar os circuitos de bootstrap, consumi-los na estiradora e na montadora e produzir outro circuito automaticamente.
- [ ] Verificar que os circuitos iniciais são consumidos por máquinas úteis e que o circuito automatizado fica disponível para receitas já existentes.
- [ ] Salvar e recarregar a linha com entradas parciais sem perder nem duplicar itens.
- [ ] Rodar a suíte, atualizar Graphify, passar Actions com smoke, Android/Web/Windows e Pages.
- [ ] Revisar o jogo publicado em desktop e em telas touch estreitas.

## Critério para passar

Uma nova partida consegue alcançar um circuito automatizado pela coleta, fabricação e logística que o jogador já usa, sem recursos entregues por teste. A rota conserva os custos e o comportamento das máquinas existentes, e os circuitos de bootstrap têm uso industrial real.
