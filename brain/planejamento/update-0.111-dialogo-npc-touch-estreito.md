# Update 0.111 — Usabilidade touch e diálogo de NPC

## Origem

O usuário pediu que conversar com um NPC abra uma janela compreensível, com ações claras, e que a UI use ícones sem texto desnecessário. A matriz de cobertura de 1.0 ainda marca diálogo, mercado e eventos para teste ponta a ponta.

Na inspeção do código, o painel de NPC cria quatro ações em uma linha no mobile. Em um viewport touch de 320 px, a janela tem 300 px de largura e 280 px úteis depois das margens. Os botões podem ficar cortados. A revisão visual publicada também mostrou alvos de ação com cerca de 38 px e navegação com 40 px no padrão.

## Pesquisa de usabilidade

- [Game Accessibility Guidelines — lista completa](https://gameaccessibilityguidelines.com/full-list/) recomenda controles virtuais grandes e espaçados em telas touch, sensibilidade ajustável e interfaces redimensionáveis. Também recomenda controles de áudio separados para música e efeitos, ajuda contextual e reforço visual para informações importantes.
- [Nielsen Norman Group — Icon Usability](https://www.nngroup.com/articles/icon-usability/) aponta que a maioria dos ícones não tem significado universal. Ícones devem ser consistentes e acompanhados de rótulo/ajuda quando a ação não for imediatamente reconhecível.
- Aplicação ao PES: manter ícones nos atalhos, usar tooltip/ajuda nos controles ambíguos e manter nomes curtos nos botões de ação contextual; aumentar os alvos touch padrão sem remover o ajuste de tamanho.
- A mochila já aparece como botão com ícone de mochila e tooltip “Inventário”; a janela já usa grade arrastável e mostra equipamento. As configurações já têm volume geral, música, efeitos, escala da interface, sensibilidade do joystick e tamanho dos botões touch. O update verifica e mantém essas funções, sem duplicá-las.

## Objetivo

Deixar ações touch principais fáceis de acertar e manter conversa, banca, contrato e fechamento legíveis em telas estreitas. Confirmar o fluxo desktop e a presença/uso das configurações que o jogador precisa para adaptar UI, controles e áudio.

## Escopo

- Ajustar o painel de NPC para largura real do modal: distribuir as ações em duas colunas quando quatro botões não couberem, e manter quatro colunas em desktop e telas touch largas.
- Manter ícone, rótulo curto e tooltip com o nome/efeito completo; preservar `Conversar`, `Banca`, `Contratar/Dispensar`, tripulação e coerção.
- Aumentar para pelo menos 44 px a altura padrão dos alvos touch de navegação e ações; manter o controle configurável de escala touch e verificar que os grupos continuam dentro da tela.
- Conferir no jogo publicado que mochila/inventário e configurações são descobertos pelos ícones atuais e que a janela de opções mostra volumes separados, escala da interface, sensibilidade do joystick e tamanho dos botões.
- Verificar diálogos de comerciante, fazendeiro/ferreiro e morador comum, incluindo estados de ação disponível e bloqueada.
- Revisar inventário/configurações, banca de compra/venda e diário de eventos em touch 320×568, 390×844 e desktop 1280×720; conferir rolagem, seleção e fechamento modal.
- Confirmar que nenhuma ação do NPC, mercado ou evento fica fora da janela e que o HUD/atalhos não aparecem atrás do modal.
- Não alterar regras sociais, preços, rotas de cargueiro, recompensas, save ou conteúdo do mundo.

## Tarefas

### Documentação

- [x] Registrar a medição do overflow potencial e o requisito do usuário.
- [x] Pesquisar diretrizes públicas de usabilidade e registrar o que já existe no jogo.
- [x] Publicar o plano antes de fechar a implementação.

### Produção

- [x] Adaptar as colunas do diálogo de NPC à largura real do painel.
- [x] Aumentar o tamanho padrão dos alvos touch sem remover a configuração de escala.
- [x] Verificar ícones e configurações existentes no fluxo real, sem reintroduzir texto de “Mochila”.
- [x] Cobrir os três tipos de morador e os modos de contrato, tripulação e coerção.
- [x] Cobrir compra/venda, scroll de eventos e abertura/fechamento de modais em regressão.

### Verificação e entrega

- [x] Rodar a suíte local e `graphify update .`.
- [x] Testar 320×568 com toque, 390×844 com toque e 1280×720; abrir mochila, configurações, diálogos, banca e eventos, confirmar alvos, nomes, ícones, scroll e fechamento.
- [x] Confirmar Android, Web, Windows e Pages no Actions e ausência de erros na página publicada.

## Critério para passar

Todos os botões do NPC cabem dentro da janela de 320 px sem sobreposição; alvos touch padrão têm ao menos 44 px; ajustes de tamanho e áudio continuam acessíveis; mochila, configurações, compra/venda e eventos abrem, rolam e fecham corretamente. A versão só fecha depois dos exports e da inspeção da build publicada.

## Registro de execução

Concluído em `86e5a54`. A suíte local e o Actions `50643291852` passaram gameplay smoke, exports Android/Web/Windows e publicação Pages. A versão publicada foi inspecionada em desktop 1280×720, touch 320×568 e 390×844 e landscape compacto 480×320; mochila e configurações abriram, os controles couberam e o JavaScript não registrou erros. A revisão visual encontrou que os rótulos do HUD ainda ficam pequenos no retrato de 320 px; esse achado virou escopo do 0.112, sem reabrir o 0.111 já publicado.
