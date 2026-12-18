# Update 0.22 — Distribuidor de correias

## Origem e decisão

- A cadeia industrial atual já extrai, transforma, monta circuitos e os entrega a um depósito.
- **Proposta do assistente:** adicionar uma bifurcação física para o jogador organizar linhas e balancear duas saídas, aumentando a decisão logística sem alongar receitas.
- Este é um passo de protótipo para testar roteamento antes de filtros, várias entradas ou redes de carga maiores.

## Objetivo

Permitir que uma linha de esteira distribua itens alternadamente por duas saídas laterais e mantenha cada item quando as saídas estiverem bloqueadas.

## Escopo fechado

### Construção e orientação

- `F11` seleciona um distribuidor de um tile; custa duas placas de ferro e um circuito. `R` gira a direção.
- A direção aponta ao longo da entrada: uma esteira deve alimentar o distribuidor pela traseira e mover o item na direção da seta.
- As duas saídas ficam nos lados perpendiculares; cada esteira de saída deve apontar para longe do distribuidor.
- Desenhar entrada e ramificações com geometria simples; sem imagens ou áudio gerados.

### Roteamento e bloqueio

- Aceitar somente um item válido no buffer, usando famílias de itens que já existem no inventário.
- Alternar a saída preferida depois de cada entrega bem-sucedida quando os dois lados estiverem disponíveis.
- Se a saída preferida estiver ausente, apontada para o distribuidor ou ocupada, tentar a outra sem perder o item.
- Se as duas saídas não puderem receber carga, reter um item e deixar a esteira de entrada parada; ao liberar espaço, enviar a carga antes de aceitar outra.
- Exibir estado de espera por carga ou de saídas bloqueadas para ajudar o jogador a ler a linha.
- Ao desmontar, devolver a carga retida e a fração padrão dos materiais de construção.

### Save e migração

- Persistir `splitter_next_output` em save v18, limitando o valor às duas saídas.
- Um save v17 carrega com a primeira saída como preferência inicial, sem alterar correias, depósitos, buffers ou outros dados.

## Fora do escopo

- Filtros por tipo de item, configuração manual de prioridade, terceiro destino ou mais de uma entrada.
- Linhas múltiplas por tile, velocidade extra, divisão de fluidos ou receitas novas.
- Buffer maior que um item ou descarte automático no inventário quando as saídas bloqueiam.

## Tarefas

### Documentação

- [x] Registrar o Update 0.21 estável (`6ace460`, Actions run #57).
- [x] Definir a geometria T, custo, orientação, alternância, bloqueio, save v18 e migração v17.
- [x] Fazer o primeiro push desta versão apenas com documentação; commit `c6d96f6`, Actions run #58 verde.

### Produção

- [x] Adicionar seleção, custo, desenho e rotação do distribuidor.
- [x] Receber carga apenas pela entrada traseira alinhada e enviar pelas saídas laterais alinhadas.
- [x] Alternar saídas disponíveis, tentar a alternativa e reter a unidade quando ambas bloquearem.
- [x] Persistir a preferência em v18 e migrar v17 com preferência inicial válida.
- [x] Devolver a carga do buffer ao desmontar.

### Verificação e entrega

- [x] Testar colocação, custo, orientação, carga válida e recusa de entrada desalinhada.
- [x] Testar alternância entre os dois lados, fallback quando um lado bloqueia, retenção quando ambos bloqueiam e retomada sem perda.
- [x] Testar desmontagem, save/load v18 e migração v17 preservando os dados antigos.
- [x] Rodar Graphify, gameplay e smoke local.
- [x] Fazer o segundo push do código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages.

## Critérios de saída

- Uma entrada alinhada consegue distribuir em alternância por duas saídas alinhadas.
- Ausência ou bloqueio de uma saída não descarta carga; o outro lado é tentado.
- Quando ambas bloqueiam, o buffer guarda no máximo um item e a entrada continua no belt até haver espaço.
- Save v18 conserva a próxima preferência; save v17 migra sem corromper o estado existente.
- O Update 0.22 só fica estável depois do gameplay local e do workflow completo de exports e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.21, código `6ace460`, Actions run #57 verde.
- **Push documental:** `c6d96f6`, Actions run #58 verde.
- **Verificação local:** `godot --headless --path . --script tests/verify_game.gd` passou; `godot --headless --path . --quit-after 2` passou; `git diff --check` passa. `graphify update .` executado; sem mudança na topologia AST.
- **Push de código:** `c585ad8` em `master`.
- **Actions do código:** run #59 verde para gameplay, exports Android/Web/Windows e deploy Pages.
- **Estado:** estável; a suíte de gameplay e a inicialização headless passaram localmente.
