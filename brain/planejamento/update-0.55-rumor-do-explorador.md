# Update 0.55 — Rumor do explorador

## Origem

- O usuário pediu que moradores ajudem quem segue a rota de aventura, com pistas que indiquem a região de um chefe ou evento sem criar um modo história.
- O explorador da vila já tem um pedido de materiais, e o mundo já gera uma dungeon real por seed. Hoje o pedido termina sem abrir uma pista de exploração.
- O rumor vai apontar para a dungeon gerada neste mundo, usando bioma, direção e distância aproximada. Nenhuma coordenada ou recompensa deve apontar para conteúdo inexistente.

## Objetivo

Dar ao jogador um motivo social para explorar a dungeon existente e um caminho legível para encontrá-la. Esta é uma missão sistêmica curta, sem diálogo de história e sem conteúdo criado por imagem ou som.

## Escopo fechado

- Depois de concluir o pedido de pedra do explorador, permitir aceitar um rumor sobre os rastros da dungeon local.
- Gerar a pista a partir do mesmo seed e do ID real da dungeon; informar bioma, direção e distância arredondada desde a vila.
- Mostrar o objetivo ativo na interface normal enquanto a pista estiver aceita, sem depender do painel F3.
- Exigir derrotar o guardião e voltar ao explorador para receber créditos e reputação uma única vez.
- Persistir os estados `available`, `accepted` e `complete` no save v43; saves v42 iniciam o rumor como disponível sem perder os dados existentes.
- Se a dungeon já estiver vencida quando o rumor for aceito, permitir entregar a missão no próximo diálogo sem repetir a recompensa do chefe.
- Manter os scripts e os arquivos de verificação abaixo de 400 linhas.

## Fora do escopo

- Modo história, novos chefes, dungeons ou espécies.
- Novos itens de recompensa; usar créditos e reputação existentes.
- Rumores sobre planetas ainda não visitados, outros sistemas estelares ou eventos sem destino disponível.
- Animações cosméticas, arte ou áudio gerados.

## Verificação e entrega

- Confirmar que o rumor só aparece após o pedido do explorador e aponta para a dungeon real do seed.
- Confirmar que aceitar a pista não recompensa; vencer o guardião e falar com o explorador conclui e recompensa uma vez.
- Testar a orientação exibida, o objetivo na interface normal, a persistência v43 e a migração v42.
- Rodar importação Godot, suíte completa de gameplay e `graphify update .`.
- Fazer o primeiro push somente de documentação; depois implementar e fazer o segundo push de código em `master`; aguardar smoke, exports Android/Web/Windows e Pages verdes.

## Registro de execução

- O explorador reutiliza o pedido de pedra existente; depois de completá-lo, o jogador aceita uma pista da dungeon gerada pelo mesmo seed.
- A pista mostra bioma, direção e distância aproximada; enquanto aceita, fica visível na HUD normal e em celular.
- Derrotar o guardião e falar novamente com o explorador concede 8 créditos, 5 de reputação e 10 de relação uma única vez.
- Save v43 persiste `available`, `accepted` ou `complete`; save v42 inicializa como `available`.
- Importação Godot e suíte completa passaram localmente. A verificação interativa da HUD não ficou disponível no desktop compartilhado; o teste headless confirmou a linha da missão.
- O push de código e o Actions estão pendentes.
