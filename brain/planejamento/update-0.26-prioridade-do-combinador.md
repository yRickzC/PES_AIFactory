# Update 0.26 — Prioridade no combinador

## Origem e objetivo

Proposta do assistente para continuar a linha de logística após o filtro do distribuidor 0.25. O combinador do 0.23 deixou prioridade configurável fora do escopo para primeiro entregar a alternância simples; agora o jogador pode favorecer uma linha importante e voltar ao modo justo quando quiser.

O recurso deve melhorar controle de fluxo sem adicionar item, receita, construção ou sistema de sinais. A prioridade é opcional; alternância permanece o padrão.

## Escopo fechado

- Configurar o combinador `belt_merger` existente, sem alterar custo, tamanho ou geometria.
- Usar `E` perto do combinador para ciclar entre **alternância**, **prioridade à entrada esquerda** e **prioridade à entrada direita**.
- “Esquerda” e “direita” são relativas à direção da saída frontal do combinador; girá-lo gira as duas entradas e suas prioridades junto.
- Em modo prioritário, aceitar primeiro o item da entrada escolhida quando a esteira estiver alinhada, carregada com item reconhecido e o buffer do combinador estiver livre.
- Se a entrada escolhida estiver ausente, vazia, desalinhada ou tiver carga desconhecida, tentar a outra entrada válida. Nunca tirar da esteira uma carga rejeitada.
- Se as duas entradas válidas tiverem carga quando o buffer ficar livre, escolher a entrada prioritária. A linha secundária aguarda sem perder itens.
- Preservar o buffer unitário, a saída frontal, o bloqueio sem perdas e as regras atuais de entrada e saída.
- No modo alternado, manter exatamente o comportamento do Update 0.23 e continuar usando `merger_next_input`.
- Não alterar `merger_next_input` em modo prioritário; ao voltar para alternância, retomar a preferência já salva.
- Mostrar no estado da fábrica se o combinador alterna, prioriza a esquerda ou prioriza a direita.
- Persistir `merger_input_priority` em save v21. Saves v20 ou anteriores iniciam em alternância, preservando `merger_next_input`, carga do combinador, splitter filtrado e demais buffers.

## Interação e arbitragem

- A configuração usa o alcance local de `E` já aplicado a outros edifícios. Entre alvos interativos próximos, o mais perto recebe a ação.
- O ciclo é determinístico: alternância → esquerda → direita → alternância.
- Prioridade favorece uma entrada somente enquanto houver carga válida nela; uma entrada prioritária sem carga pronta não impede que a outra continue produzindo.
- Prioridade fixa pode atrasar indefinidamente a linha secundária se a escolhida permanecer sempre abastecida. O modo alternado continua disponível e é o padrão; o HUD e o estado da fábrica devem deixar o modo ativo claro.
- O próximo modo afeta apenas qual entrada será aceita quando o buffer estiver livre. Uma carga já retida continua seguindo para a saída frontal normal.
- Não adicionar configuração de prioridade ao distribuidor, sinais de circuito ou prioridade para fluidos neste pacote.

## Fora deste pacote

- Mais de dois níveis de prioridade, tempos de rajada ou garantias de vazão mínima para a entrada secundária.
- Novas construções, receitas, itens, custos, materiais gráficos ou áudio gerado.
- Mudança no buffer unitário, no bloqueio de entradas ou na direção de saída do combinador.

## Tarefas

### Documentação

- [x] Registrar origem como proposta do assistente, controles, semântica, risco de espera e migração.
- [x] Fazer o primeiro push documental `f8bb8f2`; Actions run #66 passou antes de começar o código.
- [x] Registrar estável o Update 0.25: código `a095457`, Actions run #65 verde.

### Produção

- [x] Adicionar modo de prioridade ao estado do combinador e inicializar edifícios novos em alternância.
- [x] Ciclar os três modos com `E` perto do combinador sem interferir com o alvo interativo mais próximo.
- [x] Respeitar prioridades esquerda/direita após rotação, usando entradas válidas e alinhadas.
- [x] Fazer fallback para a outra entrada quando a escolhida não puder fornecer item; reter cargas inválidas.
- [x] Manter alternância, buffer, saída e preferência `merger_next_input` compatíveis com o 0.23.
- [x] Mostrar o modo atual no estado da fábrica e no HUD.
- [x] Salvar `merger_input_priority` em v21 e carregar saves v20 ou anteriores em modo alternado.

### Verificação e entrega

- [x] Testar ciclo de modos, alcance e escolha do alvo `E` mais próximo.
- [x] Testar alternância idêntica à atual, prioridade de cada entrada, entrada prioritária indisponível e fallback sem perda.
- [x] Testar a orientação do combinador nas quatro direções, buffer ocupado, saída frontal bloqueada e retomada.
- [x] Testar persistência v21, migração v20 com `merger_next_input` preservado e os demais estados da fábrica.
- [x] Rodar Graphify, gameplay, smoke e `git diff --check` localmente.
- [x] Fazer o segundo push do código `f1a88d6` e confirmar Actions run #67 verde para gameplay, Android, Web, Windows, uploads e Pages.

## Critérios de saída

- [x] Alternância começa como padrão e mantém a sequência e o estado anteriores.
- [x] Em modo prioritário, uma entrada válida escolhida ganha quando ambas têm carga, sem apagar ou descartar a secundária.
- [x] Entrada prioritária ausente, vazia, desalinhada ou inválida permite fallback para a outra entrada válida.
- [x] Rotação muda as posições físicas e preserva o significado esquerda/direita relativo à saída.
- [x] Save v21 preserva o modo; save v20 migra para alternância e conserva a preferência e os buffers antigos.
- [x] Os pushes documental e de código terminam verdes no Actions, incluindo os exports e o deploy Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.25, código `a095457`, Actions run #65 verde.
- **Push documental:** `f8bb8f2`, Actions run #66 verde para gameplay, exports Android/Web/Windows, uploads e Pages.
- **Verificação local:** `tests/verify_game.gd`, smoke headless, Graphify e `git diff --check` passaram.
- **Push de código:** `f1a88d6`, branch `master`.
- **Actions do código:** run #67 verde em gameplay, exports Android/Web/Windows, uploads e deploy Pages.
- **Status:** estável.
