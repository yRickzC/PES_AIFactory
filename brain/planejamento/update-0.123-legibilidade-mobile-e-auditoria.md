# Update 0.123 — Legibilidade mobile e auditoria de uso

## Origem

O 0.122 cobre a rota industrial vazia até o primeiro satélite. Na publicação, a inspeção em 320×568, 390×844 e 480×320 mostrou a grade de construção em três ou duas linhas com os nomes ocultos; isso faz os ícones ficarem difíceis de distinguir. O desktop 1280×720 continua legível. A matriz também precisa comprovar os controles numa sequência real de jogo.

## Objetivo

Deixar inventário, construção, interação, combate e configurações fáceis de reconhecer e acionar em telas touch compactas, preservando o fluxo de desktop.

## Escopo

1. Revisar a publicação Web em 320×568, 390×844 e 480×320, além de 1280×720 no desktop.
2. Jogar uma sequência curta: abrir e fechar mochila, arrastar um item, escolher receita, construir, interagir com NPC, ajustar opções e voltar ao jogo.
3. Conferir tamanho e nitidez de texto, contraste, área dos alvos, ícones e tooltips, espaçamento e sobreposições.
4. Verificar volume separado, tamanho dos botões, sensibilidade do joystick e persistência das configurações; confirmar que F3 mostra diagnóstico no desktop e não aparece no mobile.
5. Corrigir os defeitos observados sem redesenhar telas que já funcionam e sem copiar arte de referência.
6. Manter os scripts editados em até 400 linhas e dividir responsabilidades em módulos quando necessário.

## Decisões

- No touch, manter os 12 atalhos em uma única faixa rolável com ícone e rótulo curto visível. O recorte parcial do próximo atalho deve indicar que a faixa continua; os botões permanecem com alvos de pelo menos 44 px.

- O resultado precisa funcionar com toque real e mouse, com informações suficientes sem transformar o jogo em uma lista de instruções.
- Priorizar contraste, hierarquia e tamanhos legíveis; manter ícones acompanhados de tooltip ou rótulo curto quando o significado não for imediato.
- Não incluir multiplayer, tutorial obrigatório, imagem gerada ou áudio novo.

## Verificação e entrega

- [x] Reproduzir a tela inicial publicada nos quatro viewports e registrar capturas antes das correções.
- [ ] Corrigir texto, controles ou painéis que estejam cortados, sobrepostos, pequenos ou difíceis de descobrir.
- [ ] Rodar a suíte de gameplay; acrescentar regressões para cada falha corrigida.
- [ ] Atualizar Graphify e passar Actions com smoke, Android, Web, Windows e Pages.
- [ ] Inspecionar a publicação Web em desktop e nos três viewports touch; confirmar a página `/wiki/` e o link `/jogo/`.

## Critério para passar

Uma pessoa consegue encontrar e usar os controles centrais sem depender do painel F3, sem texto cortado e sem trocar precisão por excesso de informação. Mochila, fabricação e opções continuam distintas; o jogo funciona nos quatro viewports e nas duas formas de entrada.
