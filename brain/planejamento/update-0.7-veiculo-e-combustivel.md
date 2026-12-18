# Update 0.7 — Veículo terrestre e combustível

## Objetivo

Criar uma primeira ferramenta de viagem que faça atravessar a superfície valer a pena, sem abrir ainda a logística de trens, múltiplos planetas ou cargueiros. O veículo precisa ter uma função, um custo de fabricação e uma fonte de energia finita que também converse com a fábrica atual.

## Origem e escolhas de escopo

### Visão do usuário

- Veículos entram depois da base de exploração e fábrica. Carro, trem e transporte pesado não devem ser liberados tão juntos que o carro fique inútil.
- Combustível não pode ser infinito; devem existir fontes e receitas diferentes conforme a progressão e o planeta.
- Trem é uma parte desejada do jogo, mas requer trajetos e volume de carga que ainda não existem no planeta inicial.

### Proposta do assistente para esta fatia

- Implementar um único veículo de superfície, o **rastreador**, com deslocamento mais rápido que a pé. O escopo verifica o ciclo de veículo antes de adicionar linhas férreas ou carga automatizada.
- Fabricar o rastreador com 6 placas de ferro, 2 circuitos e 4 madeiras, colocá-lo em uma célula livre próxima e permitir apenas um por mundo. Desmontá-lo devolve metade dos materiais, como as máquinas atuais.
- O carbono bruto do planeta inicial será o combustível provisório: cada unidade dá 45 segundos de movimento motorizado, com no máximo quatro unidades armazenadas. Assim o mesmo recurso compete entre combustível e placa condutora. A era espacial deverá oferecer combustíveis equivalentes em mundos sem carbono.
- Usar `V` para montar/desmontar e `E` perto do veículo para abastecer com uma unidade de carbono. O veículo só funciona na superfície e sobre terreno atravessável; dentro de cavernas e sem combustível, o jogador volta a pé.
- Não gerar arte ou áudio novos. Desenhar o veículo com primitivas e indicar velocidade/combustível no HUD.

## Escopo

### Construção e direção

- Adicionar o rastreador como construção `7`, usando recursos que já existem e a posição guardada no mundo. O veículo é desenhado separadamente de máquinas e segue o jogador quando está montado.
- Exigir posição livre, terreno seco e alcance de construção de até 7 tiles. Não permitir duplicar o veículo no mesmo mundo.
- `V` monta se o jogador estiver até 1.5 tiles do veículo. Pressionar novamente estaciona no local atual; sair da superfície desmonta primeiro.
- Aumentar a velocidade em 60% enquanto há combustível e movimento. Não acelerar o veículo quando o jogador está parado, e não consumir combustível ao abrir menus ou em cavernas.
- O veículo não substitui o ataque, mineração nem transição de camada; essas ações exigem desmontar. Água permanece bloqueada pela colisão normal do terreno.
- Se o tanque acabar durante o deslocamento, estacionar o veículo e deixar o personagem a pé no mesmo local, sem perder o veículo.

### Combustível e leitura

- Abastecer com `E` ao lado do veículo quando houver carbono no inventário e o tanque não estiver cheio. Cada abastecimento consome 1 `carbon_ore`; tanque máximo de 4.
- Consumir 1 unidade após 45 segundos acumulados de deslocamento motorizado. Tempo parado não diminui o tanque.
- Exibir no HUD se o rastreador está estacionado/montado, combustível restante e aviso de tanque vazio.
- Manter a escolha de carbono visível: a mesma unidade também alimenta a cadeia condutora da fábrica. Não criar uma moeda de combustível sem uso fora do veículo.

## Persistência e migração

- Atualizar save para v7, guardando existência e posição do veículo, unidades no tanque, se está montado e o contador parcial de consumo.
- Save v7 recarregado não duplica veículo nem reinicia a fração do próximo consumo.
- Saves v0.1–0.6 continuam com o veículo ausente e inventário de carbono preservado. Migrar a posição de personagem e camada sem deslocar estruturas já salvas.

## Critérios de saída

1. O custo do rastreador é debitado uma vez; posicionamento inválido, repetido, em água ou em caverna não gasta recursos.
2. O veículo é persistente, pode ser montado, conduzido e estacionado; movimentação vazia retorna o jogador a pé sem apagar o veículo.
3. Abastecer consome exatamente uma unidade de carbono; dirigir consome uma unidade por 45 segundos em movimento, e ficar parado não consome.
4. O veículo funciona como uma alternativa de exploração e não altera receitas, combate ou rotinas de NPC.
5. Saves v7 preservam tanque, posição e fração de consumo; saves anteriores recebem estado de veículo ausente sem perda de progresso.
6. Testes cobrem custo, posicionamento, duplicação, controle, consumo de combustível, save/load e migração.
7. Importação/smoke, exports Android/Web/Windows, uploads e Pages passam no Actions.

## Fora deste pacote

- Trens, trilhos, carga automatizada, estradas, carretas e rotas logísticas entre regiões.
- Outros tipos de combustível, petróleo, biodiesel ou geração automática; o tanque usa o recurso existente apenas para testar o loop.
- Planetas, luas, viagens espaciais, vendedores, compradores ou economia galáctica.
- Física avançada, desgaste do veículo, colisões destrutíveis ou áudio de motor.

## Tarefas

### Design e documentação

- [x] Ligar o veículo ao roadmap de exploração e à progressão de transporte desejada.
- [x] Definir preço, combustível finito, alcance, controles e limites antes do código.
- [x] Manter trens e carga automatizada para uma versão com distâncias/volumes que justifiquem sua função.
- [x] Fazer o primeiro push documental em `master` antes do código.

### Produção

- [x] Implementar construção e estado persistente de um único rastreador.
- [x] Integrar direção ao movimento do jogador e impedir uso dentro de cavernas.
- [x] Abastecer com carbono e consumir apenas durante deslocamento.
- [x] Mostrar estado/combustível no HUD usando desenho geométrico simples.
- [x] Atualizar saves para v7 e migrar saves 0.1–0.6.

### Verificação e entrega

- [x] Cobrir construção, controle pelas teclas, abastecimento, consumo, posição/timer de save, estacionamento e migração v6.
- [x] Rodar Graphify, revisar diff, importar e executar smoke local.
- [x] Fazer o segundo push de código em `master` e confirmar Actions verde.

## Resultado local

`godot --headless --editor --path . --quit`, `godot --headless --path . --script tests/verify_game.gd` e `godot --headless --path . --quit-after 2` passaram localmente. O push documental `99bd1fb` passou no Actions run #26. Entrega estável: código em `453f730`; Actions run #27 passou o smoke, exports Android/Web/Windows, uploads e publicação Pages.
