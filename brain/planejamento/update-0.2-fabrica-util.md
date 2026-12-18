# Update 0.2 — Circuito e materiais equivalentes

**Tipo:** expansão pequena da progressão industrial.
**Origem:** detalhamento do assistente alinhado à visão do usuário de receitas alternativas, subprodutos úteis e itens com função.
**Pré-requisito:** Update 0.1 estável; documentar este pacote antes de alterar o código.

## Loop desta versão

Minerar cobre, carbono ou ferro → usar mineradora e esteira → fundir em insumos úteis → fabricar fio de cobre e circuito → usar o circuito como primeiro componente de uma máquina melhor.

## Regras de receita

- Cobre e carbono são depósitos diferentes, mas pertencem à família funcional `condutivo`. A fundidora aceita qualquer um e produz a mesma placa de cobre/fio para a receita de circuito, conforme a equivalência de recursos pedida para planetas com recursos básicos diferentes.
- Ferro pertence à família estrutural e produz placa de ferro separada.
- Uma placa condutora vira dois fios de cobre; dois fios e uma placa de ferro viram um circuito.
- Uma mineradora avançada custa um circuito, duas placas de ferro e quatro pedras, e minera mais rápido que a mineradora inicial.
- Receitas curtas e compreensíveis; sem cadeia química de dezenas de etapas.
- O circuito precisa ter uma função imediata: permitir uma melhoria da mineradora ou uma estação de produção. Não criar item decorativo sem uso.

## Escopo

- Mineradora, esteira e fundidora passam a lidar com mais de um tipo de minério.
- O fluxo de minério continua automático até a fundidora, e seus produtos aparecem no inventário.
- Adicionar ferro e carbono ao mapa procedural e garantir acesso a uma demonstração das entradas alternativas.
- Adicionar fabricação de fio e circuito por ações claramente visíveis na interface.
- Exibir contagens de minério, placas, fio e circuito; indicar máquina sem minério ou com saída bloqueada quando isso ocorrer.
- Permitir desmontar uma máquina com clique direito e devolver metade do custo, arredondada para baixo. Carga em esteira e minério na fila da fundidora voltam ao inventário; materiais de entrada não somem nem são duplicados.
- Salvar o estado dos novos itens e das máquinas; ao carregar um save 0.1, preservar placas de cobre antigas, construções, recursos e seed.
- Nenhuma imagem ou áudio gerados externamente.

## Controles adicionais propostos

- `Q`: transformar placa condutora em fio de cobre.
- `C`: montar um circuito quando houver fio e placa de ferro.
- Clique direito: desmontar a máquina sob o mouse e recuperar metade dos materiais, arredondada para baixo.

## Critérios de saída

1. A fundidora transforma tanto minério de cobre quanto carbono em placas condutoras adequadas para fio.
2. Minério de ferro gera placas de ferro distintas.
3. O jogador fabrica fio e depois um circuito; o circuito libera uma melhoria usada no jogo.
4. A interface torna estoque e progresso compreensíveis e ajuda a notar uma linha parada.
5. Desmontar uma máquina devolve materiais sem duplicar itens.
6. Um save 0.1 carrega sem perder o mundo e a fábrica.
7. O smoke test cobre as duas entradas condutoras, ferro, receita, desmontagem e carregamento antigo.
8. Workflow de importação, smoke test, exports Android/Web/Windows, uploads e deploy Web passa.

## Fora do escopo

Sem novos planetas, petróleo, líquidos, energia, robôs, trem, espaço, criaturas, cidade, multiplayer ou tabela periódica completa. Essas partes ficam no roadmap e só entram quando sua atualização tiver escopo próprio.

## Resultado da entrega

- Push documental: `f0ace9ff60eeee9c371b45d5fa3c6bc8a4ae1007`.
- Push de código: `c0197b4ea7df7f4c61072c542a45b3663ec1440b`.
- Godot 4.7.2 local importou o projeto e passou o smoke test de cobre/carbono/ferro, crafting, melhoria, desmontagem, migração de save e jazida compartilhada.
- GitHub Actions run [#17](https://github.com/yRickzC/PES_AIFactory/actions/runs/50262518507) passou no smoke test, exports Android/Web/Windows, uploads e deploy do GitHub Pages.
- Estado: estável; próximo pacote começa pela documentação do Update 0.3.
