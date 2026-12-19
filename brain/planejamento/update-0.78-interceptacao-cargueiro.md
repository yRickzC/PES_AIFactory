# Update 0.78 — Interceptação e saque de cargueiro

## Origem

O usuário quer poder interceptar uma nave cargueira, descobrir de onde ela veio e para onde leva seus itens, e atacar rotas de transporte com consequências coerentes. A rede de cargueiros e o diário de eventos já mostram carga, origem, destino e histórico, mas a interação ainda termina na inspeção do manifesto.

## Objetivo

Transformar o encontro com um cargueiro em uma escolha jogável: preparar armas e módulo de abordagem, gastar munição e combustível para desabilitar a nave, então recolher a carga sem duplicá-la nem exceder o porão.

## Escopo fechado

### Preparar a nave

- Adicionar módulos conectáveis e com massa para canhão orbital e cápsula de abordagem. Fabricá-los com placas, circuitos e outros materiais que já existem, na oficina da nave.
- Só habilitar interceptação enquanto o jogador estiver na mesma órbita de um cargueiro carregado e dentro da janela real da rota.
- Exibir no diário se faltam módulos, placas de ferro como munição, combustível além da reserva calculada de retorno ou capacidade livre no porão.

### Combate e abordagem

- A interação é manual: cada disparo reduz um ponto de integridade do cargueiro, consome uma placa de ferro da carga do jogador e um combustível em manobra evasiva. O cargueiro precisa de três impactos para ser desabilitado; o cálculo de cada disparo preserva o combustível mínimo de retorno da órbita atual ao planeta inicial.
- A nave desabilitada continua sendo um evento ativo no diário e aceita abordagem apenas com a cápsula instalada.
- Transferir itens do manifesto para o porão conforme a capacidade disponível. Se a carga não couber toda, deixar o saldo no destroço para nova tentativa enquanto ele permanecer na órbita.
- Registrar ataques, manifesto restante e saque no mesmo evento. Ao recolher tudo, encerrar a remessa como interceptada e deixar claro que o destino não recebeu aquela entrega; não gerar uma segunda cópia do cargueiro nem do saque.
- Preservar a relação causal da rota: a mina do cinturão continua sendo a origem e o estaleiro de reparo continua sendo o destino registrados no computador.

### Save e compatibilidade

- Salvar os novos módulos na nave e a integridade, manifesto restante e resultado da abordagem no diário de eventos; incrementar o save para v47.
- Save v46 carrega a nave sem os novos módulos, eventos de inspeção continuam válidos e nenhum cargueiro já interceptado reaparece com a carga intacta.

## Fora deste pacote

- PvP, interior navegável da nave, combate entre NPCs, escolta armada e rede de comércio entre galáxias.
- Novas imagens, áudio ou uma simulação tática em tela separada; a interação usa o diário de eventos existente.

## Verificação

- Validar restrições de órbita, janela, canhão, cápsula, munição, combustível de retorno e capacidade de carga.
- Confirmar três disparos reduzem a integridade uma vez cada, a abordagem recolhe somente o manifesto restante e a remessa fica marcada como perdida no destino.
- Salvar/carregar antes do combate, após desabilitar e após saque parcial; migrar v46 sem alterar eventos ou módulos antigos.
- Rodar importação e suíte Godot completa; o Actions deve passar gameplay, Android, Web, Windows e Pages antes do update seguinte.

## Critérios de saída

- Sem canhão/munição, nenhuma placa ou combustível é consumido; sem cápsula, não se pode abordar.
- O combustível mínimo calculado para a rota de volta nunca é gasto no último disparo.
- Saque parcial não perde nem duplica itens, e continua limitado à capacidade do porão.
- Resultado e manifesto do cargueiro interceptado permanecem corretos após save/load e não aparecem como carga intacta ao retornar à órbita.
- Importação, suíte e workflow completo ficam verdes.

## Tarefas

### Design e documentação

- [x] Registrar este escopo no Brain e publicar o plano em `master` antes do código.
- [x] Atualizar o roteiro, as tarefas e o histórico do Brain com o 0.77 estável.

### Produção

- [ ] Implementar os módulos de canhão e cápsula, pesos, receitas e controles na oficina.
- [ ] Integrar disparos, manobras, integridade, abordagem e saque ao evento de cargueiro existente.
- [ ] Persistir o combate/manifesto no save v47 e preservar migração v46.

### Verificação e entrega

- [ ] Cobrir combate, munição, combustível de retorno, saque parcial, idempotência e save/load.
- [ ] Executar importação e suíte completa; atualizar o Graphify e conferir limites de tamanho dos scripts.
- [ ] Corrigir falhas até Actions ficar verde em gameplay, Android, Web, Windows e Pages.
- [ ] Fazer o push de código em `master` e confirmar a estabilidade antes de iniciar o próximo update.
