# Update 0.10 — Cultivo e comida de campo

**Status:** planejamento documental; publicar este plano antes de mexer no código.

## Origem e escolhas

O usuário pediu zonas de agricultura, produtos com função clara e liberdade para alternar entre exploração, indústria e construção. O assistente propõe uma primeira lavoura pequena, com plantio e colheita manual, uma única fruta e uma utilidade imediata para ela. Trabalhador agrícola, automação de lavouras, irrigação, fertilizante e várias culturas ficam para depois de o ciclo manual funcionar.

## Objetivo

Criar um ciclo curto que seja possível testar no planeta atual: construir um canteiro, plantar uma semente, esperar o crescimento, colher comida e usar essa comida para recuperar a vida do jogador. A produção não cria item sem entrada: o canteiro precisa de semente e cada colheita devolve uma para o próximo ciclo.

## Escopo fechado

### Canteiro e controles

- Adicionar o canteiro como estrutura de superfície selecionável pela tecla `8`, com custo de 2 madeiras e 1 pedra.
- Permitir construir apenas em grama livre, sem recurso ou estrutura ocupando a célula; rejeições não consomem materiais.
- Usar `E` perto de um morador para a conversa atual; sem morador no alcance, `E` interage com o canteiro mais próximo dentro do alcance normal.
- Em canteiro vazio, `E` planta uma semente se o jogador possuir uma. Durante o crescimento, `E` informa quanto falta; maduro, `E` colhe.
- `N` consome uma comida do campo e recupera 2 pontos de vida, até o máximo do jogador. Não gastar comida com vida cheia nem durante batalha de criaturas.

### Semente, crescimento e colheita

- Introduzir um único item de semente e uma cultura inicial chamada fruta solar; a semente é um item do inventário e a fruta é comida.
- Novos mundos começam com uma semente. Saves v9 sem o item recebem uma semente na migração para v10.
- O canteiro leva 90 segundos de simulação ativa para amadurecer. O progresso continua no mesmo mundo enquanto o jogador explora a superfície ou a caverna; não há crescimento offline.
- Colher uma planta madura entrega 2 frutas solares e 1 semente, deixando o canteiro vazio e pronto para replantar.
- Desmontar canteiro em crescimento devolve a semente plantada; desmontar um canteiro maduro devolve os itens da colheita pendente. A estrutura também segue a devolução normal de metade dos materiais.
- Exibir estágio visual e progresso com formas e cores simples; não gerar imagens, animações caras ou áudio novo.

### Save e interface

- Atualizar save para v10 e guardar estágio e tempo de crescimento por canteiro.
- Migrar saves v9 sem apagar inventário, criaturas, batalha, vila, associações de trabalho, veículo ou fábrica; incluir a semente inicial apenas quando o item ainda não existir.
- Mostrar semente e fruta no HUD, junto do controle para comer e do estado do canteiro próximo.

## Fora deste pacote

- Contratar o fazendeiro para plantar, regar ou colher automaticamente; usar a rotina existente sem criar atalhos especiais para cada profissão.
- Várias culturas, estações do ano, irrigação, solo diferente, fertilizante e processamento de alimentos.
- Agricultura em outros planetas, agricultura em nave, energia, óleo, gás e cadeia petroquímica.
- Geração de arte ou som externo.

## Tarefas

### Documentação

- [x] Registrar o ciclo de cultivo no Brain e separar decisões do assistente da visão enviada pelo usuário.
- [x] Manter as rotinas do Update 0.9 como base para uma futura contratação de fazendeiro.
- [x] Publicar este plano em `master` antes do código.
- [x] Registrar o Update 0.9 como estável: código `ab2a772`, Actions run #31.

### Produção

- [x] Adicionar canteiro, custo, placement e interação contextual com `E`.
- [x] Adicionar semente inicial, crescimento, colheita renovável e comida útil.
- [x] Implementar `N` para curar sem gastar itens quando a vida estiver cheia ou a batalha estiver ativa.
- [x] Persistir canteiros em save v10 e migrar v9 sem apagar sistemas existentes.
- [x] Desenhar estágios do cultivo com formas simples e atualizar o HUD.

### Verificação local

- O push documental `bf29867` passou no Actions run #32: smoke, exports Android/Web/Windows, uploads e Pages.
- Importação Godot, `tests/verify_game.gd` e smoke headless passaram para a implementação local.
- O push de código e o Actions correspondente ainda estão pendentes.

### Critérios de saída

- [x] Plantar consome uma semente; uma colheita madura devolve exatamente 2 comidas e 1 semente.
- [x] Comida restaura até 2 HP, respeita o máximo e não é consumida em condições inválidas.
- [x] Construção inválida, falta de materiais e tentativa de colher antes da maturidade não alteram inventário.
- [x] Desmontagem devolve os itens ainda plantados ou maduros sem duplicar produção.
- [x] Save v10 retém canteiros e progresso; save v9 migra com uma semente e conserva vila, relação de trabalho, fábrica, companheiro e veículo.
- [x] Rodar Graphify, importação Godot, suíte de gameplay e smoke local.
- [ ] Fazer o segundo push de código em `master`; confirmar Actions verde para smoke, Android, Web, Windows, uploads e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.9, commit `ab2a772`, Actions run #31 verde.
- **Push documental:** `bf29867`, antes do código; Actions run #32 verde.
- **Push de código:** `f1fa819` em `master`.
- **Actions do código:** run #33 verde para smoke, exports/uploads Android/Web/Windows e deploy Pages.
- **Resultado:** ciclo manual estável; contratação de fazendeiro e automação entram no Update 0.11.
