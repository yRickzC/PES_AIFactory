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
- [ ] Publicar o plano em `master` e confirmar Actions verde antes de iniciar código.

### Produção

- [ ] Criar um mapa de biomas determinístico por seed e manter a área inicial em floresta.
- [ ] Aplicar multiplicadores de geração de madeira, pedra e minérios por bioma.
- [ ] Colorir grama e rocha com paletas que diferenciem as três regiões.
- [ ] Exibir o bioma atual na superfície e o bioma acima no subsolo.

### Verificação e entrega

- [ ] Confirmar que a mesma seed reproduz os mesmos biomas e recursos e que seeds variadas exibem as três regiões.
- [ ] Confirmar que a área inicial e seus seis recursos garantidos continuam acessíveis.
- [ ] Confirmar que os multiplicadores diferenciam as fontes sem adicionar tipos de item ou alterar o save v26.
- [ ] Rodar gameplay, smoke headless, `graphify update .` e `git diff --check` localmente.
- [ ] Publicar o push de código e confirmar Actions verde para gameplay, exports Android/Web/Windows, uploads e Pages.

## Critérios de saída

- Três biomas distintos aparecem de forma determinística no mesmo planeta.
- A região inicial continua sendo uma floresta segura com os mesmos recursos iniciais.
- Cada bioma altera de modo claro as chances de recursos e mantém todos os itens existentes úteis.
- O jogador consegue identificar seu bioma no HUD sem interromper a exploração.
- Save v26 continua válido e conserva as quantidades de recurso já modificadas.
- Os pushes documental e de código terminam verdes no Actions.

## Registro de execução

- **Estabilidade anterior:** Update 0.32, documentação `4dfb456`/run #78 e código `fcce576`/run #79 verdes.
- **Push documental:** pendente.
- **Verificação local:** pendente.
- **Push de código:** pendente.
- **Actions do código:** pendente.
