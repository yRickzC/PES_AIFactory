# Update 0.40 — Catálogo periódico de recursos

## Objetivo

Preparar uma representação consistente e expansível dos 118 elementos químicos solicitados pelo usuário, conectando o catálogo ao ciclo de recursos do jogo sem quebrar as partidas existentes. A fábrica continua como foco desta atualização.

## Origem e decisões de escopo

- **Visão do usuário:** usar todos os elementos da tabela periódica; planetas podem ter recursos diferentes e receitas equivalentes devem permitir mais de uma rota para resultados industriais.
- O catálogo é dado do jogo, não uma lista decorativa: cada registro possui número atômico, símbolo, nome em português, classe de origem e identificador estável.
- Preservar os identificadores já gravados para cobre, carbono, ferro, silício e alumínio. Traduções e rótulos nunca alteram IDs de save, receitas ou filtros.
- Separar recursos naturais, gases/líquidos extraíveis e materiais sintéticos que precisem de uma cadeia avançada. O catálogo informa a origem; updates seguintes antes da 1.0 implementam todas as rotas e receitas necessárias.
- Manter abundância e distribuição limitadas e determinísticas por seed/região. O catálogo completo não significa colocar 118 veios em cada área inicial.
- Todo item lançado deve ter utilidade imediata em venda, processamento, pesquisa ou construção. As rotas industriais mais profundas podem ser divididas em updates, mas nenhum elemento pode permanecer inalcançável ou sem uso no marco 1.0.
- Não adicionar áudio ou imagens geradas; aproveitar ícones e formas já usados no jogo.

## Escopo fechado

- Definir um único catálogo com os 118 elementos, números atômicos sem lacunas, símbolos únicos e nomes em português.
- Dar a cada registro uma origem de recurso, uma classe de abundância/progressão e um ID estável; manter aliases para os cinco minérios já usados.
- Exibir uma consulta compacta do catálogo que mostre elementos descobertos e indique a classe/origem conhecida sem ocupar o HUD permanente.
- Integrar os itens liberados aos sistemas existentes de inventário, mineração, transporte, armazenamento e venda.
- Dar preço inicial coerente e uso de comércio a cada elemento já disponibilizado; preservar as receitas úteis de cobre/carbono, ferro, silício e alumínio.
- Versionar a persistência para que saves v30 migrem sem perder estoques, cargas de esteira, depósitos, receitas selecionadas, edifícios e recursos extraídos.
- Registrar as rotas ainda não implementadas como trabalho obrigatório de versões 0.x futuras, cobrindo elementos naturais, voláteis e sintéticos antes da 1.0.

## Fora deste pacote

- Criar todas as cadeias de transformação finais em uma única atualização; receitas profundas serão adicionadas por pacotes 0.x seguintes, sempre com usos verificáveis.
- Adicionar novos planetas, mineração espacial, reatores, naves ou sistemas de logística entre planetas. São requisitos do usuário antes da 1.0 e terão seus próprios updates.
- Adicionar ideias próprias do assistente antes da conclusão do escopo do usuário.

## Tarefas

### Documentação

- [x] Registrar a regra de que 1.0 depende da implementação estável de todo o escopo original do usuário.
- [x] Corrigir o roadmap para mover a era espacial e os demais requisitos para antes de 1.0.
- [x] Publicar este plano antes de alterar código.

### Produção

- [x] Implementar e validar o catálogo canônico dos 118 elementos.
- [x] Migrar IDs antigos sem renomear recursos persistidos.
- [x] Integrar catálogo, descoberta e origem à interface sem sobrecarregar o HUD.
- [x] Permitir a circulação/venda dos recursos cadastrados e manter utilidade para cada item disponibilizado.
- [x] Migrar saves v30 para a nova estrutura sem perda de estado.

### Verificação e entrega

- [x] Testar quantidade e unicidade dos 118 registros, aliases antigos e distribuição determinística.
- [x] Testar consulta do catálogo, comércio e transporte dos elementos adicionados.
- [x] Cobrir save/load e migração v30, incluindo inventário e cargas já existentes.
- [x] Rodar gameplay smoke local e smoke de inicialização.
- [ ] Confirmar exports Android/Web/Windows e deploy Pages pelo Actions.
- [ ] Fazer o push de código depois de o push documental e seu workflow passarem.

## Critérios de saída

- O catálogo possui exatamente 118 elementos com números de 1 a 118 e símbolos únicos.
- O início continua compatível com partidas existentes e mantém as receitas básicas úteis.
- Não há item disponibilizado sem uma função no jogo.
- Saves v30 e versões anteriores cobertas pela migração mantêm recursos e construções.
- Smoke test, exportações e Pages passam no GitHub Actions.

## Registro de execução

- **Push documental:** commit `8a9264b` em `master`; Actions run #94 verde.
- **Verificação local:** `godot --headless --path . --script tests/verify_game.gd`, `godot --headless --path . --quit-after 2`, `graphify update .` e `git diff --check` aprovados.
- **Push de código:** commit `a10a51d` em `master`.
- **Actions do código:** run #95 verde para gameplay smoke, exports Android/Web/Windows, uploads e deploy Pages; Update 0.40 estável.
