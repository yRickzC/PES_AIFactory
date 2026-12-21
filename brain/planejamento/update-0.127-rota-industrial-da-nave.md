# Update 0.127 — Rota industrial da nave desde o início

## Origem

O 0.122 prova uma partida vazia até o primeiro satélite. O 0.125 prova a entrada de materiais nos depósitos por correias. O 0.126 deixa a oficina orbital legível e prova a viagem lunar com uma fixture de estaleiro; essa fixture prepara materiais e não demonstra a produção completa na mesma partida. A matriz da 1.0 ainda precisa de uma rota industrial contínua.

## Objetivo

Provar uma única partida offline, iniciada sem itens nem construções, que usa mineração, fabricação, máquinas e correias para produzir e armazenar as peças de nave, montar uma nave útil, viajar à Lua e voltar com combustível e progresso preservados.

## Escopo

1. Manter uma evidência contínua da seed vazia até o satélite, a preparação industrial da nave e a expedição lunar. Não inicializar o teste com itens, módulos, combustível, depósitos prontos ou nave orbital.
2. Produzir os materiais exigidos pelo projeto de nave selecionado a partir de recursos do mundo e receitas já existentes. Cobrir aço, circuitos, placas de alumínio, wafers de silício, ligas, combustível e os componentes avançados necessários; calcular as quantidades a partir dos custos reais dos módulos.
3. Montar as linhas industriais necessárias e encaminhar as saídas por esteiras a depósitos próximos do estaleiro. O teste deve confirmar que a fábrica produziu os itens e que a oficina os recebeu sem gravar diretamente o estoque dos depósitos.
4. Combinar os itens dos depósitos com o que o jogador fabricou ou coletou, instalar computador, casco, motores, tanques, scanner e cápsula, e conferir consumo exato e recusas sem perda em placements inválidos.
5. Lançar pela UI, validar prontidão de empuxo/massa e combustível, viajar à Lua, fazer levantamento, descer, minerar, subir e regressar. Salvar/carregar entre fases sem duplicar ou perder combustível, carga, módulos ou progresso.
6. Manter o save compatível e preservar os testes de nave de resgate, construção, logística, inventário e controles desktop/touch.
7. Rodar a suíte, Graphify e o workflow Android/Web/Windows/Pages; inspecionar jogo e wiki publicados em desktop, retrato touch e landscape touch.

## Decisões

- Nenhum item novo é necessário para provar esta rota; priorizar consumidores úteis e receitas já implementadas.
- A complexidade está na logística real entre extração, processamento, correias, depósitos e oficina.
- A partida continua offline e single-player; encontros com entidades que parecem jogadores são simulados localmente.
- Manter arquivos GDScript abaixo de 400 linhas, separando helpers de teste quando necessário.

## Verificação e entrega

- [ ] Verificar inventário e construções vazios no começo e conservar a mesma evidência até a nave industrial pronta.
- [ ] Provar a produção das quantidades requeridas sem estoque de teste injetado.
- [ ] Confirmar entrega por correias, consumo exato e nenhuma duplicação após save/load.
- [ ] Completar a rota de montagem, lançamento, Lua, mineração e retorno pela UI.
- [ ] Regressar a oficina em 1280×720, 390×844 e 480×320; testar toque e desktop.
- [ ] Passar 58 ou mais grupos locais, exports Android/Web/Windows e deploy Pages.

## Critério para passar

Uma partida única que começa sem nada consegue construir a logística, produzir e entregar os materiais, montar a nave, completar a expedição lunar e regressar. A sequência usa os sistemas reais do jogo sem preparar itens ou a nave por código de teste.
