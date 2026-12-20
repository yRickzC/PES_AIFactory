# Update 0.111 — Diálogo de NPC em touch estreito

## Origem

O usuário pediu que conversar com um NPC abra uma janela compreensível, com ações claras, e que a UI use ícones sem texto desnecessário. A matriz de cobertura de 1.0 ainda marca diálogo, mercado e eventos para teste ponta a ponta.

Na inspeção do código, o painel de NPC cria quatro ações em uma linha no mobile. Cada botão tem mínimo de 76 px e os espaços são de 8 px: a linha exige 328 px. Em um viewport touch de 320 px, a janela tem 300 px de largura e 280 px úteis depois das margens. Os botões podem ficar cortados. No 0.111 a linha deve se adaptar à largura efetiva, preservando alvos touch e nome curto/ícone em cada ação.

## Objetivo

Permitir conversa, banca, contrato e fechamento em telas touch estreitas; testar o caminho equivalente em desktop e percorrer os painéis de mercado e eventos para garantir que as janelas abrem, fecham e mantêm os controles dentro da área visível.

## Escopo

- Ajustar o painel de NPC para largura real do modal: distribuir as ações em duas colunas quando quatro botões não couberem, e manter quatro colunas em desktop e telas touch largas.
- Manter ícone, rótulo curto e tooltip com o nome/efeito completo; preservar `Conversar`, `Banca`, `Contratar/Dispensar`, tripulação e coerção.
- Verificar diálogos de comerciante, fazendeiro/ferreiro e morador comum, incluindo estados de ação disponível e bloqueada.
- Revisar banca de compra/venda e diário de eventos em touch 320×568, 390×844 e desktop 1280×720; conferir rolagem, seleção e fechamento modal.
- Confirmar que nenhuma ação do NPC, mercado ou evento fica fora da janela e que o HUD/atalhos não aparecem atrás do modal.
- Não alterar regras sociais, preços, rotas de cargueiro, recompensas, save ou conteúdo do mundo.

## Tarefas

### Documentação

- [x] Registrar a medição do overflow potencial e o requisito do usuário.
- [ ] Publicar o plano antes de editar código.

### Produção

- [ ] Adaptar as colunas do diálogo de NPC à largura real do painel.
- [ ] Cobrir os três tipos de morador e os modos de contrato, tripulação e coerção.
- [ ] Cobrir compra/venda, scroll de eventos e abertura/fechamento de modais em regressão.

### Verificação e entrega

- [ ] Rodar a suíte local e `graphify update .`.
- [ ] Testar 320×568 com toque, 390×844 com toque e 1280×720; abrir diálogos, banca e eventos, confirmar nomes, ícones, scroll e fechamento.
- [ ] Confirmar Android, Web, Windows e Pages no Actions e ausência de erros na página publicada.

## Critério para passar

Todos os botões do NPC cabem dentro da janela de 320 px sem sobreposição, sem reduzir o alvo touch abaixo do tamanho de leitura/manuseio; compra/venda e eventos continuam roláveis e fecham corretamente. A versão só fecha depois dos exports e da inspeção da build publicada.
