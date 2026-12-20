# Matriz de cobertura para 1.0

Esta matriz transforma a visão original do usuário em verificações rastreáveis. “Parcial” significa que há sistemas reais e testes de componentes, mas ainda falta provar o conjunto completo ou algum requisito explícito. Não usar 1.0 até todos os itens terem evidência estável.

| Área pedida | Evidência atual | Estado da auditoria | Próximo trabalho |
|---|---|---|---|
| Interface jogável em desktop e mobile: mochila arrastável, atalhos visuais, opções de volume/tamanho/sensibilidade | 0.91, 0.100 e revisão publicada do 0.101; `tests/verify_module_66.gd`; Actions `50600309242` e `50604682544` | Parcial: mochila e configurações funcionam; ações touch e botões de construção ainda dependem muito de rótulos | 0.102 adiciona ícones claros às ações e à barra, mantendo nomes curtos e custos acessíveis |
| Exploração top-down, combate com esquiva, acessórios de velocidade/mineração/defesa | 0.3, 0.75, 0.92 e 0.99; `tests/verify_module_46.gd`; armas e chefe em 0.95 | Parcial: movimento vertical não existe, e o plano 0.75 descartou salto duplo por causa da câmera top-down | 0.101 adiciona salto vetorial com dois impulsos sobre trechos de água, sem permitir atravessar lava, árvores, paredes ou portões de chefe |
| Regiões, planetas e luas procedurais; superfície e subsolo com depósitos ligados | 0.1, 0.33, 0.46, 0.79–0.85; `tests/verify_module_01.gd` e testes de expedição orbital | Parcial: várias fatias existem, mas falta uma verificação ponta a ponta das regras por corpo, save, retorno e exploração | Auditar os tipos de corpo e cenários inteiros antes da 1.0 |
| Temperatura de planeta, parada de máquina e proteção térmica | 0.45, 0.56, 0.57; `tests/verify_module_22.gd`, `verify_module_33.gd` e `verify_module_34.gd` | Parcial: frio/calor e aquecedor/resfriador estão testados; ainda falta provar diferenças térmicas entre corpos durante a exploração espacial | Montar casos de corpo quente, frio e temperado na matriz final |
| Tabela periódica, fontes, equivalências, receitas e itens com propósito | 0.40–0.43, 0.61, 0.90 e 0.93; `tests/verify_module_60.gd` e `verify_module_61.gd` | Parcial: 118 elementos são catalogados, armazenados e processados; usos de quatro famílias e análise espectral existem, mas a auditoria ainda precisa provar propósito e progressão de cada rota | Rastrear cada saída até fabricação, nave, comércio ou pesquisa e sinalizar itens sem consumidor |
| Fauna procedural, habitat, caça, captura e batalhas em tempo real | 0.34, 0.8, 0.82; testes de fauna/companheiros e batalha nos módulos anteriores a 46 | Parcial: geração e combate têm cobertura própria; falta comprovar regras e progressão através de biomas e corpos diferentes | Auditar presets, atributos, capturas, consumíveis e recompensas por tier |
| Vilas, profissões, relações, cidade, comércio, recrutamento e coerção | 0.5–0.6, 0.73–0.74, 0.89; módulos de NPC, contrato e cidade | Parcial: relações, tarefas, serviços, trabalho, defesa e consequências foram adicionados em versões distintas | Verificar uma cadeia completa de reputação, serviço, emprego e retaliação persistida |
| Mineração e fábrica com energia, filtros, trem, rover, foguetes, nave modular e combustível finito | 0.2, 0.13–0.35, 0.48, 0.61, 0.63 e 0.90–0.93; testes de indústria e nave | Parcial: linhas e peças existem; falta provar a sequência terrestre → foguete → nave e a progressão de transporte sem tornar o meio anterior inútil | Auditoria de rota industrial completa, custo, carga, combustível e saves antigos |
| Cargueiros, origem/destino, manifestação de carga, abordagem e eventos coerentes | 0.49–0.53, 0.71, 0.78, 0.86; `tests/verify_module_49.gd` e testes de rota | Parcial: manifestos, rotas, interceptação e memória de carga têm casos testados; falta a trilha completa de produção da origem ao consumidor | Simular e auditar uma carga real de cada cadeia usada como exemplo |
| Eventos, minijogos, progressão por rotas e PvP | 0.71, 0.86–0.90; testes de dois processos para PvP | Parcial: eventos com origem e PvP local autoritativo foram testados; Pages HTTPS não comprova transporte WSS nem PvP online público | Preservar o limite de rede local e validar a variedade de rotas/recompensas no jogo completo |

## Decisão imediata

O primeiro gap explícito confirmado é o acessório de salto duplo: a visão inicial pediu mobilidade desse tipo, mas o plano de equipamento 0.75 descartou a mecânica sem substituição funcional. Como o jogo é top-down, a adaptação será um salto com arco visual e dois impulsos que atravessam trechos de água, mantendo colisões importantes. O plano está em [`update-0.101-salto-vetorial.md`](update-0.101-salto-vetorial.md).

O 0.101 cobriu esse gap e está estável. A inspeção prática da interface revelou a lacuna visual nas ações touch e na barra de construção; o plano 0.102 cobre essa melhoria. A matriz continua aberta depois dela; o próximo 0.x virá do primeiro requisito restante sem evidência de integração.

## Regra de fechamento

- Conferir cada item contra o código, uma situação jogável e um teste de regressão.
- Registrar os exports Android, Web e Windows, o deploy de Pages e uma inspeção visual da página publicada.
- Manter explícito que o PvP comprovado é entre instâncias na rede local; não anunciar PvP público via Pages sem retransmissão WSS.
- Só fechar 1.0 quando cada linha estiver completa ou houver uma decisão do usuário documentada que retire o requisito.
