# Update 0.20 — Depósito de carga

## Origem e decisão

- O Update 0.19 tornou automática a sequência placa de cobre → fios → circuito, mas uma fábrica ainda não tem um ponto local para reunir cargas que chegam por esteira.
- **Proposta do assistente:** criar um depósito que funcione como destino de correias e buffer acessível ao jogador. Isso dá uso às saídas atuais de fundidoras e estiradoras sem criar novas receitas.
- O depósito complementa o inventário do jogador: a coleta é local e por correia; ao interagir, todo o conteúdo passa ao inventário existente.

## Objetivo

Permitir que o jogador encerre linhas de esteira num ponto de coleta e retire os itens sem buscar cada máquina ou abandonar cargas no chão.

## Escopo fechado

### Construção e entrada

- Adicionar `storage_depot`, selecionado com `F10`, com custo de quatro madeiras e duas pedras.
- Aceitar qualquer item que já exista no inventário, por qualquer lado que tenha uma esteira apontando para o depósito.
- Guardar até 20 unidades totais. Uma entrada além da capacidade permanece na esteira.
- Carga cujo nome não exista no inventário permanece na esteira, sem ser removida.

### Coleta e remoção

- Quando o jogador pressiona `E` perto do depósito, transferir todo o conteúdo para o inventário e zerar o buffer.
- Usar o mesmo raio de interação das outras máquinas de superfície e escolher a ação de superfície mais próxima.
- Ao desmontar, devolver todos os itens guardados e aplicar a restituição normal de metade do custo da construção.
- Mostrar no HUD os itens guardados, o espaço restante e os estados de depósito vazio ou cheio.

### Save e interface

- Persistir o buffer como `stored_items` em save v16.
- Um save v15 carregado sem o campo cria o depósito com buffer vazio e preserva os demais dados.
- Desenhar o depósito com formas geométricas; sem geração de imagem ou áudio.

## Fora do escopo

- Depósitos com saída automática, filtros, prioridades, receitas ou limite de pilhas por tipo.
- Inventário limitado, gestão por slots ou alterações nos itens e nas receitas existentes.
- Novas máquinas consumidoras de circuito ou mudanças nos custos de construção atuais.

## Tarefas

### Documentação

- [x] Registrar o Update 0.19 estável (`a57d27a`, Actions run #53).
- [x] Definir capacidade, aceitação de itens, coleta, desmontagem e migração.
- [x] Fazer o primeiro push desta versão apenas com documentação; commit `9627131`, Actions run #54 verde.

### Produção

- [x] Adicionar depósito, custo, desenho, seleção F10 e estado no HUD.
- [x] Receber itens pela esteira até o limite de 20, sem perder carga incompatível ou excedente.
- [x] Transferir o conteúdo ao inventário com `E`, respeitando distância e prioridade da interação mais próxima.
- [x] Persistir buffer em v16 e migrar save v15 com buffer vazio.
- [x] Devolver todos os itens guardados ao desmontar.

### Verificação e entrega

- [x] Testar seleção, custo e entrada de tipos diferentes por esteira.
- [x] Testar limite, retenção de item excedente e recusa de item inválido.
- [x] Testar coleta com `E`, alcance, depósito vazio e interação concorrente com o gerador.
- [x] Testar desmontagem e save/load v16, além de migração v15.
- [x] Rodar Graphify, gameplay e smoke local.
- [x] Fazer o segundo push do código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages (`7ef1908`, run #55).

## Critérios de saída

- O depósito nunca excede 20 itens nem descarta carga recebida.
- O jogador recolhe todas as cargas com `E` dentro do alcance.
- Itens armazenados sobrevivem a save/load e voltam ao inventário ao desmontar.
- Saves v15 continuam carregando sem alterar máquinas, relações, mundo ou inventário existentes.
- O update só fica estável depois do gameplay local e do workflow completo de Android, Web, Windows e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.19, plano `0748b72` (Actions run #52) e código `a57d27a` (run #53) verdes.
- **Push documental:** `9627131`, Actions run #54 verde.
- **Verificação local:** suíte `tests/verify_game.gd` passou; Godot 4.7.2 smoke passou; Graphify atualizado; `git diff --check` limpo.
- **Push de código:** `7ef1908` em `master`.
- **Actions do código:** run #55 verde; gameplay, APK Android, Web, Windows, publicação Pages e quatro artefatos disponíveis.
- **Estado:** Update 0.20 estável.
