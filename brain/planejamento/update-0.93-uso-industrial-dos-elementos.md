# Update 0.93 — Usos industriais dos elementos

## Origem e auditoria

**Visão do usuário:** usar todos os elementos da tabela periódica, evitar itens sem destino e manter a complexidade na logística, com rotas equivalentes de recursos.

O 0.90 tornou os 118 produtos aceitos pela análise espectral e conectou `spectral_data` à matriz da nave. Ainda falta distinguir os quatro grupos de origem no fluxo industrial e dar um uso concreto a cada rota sem multiplicar receitas por 118.

## Objetivo

Adicionar um modo de refino compartilhado que lê a origem do produto periódico e gera um material funcional. Cada saída precisa chegar a um consumidor do jogo por inventário, correia ou depósito.

## Rotas periódicas

Usar os grupos já registrados no catálogo: 68 minerais, 14 voláteis, 10 radioativos e 26 anomalias. O modo recebe **uma barra processada**, não minério cru, e produz uma unidade:

| Origem do produto | Saída do refino | Uso existente ou ligado neste pacote |
| --- | --- | --- |
| Mineral | `structural_alloy` | Construção de casco modular da nave, junto dos materiais estruturais atuais |
| Volátil | `refined_fuel` | Gerador, veículo e tanque da nave pelos fluxos de combustível atuais |
| Radioativo | `isotope_cell` | Gerador elétrico, com carga equivalente à do lingote de urânio; funciona no abastecimento manual e pela correia |
| Anomalia | `resonance_lattice` | Scanner orbital existente |

As rotas antigas continuam disponíveis. A análise espectral do 0.90 continua aceitando todos os produtos e produzindo `spectral_data`; o modo novo oferece o refino pela origem para criar escolhas logísticas.

## Decisões de implementação

- Selecionar um modo `Refino periódico` na fundidora. Se o buffer tiver entradas mistas, escolher deterministicamente o primeiro produto processado elegível e mostrar a saída correspondente no rótulo/preview da fundidora.
- Gerar as quatro rotas pelos campos `source` e `product_id` do catálogo. Não manter listas manuais de 118 IDs, nem consumir minério cru nesse modo.
- `structural_alloy` passa a ser exigido na construção de casco novo, sem invalidar cascos já presentes em saves.
- `isotope_cell` abastece geradores por interação e por correia, incluindo buffers de gerador e validação de capacidade. O combustível não pode perder carga se o gerador estiver cheio.
- `resonance_lattice` passa a ser exigida na construção de scanner orbital novo. Scanners existentes e os dados espectrais continuam válidos.
- `refined_fuel` e `spectral_data` mantêm seus fluxos, preços e nomes atuais; a nova entrada de combustível não substitui urânio bruto nem altera receitas antigas.
- Adicionar só os três itens novos ao inventário, depósitos, tradução, ícones pixel art de 16×16 e save v57. Saves v56 iniciam esses estoques em zero; buffers, receitas e itens desconhecidos continuam preservados.
- Respeitar o limite de 400 linhas por arquivo GDScript; extrair dados/mapeamento para helper quando necessário.

## Tarefas

### Documentação

- Registrar o mapeamento por grupo e o uso final de cada saída.
- Planejar a migração v56→v57 antes de alterar código.
- Atualizar o roteiro, tarefas e Brain; enviar o push documental antes da implementação.

### Produção

- Implementar e nomear o modo de refino periódico sem quebrar automático, análise espectral ou ligas atuais.
- Produzir `structural_alloy`, `refined_fuel`, `isotope_cell` ou `spectral_data` conforme a origem da barra.
- Ligar a liga ao casco, a célula isotópica ao abastecimento manual e por correia do gerador, e a malha ao scanner orbital.
- Persistir os novos itens em mochila, depósitos e save v57; migrar v56 com estoques neutros.
- Mostrar modo, entrada e saída no painel da fundidora e representar as duas peças novas com ícones legíveis.

### Verificação e entrega

- Conferir os 118 registros: cada um deve pertencer a uma das quatro origens, ter produto processado e resolver para uma saída.
- Rodar uma produção real de cada origem e verificar consumo da barra e saída correta.
- Testar barra processada em inventário, correia e depósito; verificar que minério cru é recusado pelo novo modo.
- Construir casco novo com liga estrutural; alimentar gerador com célula isotópica manualmente e por correia; confirmar recusa segura quando falta capacidade.
- Garantir que as rotas antigas de combustível, ligas e análise espectral permaneçam válidas.
- Testar save v57 e migração v56, mantendo nave, inventário, depósitos, buffers e outros sistemas.
- Passar suíte completa, smoke, exports Android/Web/Windows e Pages antes de avançar.

## Fora deste pacote

- Criar uma receita única para cada elemento ou cadeias profundas de dezenas de etapas.
- Adicionar mais elementos ou mudar as quatro classes do catálogo.
- Remover a análise espectral do 0.90 ou alterar preços e fontes de minério existentes.
- Declarar a 1.0 sem auditar os outros requisitos ainda abertos.

## Critérios de saída

- Os 118 produtos periódicos têm uma rota de refino funcional e determinística por grupo.
- Cada saída tem consumidor real: casco, gerador/combustível atual ou scanner orbital; a análise espectral antiga continua produzindo a matriz da nave.
- Correias e depósitos transportam as novas peças e o modo não consome materiais em caso de falha.
- Saves v57 carregam; saves v56 migram com novos estoques zerados e sem perda de estado anterior.
- A suíte, os exports e a publicação Pages passam.

## Estado

Implementado localmente: as quatro classes têm rotas de refino; combustível, casco, gerador e scanner consomem os novos materiais; correias e depósitos os transportam; sprites 16×16 e save v57 foram adicionados. A suíte completa local passou, inclusive as regressões de inventário arrastável, crafting separado e seis slots de equipamento. A validação de Android, Web, Windows e Pages na Actions ainda precisa passar antes de declarar o pacote estável. O plano foi publicado antes do código em `3257af3`.
