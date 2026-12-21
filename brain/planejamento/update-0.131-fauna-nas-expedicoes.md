# Update 0.131 — Fauna nas expedições planetárias

## Origem

O 0.129 colocou fauna procedural em planetas temperados das duas galáxias e o 0.130 criou o catálogo visual de companheiros. A auditoria da matriz mostra que ainda não há prova de progressão entre corpos. No fluxo atual, captura e batalha recusam a camada `expedition`; a superfície da expedição delega para esse fluxo, enquanto cavernas corretamente não têm fauna.

## Objetivo

Integrar captura e batalhas automáticas de criaturas às superfícies de expedições em vários corpos, fazendo espécie, habitat, vínculo e evolução acompanharem a criatura e o save. O catálogo deve mostrar a origem e a progressão do companheiro sem criar um segundo sistema de combate.

## Escopo

1. Auditar os donos da fauna, bioma, camada e ID do corpo no planeta atual e nas expedições. Não misturar populações nem alterar o mundo natal ao explorar outro corpo.
2. Permitir encontrar, acalmar/enfraquecer, capturar e enfrentar predadores nativos nas superfícies das expedições usando os controles existentes e os bio-selos do jogo.
3. Manter cavernas sem fauna; ações de captura e batalha nelas dão feedback claro e não consomem itens.
4. Guardar corpo e bioma de origem no companheiro capturado, preservar identidade/afinidade e garantir IDs únicos entre corpos. Atualizar o save com compatibilidade para criaturas antigas que não tenham origem de corpo.
5. Ligar a vitória ao sistema já existente de vínculo, nível, habilidade e evolução. Saúde, recuperação, estado do predador e recompensa não podem duplicar após save/load ou mudança de corpo.
6. Atualizar o catálogo para mostrar corpo de origem, habitat e progresso do vínculo; manter seleção, rolagem e leitura em desktop, touch e tela compacta.
7. Criar uma verificação de regressão em módulo separado para captura, combate, origem, progressão, cavernas e persistência em pelo menos dois corpos; manter os arquivos GDScript abaixo de 400 linhas.
8. Atualizar Brain e wiki; rodar a suíte, Graphify, exports Android/Web/Windows e Pages. Revisar a publicação visual quando a captura do canvas estiver disponível.

## Decisões

- Reutilizar a fauna procedural, o combate automático e o catálogo; não inventar moeda ou recurso novo para premiar encontros.
- Vínculo, habilidade e evolução são a recompensa de progressão; a vantagem real precisa aparecer no combate.
- A partida continua offline e single-player. Entidades com aparência de jogador são NPCs/adversários controlados pelo jogo.
- O mundo subterrâneo não recebe fauna neste pacote; cavernas continuam sendo outro tipo de exploração.

## Critérios de saída

- Na superfície de dois corpos diferentes, o jogador encontra fauna nativa, captura um companheiro e vê corpo/bioma de origem corretos no catálogo.
- O companheiro selecionado luta automaticamente contra predadores daquele corpo; vencer avança vínculo, desbloqueia habilidade/evolução no limiar previsto e muda o resultado do combate.
- Save/load preserva identidade, origem, saúde, progresso e seleção sem repetir recompensa; a fauna dos corpos permanece independente.
- Ações dentro da caverna não capturam nem iniciam batalha e não gastam bio-selo.
- Catálogo e controles continuam utilizáveis em desktop, touch e viewport compacto; regressões gerais passam.
- Actions publica Android, Web, Windows e Pages, e as páginas `/`, `/wiki/` e `/jogo/` respondem 200.

## Fora deste pacote

Provar a economia remota entre planetas, fechar os consumidores dos 118 elementos, cobrir todas as rotas sociais/cidades e concluir a auditoria visual integral da interface. Esses itens seguem abertos na matriz e podem exigir outros updates 0.x.
