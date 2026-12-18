# Graph Report - workspace  (2026-12-18)

## Corpus Check
- 14 files · ~13,356 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 11 file(s) not represented in the graph (top: .gd 3, .uid 3, (none) 1)

## Summary
- 224 nodes · 231 edges · 17 communities
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 5 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `c7b966f9`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Build Configuration
- GitHub Pages Deployment
- Export Toolchain
- Build and deploy pipeline
- Update 0.3 — Cavernas, combate e guardião
- Caderno de sistemas
- Update 0.2 — Circuito e materiais equivalentes
- Android Release Setup
- Update 0.1 — Primeiro planeta jogável
- Roadmap de versões
- Visão do jogo
- Propostas e riscos do assistente
- Update 0.6 — Expansão da vila e defesa
- Update 0.4 — Vida selvagem e criaturas
- Update 0.5 — Vila viva, ofícios e relações
- Update 0.1 — Primeiro planeta jogável
- Update 0.3 — Cavernas, combate e guardião

## God Nodes (most connected - your core abstractions)
1. `Roadmap de versões` - 14 edges
2. `Visão do jogo` - 11 edges
3. `Update 0.3 — Cavernas, combate e guardião` - 11 edges
4. `Caderno de sistemas` - 11 edges
5. `Update 0.4 — Vida selvagem e criaturas` - 10 edges
6. `Build and deploy pipeline` - 10 edges
7. `Update 0.6 — Expansão da vila e defesa` - 9 edges
8. `with` - 9 edges
9. `Quadro de tarefas` - 9 edges
10. `deploy-web` - 8 edges

## Surprising Connections (you probably didn't know these)
- `GitHub Pages` --references--> `deploy-web`  [INFERRED]
  README.md → .github/workflows/godot-build.yml
- `master branch` --references--> `pull_request`  [INFERRED]
  README.md → .github/workflows/godot-build.yml
- `master branch` --references--> `push`  [INFERRED]
  README.md → .github/workflows/godot-build.yml
- `Manual workflow dispatch` --references--> `workflow_dispatch`  [INFERRED]
  README.md → .github/workflows/godot-build.yml

## Import Cycles
- None detected.

## Communities (17 total, 0 thin omitted)

### Community 0 - "Build Configuration"
Cohesion: 0.20
Nodes (9): name, runs-on, jobs, build, name, permissions, contents, id-token (+1 more)

### Community 1 - "GitHub Pages Deployment"
Cohesion: 0.20
Nodes (10): environment, if, name, needs, runs-on, name, url, deploy-web (+2 more)

### Community 2 - "Export Toolchain"
Cohesion: 0.13
Nodes (16): steps, steps, id, if, name, run, uses, with (+8 more)

### Community 3 - "Build and deploy pipeline"
Cohesion: 0.12
Nodes (19): on, pull_request, push, workflow_dispatch, branches, branches, GitHub Actions artifacts, Android ARM64 (+11 more)

### Community 4 - "Update 0.3 — Cavernas, combate e guardião"
Cohesion: 0.21
Nodes (5): Brain do PES_AIFactory, Categorias, Ciclo de entrega, Como atualizar o Brain, Estado atual

### Community 5 - "Caderno de sistemas"
Cohesion: 0.12
Nodes (15): 10. Salvamento e consistência, 1. Geração procedural, 2. Depósitos e equivalência de minério, 3. Produção e logística, 4. Elementos químicos, 5. Criaturas e espécies, 6. NPCs, relações e cidades, 7. Combate e progressão (+7 more)

### Community 6 - "Update 0.2 — Circuito e materiais equivalentes"
Cohesion: 0.20
Nodes (8): Controles adicionais propostos, Critérios de saída, Escopo, Fora do escopo, Loop desta versão, Regras de receita, Resultado da entrega, Update 0.2 — Circuito e materiais equivalentes

### Community 7 - "Android Release Setup"
Cohesion: 0.67
Nodes (3): Android App Bundle, Google Play Store, Android release key

### Community 8 - "Update 0.1 — Primeiro planeta jogável"
Cohesion: 0.07
Nodes (28): Arte e áudio, Backlog depois de 0.6, Design, Documentação, Documentação, Documentação, Documentação, Documentação (+20 more)

