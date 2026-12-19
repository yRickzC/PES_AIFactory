# Update 0.61 — Urânio como combustível

## Origem

O catálogo já gera depósitos para os 118 elementos e a fundidora transforma minério periódico no respectivo lingote. Os geradores, porém, aceitam apenas carbono e combustível refinado. Este pacote dá uma função direta ao lingote de urânio e cria uma alternativa de alta densidade para a fábrica.

## Objetivo

Permitir que o jogador processe minério de urânio e use o lingote resultante para manter uma rede industrial energizada.

## Escopo fechado

- Usar o produto já existente do catálogo, `element_092_u_ingot`; o minério correspondente é `element_092_u_ore` e a fundidora já o processa no modo automático.
- Cada lingote abastece até 6 cargas do gerador, preenchendo sua capacidade atual quando está vazio. Carbono continua valendo 1 carga e combustível refinado 3; a rede, os geradores e os ciclos de consumo não mudam.
- Permitir abastecimento manual com `E` perto do gerador e entrega automatizada por correia. A correia segura o lingote enquanto não houver espaço para as seis cargas completas; a interação manual nunca ultrapassa a capacidade e informa a carga acrescentada.
- Preservar prioridade e comportamento atuais de carbono/combustível refinado; usar urânio como alternativa quando os combustíveis comuns não estiverem disponíveis.
- Mostrar o estoque de urânio refinado no painel técnico e mencionar a nova opção no feedback de abastecimento.
- Reutilizar o produto periódico, armazenamento, inventário e campo `power_charge` já persistidos; manter save v43 sem migração.
- Manter arquivos de script/teste com no máximo 400 linhas.

## Fora do escopo

- Reatores, resíduos, radiação no jogador, novas máquinas, receitas químicas ou outros elementos nesta atualização.
- Usar urânio em veículo, trem ou nave; esta aplicação é apenas para geradores estacionários.
- Aumentar capacidade do gerador, modificar energia/tick, mexer nos postes ou substituir combustíveis atuais.
- Alterar catálogo periódico, geração procedural, mercado orbital ou versão do save.

## Verificação e entrega

- Verificar que minério de urânio produz o lingote periódico na fundidora automática.
- Verificar abastecimento manual de seis cargas e prioridade dos combustíveis comuns; recusar ou limitar combustível sem exceder seis cargas.
- Verificar que a correia entrega um lingote quando há espaço e o mantém no transportador quando não há seis cargas livres.
- Verificar consumo de carga e persistência do lingote/inventário em save v43, sem mudança de versão.
- Rodar importação Godot, suíte completa de gameplay e `graphify update .`; fazer o push documental em `master`, depois código e aguardar gameplay, Android/Web/Windows e Pages verdes.

## Critérios de saída

- Urânio extraído e refinado oferece uma alternativa de energia alta e finita ao combustível comum.
- Abastecimento manual e logística por correia não duplicam nem perdem lingotes quando o gerador está cheio.
- Saves v43 continuam compatíveis e os geradores usam o campo de carga já existente.
- Gameplay, Android, Web, Windows e Pages passam no Actions.

## Registro de execução

- **Estado inicial:** Update 0.60 estável; plano `cefd901`/Actions #137 e código `baa7c9f`/Actions #138 verdes.
- **Push documental:** `bf65738`; Actions #139 passou em gameplay, exports Android/Web/Windows e Pages.
- **Verificação local:** passou em `godot --headless --editor --path . --quit` e na suíte completa `godot --headless --path . --script tests/verify_game.gd`.
- **Push de código e Actions:** aguardando publicação do segundo push deste pacote.
