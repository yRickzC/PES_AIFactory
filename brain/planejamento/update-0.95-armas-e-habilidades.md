# Update 0.95 — Armas e habilidades distintas

## Origem

A visão do usuário pede combate dinâmico, com habilidade própria para cada arma e chefes que percebam hábitos repetidos sem anularem formas válidas de jogar. O jogo tem ataque e habilidade da espada; este pacote cobre a próxima diferença funcional de combate. A interface continua inspirada em outros jogos sem copiar uma grade de crafting ou telas literalmente.

## Objetivo

Adicionar uma segunda arma corpo a corpo que possa ser fabricada na lista, carregada na mochila arrastável e usada em combate com ataque e habilidade distintos. Fazer o Guardião variar uma resposta quando o jogador repete esquivas, com aviso legível e oportunidade consistente de reação.

## Escopo fechado

- Criar um martelo de pedra craftável com materiais da etapa inicial. A receita aparece na lista de fabricação com custo e disponibilidade.
- Manter a espada como arma rápida de arco frontal. O martelo dá um golpe mais lento e curto; sua habilidade é uma pancada circular com alcance próximo e empurrão moderado em inimigos comuns.
- A habilidade ativa corresponde à arma que o jogador está segurando no hotbar. Se não houver arma selecionada, ataque e habilidade explicam como equipar uma.
- Exibir a arma na mão e usar animação/feedback de impacto simples, reaproveitando arte local em pixel art sem geração externa de imagem ou áudio.
- O Guardião acompanha esquivas bem-sucedidas em combate. Depois de esquivas repetidas, pode anunciar e usar um golpe de área; o ataque continua esquivável e o comportamento volta ao padrão após a tentativa.
- Preservar defesa, acessórios, bônus, PvP existente, batalha automática de criaturas, receitas restantes e migração de saves anteriores.
- Migrar save v57 para v58. Guardar a nova arma e a seleção de equipamento usando os campos compatíveis com inventário/hotbar já existentes.

## Tarefas

### Documentação

- Publicar este plano antes do código.
- Especificar as diferenças funcionais entre espada e martelo e o limite da adaptação do Guardião.

### Produção

- Acrescentar o item, custo, ícone pixel art, receita e integração no catálogo de inventário/hotbar.
- Encaminhar ataque e habilidade para a arma equipada em superfície, cavernas e encontros onde a arma atual já funciona.
- Acrescentar comportamento de área do Guardião, indicador visual/ textual antes do ataque e reset do contador de esquivas.
- Implementar migração v57→v58 e manter scripts abaixo de 400 linhas, extraindo módulos auxiliares se necessário.

### Verificação e entrega

- Testar craft com e sem materiais, consumo exato e salvamento/carregamento da arma no hotbar.
- Testar ataques e habilidades das duas armas, alcance, cooldown, dano e empurrão; assegurar que o alvo fora de alcance não receba dano.
- Testar sequência de esquivas, aviso do Guardião, ataque de área e esquiva válida do golpe anunciado.
- Preservar os testes de mochila, seis slots de equipamento, NPCs, criaturas e PvP.
- Rodar a suíte completa, Graphify, exports Android/Web/Windows e Pages; conferir a interface em desktop e mobile.
- Publicar código e estabilizar com Actions verde antes de avançar.

## Fora deste pacote

- Adicionar uma lista grande de armas ou múltiplos tipos de dano.
- Alterar a economia das armaduras, acessórios, receitas existentes ou criaturas companheiras.
- Tornar o contra-ataque inevitável ou adaptar o Guardião a ponto de bloquear uma estratégia válida.
- Adicionar efeitos sonoros gerados ou dependências externas de arte.

## Critérios de saída

- Duas armas têm ataques, habilidades, alcances e feedback distinguíveis.
- O martelo pode ser fabricado pela lista e equipado na mochila/hotbar, com estado preservado no save.
- A resposta do Guardião à esquiva repetida é anunciada, limitada e pode ser esquivada.
- Builds, suíte completa e publicação Pages passam sem quebrar os controles atuais.

## Estado

Estável em `master` no código `340ddd2`, após o plano `0e46241`. A suíte completa local passou; Actions `50581701682` passou smoke, exports Android/Web/Windows e Pages. A página publicada abriu em desktop e mobile, mostrou a receita do martelo na lista, os seis espaços de equipamento e a mochila 9×3 arrastável, sem erros JavaScript.
