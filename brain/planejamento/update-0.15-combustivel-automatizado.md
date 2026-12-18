# Update 0.15 — Combustível em esteira e gerador automático

## Origem e decisão

- O Update 0.13 criou petróleo, refino e combustível refinado; o Update 0.14 usa esse combustível na rede elétrica, mas ainda exige carregar o gerador pelo inventário.
- A visão da fábrica pede que layout e logística deem utilidade às receitas. Conectar a refinaria e o gerador com a esteira existente fecha um circuito industrial sem adicionar uma cadeia longa de subprodutos.
- A refinaria já tem direção de construção e os saves já persistem direção, progresso, carga de esteira e carga do gerador. A primeira automação não precisa criar item, máquina, recurso ou campo novo.

## Objetivo

Levar combustível refinado da refinaria ao gerador por esteiras, preservando a saída no inventário quando o jogador não montar essa rota e mantendo toda carga bloqueada recuperável.

## Escopo fechado

### Saída da refinaria

- Quando uma esteira estiver na célula indicada pela direção da refinaria, a refinaria coloca nela uma unidade de combustível refinado quando terminar o lote.
- Sem esteira naquela saída, o comportamento atual permanece: o combustível vai para o inventário.
- Uma esteira de saída ocupada reserva o produto e bloqueia o lote. A refinaria conserva petróleo, inventário e o timer completo; quando o espaço abre, conclui exatamente um lote.
- A refinaria não envia o mesmo produto ao inventário e à esteira, nem consome petróleo antes de garantir um destino.

### Esteira e entrada do gerador

- Uma esteira direcionada para um gerador pode entregar `carbon_ore` (+1 carga) ou `refined_fuel` (+3 cargas). Outros itens não são aceitos pelo gerador.
- A carga só sai da esteira se o gerador puder armazenar todo o valor do item. A unidade de combustível refinado espera se houver menos de 3 espaços livres; o carbono espera se o buffer estiver cheio.
- Esteiras bloqueadas conservam item e timer de transporte. Quando o buffer libera espaço, o fluxo retoma sem duplicação ou perda.
- Se mais de uma esteira chegar ao gerador ao mesmo tempo, a transferência usa uma ordem estável por célula da esteira.
- Combustível transferido começa a alimentar a rede no próximo ciclo de atualização. O gerador continua com capacidade 2, buffer 6 e consumo de uma carga por minuto quando alimenta consumidores.
- O jogador ainda pode abastecer manualmente com `E`. Combustível refinado no inventário mantém utilidade para o rastreador.

### Dados, interface e compatibilidade

- `R` escolhe para qual lado a refinaria tenta entregar o produto. Esteiras mantêm direção, aparência e velocidade existentes.
- O HUD apresenta o estado de saída da refinaria e do combustível no gerador por meio dos indicadores e estoques atuais.
- Não introduzir novo campo de save; direção, timer, carga da esteira, buffer e carga do gerador já são persistidos em save v13.
- Não gerar imagens ou sons. Reutilizar os desenhos geométricos e feedback atuais.

## Fora do escopo

- Distribuidores, divisores, filtros, braços mecânicos, depósitos sólidos ou prioridade configurável.
- Transporte automático de petróleo bruto por esteira, novos fluidos, pressão, ramificações ou subprodutos químicos.
- Abastecer veículos pela esteira ou retirar carga do gerador para o inventário.
- Eletrificar mineração, fundição, cultivo, aldeia ou veículo.
- Baterias, perdas de energia, novas receitas ou campos de save.

## Tarefas

### Documentação

- [x] Registrar o Update 0.14 estável (`fa3d29f`/run #40 e `9fded5c`/run #41).
- [x] Fechar o caminho de saída, bloqueio sem perda, aceitação no gerador, ordem estável e compatibilidade v13.
- [x] Fazer o primeiro push desta versão apenas com documentação (`6d92b17`, Actions run #42 verde).
- [x] Consolidar os novos pontos da visão e corrigir o estado do Brain no push documental `6826e79` (Actions run #43 verde).

### Produção

- [x] Direcionar combustível da refinaria à esteira quando ela estiver à frente, mantendo saída no inventário sem esteira.
- [x] Bloquear o lote sem consumir petróleo quando a esteira de saída estiver cheia.
- [x] Consumir carbono/combustível refinado entregue ao gerador só quando a carga completa couber no buffer.
- [x] Manter o transporte pausado e retomável, sem duplicar ou perder combustível.
- [x] Mostrar bloqueio de saída e carga do gerador em estados legíveis.

### Verificação e entrega

- [x] Testar saída pelo inventário e pela esteira direcionada.
- [x] Testar bloqueio do produto com petróleo e timer preservados.
- [x] Testar carga automática com carbono e combustível refinado, buffer insuficiente e retomada.
- [x] Testar duas esteiras concorrentes e ordem estável de aceitação.
- [x] Salvar/carregar com carga na esteira, refinaria bloqueada e gerador parcialmente abastecido sem duplicação; manter v13.
- [x] Rodar Graphify, gameplay e smoke local.
- [x] Fazer o segundo push de código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages (`9825601`, run #44).

## Critérios de saída

- Uma rota bomba → tubo → tanque → refinaria → esteira → gerador consegue alimentar sua própria rede depois do abastecimento inicial.
- Sem esteira na saída da refinaria, combustível refinado continua indo ao inventário para uso manual.
- Uma esteira ou um gerador sem capacidade mantém o recurso no lugar anterior até conseguir transferi-lo.
- Carbono e combustível refinado acrescentam respectivamente 1 e 3 unidades de carga, sem exceder o buffer de 6.
- Save v13 preserva direção, progresso, carga bloqueada e carga do gerador sem alteração de esquema.
- O update só fica estável depois do teste local e do workflow completo de Android, Web, Windows e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.14, documentação `fa3d29f` (Actions run #40) e código `9fded5c` (Actions run #41) verdes.
- **Push documental:** plano `6d92b17` (Actions run #42); consolidação da visão `6826e79` (run #43); ambos verdes.
- **Verificação local:** Graphify, gameplay (`tests/verify_game.gd`) e smoke headless passaram em Godot 4.7.2.
- **Push de código:** `9825601`.
- **Actions do código:** run #44 verde para gameplay, exports Android/Web/Windows, uploads e Pages.
