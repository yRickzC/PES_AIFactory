# Update 0.114 — primeira nave pela rota de aventura

## Objetivo

Cumprir uma rota que o usuário descreveu para quem prefere explorar: derrotar o Guardião da caverna e recuperar uma nave de resgate sem ter de montar a cadeia industrial de lançamento da primeira nave. A rota industrial por satélite, oficina e peças fabricadas continua disponível.

## Lacuna confirmada

A oficina inicial só abre em uma plataforma orbital construída e depois de liberar o satélite de levantamento. A derrota do Guardião atual melhora a habilidade do jogador, mas não oferece uma nave. Não há vendedor de primeira nave no planeta. Isso deixa a rota de aventura sem entrada para a exploração orbital, apesar da visão pedir nave recuperável em dungeon.

## Escopo e decisões

- Ao derrotar o Guardião, oferecer uma nave modular pequena e pronta quando o jogador ainda não liberou o satélite, não possui uma nave em órbita e não começou um projeto de nave.
- Compor a nave a partir do computador, casco, motor e tanque que já existem no catálogo. Validar massa e empuxo com as regras atuais.
- Entregar três unidades de combustível, conservando combustível finito e a reserva de retorno das rotas.
- Liberar levantamento e viagem orbital, manter a posição inicial da nave e abrir as rotas pelo atalho N e o mapa planetário pelo Z.
- No celular, disponibilizar as rotas em um botão só com ícone, explicar o atalho no painel de ajuda e ocultar os controles de jogo enquanto o mapa de rotas estiver aberto.
- No desktop, N abre rotas depois que há uma nave orbital; antes disso, a tecla continua com a ação de comer.
- Preservar qualquer nave ou projeto industrial existente. Não substituir carga, peças ou combustível do jogador.
- Em saves antigos com Guardião vencido, sem nave e sem levantamento, reconhecer a nova recompensa ao carregar; não adicionar uma segunda recompensa depois de recebida.
- Usar os campos de save já existentes para levantamento, módulos, combustível, posição orbital e estado orbital; evitar criar outro contador se esses dados bastam.
- Reaproveitar a arte e as telas existentes. Sem nova geração de imagem ou áudio.

## Critérios de aceite

- Vencer o Guardião sem satélite ou nave concede uma nave pronta para voo, combustível finito e acesso às rotas.
- A rota N abre o mapa de destinos e a tecla Z abre a visão orbital; viagens respeitam custo e reserva de retorno existentes.
- O botão de rotas no celular abre o mesmo mapa, mantém alvos touch configuráveis e restaura os controles ao fechar; sem nave, explica o caminho pela caverna ou pela fábrica.
- Recarregar um save com a nave de resgate mantém módulos, combustível e posição. Um save antigo com Guardião vencido e sem nave recebe a rota uma vez.
- Uma nave já construída ou em órbita não é alterada ao derrotar o Guardião.
- A rota industrial de primeira nave continua funcionando sem o Guardião.
- A suíte completa, os exports Android/Web/Windows, Pages e a revisão visual da recompensa passam antes de marcar estável.

## Estado

Concluído e estável no código `072c5f2`. A suíte Godot passou nos 47 grupos de regressão. O Actions `50664488502` passou smoke, exports Android/Web/Windows e deploy Pages. A publicação respondeu HTTP 200, título `AIFactory`, um canvas e zero erros JavaScript; foi inspecionada em 1280×720, 320×568 e 480×320.

### Revisão de usabilidade solicitada depois do 0.114

A repetição do pedido sobre ícones, volume e tamanho de botões já estava coberta pelo 0.113. Na build publicada do 0.114, o botão de configurações por ícone abriu no desktop, retrato touch e landscape touch. Foram conferidos volume geral, música, efeitos, escala da interface, sensibilidade do joystick e escala independente dos botões; o slider de botões mudou a 110% e permaneceu ao fechar/reabrir. Em 320×568, a tela rola até `Restaurar padrões`. Sem alteração de código necessária para este pedido; referências e decisões continuam em `update-0.113-auditoria-usabilidade.md`.
