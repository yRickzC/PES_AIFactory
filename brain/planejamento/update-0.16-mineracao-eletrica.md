# Update 0.16 — Mineração elétrica de superfície

## Origem e decisão

- O usuário marcou a indústria como a primeira área a aprofundar.
- Os Updates 0.14–0.15 criaram gerador, postes, consumo elétrico no petróleo e abastecimento automático por esteira. Ainda falta uma aplicação que conecte diretamente energia, depósito mineral e fluxo de minério.
- **Proposta do assistente:** adicionar uma perfuradora elétrica especializada, sem retirar a utilidade das perfuradoras mecânicas que continuam operando sem energia.

## Objetivo

Dar ao jogador uma escolha industrial visível: montar uma rede curta de energia para extrair minério de superfície mais rápido, ou continuar usando perfuradoras mecânicas sem combustível nem rede elétrica.

## Escopo fechado

### Perfuradora elétrica

- Adicionar a construção `electric_drill`, com custo de 3 placas de ferro e 2 circuitos.
- A máquina trabalha apenas em depósitos minerais de superfície aceitos pelas perfuradoras atuais. Não extrai petróleo, não minera cavernas e não altera a reserva compartilhada com o subterrâneo.
- A máquina exige energia alocada pela rede existente e uma esteira vazia na direção configurada. A produção transfere uma unidade do minério para essa esteira.
- Um ciclo completo leva 0,55 segundo. Uma esteira continua limitada ao ritmo já implementado, então aumentar a velocidade do minerador não contorna gargalos de transporte.
- Sem energia, sem depósito válido, sem esteira ou com a esteira ocupada, não remove recurso. O progresso fica limitado a um ciclo e continua quando as condições voltam.
- A perfuradora simples e a avançada permanecem mecânicas e mantêm sua velocidade e comportamento atuais.

### Rede e apresentação

- Incluir `electric_drill` entre os consumidores da rede. Cada gerador conserva a capacidade atual de dois consumidores; o critério row-major já usado define uma alocação repetível quando há demanda acima da capacidade.
- Reutilizar o resumo de energia existente para indicar a máquina sem energia. Não criar controles ou telas novos neste update.
- Reutilizar desenho e animações atuais. Não gerar imagem ou som.

### Save e compatibilidade

- Reusar `direction`, `timer` e `cargo` do estado genérico da construção.
- Não adicionar campos nem alterar o número de save v13. Saves antigos não ganham perfuradoras novas automaticamente.
- Ao salvar/carregar uma máquina parada ou com progresso parcial, preservar posição, direção, progresso e carga da esteira sem duplicar minério.

## Fora do escopo

- Tornar as perfuradoras existentes dependentes de energia.
- Eletrificar esteiras, fundição, agricultura, veículos ou postos de NPC.
- Baterias, redes com perda, novas fontes energéticas, novos minérios ou receitas.
- Pesquisa tecnológica, prioridade manual de consumidores ou automação subterrânea.
- Ajustes na química completa ou no catálogo de 118 elementos.

## Tarefas

### Documentação

- [x] Registrar o Update 0.15 estável (`9825601`, Actions run #44).
- [x] Definir a primeira aplicação elétrica diretamente ligada à mineração.
- [x] Fazer o primeiro push desta versão apenas com documentação (`95f96c9`, Actions run #45 verde).

### Produção

- [x] Adicionar a receita/custo e apresentação da perfuradora elétrica no menu de construções.
- [x] Integrar a máquina à alocação determinística de consumidores elétricos.
- [x] Produzir minério apenas com energia, depósito válido e saída disponível.
- [x] Limitar e preservar o progresso quando faltar energia ou espaço na esteira.
- [x] Manter o comportamento das perfuradoras mecânicas sem regressões.

### Verificação e entrega

- [x] Testar extração alimentada e transferência para esteira.
- [x] Testar estado sem energia, depósito esgotado, sem esteira e saída bloqueada sem reduzir a reserva.
- [x] Testar prioridade repetível com três consumidores e capacidade de dois.
- [x] Testar save/load v13 com a máquina e uma unidade em trânsito.
- [x] Rodar Graphify, gameplay e smoke local.
- [x] Fazer o segundo push de código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages (feature `69c3de1`, run #46; correção do estado `288edf0`, run #47).

## Critérios de saída

- Uma perfuradora elétrica conectada e alimentada reduz um depósito mineral e envia exatamente um minério pela esteira.
- Sem energia ou sem saída disponível, minério e progresso não se perdem.
- Perfuradoras mecânicas continuam funcionando sem energia.
- A rede mantém capacidade e prioridade determinística; uma demanda acima da capacidade aparece como sem energia.
- Save v13 preserva máquina, direção, progresso e carga sem migração de esquema.
- O update só fica estável depois do gameplay local e do workflow completo de Android, Web, Windows e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.15, plano/documentação `6d92b17` (Actions run #42), consolidação `6826e79` (run #43) e código `9825601` (run #44) verdes.
- **Push documental:** `95f96c9` (Actions run #45 verde para gameplay, exports Android/Web/Windows, uploads e Pages).
- **Verificação local:** Graphify, gameplay (`tests/verify_game.gd`) e smoke headless passaram em Godot 4.7.2.
- **Push de código:** feature `69c3de1`; correção de estado `288edf0`.
- **Actions do código:** runs #46 e #47 verdes para gameplay, exports Android/Web/Windows, uploads e Pages.
