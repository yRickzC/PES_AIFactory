# Update 0.38 — Alumínio industrial

## Objetivo

Dar sequência ao pedido de uma indústria com muitos elementos úteis, começando uma cadeia curta de alumínio que alimente uma melhoria logística existente. A placa de alumínio passa a ser um material de construção da esteira rápida.

## Origem e decisão de escopo

**Visão do usuário:** a fábrica é prioridade; o catálogo químico deve cobrir os elementos da tabela periódica antes de 1.0, com receitas úteis, equivalências de recursos e cadeias que não se tornem excessivamente longas.

**Decisão de recorte:** este update adiciona somente o próximo elemento e uma aplicação existente. É uma etapa incremental do requisito do usuário; não declara o catálogo químico completo nem inicia ideias próprias do assistente.

## Escopo fechado

- Gerar depósitos determinísticos de minério de alumínio fora da clareira inicial, com preferência regional e proteção a água, recursos, fauna, vilas, cidades, dungeons e construções.
- Permitir extração manual e pelas perfuradoras de superfície existentes.
- Processar minério de alumínio em placas de alumínio na fundidora, com seleção direta e modo automático.
- Integrar minério e placa ao inventário, HUD, esteiras, depósitos, filtros, trem e armazenamento.
- Exigir placa de alumínio ao construir esteiras rápidas novas; esteiras já colocadas continuam funcionando.
- Avançar o save para v30. Saves v29 recebem depósitos gerados pela seed somente em células livres, sem sobrescrever recursos, construções ou progresso existentes.
- Preservar custos das outras máquinas, velocidade das esteiras, ponto inicial garantido e demais receitas.

## Fora deste pacote

- Implementar os outros elementos, suas famílias minerais e receitas úteis; seguem no escopo pré-1.0.
- Catálogo jogável completo dos 118 elementos, novos planetas, substituições entre planetas ou foguetes.
- Novas máquinas, efeitos visuais elaborados, imagens ou sons.

## Tarefas

### Documentação

- [x] Registrar o Update 0.37 estável: código `cdec09e`, Actions run #89 verde.
- [x] Publicar este plano em `master` e esperar Actions verde antes de implementar: commit `d20c7b2`, run #90 verde.

### Produção

- [x] Gerar depósitos determinísticos de minério de alumínio sem invadir áreas protegidas nem cobrir recursos existentes.
- [x] Ligar mineração, fundição da placa e identificação visual do modo na fundidora.
- [x] Integrar os dois itens à logística atual e ao custo de construção da esteira rápida.
- [x] Salvar v30 e migrar v29 preservando estado existente.

### Verificação e entrega

- [x] Testar repetibilidade por seed, distribuição regional e proteção de construções durante migração.
- [x] Testar mineração manual/mecânica, receita automática/escolhida, placa via esteira, reconhecimento e filtro do depósito, mais custo da esteira rápida.
- [x] Testar saves v30 e migração v29.
- [x] Rodar gameplay, smoke headless, `graphify update .` e `git diff --check` localmente.
- [x] Fazer push do código e confirmar Actions verde para gameplay, exports Android/Web/Windows, uploads e Pages: commit `74ec3ea`, run #91.

## Critérios de saída

- Alumínio aparece em depósitos determinísticos fora da área inicial e pode ser minerado.
- A fundidora transforma minério em placa, e a cadeia funciona com seleção explícita e automática.
- A placa tem uso imediato e legível na construção de esteiras rápidas novas.
- Saves v29 carregam sem perda e recebem depósitos apenas em células livres.
- Gameplay, exports Android/Web/Windows, uploads e Pages passam no Actions.

## Resultado estável

- Código: `74ec3ea`; Actions run #91 concluído com sucesso, incluindo gameplay, exports Android/Web/Windows, uploads e Pages.
- Plano: `d20c7b2`; Actions run #90 concluído com sucesso.

## Registro de execução

- **Push documental:** commit `d20c7b2` em `master`; Actions run #90 verde antes da implementação.
- **Verificação local:** gameplay (`godot --headless --path . --script tests/verify_game.gd`), smoke (`godot --headless --path . --quit-after 2`), `graphify update .` e `git diff --check` aprovados.
- **Push de código:** commit `74ec3ea` em `master`.
- **Actions do código:** run #91 verde, com gameplay, exports Android/Web/Windows, uploads e Pages.