### Community 9 - "Roadmap de versões"
Cohesion: 0.14
Nodes (14): Roadmap de versões, Update 0.1 — Primeiro planeta jogável, Update 0.2 — Fábrica útil, Update 0.3 — Cavernas, equipamentos e chefes, Update 0.4 — Vida selvagem e criaturas, Update 0.5 — Vila viva, ofícios e relações, Update 0.6 — Expansão da vila e defesa, Update 0.7 — Veículos e logística de mundo (+6 more)

### Community 10 - "Visão do jogo"
Cohesion: 0.18
Nodes (11): Arte, som e custo de produção, Criaturas, combate e eventos, Fantasia e ciclo geral, Indústria, assentamentos e logística, Mundo e exploração, Nave e espaço, Pilares, PvP e cooperação (+3 more)

### Community 11 - "Propostas e riscos do assistente"
Cohesion: 0.29
Nodes (6): Decisões provisórias até uma nova instrução, Escopo do primeiro protótipo, Pesquisa pendente, Propostas e riscos do assistente, Recomendações de design, Riscos que precisam de revisão por update

### Community 12 - "Update 0.6 — Expansão da vila e defesa"
Cohesion: 0.12
Nodes (17): Construção do assentamento, Critérios de saída, Design e documentação, Escopo, Fora deste pacote, Interface e áudio, Invasão com causa persistente, Objetivo (+9 more)

### Community 13 - "Update 0.4 — Vida selvagem e criaturas"
Cohesion: 0.12
Nodes (17): Batalha automática em tempo real, Captura e catálogo, Critérios de saída, Design e documentação, Ecologia, Escopo da primeira fatia, Espécies e identidade, Fantasia e ciclo (+9 more)

### Community 14 - "Update 0.5 — Vila viva, ofícios e relações"
Cohesion: 0.13
Nodes (15): Critérios de saída, Design e documentação, Escopo, Fantasia e ciclo, Fora deste pacote, Objetivo, Pedidos, reputação e escolhas, Persistência e compatibilidade (+7 more)

### Community 15 - "Update 0.1 — Primeiro planeta jogável"
Cohesion: 0.29
Nodes (7): Controles propostos, Critérios de saída, Depois da implementação, Escopo, Loop desta versão, Resultado entregue, Update 0.1 — Primeiro planeta jogável

### Community 16 - "Update 0.3 — Cavernas, combate e guardião"
Cohesion: 0.18
Nodes (11): Combate, Critérios de saída, Fora do escopo, Geração da caverna e dungeon, Interface e recursos, Loop do jogador, Objetivo, Persistência e compatibilidade (+3 more)

## Knowledge Gaps
- **9 isolated node(s):** `GitHub Actions artifacts`, `Android ARM64`, `Android debug signing`, `Android SDK`, `JDK 17` (+4 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 163 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Quadro de tarefas` connect `Update 0.1 — Primeiro planeta jogável` to `Update 0.3 — Cavernas, combate e guardião`?**
  _High betweenness centrality (0.138) - this node is a cross-community bridge._
- **What connects `GitHub Actions artifacts`, `Android ARM64`, `Android debug signing` to the rest of the system?**
  _9 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Export Toolchain` be split into smaller, more focused modules?**
  _Cohesion score 0.13333333333333333 - nodes in this community are weakly interconnected._
- **Why does `Update 0.6 — Expansão da vila e defesa` connect `Update 0.6 — Expansão da vila e defesa` to `Update 0.3 — Cavernas, combate e guardião`?**
  _High betweenness centrality (0.086) - this node is a cross-community bridge._
- **Should `Build and deploy pipeline` be split into smaller, more focused modules?**
  _Cohesion score 0.12280701754385964 - nodes in this community are weakly interconnected._
- **Why does `Update 0.4 — Vida selvagem e criaturas` connect `Update 0.4 — Vida selvagem e criaturas` to `Update 0.3 — Cavernas, combate e guardião`?**
  _High betweenness centrality (0.086) - this node is a cross-community bridge._
- **Should `Caderno de sistemas` be split into smaller, more focused modules?**
  _Cohesion score 0.125 - nodes in this community are weakly interconnected._