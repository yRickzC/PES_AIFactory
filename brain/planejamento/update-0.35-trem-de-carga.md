# Update 0.35 — Trem de carga entre depósitos

## Objetivo

Criar uma forma de transportar produção automaticamente entre dois pontos físicos da fábrica, usando o sistema de correias e depósitos que já existe e mantendo o rastreador como opção de exploração.

## Origem e decisão de escopo

O usuário pediu trens, mas também pediu que cada transporte tivesse uma função e que um novo meio não tornasse o anterior inútil. A fábrica já pode colocar itens em depósitos locais, receber saídas de esteira e exportá-las por filtro ou ordem circular. O primeiro trem pode dar uma finalidade nova a esses buffers: coletar itens de um depósito e entregá-los a outro.

O inventário do jogador é global, então um trem que só carregasse o jogador ou funcionasse como decoração não resolveria uma necessidade. Este pacote exige que a carga viaje entre depósitos locais. A faixa inicial é deliberadamente pequena: uma locomotiva e uma linha reta entre dois depósitos.

## Escopo fechado

- Adicionar peças de `Trilho` selecionadas com `Shift+5`, ao custo de uma chapa de ferro e uma madeira por segmento.
- Adicionar uma locomotiva de carga selecionada com `Shift+6`, ao custo de quatro chapas de aço e dois circuitos. Usar desenho geométrico já existente; sem arte gerada.
- Construir uma rota contínua e reta horizontal ou vertical entre exatamente dois depósitos já colocados. Colocar a locomotiva em um trilho e orientar com `R` antes de construir; ela procura os dois terminais nos sentidos da rota. Trilho quebrado, curva, ramificação, terceiro depósito ou trilho ocupado rejeitam a construção sem consumir material.
- Fazer o trem percorrer a linha nos dois sentidos. O depósito na estação atual fornece até oito itens por viagem; o depósito de destino recebe a carga ao chegar. Cada item carrega e descarrega no ritmo de 0,65 s para que a transferência seja visível.
- Consumir uma unidade de combustível por trecho percorrido. `carbon_ore` abastece uma unidade de percurso; `refined_fuel` abastece três. A reserva comporta quatro unidades. `E` perto da locomotiva abastece a partir do inventário do jogador, dando prioridade ao combustível refinado. Sem combustível, o trem espera na estação e conserva carga e progresso.
- Usar a mesma configuração de filtro e preferência circular do depósito ao carregar, compartilhando o cursor de saída com a correia. Isso impede a carga de duplicar e permite que a esteira e o trem concorram pelo estoque sem starvation intencional.
- Ao descarregar, respeitar o limite existente de 20 itens do depósito. Se não houver espaço para a próxima carga, o trem espera na estação com os itens restantes; volta a andar quando uma esteira ou o jogador liberar espaço.
- Mostrar a estação atual, destino, carga, combustível e situação no HUD/status; desenhar o trem na posição correspondente ao progresso do trecho.
- Persistir trilhos, rota, carga, reserva, terminal atual, direção e tempo de movimento em save v27. Saves v26 ou anteriores começam sem trilhos nem trem.
- Preservar o rastreador: ele pode atravessar terreno não preparado e serve para explorar; o trem leva volumes de itens apenas por uma linha construída. Não alterar velocidade, combustível ou controle do rastreador.

## Fora deste pacote

- Trilhos curvos, cruzamentos, desvios, sinalização, mais de uma locomotiva ou descoberta automática de uma rede complexa.
- Vagões separados, comboios, estações construídas novas, passageiros e viagens de NPCs.
- Transporte entre planetas, contratação de maquinista ou produção de trens em foguetes.
- Recursos, itens, receitas, tipos de combustível ou assets novos.
- Remover depósitos, filtros, exportação por esteira, veículo terrestre, combustível refinado ou campos existentes do save.

## Tarefas

### Documentação

- [x] Ligar a ideia explícita de trens ao sistema atual de correias, depósitos e rastreador.
- [x] Enviar este plano para `master` e esperar o Actions verde antes do código (commit `39001ce`, run #84).

### Produção

- [x] Implementar trilhos e uma locomotiva com custos existentes, regras de orientação e validação de rota entre dois depósitos.
- [x] Implementar carga bidirecional até oito itens, respeitando filtro, cursor, capacidade e ritmo de transferência do depósito.
- [x] Implementar quatro unidades de reserva, abastecimento próximo com `E` e custo de uma unidade por trecho.
- [x] Desenhar e exibir status do trem sem gerar arte ou áudio.
- [x] Atualizar save para v27 e migrar v26 com estado vazio de trem.

### Verificação e entrega

- [x] Confirmar que uma rota reta válida liga dois depósitos e que rotas interrompidas, curvadas, ramificadas ou com terceiro depósito são rejeitadas sem custo.
- [x] Confirmar carga de até oito itens, filtro ativo, cursor circular compartilhado, depósito cheio, retorno bidirecional e concorrência com esteira sem duplicar nem perder itens.
- [x] Confirmar consumo de carbono e combustível refinado, limite de quatro unidades, espera sem combustível e retomada após `E`.
- [x] Confirmar movimentação visual e reconstrução de rota/carga/progresso/fuel ao salvar e carregar.
- [x] Confirmar saves v26 e funcionamento inalterado do rastreador e da logística atual.
- [x] Rodar gameplay, smoke headless, `graphify update .` e `git diff --check` localmente.
- [x] Fazer push de código e confirmar Actions verde para gameplay, exports Android/Web/Windows, uploads e Pages.

## Critérios de saída

- Um trem completa uma viagem entre dois depósitos reais e entrega os itens nos buffers de destino.
- A rota é fisicamente explícita, reta e limitada a dois terminais; falhas de layout não cobram recursos.
- Sem combustível ou espaço livre no destino, carga, estação e progresso continuam íntegros até a condição ser resolvida.
- A preferência do depósito e o caminho por correia continuam coerentes quando ambos disputam estoque.
- O rastreador conserva uma função distinta fora dos trilhos.
- Save v27 preserva a locomotiva e a linha; partidas v26 continuam carregando.
- O push documental e o push de código terminam verdes no Actions.

## Registro de execução

- **Estabilidade anterior:** Update 0.34, documentação `b1282d7`/Actions #82 e código `52e6786`/Actions #83 verdes.
- **Push documental:** commit `39001ce`, Actions run #84 verde antes de implementar.
- **Verificação local:** gameplay (`godot --headless --path . --script tests/verify_game.gd`), smoke (`godot --headless --path . --quit-after 2`), `graphify update .` e `git diff --check` aprovados.
- **Push de código:** commit `d6f4ca2` em `master`.
- **Actions do código:** run #85 verde em gameplay, exports Android/Web/Windows, uploads e deploy Pages.
- **Estabilidade:** Update 0.35 concluído; o próximo ciclo pode começar pela documentação.
