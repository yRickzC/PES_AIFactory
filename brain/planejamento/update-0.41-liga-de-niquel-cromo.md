# Update 0.41 — Liga de níquel e cromo

## Objetivo

Transformar dois elementos do catálogo periódico já extraíveis em uma liga industrial útil. A atualização aprofunda o sistema de receitas sem criar uma cadeia extensa de intermediários.

## Origem e decisões de escopo

- **Visão do usuário:** usar os elementos químicos em receitas com propósito, combinar minérios para obter ligas especiais e manter a fábrica desafiadora pela logística, não por subreceitas inúteis.
- O catálogo do Update 0.40 já contém níquel (Ni, número atômico 28) e cromo (Cr, número atômico 24), com IDs de recurso persistentes.
- A receita de nichrome transforma 2 minérios de níquel e 2 minérios de cromo em 1 barra na fundidora. Ela não exige produzir peças intermediárias.
- A liga terá uso imediato na construção de uma perfuradora avançada, além de poder ser transportada, armazenada e negociada pelos sistemas existentes.
- Adicionar o modo sem renumerar os modos anteriores, para preservar receitas selecionadas em saves. No automático, escolher nichrome quando houver os dois insumos completos; sem isso, manter as receitas já existentes.
- A expansão da aplicação de outros elementos continuará em versões 0.x; nenhuma ideia própria do assistente entra antes da conclusão do escopo do usuário.

## Escopo fechado

- Adicionar a receita de nichrome à fundidora, com modo selecionável e detecção no modo automático quando os dois minérios necessários estiverem disponíveis.
- Produzir uma barra de nichrome a partir de 2 minérios de níquel e 2 minérios de cromo.
- Manter os dois insumos no buffer se algum estiver faltando ou se a saída não puder receber o produto; nunca consumir receita sem garantir o espaço de saída.
- Exigir 1 barra de nichrome na construção de uma perfuradora avançada nova, preservando construções existentes e custos já pagos.
- Integrar o produto à identificação de itens, inventário, esteiras, depósitos, filtros, transporte ferroviário e mercado sem criar exceções frágeis.
- Atualizar a persistência de v31 para v32 e migrar saves sem apagar estado industrial, recursos ou descoberta.
- Mostrar o modo da fundidora de forma curta e legível, mantendo os selos já existentes.

## Fora deste pacote

- Novas máquinas, tipos de energia, planetas ou sistemas de liga além da receita de nichrome.
- Cadeias químicas longas ou subprodutos que não tenham uma aplicação jogável imediata.
- Ideias próprias do assistente antes de todos os requisitos do usuário chegarem a uma 1.0 estável.

## Tarefas

### Documentação

- [x] Registrar a necessidade de aplicação útil para elementos e ligas.
- [x] Atualizar o sistema químico, roadmap e lista de tarefas.
- [x] Publicar este plano em `master` e confirmar o workflow documental antes do código.

### Produção

- [x] Adicionar receita de nichrome por minério de níquel e cromo à fundidora manual e automática.
- [x] Integrar nichrome à construção da perfuradora avançada e aos sistemas atuais de item e mercado.
- [x] Preservar modos de receita anteriores e atualizar saves v31→v32 sem perda.
- [x] Atualizar Graphify e revisar o diff.

### Verificação e entrega

- [x] Testar receita manual/automática, falta de insumo, saída bloqueada e conservação dos buffers.
- [x] Testar produção e transporte do nichrome por esteira, depósito e trem.
- [x] Testar custo da perfuradora avançada e ofertas de compra/venda da liga.
- [x] Cobrir save/load e migração v31, preservando construções, receitas, cargas e inventário.
- [x] Rodar o fluxo de gameplay e o smoke local.
- [x] Revisar o diff com `git diff --check`.
- [x] Fazer o segundo push de código em `master` e aguardar Actions verde para Android/Web/Windows e Pages.

## Critérios de saída

- Níquel e cromo podem ser combinados numa receita curta e visível de fundidora.
- A liga tem uma aplicação de progressão real na perfuradora avançada e funciona com a logística existente.
- Insumos e saída nunca são perdidos por bloqueio ou falta de capacidade.
- Saves v31 migram para v32 sem perder o estado anterior.
- Gameplay, exports e deploy passam no GitHub Actions.

## Registro de execução

- **Push documental:** commit `56f04ab` em `master`.
- **Actions documental:** run #96 verde; exports Android/Web/Windows, gameplay smoke e Pages.
- **Verificação local:** gameplay suíte `godot --headless --path . --script tests/verify_game.gd`, smoke `godot --headless --path . --quit-after 2`, `graphify update .` e `git diff --check` aprovados.
- **Push de código:** commit `63c1ef7` em `master`.
- **Actions do código:** run #97 verde para gameplay smoke, exports Android/Web/Windows, uploads e deploy Pages; Update 0.41 estável.
