# Update 0.60 — Defesa dos distritos

## Origem

O usuário pediu dungeons capazes de atacar cidades. O Update 0.59 abriu distritos para ampliar a cidade, mas a raid existente sempre segue para o centro da vila e conta todas as defesas globalmente. Este pacote liga os distritos à raid já existente, sem criar um segundo sistema de invasão.

## Objetivo

Fazer um marco urbano próximo de uma dungeon funcionar como um alvo real: a ameaça escolhe o distrito alcançável mais próximo e as muralhas/torres locais determinam a chance de defendê-lo.

## Escopo fechado

- Considerar o centro da vila e os marcos urbanos como distritos elegíveis para a raid da dungeon já existente.
- Se o guardião estiver vivo e uma dungeon estiver dentro do alcance de raid de algum distrito, escolher o distrito mais próximo da dungeon; em empate, preferir o centro da vila. Só há uma dungeon/raid por mundo atualmente.
- Fixar as coordenadas do alvo no registro `village_raid` ao iniciar o alerta, para que construir ou desmontar estruturas no meio do ataque não mude o destino.
- Fazer os invasores marcharem da dungeon até o alvo e mostrar o alvo correto no indicador da raid e no F3.
- Contar somente muralhas e torres dentro do raio do distrito alvo: torres locais aumentam o tempo de alerta e atacam invasores locais; muralhas locais reduzem sua velocidade e o dano à integridade da cidade.
- Preservar consequências atuais da raid para integridade e reputação. Abrigar os moradores apenas quando o alvo for o centro da vila; marcos ainda não têm população.
- Gravar o alvo como coordenadas inteiras no dicionário `village_raid` já salvo. Saves v43 sem essas coordenadas usam o centro da vila e não exigem nova versão.
- Manter arquivos de script/teste com no máximo 400 linhas.

## Fora do escopo

- Várias dungeons, raids simultâneas, novos inimigos, raids recorrentes ou ataques não motivados pelo mundo.
- Integridade separada por distrito, população em marcos, conquista de cidades, PvP ou nova economia.
- Alterar a geração procedural, as receitas de construção, a fórmula global exibida de defesa ou o save v43.

## Verificação e entrega

- Verificar que uma dungeon próxima de um marco ameaça o distrito urbano, que um alvo sem marco ainda pode ser a vila e que um ataque escolhe o distrito elegível mais próximo.
- Verificar destino, seta/aviso, torres e muralhas locais; defesas distantes não ajudam o distrito alvo.
- Verificar que o alvo permanece fixo durante alerta/invasão e sobrevive a salvar/carregar.
- Verificar que save v43 antigo sem alvo migra de modo compatível para a vila, sem mudar `CURRENT_SAVE_VERSION`.
- Rodar importação Godot, suíte completa de gameplay e `graphify update .`; publicar documentação em `master`, depois código e aguardar gameplay, Android/Web/Windows e Pages verdes.

## Critérios de saída

- Uma dungeon próxima pode alcançar e ameaçar o marco urbano em vez de sempre ignorar a cidade expandida.
- A defesa que atua pertence ao distrito alvo; muralhas/torres remotas não afetam esse resultado.
- Saves v43 antigos e novos carregam sem perda e continuam usando a versão existente.
- Gameplay, Android, Web, Windows e Pages passam no Actions.

## Registro de execução

- **Estado inicial:** Update 0.59 estável; plano `f2034df`/Actions #135 e código `a32891b`/Actions #136 verdes.
- **Push documental:** `cefd901`; Actions #137 passou em gameplay, exports Android/Web/Windows e Pages.
- **Verificação local:** passou em `godot --headless --editor --path . --quit` e na suíte completa `godot --headless --path . --script tests/verify_game.gd`.
- **Push de código:** `baa7c9f`.
- **Actions:** run #138 passou em gameplay, exports Android/Web/Windows e Pages.
- **Resultado:** estável; o alvo da dungeon e as defesas locais persistem em v43.
