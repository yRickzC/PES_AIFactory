# Update 0.123 — Legibilidade mobile e faixa de construção

## Origem

Na revisão do 0.122, os doze atalhos de construção ficavam em mais de uma linha nos tamanhos touch e perdiam os nomes. Os ícones sozinhos eram difíceis de distinguir. O problema apareceu em 320×568, 390×844 e 480×320; o desktop 1280×720 permanecia legível.

## Objetivo

Manter os atalhos de construção identificáveis e acionáveis por toque em telas estreitas, com a mesma ação por mouse no desktop.

## Escopo

1. Manter os doze atalhos em uma faixa horizontal com rótulo curto visível e alvo de pelo menos 44 px.
2. Confirmar que toque seleciona uma construção e que deslize revela os atalhos que não cabem na tela.
3. Abrir e fechar a mochila e as configurações por toque; verificar que F3 abre o painel de diagnóstico no desktop.
4. Revisar a build publicada em 320×568, 390×844, 480×320 e 1280×720.
5. Rodar a regressão local, os exports Android/Web/Windows e a publicação Pages.

## Decisões

- O modo touch usa uma única faixa rolável. Uma subclasse recebe o arrasto sem impedir o toque nos botões.
- Os atalhos mostram nomes curtos ao lado dos ícones; o recorte da faixa indica que há mais opções.
- A alteração mantém os controles desktop e não adiciona assets de imagem ou áudio.

## Verificação e entrega

- [x] Reproduzir o problema nas quatro dimensões e salvar capturas de referência.
- [x] Testar toque, deslize e seleção numa sessão Web publicada.
- [x] Abrir e fechar a mochila e as configurações por toque; confirmar o painel F3 no desktop.
- [x] Passar as 54 verificações locais e o Actions #309 (`50732341717`).
- [x] Confirmar Android, Web, Windows e Pages; revisar as quatro dimensões, sem erro JavaScript na verificação final.
- [x] Confirmar `/wiki/` publicado, com sete páginas e links para a build Web.

## Resultado

A faixa de construção apresenta os doze atalhos numa linha rolável. No Web publicado, um deslize real revela itens como Rover, Horta, Bomba e Frio; tocar em um deles atualiza a seleção. A mochila e as configurações abrem e fecham por toque. F3 continua exclusivo do desktop. O Actions #309 concluiu smoke, exports Android/Web/Windows e Pages.

A inspeção visual manual deste pacote ficou concentrada na faixa e na abertura/fechamento dos painéis. A matriz 1.0 continua rastreando a auditoria de arrastar itens e de interações com NPCs.

## Critério para passar

Os atalhos ficam identificáveis e alcançáveis em todas as dimensões touch; o deslize não rouba o toque de seleção; inventário e configurações continuam acessíveis; o build desktop não perde seus atalhos.
