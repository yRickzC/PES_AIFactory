# Update 0.1 — Primeiro planeta jogável

**Tipo:** protótipo vertical de gameplay.
**Origem do escopo:** proposta de implementação do assistente a partir da visão do usuário.
**Limite:** provar uma sessão pequena; não representar a quantidade de conteúdo da versão completa.

## Loop desta versão

Explorar um terreno gerado por seed → colher madeira, pedra e cobre → colocar uma máquina de mineração sobre cobre → conectar esteiras → fundir minério em placas → visitar a camada subterrânea e observar a jazida compartilhada.

## Escopo

- Mapa top-down 2D pequeno, finito nesta versão e gerado por código a partir de uma seed visível.
- Camada superficial com terreno navegável, árvores, pedras, cobre e entrada de caverna.
- Camada subterrânea de salas abertas e paredes procedurais; um pilar de cobre usa a mesma jazida/quantidade do depósito correspondente na superfície.
- Movimento e câmera seguindo o jogador; feedback visual legível usando formas e cores do próprio Godot.
- Colheita manual de madeira, pedra e cobre com apontar e interagir.
- Construções: mineradora de cobre, esteira direcional e fundidora de cobre.
- A mineradora tira minério da jazida, esteira move itens e fundidora os transforma em placas. A produção deve ser visível e refletida no inventário.
- Objetivo curto: produzir três placas de cobre.
- Save local simples para seed, jogador, inventário, jazidas e máquinas; teclas para salvar/carregar durante o protótipo.
- Nenhuma imagem ou áudio gerados externamente. Sem modo história, espaço, aldeias, criaturas colecionáveis, PvP ou mundo infinito nesta versão.

## Controles propostos

- `WASD`: andar.
- Mouse: apontar para recurso ou célula de construção.
- `E`: colher o recurso apontado se estiver ao alcance.
- `1`: selecionar mineradora; `2`: selecionar esteira; `3`: selecionar fundidora.
- `R`: girar a orientação da próxima construção.
- Clique esquerdo: colocar construção selecionada se os materiais e o espaço permitirem.
- `F`: alternar superfície/caverna quando estiver perto da entrada.
- `F6`: salvar; `F7`: carregar.

## Critérios de saída

1. Projeto abre a cena principal sem erro.
2. Seed gera o mesmo layout e pode ser recuperada do save.
3. Jogador se move, coleta ao menos madeira/pedra/cobre e não atravessa água/paredes.
4. Mineradora colocada em jazida de cobre produz minério; esteira conectada o transporta; fundidora entrega placas.
5. Minerar o pilar na caverna reduz a mesma quantidade da jazida compartilhada.
6. O objetivo de três placas é legível no HUD.
7. Importação e inicialização headless funcionam; workflow de build do repositório fica verde.

## Depois da implementação

Revisar esta página e [`tarefas.md`](tarefas.md), registrar o resultado do build e do workflow, atualizar o Graphify e fazer o push de implementação para `master`. Bugs que bloqueiem os critérios de saída pertencem ao mesmo update e devem ser corrigidos antes de avançar.

## Resultado entregue

- Documentação publicada em `master` no commit `6c276a3`.
- Código publicado em `master` no commit `193622f`.
- Smoke test de gameplay passou localmente e no GitHub Actions.
- Workflow run #15 passou na importação, no smoke test, nos exports Android/Web/Windows, nos uploads e no deploy Web em GitHub Pages.
