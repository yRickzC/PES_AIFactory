# Update 0.47 — Nave modular e propulsão orbital

## Objetivo

Transformar a visão orbital liberada em 0.46 em uma primeira nave construída pelo jogador. O pacote estabelece montagem modular, cálculo legível de massa e propulsão, combustível finito e permanência em órbita, usando os materiais industriais que já existem.

## Origem e escolhas de escopo

O usuário pediu uma nave montada do jeito e tamanho escolhidos pelo jogador, com camada de lógica/dano separada da aparência, peso limitado pela força dos motores, combustível não infinito e nave mantida em órbita em vez de pousar. A visão global e o acesso à órbita dependem do satélite do Update 0.46.

Esta primeira fatia entrega montagem, uma camada visual simples e o lançamento em órbita do planeta inicial. A viagem entre astros, pouso em superfície, tripulação, cargas comerciais e combate espacial continuam em updates posteriores. O navio não pousa neste pacote.

## Escopo fechado

- Interagir com a base orbital abre uma oficina somente depois de o satélite estar lançado.
- Montar a nave em uma grade simétrica e ampliável de peças conectadas ortogonalmente. O computador é o núcleo; cascos, motores e tanques podem ser adicionados em mais de uma posição.
- O deck de lógica apresenta cada peça e suas propriedades. Um segundo deck armazena acabamento visual por célula e não altera massa, empuxo ou capacidade.
- Usar apenas itens que já têm cadeia e uso no jogo:
  - casco: 1 chapa de aço, massa 1;
  - computador: 2 circuitos e 1 wafer de silício, único, massa 3;
  - motor: 3 chapas de aço, 1 barra de nicromo e 1 barra de bronze, massa 5 e empuxo 12;
  - tanque: 1 chapa de aço e 2 placas de alumínio, massa 3 e capacidade para 4 unidades de combustível refinado.
- A interface mostra massa total, empuxo disponível, capacidade e combustível carregado. Um projeto de voo exige computador, pelo menos um casco, motor e tanque, e empuxo igual ou maior que a massa total.
- `F` carrega combustível refinado do inventário até a capacidade disponível. Lançar consome uma unidade; combustível e capacidade restantes persistem.
- Um lançamento válido marca a nave como orbital. A visão Z pode mostrar sua órbita em torno do planeta; a nave não entra em tiles de superfície.
- Save v37 mantém módulos, acabamentos, combustível e situação orbital. Saves v36 ou anteriores mantêm o desbloqueio de satélite e iniciam sem projeto de nave.
- Não adicionar imagens ou áudio gerados. Desenhar os módulos com formas e cores locais.

## Tarefas

### Documentação

- [x] Registrar a relação com o satélite, montagem modular, fórmula de voo, consumo de combustível, órbita e migração.
- [ ] Fazer o primeiro push documental do update 0.47 em `master` e esperar Actions verde.

### Produção

- [ ] Criar a grade da oficina orbital e bloquear construção antes do satélite.
- [ ] Implementar peças conectadas, núcleo único, custos, massa, empuxo e capacidade de tanque.
- [ ] Separar a camada funcional da camada visual por célula e preservar os acabamentos.
- [ ] Abastecer pelos recursos do inventário, validar limites e exigir um projeto viável antes do lançamento.
- [ ] Desenhar a nave em órbita e impedir sua colocação ou pouso em terreno.
- [ ] Salvar/carregar o projeto e migrar v36 para v37 preservando todo o progresso anterior.

### Verificação e entrega

- [ ] Cobrir bloqueio sem satélite, custos, conexão, núcleo duplicado, limites, massa/empuxo, combustível, lançamento, órbita e save/migração.
- [ ] Rodar importação Godot, smoke de gameplay e inicialização headless.
- [ ] Rodar `graphify update .` após alterar código e incluir as saídas rastreadas.
- [ ] Fazer o segundo push do código em `master` e confirmar gameplay, exports Android/Web/Windows e Pages verdes.

## Critérios de saída

- Nenhum material é consumido quando faltar custo, limite, conexão ou requisito de voo.
- Desmontar módulo devolve no máximo metade de cada ingrediente (arredondado para baixo), evitando duplicação por repetição.
- A visualização por acabamento não altera as propriedades do casco.
- Saves v36 carregam sem nave e ainda permitem lançar o satélite; saves v37 mantêm grade, acabamento, combustível e status orbital.
- Apenas uma nave pode ser lançada nesta primeira fatia; o estado orbital é persistente e não permite pouso.

## Registro de execução

- Aguardando o primeiro push documental.
