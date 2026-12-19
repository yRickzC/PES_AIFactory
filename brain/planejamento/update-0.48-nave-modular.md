# Update 0.48 — Nave modular e propulsão orbital

## Objetivo

Transformar a visão orbital liberada em 0.46 em uma primeira nave construída pelo jogador. O pacote estabelece montagem modular, cálculo legível de massa e propulsão, combustível finito e permanência em órbita, usando os materiais industriais que já existem. Toda ação da oficina também deve funcionar pela interface touch adicionada em 0.47.

## Origem e escolhas de escopo

O usuário pediu uma nave montada do jeito e tamanho escolhidos pelo jogador, com camada de lógica/dano separada da aparência, peso limitado pela força dos motores, combustível não infinito e nave mantida em órbita em vez de pousar. A visão global e o acesso à órbita dependem do satélite do Update 0.46.

Esta primeira fatia entrega montagem, uma camada visual simples e o lançamento em órbita do planeta inicial. A viagem entre astros, pouso em superfície, tripulação, cargas comerciais e combate espacial continuam em updates posteriores. O navio não pousa neste pacote.

## Escopo fechado

- Interagir com a base orbital abre uma oficina somente depois de o satélite estar lançado.
- Montar a nave em uma grade expansível com o computador como origem central. A forma pode ser assimétrica; cada peça precisa estar ligada ortogonalmente ao casco restante.
- A oficina é um painel responsivo para mouse e touch. Toque em uma peça da lista e depois em uma célula vazia para instalar; use ações visíveis para desmontar, abastecer, lançar, trocar deck e voltar ao jogo. Teclas e cliques do desktop chamam as mesmas ações.
- Alternar explicitamente entre o deck de lógica e o deck visual. A lista do deck lógico mostra peça, custo e massa/empuxo/capacidade; o deck visual edita acabamento por célula e não altera nenhum valor de voo.
- O gradeamento exibe um espaço livre junto às extremidades ocupadas, cresce quando peças chegam à borda e rola nos dois eixos para continuar usável em telas menores. Para limitar a quantidade de controles na interface, a primeira nave admite até 128 módulos dentro de ±16 células.
- Usar apenas itens que já têm cadeia e uso no jogo:
  - casco: 1 chapa de aço, massa 1;
  - computador: 2 circuitos e 1 wafer de silício, único, massa 3;
  - motor: 3 chapas de aço, 1 barra de nicromo e 1 barra de bronze, massa 5 e empuxo 12;
  - tanque: 1 chapa de aço e 2 placas de alumínio, massa 3 e capacidade para 4 unidades de combustível refinado.
- A interface mostra massa total, empuxo disponível, capacidade e combustível carregado. Um projeto de voo exige computador, pelo menos um casco, motor e tanque, e empuxo igual ou maior que a massa total.
- Cada peça nova deve ser ligada ao projeto; o computador é único. Recusar custos, peças desconectadas e remoções que deixem qualquer módulo isolado sem mudar recursos ou save.
- Botão **Abastecer** transfere combustível refinado do inventário até o limite dos tanques; `F` faz a mesma ação no desktop. **Lançar** consome uma unidade; combustível e capacidade restantes persistem.
- Um lançamento válido marca a nave como orbital. A visão Z pode mostrar sua órbita em torno do planeta; a nave não entra em tiles de superfície.
- Save v37 mantém módulos, acabamentos, deck selecionado, combustível e situação orbital. Saves v36 ou anteriores mantêm o desbloqueio de satélite e iniciam sem projeto de nave.
- Não adicionar imagens ou áudio gerados. Desenhar os módulos com formas e cores locais.

## Tarefas

### Documentação

- [x] Registrar a relação com o satélite, montagem modular, fórmula de voo, consumo de combustível, órbita e migração.
- [x] Registrar 0.47 como estável e publicar o primeiro push documental de 0.48 em `master` (`b70c4a9`; Actions #111 verde).

### Produção

- [x] Criar a oficina touch responsiva, a lista de módulos, a grade expansível e a alternância entre deck lógico e visual.
- [x] Bloquear a oficina antes do satélite; implementar peças conectadas, computador único, custos e remoção sem órfãos.
- [x] Calcular massa, empuxo e capacidade pelos módulos e mostrar por que um projeto ainda não pode voar.
- [x] Abastecer pelos recursos do inventário e lançar apenas com casco, computador, motor, tanque, combustível e empuxo suficiente.
- [x] Desenhar a nave em órbita e impedir sua colocação ou pouso em terreno.
- [x] Salvar/carregar projeto, deck visual, combustível e estado orbital; migrar v36 para v37 preservando todo o progresso anterior.

### Verificação e entrega

- [x] Simular controle touch da oficina, instalação/desmontagem e troca de deck; cobrir bloqueio sem satélite, conexão, núcleo duplicado, custo, limites, massa/empuxo e combustível.
- [x] Cobrir lançamento, permanência orbital sem pouso, atualização da UI, save/load e migração v36→v37.
- [x] Confirmar que todos os arquivos `.gd` novos ou alterados continuam com até 400 linhas.
- [x] Rodar importação Godot, smoke de gameplay e inicialização headless.
- [x] Rodar `graphify update .` após alterar código e incluir as saídas rastreadas.
- [x] Fazer o segundo push do código em `master` após a verificação local.
- [x] Confirmar gameplay, exports Android/Web/Windows e Pages verdes no workflow do push (Actions #112).

## Critérios de saída

- Nenhum material é consumido quando faltar custo, limite, conexão ou requisito de voo.
- Desmontar módulo devolve no máximo metade de cada ingrediente (arredondado para baixo), evitando duplicação por repetição.
- A visualização por acabamento não altera as propriedades do casco.
- Saves v36 carregam sem nave e ainda permitem lançar o satélite; saves v37 mantêm grade, acabamento, combustível e status orbital.
- Apenas uma nave pode ser lançada nesta primeira fatia; o estado orbital é persistente e não permite pouso.

## Registro de execução

- Primeiro push documental: `b70c4a9` em `master`; Actions #111 passou em gameplay, Android, Web, Windows e Pages.
- Implementação e gameplay local passam: oficina touch, materiais/limites, custo, montagem/conexão, desmontagem, massa/empuxo, acabamento, abastecimento, lançamento orbital, save v37 e migração v36.
- Smoke headless, importação Godot, gameplay local em viewport 480×320 e matriz de exports/Pages passam; todos os scripts `.gd` alterados ou novos têm até 400 linhas. Código `6a93002`, Actions #112 verde.
