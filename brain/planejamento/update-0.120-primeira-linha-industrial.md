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

- [ ] Provar que nenhuma unidade inicial de recurso, ferramenta ou equipamento foi concedida.
- [ ] Colher os materiais necessários no mundo, usando ações normais do jogador.
- [ ] Fabricar picareta e esteiras pelas receitas e validar o consumo exato dos materiais.
- [ ] Montar uma linha de cobre e esperar uma placa produzida, sem escrita direta no inventário do teste.
- [ ] Repetir o caminho de coleta e fabricação pelo inventário touch.
- [ ] Rodar toda a suíte, Graphify, Actions com exports Android/Web/Windows e Pages.
- [ ] Inspecionar o primeiro loop publicado em desktop e nas três telas touch do projeto.

## Critério para passar

Uma partida nova começa realmente vazia, o jogador consegue coletar materiais próximos, fabricar ferramentas e esteiras e completar uma primeira linha automatizada que produz cobre. O teste usa o mesmo fluxo de fabricação disponível ao jogador e não altera o restante da progressão.
