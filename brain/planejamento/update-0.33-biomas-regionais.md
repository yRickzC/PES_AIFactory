# Update 0.33 — Biomas e recursos regionais

## Objetivo

Dar identidade às regiões do primeiro planeta e fazer a exploração revelar fontes diferentes de madeira, cobre, carbono, ferro e pedra.

## Origem e escolha de escopo

A visão do usuário pede um universo procedural com planetas, luas e vários biomas. Hoje o planeta já é gerado por seed e separa água, grama e rocha, mas não possui biomas que mudem sua aparência e seus recursos. Começar por três regiões no mesmo planeta é uma fatia que prepara variedade sem abrir ainda os custos de clima, habitabilidade ou novos planetas.

## Escopo fechado

- Gerar `Floresta`, `Deserto` e `Terras altas` a partir da seed, com regiões amplas e reproduzíveis.
- Fixar o ponto inicial em floresta e manter a clareira, madeira, pedra, cobre, carbono e ferro já garantidos.
- Diferenciar as chances de recursos existentes: mais madeira na floresta, mais cobre/carbono no deserto e mais ferro/pedra nas terras altas.
- Aplicar paletas diferentes às células de grama e rocha; a forma do relevo e a distribuição de água continuam usando a geração atual.
- Mostrar o nome do bioma da posição atual no HUD. Na caverna, indicar o bioma da superfície acima da posição do jogador.
- Regerar o mapa de biomas pelo `world_seed`; recursos, quantidades e reservas continuam persistindo pelos campos de save atuais.
- Manter save v26, sem novo item, receita, asset, clima ou efeito sonoro.

## Fora deste pacote

- Novos minérios, plantas, animais ou receitas regionais.
- Temperatura, máquinas que exigem aquecimento, fundações de lava, mundos inabitáveis ou geração de outros planetas.
- Alterações de água, penhascos, dungeons, cavernas, vilas ou recursos já salvos.

## Tarefas

### Documentação

- [x] Registrar a proposta do assistente em cima da visão do usuário de vários biomas.
- [x] Publicar o plano em `master` e confirmar Actions verde antes de iniciar código.

### Produção

- [x] Criar um mapa de biomas determinístico por seed e manter a área inicial em floresta.
- [x] Aplicar multiplicadores de geração de madeira, pedra e minérios por bioma.
- [x] Colorir grama e rocha com paletas que diferenciem as três regiões.
- [x] Exibir o bioma atual na superfície e o bioma acima no subsolo.

### Verificação e entrega

- [x] Confirmar que a mesma seed reproduz os mesmos biomas e recursos e que as seeds 12345, 12346 e 12347 exibem as três regiões.
- [x] Confirmar que a área inicial e seus cinco depósitos garantidos continuam acessíveis.
- [x] Confirmar que os multiplicadores diferenciam as fontes sem adicionar tipos de item ou alterar o save v26.
- [x] Rodar gameplay, smoke headless, `graphify update .` e `git diff --check` localmente.
- [x] Publicar o push de código e confirmar Actions verde para gameplay, exports Android/Web/Windows, uploads e Pages.

## Critérios de saída

- Três biomas distintos aparecem de forma determinística no mesmo planeta.
- A região inicial continua sendo uma floresta segura com os mesmos recursos iniciais.
- Cada bioma altera de modo claro as chances de recursos e mantém todos os itens existentes úteis.
- O jogador consegue identificar seu bioma no HUD sem interromper a exploração.
- Save v26 continua válido e conserva as quantidades de recurso já modificadas.
- Os pushes documental e de código terminam verdes no Actions.

## Registro de execução

- **Estabilidade anterior:** Update 0.32, documentação `4dfb456`/run #78 e código `fcce576`/run #79 verdes.
- **Push documental:** `f8bb4a5`, Actions run #80 verde para gameplay, exports Android/Web/Windows, uploads e Pages.
- **Implementação local:** o ruído `FastNoiseLite` com seed `world_seed + 1307`, frequência `0.038` e duas oitavas classifica valores abaixo de `-0.16` como deserto, acima de `0.16` como terras altas e o intervalo central como floresta. A clareira e a plataforma inicial são fixadas em floresta.
- **Densidades por bioma:** floresta favorece madeira (`1.7x`); deserto favorece cobre e carbono (`1.55x`); terras altas favorecem ferro (`1.6x`) e pedra (`1.45x`). Os pesos reduzem ou aumentam as chances de depósitos já existentes, sem introduzir itens.
- **Apresentação:** grama e rocha recebem paletas regionais; o HUD mostra o bioma da célula sob o jogador, inclusive ao consultar a posição correspondente no subsolo.
- **Persistência:** o mapa de biomas é refeito pela seed; jazidas e quantidades continuam nos registros atuais; save v26 não mudou.
- **Verificação local:** `godot --headless --path . --script tests/verify_game.gd` passou, cobrindo as três seeds, cinco depósitos garantidos, pesos regionais, regeneração determinística e reconstrução do mapa ao carregar save.
- **Graphify:** `graphify update .` terminou sem erro; o analisador informa que não classifica arquivos GDScript neste projeto.
- **Push de código:** `b09e890` em `master`.
- **Actions do código:** run #81 verde para gameplay, exports Android/Web/Windows, uploads e Pages.
