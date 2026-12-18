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
- [ ] Publicar este plano em `master` e esperar Actions verde antes de implementar.

### Produção

- [ ] Gerar depósitos determinísticos de minério de alumínio sem invadir áreas protegidas nem cobrir recursos existentes.
- [ ] Ligar mineração, fundição da placa e identificação visual do modo na fundidora.
- [ ] Integrar os dois itens à logística atual e ao custo de construção da esteira rápida.
- [ ] Salvar v30 e migrar v29 preservando estado existente.

### Verificação e entrega

- [ ] Testar repetibilidade por seed, distribuição regional e proteção de construções durante migração.
- [ ] Testar mineração manual/mecânica, receita automática/escolhida, placa via esteira/depósito e custo da esteira rápida.
- [ ] Testar saves v30 e migração v29.
- [ ] Rodar gameplay, smoke headless, `graphify update .` e `git diff --check` localmente.
- [ ] Fazer push do código e confirmar Actions verde para gameplay, exports Android/Web/Windows, uploads e Pages.

## Critérios de saída

- Alumínio aparece em depósitos determinísticos fora da área inicial e pode ser minerado.
- A fundidora transforma minério em placa, e a cadeia funciona com seleção explícita e automática.
- A placa tem uso imediato e legível na construção de esteiras rápidas novas.
- Saves v29 carregam sem perda e recebem depósitos apenas em células livres.
- Gameplay, exports Android/Web/Windows, uploads e Pages passam no Actions.

## Registro de execução

- Plano e implementação pendentes.
