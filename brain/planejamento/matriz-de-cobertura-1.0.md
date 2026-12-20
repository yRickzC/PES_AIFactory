# Matriz de cobertura para 1.0

Esta matriz transforma a visão original do usuário em verificações rastreáveis. “Parcial” significa que há sistemas reais e testes de componentes, mas ainda falta provar o conjunto completo ou algum requisito explícito. Não usar 1.0 até todos os itens terem evidência estável.

| Área pedida | Evidência atual | Estado da auditoria | Próximo trabalho |
|---|---|---|---|
| Interface jogável em desktop e mobile: mochila arrastável, atalhos visuais, opções de volume/tamanho/sensibilidade | 0.91, 0.100, 0.102–0.104; `tests/verify_module_66.gd`, `verify_module_68.gd` e `verify_module_69.gd`; Actions `50600309242`, `50607774568`, `50609656328` e `50612004193`; inspeção publicada 1280×720, 390×844 e 480×320 | Parcial: mochila, sliders, ícones e painéis passam; falta uma verificação final de navegação por todos os painéis e estados de fechar/retornar | Fazer percurso final pelos painéis de inventário, NPC, mercado e eventos e confirmar foco, retorno e ações acessíveis |
| Exploração top-down, combate com esquiva, acessórios de velocidade/mineração/defesa | 0.3, 0.75, 0.92, 0.99 e 0.101; `tests/verify_module_46.gd` e `verify_module_67.gd`; Actions `50604682544` | Parcial: salto vetorial cobre travessia de água; falta auditoria ponta a ponta dos tiers de combate, habilidades e acessórios em exploração/caverna/PvP | Verificar uma rota de progressão de cada estilo e preservar a diferença entre combate local e PvP autoritativo |
| Regiões, planetas e luas procedurais; superfície e subsolo com depósitos ligados | 0.1, 0.33, 0.46, 0.79–0.85; `tests/verify_module_01.gd`, `verify_module_50.gd` e `verify_module_52.gd` | Parcial: levantamento informa temperatura e biomas, mas os testes de superfície cobrem principalmente a Lua e a UI de expedição não exibe os biomas do corpo atual | Exibir biomas em 0.105 e testar relatório/superfície de corpos temperados, lunares, áridos, gelados e rochosos; depois auditar save e retorno completos |
| Temperatura de planeta, parada de máquina e proteção térmica | 0.44–0.45, 0.56–0.57; `tests/verify_module_22.gd`, `verify_module_33.gd` e `verify_module_34.gd` | Parcial: restrições de lava e aquecimento existem na base inicial; não há fábrica persistente em superfícies de outros corpos para aplicar seus climas | Dar suporte a fábricas em superfícies procedurais e aplicar clima e proteção térmica por corpo |
| Tabela periódica, fontes, equivalências, receitas e itens com propósito | 0.40–0.43, 0.61, 0.90 e 0.93; `tests/verify_module_60.gd` e `verify_module_61.gd` | Parcial: 118 elementos são catalogados, armazenados e processados; usos de quatro famílias e análise espectral existem, mas a auditoria ainda precisa provar propósito e progressão de cada rota | Rastrear cada saída até fabricação, nave, comércio ou pesquisa e sinalizar itens sem consumidor |
| Fauna procedural, habitat, caça, captura e batalhas em tempo real | 0.34, 0.8, 0.82; testes de fauna/companheiros e batalha nos módulos anteriores a 46 | Parcial: geração e combate têm cobertura própria; falta comprovar regras e progressão através de biomas e corpos diferentes | Auditar presets, atributos, capturas, consumíveis e recompensas por tier |
| Vilas, profissões, relações, cidade, comércio, recrutamento e coerção | 0.5–0.6, 0.73–0.74, 0.89; módulos de NPC, contrato e cidade | Parcial: relações, tarefas, serviços, trabalho, defesa e consequências foram adicionados em versões distintas | Verificar uma cadeia completa de reputação, serviço, emprego e retaliação persistida |
| Mineração e fábrica com energia, filtros, trem, rover, foguetes, nave modular e combustível finito | 0.2, 0.13–0.35, 0.48, 0.61, 0.63 e 0.90–0.93; testes de indústria e nave | Parcial: linhas e peças existem; falta provar a sequência terrestre → foguete → nave e a progressão de transporte sem tornar o meio anterior inútil | Auditoria de rota industrial completa, custo, carga, combustível e saves antigos |
| Cargueiros, origem/destino, manifestação de carga, abordagem e eventos coerentes | 0.49–0.53, 0.71, 0.78, 0.86; `tests/verify_module_49.gd` e testes de rota | Parcial: manifestos, rotas, interceptação e memória de carga têm casos testados; falta a trilha completa de produção da origem ao consumidor | Simular e auditar uma carga real de cada cadeia usada como exemplo |
| Eventos, minijogos, progressão por rotas e PvP | 0.71, 0.86–0.90; testes de dois processos para PvP | Parcial: eventos com origem e PvP local autoritativo foram testados; Pages HTTPS não comprova transporte WSS nem PvP online público | Preservar o limite de rede local e validar a variedade de rotas/recompensas no jogo completo |

## Decisão imediata

O gap de mobilidade top-down e as lacunas de iconografia dos painéis e configurações foram cobertos por 0.101–0.104. O 0.105 torna os biomas orbitais legíveis na expedição; depois, a auditoria segue para fábricas persistentes e clima em outros corpos.

## Regra de fechamento

- Conferir cada item contra o código, uma situação jogável e um teste de regressão.
- Registrar os exports Android, Web e Windows, o deploy de Pages e uma inspeção visual da página publicada.
- Manter explícito que o PvP comprovado é entre instâncias na rede local; não anunciar PvP público via Pages sem retransmissão WSS.
- Só fechar 1.0 quando cada linha estiver completa ou houver uma decisão do usuário documentada que retire o requisito.
