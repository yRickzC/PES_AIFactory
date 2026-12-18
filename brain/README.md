# Brain do PES_AIFactory

Este diretório guarda a memória de projeto entre conversas e entre etapas do loop. Ele separa o que veio da visão do usuário das propostas feitas pelo assistente.

## Categorias

- [`planejamento/`](planejamento/) — visão recebida, regras de design, roadmap e tarefas acordadas.
- [`ideias-assistente/`](ideias-assistente/) — propostas, críticas, riscos e decisões provisórias do assistente. Nada aqui substitui uma ideia do usuário sem registrar a mudança.

## Como atualizar o Brain

Quando chegar um novo áudio ou prompt:

1. Condensar o conteúdo novo e compará-lo com o que já está documentado.
2. Acrescentar ideias novas na categoria certa; se algo já foi implementado, registrar como concluído em vez de replanejar.
3. Atualizar roadmap, tarefas e decisões afetadas antes de programar.
4. Preservar a origem das decisões: `Visão do usuário`, `Proposta do assistente` ou `Decisão provisória`.
5. Consultar o Graphify para navegar relações relevantes quando o grafo estiver disponível; atualizar o grafo depois de mudanças no código.

## Ciclo de entrega

Cada atualização percorre: idealização → documentação e tarefas → push da documentação em `master` → implementação a partir dos `.md` → verificações e deploy → correções até a atualização ficar estável → push do código em `master` → próxima atualização. Esta sequência foi pedida pelo usuário para manter a documentação recuperável antes de cada etapa de código. O escopo desta sessão é trabalhar continuamente até o limite autorizado de cinco horas ou até o usuário interromper.

Não iniciar uma atualização sem revisar o Brain. Não misturar propostas do assistente com requisitos atribuídos ao usuário. Evitar geração de imagem e áudio e manter os custos de ferramentas baixos; usar formas e recursos simples enquanto isso for suficiente.

## Estado atual

- Repositório: `PES_AIFactory`, branch `master`.
- Projeto: Godot; o workflow existente prepara exports Android, Web e Windows.
- Ainda não há sistemas de gameplay documentados como implementados; a primeira entrega precisa ser pequena e jogável, não uma tentativa de construir de uma vez a visão completa.
- Esta é a primeira consolidação da visão do jogo. Consulte [`planejamento/roteiro-de-versoes.md`](planejamento/roteiro-de-versoes.md) para o primeiro pacote de implementação.
