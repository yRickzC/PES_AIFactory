# Update 0.136 — Retaliação de morador no diário de eventos

## Lacuna confirmada

As decisões sociais e suas consequências já existem: intimidar muda a relação, coerção põe um morador para trabalhar, resistência pode terminar em fuga e sabotagem da cidade. A fuga altera reputação, integridade e rotina do residente, mas o diário de eventos não registra esse acontecimento. A causa aparece só na mensagem curta da HUD e se perde no histórico.

## Objetivo

Fazer uma consequência causada por um NPC aparecer como evento de mundo verificável, com origem, participante, dano e resultado persistidos. O evento deve refletir a fuga e a sabotagem que realmente ocorreram.

## Escopo

1. Ao completar a fuga de um morador coagido, registrar uma ocorrência única ligada ao ID, nome, profissão e vila do NPC.
2. Informar que a coerção causou a fuga, quais foram as mudanças de reputação e integridade e que o morador ficou hostil e livre.
3. Marcar a ocorrência como resolvida, pois a sabotagem já aconteceu; não inventar um segundo ataque nem conceder recompensa.
4. Mostrar o registro no diário de eventos existente, com posição da vila, participante, causa, risco e resultado.
5. Não registrar retaliação para contratação cooperativa, demissão normal ou ameaça que não chegou à fuga.
6. Reutilizar o histórico já salvo em v43. Save v64 mantém os registros e não precisa de uma nova migração.
7. Confirmar que uma fuga, ao salvar e carregar, não duplica a ocorrência nem desfaz os danos, a reputação, a fuga ou o vínculo do morador.
8. Manter todas as entidades sob controle do jogo numa sessão offline; nenhum jogador remoto participa do evento.

## Fora deste pacote

- Novo combate ou perseguição espacial.
- Recompensas por abrir o diário.
- Outro sistema de evento ou outro formato de save.

## Critérios de saída

- A fuga e a sabotagem real geram exatamente uma entrada resolvida no diário.
- A entrada identifica corretamente morador, profissão, vila, causa, efeitos e resultado.
- Contrato cooperativo, demissão e intimidação sem fuga não geram o evento de sabotagem.
- Save/load mantém a entrada única e o estado social/cívico correspondente.
- Desktop e mobile abrem o mesmo detalhe pelo diário atual; evento sem jogador humano remoto.
- Suíte local, exports Android/Web/Windows e Pages passam.

## Tarefas

- [x] Publicar este plano em `master` antes da implementação.
- [x] Emitir uma ocorrência resolvida quando a fuga coerciva aplicar a sabotagem já existente.
- [x] Cobrir participante, profissão, causa, cidade, deduplicação, diário e save/load do evento.
- [x] Atualizar a wiki e a matriz da 1.0 com o resultado observado.
- [x] Passar localmente as 66 verificações.
- [ ] Validar Android, Web, Windows e Pages no Actions depois do push de código.
