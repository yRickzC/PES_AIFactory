# Update 0.102 — Ícones e legibilidade dos controles

## Origem

A inspeção do jogo publicado em desktop 1280×720 e mobile 390×844 confirmou que a mochila é um painel arrastável e que as configurações persistem volume geral, música, efeitos, escala da interface e sensibilidade do joystick. O próximo ajuste vem do uso real: as ações touch e a barra de construção ainda dependem principalmente de texto, então os ícones precisam ajudar o jogador a reconhecer cada ação sem perder nomes claros.

## Objetivo

Tornar as ações mais rápidas de identificar em telas pequenas e manter nomes e custos acessíveis quando o jogador precisar aprender um botão.

## Escopo

- Criar ícones pixel art próprios de 16×16 para atacar, usar/interagir, esquivar, habilidade, caverna, comida e salto.
- Mostrar ícone com rótulo curto nos botões touch. Manter o nome completo no tooltip e numa legenda curta da ajuda.
- Adicionar ícones correspondentes aos botões de construção e manter nomes compactos visíveis. Tooltips continuam mostrando o nome e o custo completos.
- Manter a ação de salto escondida até equipar o amuleto e preservar `Alt` no desktop.
- Aplicar cores e tamanho consistentes com os botões existentes; fazer a escala escolhida pelo jogador redimensionar também ícones e rótulos.
- Confirmar que a barra de construção pode rolar e que os botões touch não invadem joystick, mochila, hotbar ou painéis.

## Verificação

- Conferir cada ícone junto do rótulo e da ação que dispara; nenhum controle pode mudar de comportamento.
- Abrir configurações e mochila e confirmar que seus botões continuam identificáveis e que os controles ficam legíveis nos extremos de escala.
- Verificar desktop 1280×720 e touch 390×844 e 480×320, incluindo o salto equipado/desquipado.
- Rodar a suíte completa e os exports Android, Web e Windows; aguardar o deploy de Pages.
- Abrir a publicação em desktop e mobile, registrar erros do navegador e inspecionar a UI publicada.
- Manter cada GDScript editado com no máximo 400 linhas.

## Fora deste pacote

- Alterar receitas, equilíbrio, controles de teclado ou comportamento de combate.
- Remover os rótulos curtos de ação ou os nomes e custos completos dos tooltips.
- Fechar a auditoria geral ou declarar a versão 1.0.

## Estado

Estável em `master` no commit `54318ac` (implementação `9ed2ace`, correções compactas `4a104e3` e `54318ac`). Os 38 checks locais passaram; Actions `50607774568` passou gameplay smoke, Android/Web/Windows e Pages. A publicação abriu sem erros JavaScript em desktop 1280×720 e touch 390×844 e 480×320; em 480×320, status, construção, hotbar, joystick e ações ficaram em áreas separadas.
