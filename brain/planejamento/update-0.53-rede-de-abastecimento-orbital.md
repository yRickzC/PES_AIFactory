# Update 0.53 — Rede de abastecimento orbital

## Objetivo

Dar origem visível ao combustível que o estaleiro orbital vende. Um cargueiro procedural transporta combustível refinado da refinaria do planeta inicial até `dry_orbit`; sua chegada repõe o estoque que o jogador pode comprar.

## Origem e escolhas de escopo

- O usuário pediu que cargas tenham origem, destino e motivo coerentes, que o combustível seja finito e que cargueiros atravessem o mundo como eventos orgânicos.
- O Update 0.52 estabeleceu um mercado orbital com estoque finito, mas esse estoque ainda se renovava por calendário sem mostrar quem o abastecia. Esta atualização liga as regras do mercado a uma remessa existente no universo.
- A origem usa a refinaria planetária já existente e o item `refined_fuel`; o destino usa o tanque de suprimento do Estaleiro em `dry_orbit`. Não há produção grátis de combustível no espaço.
- O cargueiro tem identidade, manifesto e rota determinísticos por seed: planeta inicial → estaleiro orbital → planeta inicial. A rota corresponde à ligação orbital direta já existente.
- O estoque inicial de mundos novos começa vazio. Cada chegada entrega quatro unidades, até o limite de oito. O saldo continua disponível ao atravessar dias; apenas a demanda diária do estaleiro por placas é renovada pelo calendário.
- Saves v40 preservam o saldo de combustível que já tinham e iniciam o controle da nova remessa no ciclo atual, sem conceder entregas retroativas. Save v41 guarda saldo e ciclo processado.
- A mudança de identificador Android para `com.yrickz.aifactory` entrou no Update 0.52; nomes públicos continuam `AIFactory` e `PES_AIFactory` continua identificando somente o repositório.

## Escopo fechado

- Gerar um cargueiro de combustível refinado cuja origem e destino tenham nomes e instalações que expliquem a carga.
- Calcular sua posição por seed e relógio do mundo, usando somente a rota orbital `home_orbit` ↔ `dry_orbit`.
- Mostrar rota, manifesto, corpo atual e previsão de chegada nas telas orbitais e do entreposto; manter o mapa sem marcadores de cargueiro em movimento.
- Adicionar quatro unidades ao estoque do entreposto somente na chegada do cargueiro, respeitando o limite de oito.
- Processar entregas perdidas entre saves/avanços de tempo uma única vez, sem duplicar entrega ao carregar.
- Preservar demanda diária de placas e saldo de combustível entre dias.
- Salvar estoque e ciclo de entrega em v41; migrar save v40 preservando combustível, navegação, histórico de cargas e saldo comprado.
- Não adicionar arte, áudio, fabricação de combustível no espaço ou combate de nave.

## Fora deste pacote

- Interceptar, abordar ou saquear cargueiros.
- Rotas próprias de jogador, contratos de entrega, múltiplas galáxias ou novos postos.
- Alterar a receita de refinaria e o fluxo de combustível nas fábricas terrestres.

## Regras de implementação

- Usar tempo do mundo para sincronizar a rota; não depender de frames ou de visitar a tela orbital.
- A entrega só acontece quando o cargueiro alcança `dry_orbit`, não quando parte da refinaria.
- O id da remessa/ciclo é determinístico e salvo como processado antes que uma nova entrega possa ocorrer.
- Ao avançar vários ciclos de uma vez, aplicar cada chegada uma única vez e limitar o saldo a oito.
- Reabrir uma mesma seed e ciclo deve produzir posição, manifesto e estoque iguais.
- Dividir scripts e testes em arquivos com até 400 linhas.

## Tarefas

### Documentação

- [x] Registrar a ligação entre refinaria existente, cargueiro, estoque do entreposto e abastecimento da nave.
- [x] Publicar o plano em `master` antes de alterar o código.

### Produção

- [x] Criar a remessa seedada de combustível da órbita do planeta ao estaleiro.
- [x] Mostrar origem, destino, manifesto, corpo atual e previsão de chegada em telas orbital e do entreposto; manter o mapa sem marcadores de cargueiro em movimento.
- [x] Abastecer o estoque somente quando o cargueiro chegar e limitar o total a oito unidades.
- [x] Manter estoque entre dias e continuar renovando a demanda diária de placas.
- [x] Salvar estado em v41 e migrar v40 sem perder saldos, rota, nave ou histórico.
- [x] Manter os arquivos GDScript abaixo de 400 linhas.

### Verificação e entrega

- [x] Testar determinismo de posição, manifesto, calendário e conexão das órbitas.
- [x] Testar entrega única ao chegar, falta de estoque antes da chegada, limite máximo e ciclos de tempo ignorados.
- [x] Testar que o estoque persiste ao passar o dia enquanto a demanda de placas reseta.
- [x] Testar save v41, migração v40 e abertura das telas touch/desktop.
- [x] Rodar importação, gameplay smoke, inicialização headless e `graphify update .`.
- [ ] Fazer push do código em `master`; aguardar gameplay, exports Android/Web/Windows e Pages verdes.

## Critérios de saída

- O combustível exibido como estoque tem uma origem e uma viagem visíveis.
- Apenas uma chegada física por ciclo adiciona quatro unidades, sem passar de oito ou duplicar após load.
- Comprar combustível diminui o saldo recebido; passar um dia não recria o estoque.
- A demanda de placas ainda se renova por dia e o save preserva ambos os sistemas.
- Save v40 migra sem perder o saldo anterior; v41 restaura o estado e o cargueiro sem reentregas.
- Os testes locais e os exports Android/Web/Windows/Pages passam.
