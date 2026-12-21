# Update 0.126 — Oficina orbital e prontidão de voo

## Origem

O 0.125 conectou depósitos abastecidos por correias à oficina modular. A oficina ainda precisava mostrar de onde vêm os materiais, destacar cada peça com ícone e explicar por que uma nave não podia ser lançada. O roteiro também precisava provar montagem, lançamento e viagem lunar com reserva de combustível.

## Objetivo

Deixar montagem e lançamento da nave industrial claros na oficina, consumir corretamente materiais da mochila e de depósitos próximos e conferir uma viagem lunar com retorno.

## Escopo entregue

- Adicionar ícones pixel art e tooltips às peças da oficina orbital.
- Mostrar o custo da peça selecionada separado entre mochila e depósitos próximos.
- Exibir prontidão de computador, casco, empuxo/massa, tanques, combustível e satélite; manter o botão de lançamento bloqueado enquanto faltar requisito.
- Completar a montagem de computador, casco, três motores, dois tanques, scanner e cápsula usando o estoque dos depósitos e da mochila.
- Lançar pela oficina, viajar à Lua, fazer levantamento, descer com a cápsula, minerar, salvar/carregar no meio da expedição e retornar à superfície e à órbita de origem.
- Confirmar que falhas de construção não consomem estoque e que os painéis se mantêm dentro da área visível nos viewports desktop, retrato touch e landscape touch.

## Limite descoberto

O teste 0.126 começa num checkpoint de estaleiro com materiais já disponíveis: a fixture entrega parte do estoque por correias e prepara os itens restantes na mochila. Isso prova a oficina, as origens do custo e a viagem, mas ainda não prova uma única partida vazia que fabrique todos os componentes da nave antes de lançá-la. O 0.122 prova a partida vazia até o satélite; unir essa rota à fabricação e expedição industrial passa a ser o 0.127.

## Verificação e entrega

- [x] Suíte local completa: 57 verificações passaram, incluindo montagem, bloqueio de lançamento, expedição lunar, save/load e retorno.
- [x] Actions `50748666860` publicou Android, Web, Windows e Pages; código `850ec53`.
- [x] Web publicada abriu em 1280×720, 390×844 e 480×320; cada viewport mostrou um canvas do jogo cobrindo a tela e nenhum erro JavaScript.
- [x] A fixture da oficina passou pelos botões de seleção, instalação e lançamento, e confirmou custos por origem e prontidão.

## Resultado

Estável em `master` no código `850ec53`. A interface explica custos e bloqueios de voo; uma nave industrial modular consegue fazer a rota de Lua e voltar. A prova contínua desde uma partida vazia segue como escopo aberto do 0.127.
