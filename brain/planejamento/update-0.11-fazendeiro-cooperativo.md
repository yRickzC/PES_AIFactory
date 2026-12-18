# Update 0.11 — Fazendeiro cooperativo

## Origem e escolhas

- **Visão do usuário:** moradores têm profissões, rotinas e podem trabalhar na fábrica do jogador; a rota inicial deve permitir cooperação.
- **Base já estável:** o Update 0.9 atribui o ferreiro a uma fundidora, e o Update 0.10 adiciona o canteiro, a semente e a fruta solar.
- **Proposta do assistente:** depois de provar a lavoura manual, dar ao fazendeiro já gerado na vila um posto de trabalho concreto. O mesmo contrato social liga pessoa, rotina e estrutura.
- **Decisão provisória:** usar o horário e os requisitos de confiança atuais; não avançar ainda para irrigação, coerção, salários ou logística de alimentos.

## Objetivo

Fechar o primeiro ciclo de trabalho agrícola automatizado: concluir o pedido do fazendeiro, contratar, construir um canteiro próximo e observar o NPC plantar e colher durante o expediente. Sem funcionário, a interação manual do Update 0.10 continua funcionando.

## Estado atual observado

- A vila já gera um morador com profissão `farmer`, casa, posto, rotina, pedido e relação.
- O contrato do ferreiro já exige pedido concluído, relação mínima 20 e ausência de hostilidade/ameaça; `P` alterna contratação e dispensa.
- Cada morador já serializa uma célula de trabalho, e a rotina de vila distingue caminhada, trabalho, casa e convivência.
- O canteiro salva estado e temporizador de crescimento no save v10. A lavoura rende duas frutas solares e uma semente por colheita.

## Escopo fechado

### Contrato do fazendeiro

- Perto de um fazendeiro, `P` contrata ou dispensa o morador. Para contratar, o pedido precisa estar concluído, a relação deve ser 20 ou maior, e o morador não pode estar hostil nem ameaçado.
- Ao contratar, associar o fazendeiro ao canteiro livre mais próximo, dentro de 10 tiles do posto de trabalho e com ao menos uma posição adjacente caminhável.
- Permitir uma associação por morador e um trabalhador por canteiro. Sem canteiro elegível, explicar o motivo e manter o estado anterior.
- Dispensar ou perder o canteiro limpa a associação e devolve o morador à rotina da vila. Intimidação, abrigo e ameaça impedem a produção.
- `P` perto de outras profissões preserva o comportamento atual; o ferreiro continua associado apenas a uma fundidora.

### Rotina e lavoura

- Durante o expediente da vila, o fazendeiro caminha até uma posição adjacente ao canteiro. Só produz quando o estado da rotina indica `working` e o NPC alcançou o posto.
- Em um canteiro vazio, consome uma `crop_seed` do inventário compartilhado e inicia a cultura existente. Sem semente, aguarda sem alterar o canteiro.
- Quando a cultura fica madura, colhe exatamente duas `field_food` e uma `crop_seed`, seguindo o mesmo resultado do jogador.
- O progresso da cultura continua usando o temporizador de 90 segundos do Update 0.10. O jogador ainda pode plantar, consultar ou colher manualmente.
- Fora do expediente, longe do posto, em abrigo, sob ameaça ou hostilidade, o fazendeiro não inicia plantio nem colheita.

### Save e apresentação

- Reutilizar a célula de emprego do morador e o estado persistente do canteiro. Não adicionar campos ao save nem elevar v10 se os testes confirmarem que esses estados existentes bastam.
- Validar associação ao carregar: fazendeiro só pode apontar para canteiro existente; fundidor continua exclusivo ao ferreiro.
- Mostrar no HUD o nome do fazendeiro, canteiro e estado do trabalho, além do controle `P` para contratar/dispensar.
- Usar as formas geométricas atuais; sem novos assets ou áudio.

## Fora deste pacote

- Mais de uma cultura, fertilizantes, irrigação, estações do ano e animais de fazenda.
- Trabalho forçado, fuga, sabotagem, salário, fome de NPC ou uma economia separada de estoque.
- Empregos simultâneos por pessoa, trocar de posto sem dispensar ou contratos para todas as profissões.
- Nova versão de save, salvo se a implementação realmente exigir um estado persistente que não caiba no modelo atual.

## Tarefas

### Documentação

- [x] Registrar o Update 0.10 estável e seu resultado de deploy.
- [x] Publicar este plano em `master` antes de começar a produção.
- [x] Atualizar o grafo do Brain após a mudança documental.

### Produção

- [x] Generalizar o alvo de trabalho validado para permitir `farmer → farm_plot` mantendo `blacksmith → smelter`.
- [x] Implementar atribuição e dispensa do fazendeiro por `P`, com validação social, alcance e posição acessível.
- [x] Direcionar o fazendeiro até o canteiro durante o expediente e impedir produção fora do posto.
- [x] Automatizar plantio e colheita usando os mesmos itens e quantidades do ciclo manual.
- [x] Apresentar a associação e o estado atual no HUD.

### Verificação local

- [x] Testar ausência de contrato antes de pedido/relação concluídos e contratação válida depois deles.
- [x] Testar canteiro ausente, fora do alcance, ocupado e sem posição de trabalho acessível.
- [x] Testar chegada ao posto, bloqueio fora de expediente e interrupção por ameaça/abrigo/hostilidade.
- [x] Testar plantio com e sem semente, crescimento, uma colheita por maturação e renovação exata dos itens.
- [x] Testar dispensa, desmontagem, save/load e coexistência com o contrato do ferreiro.
- [x] Rodar Graphify, importação Godot, suíte de gameplay e smoke local.

### Verificação e entrega

- [x] Fazer o segundo push do update em `master` e confirmar Actions verde para smoke, Android, Web, Windows, uploads e Pages (código `259dd23`, run #35).
- [x] Só iniciar o próximo pacote após o update ficar estável.

## Critérios de saída

- O fazendeiro só aceita um posto válido após o pedido e a relação exigidos; operações inválidas não mudam inventário nem contrato.
- O trabalhador chega a um único canteiro e não produz durante descanso, deslocamento, abrigo, ameaça ou hostilidade.
- A automação reproduz exatamente o ciclo manual: uma semente consumida para plantar; duas comidas e uma semente por colheita madura.
- Desmontar o canteiro libera o contrato sem apagar o morador; salvar e carregar preserva canteiro, lavoura e associação.
- A versão do save só muda se os testes demonstrarem que é necessária.
- A importação, gameplay, smoke e Actions passam, incluindo Android, Web, Windows e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.10, código `f1fa819`, Actions run #33 verde.
- **Push documental:** `709c8fe` em `master`; Actions run #34 verde.
- **Push de código:** `259dd23` em `master`.
- **Actions do código:** run #35 verde; smoke, Android, Web, Windows, uploads e Pages concluídos.
- **Verificação local:** importação Godot, suíte de gameplay, smoke e Graphify passaram antes do push.
- **Resultado:** Update 0.11 estável; o fazendeiro coopera em um canteiro acessível durante o expediente e preserva a compatibilidade com save v10.
