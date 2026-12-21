# Update 0.122 — Do circuito ao primeiro lançamento orbital

## Origem

O 0.121 provou a primeira cadeia eletrônica a partir de inventário vazio. A visão do usuário descreve foguetes, indústria espacial e uma passagem clara do jogo no planeta para a exploração orbital. A matriz 1.0 ainda não demonstra a rota industrial completa até o primeiro lançamento.

## Objetivo

Provar uma partida nova que coleta e processa os recursos do próprio mundo, constrói a plataforma orbital e lança o satélite com a interação normal. O teste não concede materiais nem muda custos.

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
- Usar o seed como única fonte de repetibilidade. Coleta, mineração, fabricação, construção e lançamento precisam usar as regras e os custos do jogo; o satélite deve ser lançado pela interação da plataforma.
- Manter custos de aço, circuito, alumínio, wafer e combustível. Se a partida ficar bloqueada, corrigir a disponibilidade/legibilidade das fontes em vez de baratear o foguete sem motivo de design.
- Manter combustível finito e feedback claro para recursos ausentes, máquinas sem insumo e materiais de receita incompatíveis.
- Não acrescentar tutorial obrigatório, história, multiplayer, imagem ou áudio.

## Verificação e entrega

- [x] Demonstrar o inventário vazio e nenhuma máquina inicial; não inserir materiais nem reduzir custos.
- [x] Coletar recursos do mundo do seed, automatizar a fundição e fabricar circuitos na interface existente.
- [x] Produzir aço, alumínio, silício e combustível a partir de veios e petróleo reais.
- [x] Construir a plataforma e lançar o satélite pela interação normal; conferir os ingredientes consumidos.
- [x] Salvar/recarregar antes e depois do lançamento; confirmar a persistência do mundo, da fábrica e do levantamento orbital.
- [x] Rodar a suíte completa com 53 verificações e atualizar Graphify.
- [x] Passar Actions com smoke, exports Android/Web/Windows e Pages.
- [x] Inspecionar a publicação em desktop 1280×720 e touch 320×568, 390×844 e 480×320.

## Critério para passar

Uma partida limpa alcança o primeiro levantamento orbital pela coleta, fábrica, logística e interação do próprio jogo. Nenhum recurso avançado é concedido pelo teste; os custos permanecem válidos; saves não duplicam produção nem consumo; e o jogador consegue confirmar o desbloqueio na interface.

## Resultado local

- `tests/verify_module_83.gd` reproduz o fluxo inteiro em inventário vazio: minério de cobre e ferro, aço de ferro/carbono, alumínio, wafers, 11 circuitos, petróleo refinado e plataforma.
- O satélite é lançado com a interação da plataforma. O teste salva e recarrega nos dois lados do lançamento e verifica a persistência e a retirada exata dos custos do satélite.
- As 53 verificações de gameplay passaram no Godot local. Actions #306 passou gameplay smoke, exportou Android/Web/Windows e publicou Pages.
- A inspeção publicada não encontrou erros JavaScript. No desktop a barra de construção continua legível; nos três tamanhos touch, os atalhos de construção ficam sem rótulos e ocupam várias linhas. O 0.123 corrige esse achado transversal de interface.
- Multiplayer permanece fora do escopo; a rota orbital é single-player e sem itens concedidos pelo teste.
