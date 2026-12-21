# Update 0.120 — Da mão vazia à primeira linha industrial

## Origem

A visão do usuário diz que uma nova partida começa sem itens nem ferramentas e que esteiras, ferramentas e máquinas são fabricadas com recursos do mundo. A matriz 1.0 registra a rota industrial como parcial: o teste inicial confirma inventário vazio, mas a primeira fábrica é testada depois de injetar 100 madeiras e 100 pedras. A lógica de fabricação existe; falta provar o percurso jogável sem atalhos de teste.

## Objetivo

Validar e, se o percurso encontrar barreiras reais, corrigir a primeira cadeia desde a coleta manual até a produção da primeira placa de cobre.

## Escopo do jogador

1. Iniciar um mundo determinístico com inventário e equipamento vazios.
2. Colher madeira e pedra acessíveis na clareira inicial.
3. Fabricar a picareta de pedra e as esteiras usando as receitas normais.
4. Construir uma mineradora no depósito inicial de cobre, ligar uma fundidora com esteiras e receber a primeira placa de cobre.
5. Repetir a coleta e fabricação através do painel real de inventário em touch.

## Decisões

- Não conceder materiais, ferramentas, esteiras ou máquinas ao jogador.
- Usar o depósito inicial garantido e um seed fixo para tornar a verificação repetível.
- Manter a clareira e o primeiro depósito generosos o bastante para alcançar a primeira produção sem uma busca longa.
- Ajustar coleta, receita, feedback ou acesso ao inventário apenas se a simulação do percurso revelar um bloqueio real.
- Não acrescentar um tutorial obrigatório, alterar a rota posterior nem gerar arte ou áudio.
- Permanecer offline e single-player; entidades com aparência de jogador continuam controladas pelo jogo.

## Verificação e entrega

- [x] Provar que nenhuma unidade inicial de recurso, ferramenta, equipamento ou máquina foi concedida.
- [x] Colher madeira e pedra da clareira pela lógica normal de mineração do jogo.
- [x] Fabricar picareta e esteira pelas receitas do inventário touch e validar o consumo exato.
- [x] Montar a linha de cobre e esperar uma placa produzida sem inserir itens no inventário.
- [x] Rodar os 51 grupos locais; Graphify foi atualizado e Actions #300 passou smoke, exports Android/Web/Windows e Pages.
- [x] Conferir o Web publicado em 1280×720, 320×568, 390×844 e 480×320: HTTP 200, um canvas e nenhum erro JavaScript.

## Registro da entrega

- Código: `dd50b52` (`feat: add first industrial route in 0.120`).
- O teste de partida vazia encontrou apenas seis pedras na clareira. A clareira agora garante 8 madeiras e 10 pedras no mundo, sem colocar recursos no inventário.
- A suíte cobre coleta, fabricação pela janela touch, custo exato da picareta e da esteira, montagem da linha de cobre e produção da primeira placa.
- Actions run #300 (`50715909593`) passou os exports e publicou a versão Web e o Brain.
- Revisão publicada por Chromium/Playwright: HTTP 200 em desktop e três tamanhos touch; canvas ocupa a viewport e `page_errors=[]`.

## Critério para passar

Uma partida nova começa realmente vazia, o jogador consegue coletar materiais próximos, fabricar ferramentas e esteiras e completar uma primeira linha automatizada que produz cobre. O teste usa o mesmo fluxo de fabricação disponível ao jogador e não altera o restante da progressão.
