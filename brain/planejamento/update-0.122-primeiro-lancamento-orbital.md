# Update 0.122 — Do circuito ao primeiro lançamento orbital

## Origem

O 0.121 provou a primeira cadeia eletrônica a partir de inventário vazio. A visão do usuário descreve foguetes, indústria espacial e uma passagem clara do jogo no planeta para a exploração orbital. A matriz 1.0 ainda não demonstra a rota industrial completa até o primeiro lançamento.

## Objetivo

Provar uma partida nova, sem atalhos de teste, que coleta e processa os recursos do próprio mundo, constrói a plataforma orbital e lança o satélite de levantamento já definido pelo jogo.

## Escopo do jogador

1. Começar com inventário, equipamentos e fábrica vazios.
2. Construir sobre a rota real de cobre, ferro e circuito dos updates 0.120–0.121.
3. Localizar e extrair silício, alumínio, ferro, carbono e petróleo do mundo gerado para o seed do teste.
4. Produzir aço, placas de alumínio, wafers de silício, circuitos e combustível refinado com as máquinas e receitas existentes.
5. Construir a plataforma orbital e lançar o satélite usando os custos existentes, sem inserir itens no inventário, reduzir custos ou chamar diretamente a função de lançamento no teste.
6. Salvar e carregar a partida antes e depois do lançamento, preservando recursos, fábrica e desbloqueio sem duplicar consumo.
7. Confirmar que o levantamento libera a visão orbital e abre a próxima etapa de expansão.

## Decisões

- Tratar essa rota como a progressão industrial pré-espaço. A nave modular e a exploração de vários corpos continuam em pacotes posteriores se ainda faltar prova ponta a ponta.
- Usar o seed como única fonte de repetibilidade. Coleta, mineração, fabricação, construção e lançamento precisam seguir as ações normais do jogo.
- Manter custos de aço, circuito, alumínio, wafer e combustível. Se a partida ficar bloqueada, corrigir a disponibilidade/legibilidade das fontes em vez de baratear o foguete sem motivo de design.
- Manter combustível finito e feedback claro para recursos ausentes, máquinas sem insumo e materiais de receita incompatíveis.
- Não acrescentar tutorial obrigatório, história, multiplayer, imagem ou áudio.

## Verificação e entrega

- [ ] Demonstrar o inventário vazio e nenhuma máquina inicial, sem alterações de estado pelo teste.
- [ ] Coletar e minerar recursos de verdade no mundo do seed e produzir a cadeia de cobre/ferro/circuito.
- [ ] Produzir aço, alumínio, silício e combustível por fontes e máquinas existentes.
- [ ] Construir a plataforma e lançar o satélite pelo fluxo de interação normal; validar todos os custos e consumo único.
- [ ] Salvar/recarregar antes e depois do lançamento e conferir persistência do mundo, da produção e da visão orbital.
- [ ] Rodar a suíte, atualizar Graphify, passar Actions com smoke, Android/Web/Windows e Pages.
- [ ] Inspecionar a publicação em desktop e em telas touch; corrigir texto ou controles que fiquem ilegíveis.

## Critério para passar

Uma partida limpa alcança o primeiro levantamento orbital pela coleta, fábrica, logística e interação do próprio jogo. Nenhum recurso avançado é concedido pelo teste; os custos permanecem válidos; saves não duplicam produção nem consumo; e o jogador consegue confirmar o desbloqueio na interface.
