# Update 0.4 — Vida selvagem e criaturas

## Objetivo

Transformar a exploração do planeta em um ecossistema pequeno que responde ao jogador e inaugurar a coleção de criaturas. A fatia deve provar que espécies podem ser geradas de forma reconhecível, ter comportamento simples, ser capturadas e batalhar em tempo real. A base precisa aceitar novas espécies e habilidades sem exigir um catálogo enorme nem conteúdo de imagem ou áudio gerado.

## Fantasia e ciclo

1. Explorar a superfície e encontrar animais diferentes que pertencem ao mesmo habitat.
2. Observar a criatura se alimentar, descansar ou reagir a um predador.
3. Enfraquecer ou atrair uma criatura e tentar registrá-la com um dispositivo de captura fabricável.
4. Consultar no catálogo a espécie, identidade individual, traços e estado do companheiro.
5. Enviar um companheiro contra um animal selvagem em uma luta automática observável; o jogador escolhe a criatura e a habilidade inicial, mas não causa dano diretamente.
6. Receber experiência de vínculo e desbloquear uma habilidade simples ao alcançar um marco.

## Escopo da primeira fatia

### Espécies e identidade

- Começar com poucos templates compatíveis: uma criatura pacífica que coleta alimento, uma espécie que foge e busca abrigo, e um predador que caça as anteriores.
- Compor variações por tags válidas de habitat, dieta, porte, velocidade, resistência e temperamento. Uma combinação deve sempre caber na arte primitiva disponível e ser balanceável.
- Derivar aparência simples, nome e atributos a partir de `world_seed`, `species_seed` e versão do template. Derivar também um ID individual a partir do seed do mundo, do ponto de nascimento e do template. Saves e catálogo preservam o ID e os atributos já gerados.
- Os nomes devem ser originais e montados de partes de sílabas ou raízes determinísticas; não usar nomes, imagens ou áudio de Pokémon ou de outra franquia.

### Ecologia

- Estados ambientais limitados: vaguear, procurar alimento, comer, descansar, buscar abrigo e fugir.
- Predador procura presas em alcance local, persegue, ataca e abandona a caça quando perde o rastro, o alvo sai da área ou o predador está em desvantagem.
- Criaturas não tomam decisões complexas a cada quadro. Atualizar decisões ambientais em intervalos; manter movimento e ataques próximos responsivos.
- Regras locais e determinísticas devem permitir reproduzir o comportamento em testes. Criaturas distantes podem dormir ou atualizar em baixa frequência.

### Captura e catálogo

- Uma receita de dispositivo de captura usa materiais que já têm função na fábrica; não adicionar minério ou moeda isolada para este update.
- Pressionar T converte uma madeira e uma pedra em um bio-selo; G usa um selo para registrar uma criatura próxima.
- A captura funciona durante alimentação/descanso ou quando a criatura está com metade da vida ou menos. O catálogo restaura um mínimo de saúde ao capturar uma criatura exausta.
- O catálogo lista criaturas capturadas com nome gerado, template, traços, saúde, vínculo e habilidades desbloqueadas.
- Impedir IDs duplicados, perda de criaturas ou repetição de recompensa após salvar e carregar.
- Companheiros fora de batalha recuperam um ponto de vida a cada três segundos; perder uma luta deixa a criatura ferida no catálogo em vez de removê-la.

### Batalha automática em tempo real

- Um companheiro enfrenta uma criatura selvagem em uma arena ou encontro isolado; ambos se movem, aproximam-se, atacam e usam habilidades com recargas próprias.
- Pressionar B inicia o encontro automático com o predador mais próximo num raio curto; Tab troca o companheiro escolhido.
- O jogador escolhe o companheiro antes da luta, mas não causa dano diretamente. O dano vem das criaturas.
- Movimentos e avisos precisam ser legíveis em tela pequena. Usar círculos, formas e cores existentes; nenhum pacote de som ou arte gerada é necessário.
- Ao vencer, a criatura sobrevivente ganha um ponto de vínculo. Duas vitórias desbloqueiam a habilidade própria da espécie; sem árvore extensa nesta versão.
- A derrota não deve apagar uma criatura capturada. Ela volta ferida ao catálogo, com recuperação por tempo ou um consumível já integrado a uma receita.

## Persistência e compatibilidade

