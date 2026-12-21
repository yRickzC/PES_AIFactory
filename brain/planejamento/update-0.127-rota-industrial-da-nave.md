# Update 0.127 — Rota industrial da nave desde o início

## Origem

O 0.122 prova uma partida vazia até o primeiro satélite. O 0.125 prova a entrada de materiais nos depósitos por correias. O 0.126 deixa a oficina orbital legível e prova a viagem lunar com uma fixture de estaleiro; essa fixture prepara materiais e não demonstra a produção completa na mesma partida. A matriz da 1.0 ainda precisa de uma rota industrial contínua.

## Objetivo

Provar uma única partida offline, iniciada sem itens nem construções, que usa mineração, fabricação, máquinas e correias para produzir e armazenar as peças de nave, montar uma nave útil, viajar à Lua e voltar com combustível e progresso preservados.

## Escopo

1. Manter uma evidência contínua da seed vazia até o satélite, a preparação industrial da nave e a expedição lunar. Não inicializar o teste com itens, módulos, combustível, depósitos prontos ou nave orbital.
2. Produzir os materiais exigidos pelo projeto de nave selecionado a partir de recursos do mundo e receitas já existentes. Cobrir aço, circuitos, placas de alumínio, wafers de silício, ligas, combustível e os componentes avançados necessários; calcular as quantidades a partir dos custos reais dos módulos.
3. Montar linhas industriais com correias alimentando máquinas reais. Os refinadores periódicos entregam a produção ao inventário do jogador nesta rota integrada; a entrega por correia a depósitos já tem cobertura própria no 0.125.
4. Construir um depósito junto ao estaleiro, produzir os materiais requeridos e instalar computador, casco, motores, tanques, scanner e cápsula pelos controles da oficina orbital.
5. Lançar pela UI, validar prontidão de empuxo/massa e combustível, viajar à Lua, fazer levantamento, descer, minerar, subir e regressar. Salvar/carregar durante a expedição e conferir combustível, estado da expedição e módulos instalados.
6. Manter o save compatível e regressar os testes de nave de resgate, construção, logística, inventário e controles desktop/touch.
7. Rodar a suíte, Graphify e o workflow Android/Web/Windows/Pages. A auditoria final faz a revisão visual em desktop, retrato touch e landscape touch.

## Decisões

- Nenhum item novo é necessário para provar esta rota; priorizar consumidores úteis e receitas já implementadas.
- A complexidade está na logística real entre extração, processamento, correias e oficina. O teste integrado recolhe a saída dos refinadores periódicos para o inventário; a entrega a depósitos continua coberta pelo 0.125.
- A partida continua offline e single-player; encontros com entidades que parecem jogadores são simulados localmente.
- Manter arquivos GDScript abaixo de 400 linhas, separando helpers de teste quando necessário.

## Verificação e entrega

- [x] Verificar inventário e construções vazios no começo e conservar a mesma evidência até a nave industrial pronta.
- [x] Provar a produção das quantidades requeridas sem estoque de teste injetado.
- [x] Confirmar máquinas e correias nas linhas de produção e a coleta dos materiais no inventário, sem injetar estoque de teste.
- [x] Completar a rota de montagem, lançamento, Lua, mineração, save/load e retorno usando os controles reais das oficinas.
- [x] Revisar a publicação em 1280×720, 390×844 e 480×320: portal/wiki/jogo abriram sem erro JavaScript; a mochila abriu por toque no mobile, e no desktop a coleta de um recurso seguida de drag-and-drop moveu o item da hotbar para a grade.
- [x] Passar os 58 grupos locais; Actions #317 (`50773523764`) publicou Android, Web, Windows e Pages após o push de código `163bf0c`.

## Critério para passar

Uma partida única que começa sem nada consegue construir a logística, produzir e entregar os materiais, montar a nave, completar a expedição lunar e regressar. A sequência usa os sistemas reais do jogo sem preparar itens ou a nave por código de teste.
