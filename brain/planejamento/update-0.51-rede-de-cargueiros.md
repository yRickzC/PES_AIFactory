# Update 0.51 — Rede local de cargueiros

## Objetivo

Fazer os encontros espaciais de carga terem motivo e consequência legíveis. Uma nave cargueira deve ligar um produtor real a um consumidor real; seu manifesto e histórico precisam permitir ao jogador rastrear a origem e entender por que a carga estava viajando.

## Origem e escolhas de escopo

O usuário pediu eventos orgânicos em que um cargueiro tenha uma rota entre locais existentes. Se ele transporta ferro, aço, fios ou circuitos, a origem precisa explicar como os produziu e o destino precisa ter uma instalação que os use. Ao abordar uma nave, o computador deve mostrar destino, origem e histórico para que o jogador possa seguir esses elos.

O Update 0.49 já oferece cinco corpos orbitais seedados e um grafo de viagens com combustível finito e reserva de volta. A primeira fatia usa esse sistema local; não cria uma galáxia vazia nem pouso, que contradiz a regra atual de a nave permanecer em órbita. A implementação usa um item e uma receita existentes, confirmados no código antes de fechar a rota.

## Escopo fechado

- Gerar, de forma determinística pela seed, ao menos uma linha de carga entre dois corpos orbitais distintos do sistema local existente.
- Registrar uma cadeia de origem com produtor e produção do item real; registrar um destino com consumidor/necessidade explícitos. A carga não pode aparecer sem produção ou demanda correspondente.
- Gerar nave, manifesto com quantidades de itens válidos, motivo comercial/industrial, caminho compatível com as ligações de rota locais e registros de saída/chegada.
- Mostrar o sinal de cargueiro apenas no corpo/trecho em que a nave realmente se encontra no seu ciclo. Ao aproximar-se ou inspecionar, mostrar manifesto, destino, origem, instalações ligadas à carga e histórico já percorrido.
- Deixar o jogador seguir a rota no mapa existente. A viagem do jogador continua usando o custo de combustível e a reserva de retorno do Update 0.49.
- Persistir ciclo de tráfego e histórico em save v39; carregar save v38 sem perder órbita atual, visitas, nave, combustível ou superfície.
- Operar a inspeção por toque e teclado/mouse; manter a ajuda e a interface de 0.50.
- Incluir ícone pixel art próprio nos exports desktop e Android. O nome visível do jogo, do APK e do executável será `AIFactory`; `PES_AIFactory` permanece como nome do repositório no GitHub. Manter a identidade técnica do pacote Android para preservar instalações e saves existentes.

## Regras de implementação

- Preferir IDs existentes de itens, receitas, corpos e instalações; acrescentar somente os dados de tráfego que faltarem.
- Se o projeto ainda não tiver um relógio de nave adequado, avançar o ciclo do cargueiro em passos determinísticos vinculados às viagens/visitas orbitais, sem usar relógio real nem sorteio por frame.
- Não alterar inventário do jogador ao ler o computador do cargueiro. Abordagem hostil, roubo, combate espacial, comércio e múltiplos cargueiros ficam em outros updates; esta fatia estabelece a rota causal e investigável.
- Manter todos os `.gd` novos ou alterados em até 400 linhas.

## Tarefas

### Documentação

- [x] Registrar o vínculo obrigatório entre produção, manifesto, rota, consumidor e histórico, como descrito na visão do usuário.
- [x] Limitar a primeira rota ao sistema local do Update 0.49 e preservar órbita/combustível.
- [x] Publicar o plano do Update 0.51 em `master` antes de alterar código.
- [x] Registrar o ajuste prioritário de ícone e nome pedido enquanto o código ainda não havia sido publicado.

### Produção

- [x] Inspecionar as receitas e IDs existentes e escolher uma cadeia curta que possa sustentar a carga.
- [x] Gerar origem, destino, produtor, consumidor, manifesto, caminho e identificadores estáveis a partir da seed.
- [x] Avançar a posição do cargueiro somente em etapas determinísticas e representar o trecho atual no mapa.
- [x] Adicionar UI touch/desktop para inspecionar o computador, manifesto, origem/destino e histórico da carga.
- [x] Persistir o estado/histórico em save v39 e migrar v38 preservando a posição orbital e a superfície.
- [x] Criar o ícone pixel art e configurar o nome visível `AIFactory` nos metadados do app, no launcher Android, no APK e no executável Windows, preservando o ID técnico do app.
- [x] Manter todos os `.gd` alterados em até 400 linhas.

### Verificação e entrega

- [x] Testar determinismo, item existente, receita/origem válida, demanda de destino, ligações do caminho e avanço do cargueiro.
- [x] Testar que uma inspeção só aparece no trecho atual e revela um histórico coerente sem criar carga órfã.
- [x] Testar UI touch/desktop, combustível e reserva do jogador sem alteração pela inspeção.
- [x] Testar save v39 e migração v38 mantendo nave, combustível, corpo orbital, visitas, jogador, construções e inventário.
- [x] Conferir ícone, dimensões, nome do aplicativo e nomes dos exports Android/Windows.
- [x] Rodar importação Godot, gameplay smoke, inicialização headless e `graphify update .`.
- [ ] Fazer o segundo push de código em `master`; aguardar gameplay, exports Android/Web/Windows e Pages verdes.

## Critérios de saída

- A mesma seed gera o mesmo produtor, consumidor, nave, manifesto e caminho; diferentes seeds podem variar nomes/dados sem quebrar IDs ou receitas.
- Todo item do manifesto tem uma produção válida na origem e um consumidor/demanda definido no destino.
- O sinal e a tela de inspeção correspondem ao trecho atual, e o histórico só lista etapas já percorridas.
- Inspecionar não consome combustível nem altera os itens do jogador, prédios, planeta ou corpo orbital.
- Save v38 migra para v39 sem perda; save v39 mantém ciclo e histórico.
- Touch e desktop alcançam os dados principais sem ocultar o mapa ou criar telas travadas.
- O APK Android e o executável Windows apresentam o ícone novo e o nome `AIFactory`, sem `PES` no nome visível do aplicativo; o ID técnico Android continua compatível com saves anteriores.
- Todos os `.gd` alterados têm até 400 linhas; workflow e deploy passam.

## Registro de execução

- Plano publicado após 0.50 estável (`59f030a`, Actions #117 verde). A implementação usa a receita existente `iron_ore → iron_plate`; inspeção não transfere carga nem combustível. Os testes locais e a importação passam; os exports locais não puderam iniciar porque o ambiente não tem templates Godot 4.7.2. O workflow da versão 4.4.1 valida todos os exports e Pages após o push de código.
