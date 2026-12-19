# Update 0.62 — Veio de urânio na dungeon

## Origem

O usuário pediu que a rota de aventura também permita obter, dentro de uma dungeon, um minério de alto valor energético que possa abastecer a indústria. O Update 0.61 já conecta urânio refinado aos geradores; esta etapa liga a dungeon a esse ciclo existente.

## Objetivo

Permitir que um jogador focado em exploração vença o guardião, extraia uma reserva limitada de minério de urânio e leve esse material à fundidora e ao gerador.

## Escopo fechado

- Cada dungeon gerada pelo seed tem uma jazida finita de 6–10 unidades de minério de urânio na câmara de saída, além do portão do guardião. Localização e quantidade são determinísticas para o mundo.
- A jazida só pode ser extraída depois da derrota do guardião e abertura do portão. Ela pertence à camada da caverna e não cria um depósito visível ou minerável na superfície.
- Usar a ação de mineração existente para coletar `element_092_u_ore`. A fundidora automática já converte esse minério em `element_092_u_ingot`; o gerador do Update 0.61 já aceita o lingote como seis cargas por unidade.
- Mostrar a jazida como um depósito de minério legível e dar retorno sobre extração, esgotamento e requisito do guardião.
- Persistir a quantidade restante junto ao estado da dungeon. Um save v43 sem o novo campo recebe a reserva inicial uma vez; saves novos conservam o saldo minerado ao salvar e carregar. Não incrementar o número do save se o campo opcional bastar.

## Fluxo do jogador

1. Explorar a caverna e derrotar o guardião.
2. Atravessar o portão aberto até a câmara de saída.
3. Minerar a jazida finita e carregar o minério para a base.
4. Fundir o minério em lingotes e usar o mesmo abastecimento manual ou por correia do gerador.

## Fora do escopo

- Novas receitas, máquinas, combustíveis ou geradores.
- Radiação, dano ambiental, sistemas nucleares ou outro tipo de dungeon.
- Aumentar a quantidade de recursos na superfície ou mudar a geração de depósitos periódicos.

## Tarefas

### Documentação

- [x] Relacionar a jazida ao pedido do usuário e ao combustível de urânio já implementado.
- [x] Fixar o acesso pós-guardião, o limite finito e o uso das receitas e máquinas existentes.
- [x] Registrar a compatibilidade do save v43 e os critérios de persistência.
- [x] Fazer o push documental em `master` (`fa14ab1`) e confirmar Actions verde antes do código (run #141).

### Produção

- [x] Gerar a jazida na câmara de saída a partir do seed do mundo, sem espelhá-la na superfície.
- [x] Liberar mineração apenas depois da derrota do guardião e renderizar um marcador de minério reconhecível.
- [x] Integrar minério extraído, fundição, inventário e abastecimento do gerador existente.
- [x] Salvar e restaurar o saldo restante sem duplicação; manter saves v43 compatíveis.

### Verificação e entrega

- [x] Testar vários seeds, acesso antes/depois do guardião, extração finita, fundição e uso pelo gerador.
- [x] Testar persistência após mineração parcial, save antigo v43 e reload, sem duplicar a jazida.
- [x] Rodar importação Godot, suíte de gameplay e Graphify; exportações Android/Web/Windows aguardam Actions.
- [ ] Fazer o segundo push em `master` e confirmar Actions verde para gameplay, exports e Pages.

## Critérios de saída

- A câmara da dungeon contém uma jazida visível e finita que não existe na superfície.
- O guardião bloqueia o acesso à extração; vencê-lo permite minerar a jazida.
- O minério extraído chega ao inventário, pode ser fundido e os lingotes abastecem o gerador.
- A jazida não se reabastece ao salvar/carregar; um save v43 anterior continua válido.
- Importação, suíte e pipeline completo passam; arquivos GDScript editados ficam com no máximo 400 linhas.

## Registro de execução

- **Estado inicial:** Update 0.61 estável; plano `bf65738`/Actions #139 e código `3ab3b91`/Actions #140 verdes.
- **Push documental:** `fa14ab1`; Actions #141 verde para gameplay, exports Android/Web/Windows e Pages.
- **Verificação local:** importação Godot e suíte completa passaram; Graphify atualizado.
- **Push de código e Actions:** pendente.
