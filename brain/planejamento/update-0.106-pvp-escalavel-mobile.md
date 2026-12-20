# Update 0.106 — PvP legível e escalável no mobile

## Origem e auditoria

Depois do deploy 0.105, abri a versão publicada em Chromium com viewport 390×844, `isMobile` e toque habilitado. Os botões principais do HUD respeitam a escala de toque, mas a tela independente de sessão PvP usa coordenadas da viewport lógica sem compensar o tamanho físico: o atalho e o formulário ficam minúsculos. A escala escolhida em Configurações também não é aplicada a esse CanvasLayer.

Referência pesquisada: [Game Accessibility Guidelines — Full list](https://gameaccessibilityguidelines.com/full-list/), em especial as orientações para interfaces redimensionáveis e alvos grandes e espaçados em telas touch.

## Objetivo

Deixar a entrada e a configuração de uma sala PvP fáceis de localizar e operar no desktop, mobile e telas compactas, respeitando a escala escolhida pelo jogador.

## Escopo

- Aplicar ao CanvasLayer PvP o mesmo fator de escala touch e escala de interface usado no HUD.
- Trocar o atalho textual comprido por um ícone pixel art com rótulo curto e dica de ferramenta; garantir alvo touch de pelo menos 40×42 px.
- Redimensionar e centralizar a janela PvP na tela física; fazer o conteúdo rolar quando a altura não comportar os campos e as ações.
- Reaplicar o layout quando a pessoa alterar a escala da interface, sem reiniciar o jogo.
- Preservar criação/conexão local, validação de porta/IP, estados da sala, combate, saída e o bloqueio de host no navegador.
- Não anunciar transporte PvP público em Pages: o serviço continua restrito a sessões locais enquanto não houver retransmissão WSS.
- Manter cada GDScript editado abaixo de 400 linhas.

## Verificação

- Testar o atalho e a janela em 1280×720, mobile touch 390×844 e tela compacta 480×320, incluindo escala 90% e 140%.
- Confirmar que todos os controles cabem no retângulo visível ou ficam acessíveis por rolagem, com alvos touch dimensionados em pixels físicos.
- Regressar host/conectar/sair e impedir que alterações de escala mudem o estado da sala.
- Rodar a suíte completa, exports Android/Web/Windows e deploy de Pages; abrir a publicação desktop/mobile e inspecionar a janela PvP.

## Estado

**Estável.** Os 41 checks locais passaram; Actions `50616750136` passou smoke, exports Android/Web/Windows e Pages. A publicação respondeu em 200 no desktop 1280×720 e mobile touch 390×844, sem erros JavaScript. Em 480×320, o painel PvP abriu e rolou até os controles inferiores. Código `d9f06d5`. A próxima lacuna original é fábrica persistente com regras de clima em outros corpos.
