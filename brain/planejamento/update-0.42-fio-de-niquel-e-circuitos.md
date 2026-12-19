# Update 0.42 — Fio de níquel e receita alternativa de circuito

## Objetivo

Ampliar a equivalência de recursos na fábrica: níquel pode virar um fio condutor, e o circuito aceita cobre ou níquel como material condutor. Isso dá uma finalidade industrial direta ao minério de níquel e oferece uma rota útil quando os recursos de um planeta variam.

## Origem e decisões de escopo

- **Visão do usuário:** planetas podem oferecer minérios diferentes; materiais equivalentes devem permitir produzir itens industriais úteis. As cadeias devem ser legíveis, com a complexidade concentrada na logística.
- O catálogo do Update 0.40 já gera minério de níquel e o Update 0.41 já o usa na liga de nichrome; sua barra genérica existe no ciclo atual da fundidora.
- A estiradora transforma 1 placa de cobre em 2 fios de cobre como antes, e também transforma 1 barra de níquel em 2 fios de níquel.
- Um circuito exige 2 fios no total e 1 placa de ferro. Os fios podem ser de cobre, de níquel ou uma mistura; cada unidade conta como condutor equivalente.
- Não introduzir um prédio novo nem uma cadeia longa. Os dois caminhos usam a estiradora, a montadora, esteiras e buffers existentes.
- O item `nickel_wire` deve chegar ao fim da lista de tipos de armazenamento, sem deslocar os índices já salvos para a saída automática dos depósitos.
- A saída pendente da estiradora passa a guardar o tipo de fio. Em saves v32, a fila antiga sem campo de tipo é interpretada como `copper_wire`.
- A atualização continua no escopo do usuário antes da 1.0; não adicionar propostas próprias do assistente.

## Escopo fechado

- Fazer a estiradora aceitar `copper_plate` e a barra de níquel do catálogo, produzindo 2 fios do tipo correspondente.
- Permitir entrega unitária dos fios pela esteira, mantendo quantidade e tipo enquanto a saída estiver cheia; sem esteira, entregar as duas unidades ao inventário.
- Incluir `nickel_wire` no inventário, nomes localizados, armazenamento, filtros, esteiras, depósitos, trem e mercado.
- Atualizar a montadora para aceitar até 2 fios totais de cobre/níquel junto a 1 placa de ferro. Misturas são válidas; nenhuma unidade extra pode ser consumida.
- Atualizar a receita manual de circuito para aceitar os mesmos insumos e conservar a receita antiga de 2 fios de cobre.
- Persistir `wire_output_kind`, inventário e buffers na versão de save v33; migrar v32 sem perder instalações, estoques, carga de esteira ou progresso.
- Ao migrar uma estiradora v32 com fios pendentes, definir seu tipo como cobre. A ordem dos tipos existentes nos depósitos permanece estável.
- Exibir no HUD/status a receita e o tipo da fila de fios de forma curta.

## Fora deste pacote

- Fios de outros metais, novas máquinas, componentes eletrônicos adicionais ou outros níveis de circuito.
- Mudanças nos custos das construções existentes.
- Novas ideias do assistente antes de a visão do usuário chegar à 1.0 estável.

## Tarefas

### Documentação

- [x] Registrar a equivalência de condutores e atualizar o sistema de produção.
- [x] Atualizar o roadmap, tarefas e estado estável do Update 0.41.
- [x] Publicar este plano em `master` (`d082ab7`) e confirmar Actions #98 verde antes de alterar código.

### Produção

- [x] Processar barra de níquel em fios de níquel na estiradora, com saída tipada e sem perdas.
- [x] Permitir dois fios de cobre/níquel na montadora e no craft manual de circuito.
- [x] Integrar o novo fio ao inventário, mercado, filtros e logística existente.
- [x] Migrar saves v32 para v33 e preservar filas antigas de cobre.
- [x] Atualizar Graphify e revisar o diff.

### Verificação e entrega

- [x] Testar fio de níquel por inventário, esteira, depósito, filtro, trem e mercado.
- [x] Testar saída cheia, remoção da estiradora e persistência do tipo/quantidade pendente.
- [x] Testar circuitos com cobre, níquel e combinação dos dois, incluindo entrada/saída bloqueadas.
- [x] Testar receita manual com fios de níquel e ofertas de mercado.
- [x] Cobrir saves v33 e migração v32 sem perder estoque ou fábricas.
- [x] Rodar gameplay smoke e smoke de inicialização localmente.
- [x] Confirmar exports Android/Web/Windows e deploy Pages no Actions #99.
- [x] Fazer o segundo push de código em `master` e aguardar Actions verde.

## Critérios de saída

- Uma barra de níquel produz 2 fios de níquel na estiradora e os fios preservam o tipo em toda a logística.
- A montadora e a receita manual fazem circuito com 2 fios condutores no total e 1 placa de ferro, aceitando cobre/níquel em qualquer combinação.
- Buffers e filas nunca perdem itens ou tipos ao bloquear, salvar, carregar ou migrar.
- Saves v32 migram para v33 com as filas antigas reconhecidas como cobre.
- Gameplay, exports e deploy passam no GitHub Actions.

## Registro de execução

- **Push documental:** `d082ab7`.
- **Actions documental:** run #98 verde.
- **Verificação local:** gameplay smoke, inicialização headless, `git diff --check` e atualização Graphify passaram.
- **Push de código:** `8eafb16`.
- **Actions de código:** run #99 verde para gameplay, exports Android/Web/Windows e Pages.
