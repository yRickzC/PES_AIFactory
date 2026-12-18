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
- [ ] Enviar o plano documental para `master` e esperar o Actions verde.

### Produção

- [ ] Substituir a distribuição uniforme por uma seleção de células ponderada pelo arquétipo e pelo bioma.
- [ ] Preservar contagem, identidade por seed e proteção contra terreno bloqueado, água, dungeon, vila e duplicação de posições.
- [ ] Manter a movimentação livre e a IA existente depois do surgimento.
- [ ] Manter saves existentes e novos na versão atual.

### Verificação e entrega

- [ ] Confirmar que as seeds testadas reproduzem os mesmos sete animais, nomes, tipos e posições.
- [ ] Confirmar preferência regional dos três arquétipos e sobreposição suficiente entre predadores e presas.
- [ ] Confirmar fallback quando uma busca de habitat não acha célula adequada e rejeitar água/células bloqueadas.
- [ ] Confirmar que captura, catálogo, comportamento de caça e save/load continuam funcionais sem migração.
- [ ] Rodar teste de gameplay, inicialização headless, `graphify update .` e `git diff --check` localmente.
- [ ] Fazer o push de código e confirmar Actions verde para smoke, exports Android/Web/Windows, artifacts e Pages.

## Critérios de saída

- O mapa mantém os mesmos sete animais, com distribuição repetível por seed e coerente com os três biomas.
- Há predadores em regiões onde podem encontrar presas; o fallback impede mundos sem fauna por falta de um habitat ideal.
- Nenhum animal nasce na água, dentro de parede, sobre outro animal ou em um ponto de dungeon que o torne inacessível.
- Os comportamentos existentes continuam ativos e as criaturas podem atravessar limites de bioma.
- Saves atuais continuam usando a versão vigente, sem migração nem dados redundantes.
- O push documental e o push de código terminam com Actions verde.

## Registro de execução

- **Estabilidade anterior:** Update 0.33, documentação `f8bb4a5`/Actions #80 e código `b09e890`/Actions #81 verdes.
- **Push documental:** pendente.
- **Verificação local:** pendente.
- **Push de código:** pendente.
- **Actions do código:** pendente.
