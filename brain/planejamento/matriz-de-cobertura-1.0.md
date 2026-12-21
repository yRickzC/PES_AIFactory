# Matriz de cobertura — versão 1.0

**Estado: fechada.** A versão 1.0 reúne os sistemas jogáveis pedidos para o protótipo offline. Cada área abaixo tem implementação, regressões na suíte acumulada e histórico de publicação. A suíte confirma regras representativas e rotas integradas; ela não tenta percorrer todas as combinações possíveis de um universo procedural.

| Área do escopo | Implementação e evidência | Regressão principal | Estado |
|---|---|---|---|
| Interface desktop e mobile, mochila arrastável, ícones, receitas e opções de volume/escala/controles | UI responsiva em desktop, toque e telas compactas; F3 é exclusivo do desktop e passa a mostrar a versão do projeto | `verify_module_31` e regressões de UI até `verify_module_93`; fechamento 1.0 em `verify_module_100` | Fechada |
| Exploração top-down, mineração, esquiva, armas, habilidades e equipamento | Superfície, cavernas, chefes, armaduras e acessórios ligados a atributos e combate offline | `verify_module_46`, `verify_module_67`, `verify_module_85`, `verify_module_87`–`verify_module_88`, `verify_module_95` | Fechada |
| Mundos, biomas, clima, cavernas e veios ligados entre superfície e subsolo | Corpos e rotas gerados por seed, camadas vinculadas, depósitos e condições ambientais persistentes | `verify_module_52`, `verify_module_55`, `verify_module_90`–`verify_module_91` | Fechada |
| Temperatura, energia e proteção de máquinas | Frio, calor, energia e fundações alteram operação; fábricas remotas mantêm estado por corpo | `verify_module_72` e `verify_module_96` | Fechada |
| 118 elementos, equivalências e usos industriais | Catálogo completo com fontes, produtos e consumidores em rotas de casco, combustível, energia e exploração | `verify_module_60`, `verify_module_61` e `verify_module_98` | Fechada |
| Fauna procedural, captura e batalhas em tempo real | Fauna por habitat/corpo, população salva, companheiros, combate e migração de save | `verify_module_95`; catálogo visual revisado na publicação 0.138 | Fechada |
| Vilas, profissões, relações, comércio, cidade e consequências | Contratos, trabalho, reputação, coerção, fuga/sabotagem e diário persistente de eventos | `verify_module_74` e `verify_module_97` | Fechada |
| Fábrica, agricultura, transporte, combustível e naves | Linhas de mineração e processamento, trem/veículo, foguete, oficina, nave modular e fábricas em outros corpos | `verify_module_72`, `verify_module_96` e rotas de partida vazia em `verify_module_81`–`verify_module_84` | Fechada |
| Cargueiros, rotas, manifesto, abordagem e comércio | Remessas com origem/destino, interceptação, entrega, processamento orbital, save/load e compatibilidade legada | `verify_module_49`, `verify_module_79` e `verify_module_99` | Fechada |
| Eventos e progressão por aventura, fábrica, cidade e criaturas | Eventos persistentes e recompensas que conectam exploração, expedição, carga, NPCs e rotas industriais | `verify_module_49`, `verify_module_71`, `verify_module_77`–`verify_module_79`, `verify_module_97`–`verify_module_99` | Fechada |
| Brain, wiki HTML e jogo Web | Brain organizado; sete páginas em `brain/Docs`; wiki e build Web publicadas no Pages | Workflow Godot/Pages e inspeções publicadas em desktop, retrato e landscape touch | Fechada |

## Critérios finais

- Jogo offline e single-player. Não há PvP entre pessoas, lobby ou WSS; entidades humanoides são personagens controlados pelo jogo.
- Sem campanha narrativa obrigatória. A progressão é sistêmica e os eventos dão contexto às rotas.
- A versão é fechada quando a suíte acumulada passa, o F3 mostra `1.0` no desktop, os exports Android/Web/Windows passam e as rotas públicas `/`, `/wiki/` e `/jogo/` respondem após o deploy.
- A suíte verifica os sistemas e fluxos representativos da versão; o espaço de combinações do gerador procedural não é finito nem coberto exaustivamente.

## Publicação

Actions #345, commit `93bad19`, passou o smoke test, exportou Android/Web/Windows e publicou Pages. `/`, `/wiki/` e `/jogo/` responderam HTTP 200. O jogo publicado abriu em 1280×720 e 390×844 sem erros JavaScript; o F3 exibiu a metadata `1.0` no desktop.
