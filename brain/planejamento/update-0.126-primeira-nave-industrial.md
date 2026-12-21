# Update 0.126 — Primeira nave industrial

## Origem

O 0.122 leva uma partida vazia ao satélite; o 0.124 cobre a nave de resgate e a expedição lunar pela rota de aventura; o 0.125 conecta correias e depósitos à oficina modular. Falta provar que a rota industrial realmente constrói uma nave útil e conclui uma viagem de exploração com combustível e retorno seguros. A oficina também precisa mostrar com clareza o que falta para montar e lançar.

## Objetivo

Construir uma nave modular para exploração usando peças e materiais fabricados e entregues pela fábrica, mostrar os bloqueios de construção/voo na oficina e completar a primeira expedição lunar industrial até regressar à base.

## Escopo

1. Estender a rota de partida vazia do primeiro lançamento orbital até uma nave montada na oficina. O cenário de regressão não pode receber itens injetados nem chamar diretamente o método de lançamento.
2. Levar por correias ao menos dois materiais distintos a depósitos próximos da plataforma e usar esses estoques, junto com materiais da mochila, para instalar o computador, casco, motores, tanques, scanner e cápsula da nave.
3. Preservar a conexão ortogonal, os custos atuais e o limite de três células do estaleiro. A construção inválida ou incompleta não consome materiais.
4. Mostrar na oficina, com ícones, tooltips e contagens curtas, os materiais exigidos por peça, as quantidades carregadas pelo jogador e as quantidades nos depósitos da área.
5. Mostrar uma lista de prontidão para computador, casco, empuxo/massa, tanques e combustível. Identificar o requisito em falta antes de habilitar o lançamento.
6. No mapa de rotas, mostrar custo de ida e combustível mínimo de volta; bloquear a viagem quando a nave não puder chegar ou não puder regressar.
7. Lançar, viajar à Lua, fazer levantamento, descer com a cápsula, coletar minério, subir e voltar à origem. Salvar e carregar durante a sequência sem duplicar combustível, carga ou materiais.
8. Revisar a oficina e o mapa em desktop, retrato touch e landscape touch. Manter os controles utilizáveis sem F3; no desktop, o painel técnico continua atrás de F3.
9. Rodar a suíte completa e o workflow de export/deploy para Android, Web, Windows e wiki.

## Decisões

- O update fecha a rota industrial que complementa a nave recuperada da rota de aventura.
- Massa, empuxo, receita, combustível finito, depósito e saves continuam usando as regras já existentes.
- Os detalhes de custo aparecem junto da peça selecionada. Não adicionar novos itens, receitas ou formatos de save para completar a auditoria.
- A experiência continua offline e single-player. NPCs e adversários simulados pelo jogo cobrem o pedido de entidades com aparência de jogador.

## Verificação e entrega

- [ ] Provar a sequência de partida vazia até a primeira nave com materiais produzidos e enviados por correia.
- [ ] Confirmar custo por fonte, consumo exato e nenhuma perda em posição ocupada, peça desconectada ou receita incompleta.
- [ ] Confirmar prontidão de massa/empuxo, capacidade do tanque, combustível de lançamento e reserva de retorno.
- [ ] Fazer uma expedição lunar completa e salvar/carregar no meio da rota.
- [ ] Revisar oficina e mapa orbital em desktop 1280×720, retrato touch 390×844 e landscape touch 480×320.
- [ ] Passar testes locais, smoke, exports Android/Web/Windows e deploy de Pages.

## Critério para passar

Uma partida que começa vazia pode usar a fábrica para montar uma nave modular pronta, entender os requisitos de voo antes de lançar, explorar a Lua e regressar com combustível e progresso preservados. A oficina e o mapa deixam claros os custos, o empuxo e a reserva de retorno em desktop e touch.
