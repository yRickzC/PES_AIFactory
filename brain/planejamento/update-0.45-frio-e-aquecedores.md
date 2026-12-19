# Update 0.45 — Frio ambiental e aquecedores

## Objetivo

Fazer uma região fria do primeiro planeta alterar a produção. Máquinas e logística param no frio até um aquecedor alimentado pela rede elétrica cobrir sua posição.

## Origem e decisões de escopo

O usuário pediu planetas em que máquinas possam deixar de funcionar por causa do ambiente e precisem de aquecedores. Depois da amostra vulcânica do 0.44, esta versão adiciona a primeira regra de temperatura com regiões e clima gerados por seed. A implementação fica restrita ao planeta atual.

## Escopo fechado

- Adicionar o bioma congelado por geração procedural determinística, sem alterar a clareira inicial.
- Representar o bioma com cores de gelo e neve e exibir seu nome no HUD. A região fria não cria um planeta separado nem adiciona recursos.
- Adicionar o `heater`, selecionado com Shift+4, conectado ao gerador e aos postes existentes e com custo de 2 placas de aço e 1 circuito.
- Um aquecedor consome 1 unidade da capacidade elétrica e cobre células até 4 passos ortogonais.
- Dentro do bioma congelado, máquinas de extração, processamento e logística ficam paradas sem um aquecedor alimentado no alcance. Geradores, postes e o próprio aquecedor continuam operando.
- A parada preserva fila, carga e progresso parcial. Quando a rede volta ou um aquecedor entra no alcance, a máquina retoma o trabalho.
- Fora do bioma congelado, máquinas continuam com o comportamento atual. O equipamento usa o estado de energia derivado da rede, sem exigir novo item ou versão de save.

## Fora deste pacote

- Uma simulação contínua de temperatura e clima, mudanças de estação ou mais planetas.
- Resfriadores para regiões quentes, dano ambiental ou desgaste de máquinas.
- Novas fontes de energia, itens, receitas ou upgrades de gerador.

## Tarefas

### Documentação

- [x] Registrar a regra de frio e aquecimento solicitada antes do código.
- [x] Atualizar o Brain com o estado estável 0.44 e este próximo pacote.
- [ ] Publicar o plano em `master` e confirmar Actions verde antes de alterar código.

### Produção

- [ ] Gerar bioma congelado por seed, sem cobrir a área inicial.
- [ ] Adicionar o aquecedor e integrá-lo à rede elétrica existente.
- [ ] Parar e retomar produção e logística conforme o alcance de aquecimento.
- [ ] Atualizar preview, HUD e nomes do novo bioma e aquecedor.
- [ ] Atualizar Graphify e revisar o diff.

### Verificação e entrega

- [ ] Verificar bioma congelado reproduzível, área inicial segura e seeds testados.
- [ ] Verificar aquecedor sem energia/fora da rede, aquecedor ligado e o limite do alcance.
- [ ] Verificar que máquinas frias preservam fila e retomam; máquinas fora do frio não param.
- [ ] Verificar que saves existentes preservam máquinas, aquecedores, energia e cargas.
- [ ] Rodar gameplay smoke e inicialização headless.
- [ ] Confirmar exports Android/Web/Windows e Pages no GitHub Actions.
- [ ] Fazer o segundo push de código em `master` e aguardar Actions verde.

## Critérios de saída

- O mesmo seed gera as mesmas regiões frias, e a clareira inicial permanece segura.
- Uma máquina dentro do bioma congelado só opera quando coberta por aquecedor ligado à rede.
- Um aquecedor consome capacidade elétrica, cobre o alcance indicado e não se aquece sozinho.
- Máquinas frias pausam sem perder carga ou progresso e retomam quando recebem calor.
- Máquinas fora do bioma congelado continuam operando sem aquecedor.
- Saves v35 preservam os equipamentos e estados de fábrica existentes.
- Gameplay, exports e deploy passam no GitHub Actions.

## Registro de execução

- **Estado anterior:** Update 0.44 estável; documentação `2c12bbd`/Actions #102 e código `363594b`/Actions #103.
- **Push documental:** pendente.
- **Actions documental:** pendente.
- **Verificação local:** pendente.
- **Push de código e Actions:** pendentes.
