# Update 0.75 — Acessórios equipáveis do jogador

## Origem

O usuário quer equipamentos e acessórios com efeitos legíveis, como mobilidade melhor e vantagens de combate. A mochila atual tem espaços de equipamento desenhados, mas ainda inertes; duas receitas e dois espaços ativos dão uma progressão utilizável sem introduzir um sistema de armadura vazio.

## Objetivo

Fabricar e equipar duas peças na mochila e fazer seus bônus funcionarem durante a exploração, com controles de mouse e toque.

## Escopo fechado

### Peças e efeitos

- **Botas de trilha** (`field_boots`): receita de 1 placa de ferro e 2 fios de cobre; equipadas em Pernas, aumentam a velocidade de caminhada em 15%.
- **Broche de guarda** (`guard_brooch`): receita de 1 circuito e 1 placa de ferro; equipado em Acessório, reduz de 2 para 1 um golpe que causaria 2 ou mais de dano. Golpes de 1 ponto continuam causando dano.
- Os dois espaços podem permanecer equipados ao mesmo tempo. Cada item equipado deixa o inventário e volta para ele ao desequipar ou substituir.
- Não adicionar saltos ao movimento top-down; as botas cumprem a função de mobilidade sem introduzir uma mecânica de altura incompatível com este mundo.

### Interface

- Tornar `Pernas` e `Acessório` espaços visíveis e funcionais na janela de equipamento existente.
- Desktop: aceitar arrastar o item compatível do inventário para o espaço; toque: selecionar o item e tocar no espaço. Um toque no espaço ocupado devolve a peça à mochila.
- Mostrar nome, bônus e estado equipado no tooltip/rotulo do espaço; mostrar o custo e os ingredientes nos botões de fabricação.
- Recusar item incompatível ou ação durante a batalha de criaturas; nunca consumir receita incompleta nem perder uma peça se não houver espaço para recebê-la.

### Save e compatibilidade

- Salvar botas e broche equipados no save v44.
- Carregar v43 e anteriores com os espaços vazios, sem alterar inventário, equipamento de companheiros ou contratos de NPC.
- Manter o inventário por slots arrastáveis e a hotbar existentes; registrar a ordem e as quantidades ao equipar/desequipar.

## Regras de implementação

- Reutilizar ingredientes existentes; não adicionar moeda, recurso ou som.
- Fazer os itens usarem ícones pixel art 16×16 dedicados e nomes legíveis na mochila.
- Aplicar bônus no controlador do jogador e na função central de receber dano para que teclado, toque, dungeon e raids respeitem os mesmos efeitos.
- Manter cada script editado com no máximo 400 linhas.

## Fora deste pacote

- Equipamento de cabeça/corpo, encantamentos, raridade aleatória, nível de item ou durabilidade.
- Alterar acessórios já equipados em criaturas, suas batalhas ou o save v43 além da migração necessária.
- Pulo duplo: não existe altura ou plataforma no mapa top-down atual.

## Tarefas

- [x] Publicar este plano em `master` após estabilizar o Update 0.74.
- [x] Adicionar botas e broche como receitas da mochila com ícones e custos corretos.
- [x] Implementar espaços de pernas/acessório com arraste no desktop, toque no mobile, substituição e devolução segura.
- [x] Aplicar os bônus de velocidade e redução de dano em todos os caminhos de jogo.
- [x] Serializar equipamentos em v44 e carregar save v43 sem perda ou bônus fantasma.
- [x] Verificar receitas insuficientes, substituição, desequipamento, toque, bloqueio durante batalha, dano mínimo e persistência; a mochila amplia a grade para receber peças devolvidas.
- [ ] Aguardar exports Android/Web/Windows e Pages no Actions; importação e suíte completa passaram localmente. A sessão gráfica continua indisponível para inspeção visual.

## Critérios de saída

- Os dois slots deixam de ser decoração e permitem fabricar, equipar, substituir e desequipar as peças nos controles desktop/mobile.
- Botas alteram a velocidade em 15%; o broche só reduz golpes de 2 ou mais para 1, sem anular dano.
- Nenhum item ou ingrediente some com receitas inválidas, substituição ou inventário cheio.
- O save v44 preserva equipamentos; saves anteriores iniciam vazios sem regressão nos outros sistemas.
- Importação, suíte e workflow Android/Web/Windows/Pages passam; cada script editado tem no máximo 400 linhas.
