# Update 0.19 — Montadora de circuitos

## Origem e decisão

- O usuário quer uma fábrica com logística interessante, receitas úteis e etapas que não cresçam até exigir dezenas de itens intermediários.
- O jogo já fabrica manualmente um circuito com dois fios de cobre e uma placa de ferro. Os Updates 0.17 e 0.18 já levam placas a uma estiradora e fios à esteira.
- **Proposta do assistente:** adicionar uma montadora para automatizar exatamente essa receita. Circuitos continuam disponíveis pelo craft manual, e o produto da máquina entra no inventário para alimentar construções já existentes.

## Objetivo

Permitir uma linha automática de componentes básicos: esteiras alimentam dois fios e uma placa de ferro à montadora, que os transforma em um circuito.

## Escopo fechado

### Entrada e montagem

- Adicionar `circuit_assembler`, selecionada por `F9`, com custo de duas placas de ferro e um circuito.
- A máquina aceita esteiras que apontam para ela. Itens podem chegar de uma ou mais direções; não é necessário sincronizar as correias.
- O buffer aceita no máximo dois `copper_wire` e uma `iron_plate`. Qualquer outro item, ou unidade além da capacidade, permanece na esteira sem ser consumido.
- Quando a receita estiver completa, processar por 1,5 segundo e adicionar exatamente um circuito ao inventário.
- Manter os ingredientes no buffer até o término do ciclo; salvar durante a montagem conserva tanto a receita quanto o progresso.
- O circuito continua podendo ser fabricado manualmente com `C`, mesmo sem montadora.

### Save e remoção

- Persistir `input_buffer` e o temporizador da máquina no formato v15.
- Ao carregar save v14, uma montadora recém-encontrada começa com buffer vazio; preservar todos os outros campos e edifícios.
- Ao desmontar a montadora, devolver os fios e a placa guardados no buffer ao inventário.

### Interface

- Exibir nome, custo, seleção F9 e estado: aguardando ingredientes ou montando circuito.
- Usar a forma geométrica já adotada; sem geração de imagem ou áudio.

## Fora do escopo

- Saída de circuitos por esteira, melhorias de velocidade ou consumo de energia.
- Novas placas, fios, ligas, circuitos ou outras receitas.
- Divisores, filtros, braços mecânicos ou múltiplas receitas configuráveis.
- Substituir o craft manual `C` ou a função atual dos circuitos.

## Tarefas

### Documentação

- [x] Registrar o Update 0.18 estável (`acec947`, Actions run #51).
- [x] Definir receita, capacidades do buffer, montagem, fallback manual e migração.
- [ ] Fazer o primeiro push desta versão apenas com documentação e confirmar Actions verde.

### Produção

- [ ] Adicionar a montadora, custo, nome, desenho, estado e atalho F9.
- [ ] Aceitar fios e placas pela esteira até os limites da receita, sem consumir itens incompatíveis.
- [ ] Montar um circuito em 1,5 segundo e manter o craft manual.
- [ ] Persistir `input_buffer` em v15 e migrar save v14 com buffer vazio.
- [ ] Devolver ingredientes guardados ao desmontar a máquina.

### Verificação e entrega

- [ ] Testar alimentação em ordens diferentes, capacidade cheia e item incompatível.
- [ ] Testar montagem de um circuito e confirmar que a receita consome dois fios e uma placa.
- [ ] Testar save v14 e save/load v15 durante um ciclo de montagem.
- [ ] Testar desmontagem antes da receita ser concluída e craft manual `C`.
- [ ] Rodar Graphify, gameplay e smoke local.
- [ ] Fazer o segundo push de código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages.

## Critérios de saída

- Cada circuito automático consome exatamente dois fios e uma placa de ferro.
- A entrada aceita os componentes na ordem em que chegam e nunca descarta carga excedente ou incompatível.
- Save/load retoma o buffer e o ciclo de 1,5 segundo; save v14 migra com buffer vazio.
- Desmontar a máquina devolve todos os ingredientes armazenados.
- O jogador ainda pode fabricar circuito manualmente.
- O update só fica estável depois do gameplay local e do workflow completo de Android, Web, Windows e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.18, plano `d7f078c` (Actions run #50) e código `acec947` (run #51) verdes.
- **Push documental:** pendente.
- **Verificação local:** pendente.
- **Push de código:** pendente.
- **Actions do código:** pendente.