- Salvar identidades, coleção, estado de saúde, vínculo, habilidades e seed de cada encontro.
- Saves 0.1, 0.2 e 0.3 recebem coleção vazia e configuração de ecologia padrão, mantendo mundo, fábrica, dungeon, equipamento e progresso do guardião.
- Uma criatura já capturada não pode ser gerada novamente com o mesmo ID depois de carregar.

## Critérios de saída

1. Mesmo seed e versão do gerador produzem os mesmos tipos, traços e IDs nos mesmos pontos.
2. Criaturas pacíficas executam ao menos alimentação e descanso; predadores detectam, perseguem, atacam e desistem sob uma condição testável.
3. Captura e catálogo funcionam e permanecem corretos após save/load.
4. Uma criatura controlada pelo jogador consegue vencer ou perder uma batalha automática em tempo real sem ataque direto do jogador.
5. Vencer concede vínculo uma única vez e habilita uma habilidade útil.
6. Derrota não remove criaturas nem apaga equipamentos e progresso do planeta.
7. Saves 0.1–0.3 continuam carregando sem perda.
8. Smoke test cobre determinismo, ecologia, captura, batalha, persistência e migração; Actions exporta Android, Web e Windows e publica Pages.

## Fora deste pacote

- Grande bestiário, geração ilimitada de partes visuais ou IA com aprendizado irrestrito.
- Evolução em várias etapas, tipos elementais extensos, muitos acessórios e dezenas de habilidades.
- Aldeias e espécies inteligentes com relações; cidade, escravidão e tripulação.
- PvP, modo história, fauna espacial e eventos de frota.
- Áudio novo e imagens geradas.

Essas ideias permanecem no caderno de sistemas e entram em pacotes posteriores apenas quando tiverem um uso claro no ciclo de jogo.

## Tarefas

### Design e documentação

- [x] Usar o Brain existente e as instruções recentes sobre captura, ecologia e batalha como base do update.
- [x] Especificar identidade determinística, limites da simulação, captura, recompensa, persistência, critérios e fora de escopo.
- [x] Publicar este plano antes de começar a implementação.

### Produção

- [x] Implementar templates, composição por tags e IDs estáveis.
- [x] Implementar estados ambientais e predação com atualização econômica.
- [x] Implementar captura, catálogo, save e migração.
- [x] Implementar batalha automática em tempo real e vínculo.
- [x] Integrar o encontro à exploração atual sem quebrar mineração, fábrica ou dungeon.

### Verificação e entrega

- [x] Adicionar cobertura dos critérios ao smoke test existente.
- [x] Executar importação e smoke test local com Godot 4.7.2.
- [x] Atualizar Graphify e conferir o diff.
- [x] Fazer o segundo push de código em `master` e aguardar Actions verde para Android/Web/Windows e Pages.

## Implementação local

- O mapa seedado coloca sete indivíduos de três templates: herbívoro, arisco e predador. Nome, traços, espécie, ID individual e ponto inicial são reproduzíveis por seed.
- Predadores perseguem e atacam presas, abandonam alvos fora do alcance e fogem quando feridos. Animais alimentam-se, descansam, evitam ameaças e recuperam vida sem atualizar IA em cada decisão complexa a cada quadro.
- T monta bio-selos com materiais existentes; G captura; Tab alterna o companheiro; B inicia batalha automática com um predador próximo. Duas vitórias liberam a habilidade do companheiro.
- Save v4 persiste fauna, catálogo, saúde, vínculo, identidade e batalha em andamento. Saves 0.1, 0.2 e 0.3 recebem uma fauna nova e coleção vazia.
- Importação e smoke test local passaram; a cobertura inclui predação, abandono, batalha, vínculo, recuperação e restauração de uma batalha ativa.

## Resultado estável

- Implementação entregue em `ebd98338d5a8625a7522887ac5c41d5c78dc7281`; documentação publicada antes do código em `2f46393`.
- Actions run [#21](https://github.com/yRickzC/PES_AIFactory/actions/runs/50273807318) passou em smoke test, exports Android/Web/Windows, uploads de artefatos e deploy Pages.
- O escopo usa sete criaturas de três templates, uma receita de captura, batalhas 1×1 e uma habilidade de vínculo; catálogo extenso, evolução, equipamentos e fauna de outros planetas ficam para depois.
- Próximo pacote: [`update-0.5-vila-viva.md`](update-0.5-vila-viva.md), primeiro ciclo de vila, profissão, relação e reputação.
