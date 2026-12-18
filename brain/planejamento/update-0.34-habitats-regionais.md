# Update 0.34 — Habitats regionais da fauna

## Objetivo

Fazer os biomas do primeiro planeta influenciarem onde vivem os animais, para que floresta, deserto e terras altas tenham presença ecológica além da paleta e dos recursos.

## Origem e escolha de escopo

O usuário pediu entidades ambientais geradas proceduralmente, com dieta, abrigo, caça e fuga, além de vários biomas. A fauna atual já tem três arquétipos e comportamentos de presa/predador; o Update 0.33 adicionou regiões de terreno. A menor ligação entre esses sistemas é usar o bioma como preferência de surgimento. Mover indivíduos pela região ou recalcular preferências a cada quadro aumentaria o custo sem ajudar a demonstrar a ideia nesta etapa.

## Escopo fechado

- Manter a população atual de sete animais: três `grazer`, dois `skitter` e dois `stalker`.
- Gerar posições com preferências regionais: herbívoros favorecem floresta e terras altas; animais pequenos favorecem deserto e bordas de floresta; predadores favorecem áreas onde presas também podem surgir.
- Combinar preferência com células transitáveis e desocupadas. Se a busca limitada não encontrar uma célula ideal, escolher uma posição segura de fallback em vez de reduzir a população ou prender a geração.
- Usar a seed do mundo para manter distribuição, espécies, nomes e posições reproduzíveis.
- Deixar indivíduos livres para atravessar biomas. Os pesos afetam o local inicial; alimentação, abrigo, fuga, perseguição e combate usam a IA existente.
- Continuar carregando criaturas já salvas com seus registros atuais. Não alterar versão nem campos do save.
- Apresentar a distribuição pelo próprio mapa e pelo comportamento existente; não criar nomes de bioma, indicadores ou interfaces novos nesta fatia.

## Fora deste pacote

- Templates, tipos, combinações de espécie, nomes, atributos, drops ou população novos.
- Ciclo de vida complexo, cadeia alimentar com novos recursos, migração de rebanhos, territorialidade ou memória persistente.
- Mudanças em captura, catálogo, batalhas, equipamentos, relações com NPCs, eventos ou cavernas.
- Novos itens, receitas, assets, sons, planetas, clima ou campos de save.

## Regras de distribuição propostas

| Arquétipo existente | Regiões favorecidas | Requisito ecológico |
| --- | --- | --- |
| `grazer` | Floresta; terras altas em menor peso | Vários indivíduos podem coexistir em área transitável |
| `skitter` | Deserto; borda de floresta em menor peso | Evitar sobrepor células ocupadas |
| `stalker` | Floresta e terras altas perto de áreas possíveis para herbívoros | Manter presa alcançável sem fixar o predador no mesmo tile |

Os pesos exatos devem ser pequenos e explícitos no código. A rolagem final continua determinística pela seed. As regras precisam admitir um fallback quando uma categoria não tiver célula válida, inclusive em seeds incomuns.

## Tarefas

### Documentação

- [x] Relacionar habitats regionais à visão de fauna procedural e aos biomas do Update 0.33.
- [x] Enviar o plano documental para `master` e esperar o Actions verde.

### Produção

- [x] Substituir a distribuição uniforme por uma seleção de células ponderada pelo arquétipo e pelo bioma.
- [x] Preservar contagem, identidade por seed e proteção contra terreno bloqueado, água, dungeon, vila e duplicação de posições.
- [x] Manter a movimentação livre e a IA existente depois do surgimento.
- [x] Manter saves existentes e novos na versão atual.

### Verificação e entrega

- [x] Confirmar que as seeds 12345, 12346 e 12347 reproduzem os mesmos sete animais, nomes, tipos e posições.
- [x] Confirmar preferência regional dos três arquétipos e sobreposição suficiente entre predadores e presas.
- [x] Confirmar fallback quando uma busca de habitat não acha célula adequada e rejeitar água/células bloqueadas.
- [x] Confirmar que captura, catálogo, comportamento de caça e save/load continuam funcionais sem migração.
- [x] Rodar teste de gameplay, inicialização headless, `graphify update .` e `git diff --check` localmente.
- [x] Fazer o push de código e confirmar Actions verde para smoke, exports Android/Web/Windows, artifacts e Pages.

## Critérios de saída

- O mapa mantém os mesmos sete animais, com distribuição repetível por seed e coerente com os três biomas.
- Há predadores em regiões onde podem encontrar presas; o fallback impede mundos sem fauna por falta de um habitat ideal.
- Nenhum animal nasce na água, dentro de parede, sobre outro animal ou em um ponto de dungeon que o torne inacessível.
- Os comportamentos existentes continuam ativos e as criaturas podem atravessar limites de bioma.
- Saves atuais continuam usando a versão vigente, sem migração nem dados redundantes.
- O push documental e o push de código terminam com Actions verde.

## Registro de execução

- **Estabilidade anterior:** Update 0.33, documentação `f8bb4a5`/Actions #80 e código `b09e890`/Actions #81 verdes.
- **Push documental:** `b1282d7`, Actions run #82 verde para gameplay, exports Android/Web/Windows, uploads e Pages.
- **Distribuição:** `grazer` prefere floresta (`1.0`) e terras altas (`0.78`); `skitter` prefere deserto (`1.0`) e bordas florestais (`0.82`); `stalker` prefere floresta e terras altas (`0.84`). Pesos menores mantêm encontros possíveis fora das regiões favorecidas.
- **Segurança de surgimento:** candidatos precisam estar em grama transitável e fora de recursos, dungeon, corredor da caverna, edifícios, caminhos e raio central da vila; indivíduos respeitam distância mínima entre si. A vila e os depósitos de petróleo são gerados antes da fauna para que a seleção os considere.
- **Fallback:** se nenhuma célula passar a rolagem de preferência, a busca determinística seleciona a melhor célula válida, mantendo os sete lugares ocupados sem prender a IA depois.
- **Persistência:** não há novo campo nem migração; fauna já salva mantém posições, IDs e atributos.
- **Verificação local:** `godot --headless --path . --script tests/verify_game.gd` passou. Testa população, habitats nas três seeds, identidades/posições repetíveis, exclusões e fallback, além da captura, batalha, save e migrações existentes.
- **Godot:** inicialização `godot --headless --path . --quit` passou.
- **Graphify:** `graphify update .` reconstruiu o grafo sem erro; arquivos GDScript continuam fora dos tipos que o analisador classifica.
- **Push de código:** `52e6786` em `master`.
- **Actions do código:** run #83 verde para gameplay, exports Android/Web/Windows, uploads e Pages.
