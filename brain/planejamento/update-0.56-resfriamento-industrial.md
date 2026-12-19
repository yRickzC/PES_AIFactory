# Update 0.56 — Resfriamento industrial

## Origem

O Update 0.45 já pausa máquinas e logística em áreas congeladas até um aquecedor ligado cobrir sua posição. O bioma vulcânico e a temperatura por célula permitem completar a regra para áreas muito quentes, em linha com a visão de fábricas sujeitas ao clima do planeta.

O pacote fica na fábrica, que é a primeira prioridade de validação do jogo. Não adiciona novos materiais nem uma simulação climática por quadro.

## Objetivo

Permitir que a fábrica opere nos extremos térmicos do primeiro planeta. Em uma região muito quente, o jogador instala e alimenta um cooler; a máquina retoma a mesma carga e o mesmo progresso depois de receber refrigeração.

## Escopo fechado

- Usar a temperatura ambiental determinística já atribuída a cada célula. Só células acima do limite industrial de calor exigem resfriamento; temperaturas moderadas continuam funcionando como hoje.
- Adicionar `cooler` por Shift+F2 e pela hotbar de toque. O custo é 2 placas de alumínio, 1 placa de aço e 1 circuito.
- O cooler é infraestrutura térmica, requer a rede elétrica e consome uma vaga de capacidade, como o aquecedor. Ele cobre até quatro células em alcance ortogonal e não exige resfriamento próprio.
- Máquinas, correias e trens cobertos por um cooler alimentado operam em áreas quentes. Sem cooler ou sem energia, pausam sem descartar carga, filas, combustível ou progresso parcial.
- A regra de frio e aquecedores permanece igual. Áreas temperadas não exigem nenhum dos dispositivos.
- Usar desenho vetorial feito no Godot, texto de estado compreensível e contagem técnica no painel F3. Sem geração de imagens ou sons.
- Persistir o cooler como construção normal; saves existentes permanecem em v43 e não precisam de migração.

## Fora do escopo

- Resfriamento de jogador ou criaturas, dano ambiental e mudança dinâmica de temperatura.
- Planetas adicionais, clima em órbita, desgaste de máquina, recursos ou receitas novas.
- Alterações na regra de frio já estável ou na capacidade total do gerador.

## Verificação e entrega

- Rodar importação Godot, suíte completa de gameplay e `graphify update .`.
- Verificar temperaturas logo abaixo e acima do limite, cooler desconectado, sem energia e alimentado, borda de alcance, consumo elétrico e retomada de carga/progresso.
- Verificar que o aquecedor continua funcionando em área fria e que máquinas em temperatura moderada não param.
- Verificar hotbar touch, atalho desktop, preview e ícone do cooler, custo e persistência em save v43.
- Fazer o primeiro push de documentação antes do código; depois publicar a implementação em `master` e aguardar gameplay, exports Android/Web/Windows e Pages verdes.

## Critérios de saída

- Um cooler aparece na hotbar e pode ser selecionado por Shift+F2 no desktop.
- Células com temperatura acima do limite pausam a produção e a logística sem um cooler ligado em alcance; o cooler usa uma vaga da rede.
- Ao ligar o cooler, máquinas no alcance retomam exatamente o estado de carga e progresso que haviam preservado.
- A área alcançada termina a quatro passos ortogonais, e células fora do alcance continuam quentes.
- O aquecedor continua resolvendo a região fria e o terreno temperado não sofre pausa.
- Construções cooler sobrevivem a salvar/carregar em v43; saves antigos continuam carregando.
- Gameplay, Android, Web, Windows e Pages passam no Actions.

## Registro de execução

- **Estado inicial:** Update 0.55 estável; plano `4082775` e código `a679b22`, Actions #128 verdes.
- **Push documental:** `85a1260`; Actions #129 verde em gameplay, Android/Web/Windows e Pages.
- **Verificação local:** importação Godot e suíte completa de gameplay passaram, incluindo pausa/retomada térmica e persistência do cooler.
- **Push de código:** `5e81287`.
- **Actions:** #130 passou em gameplay, exports Android/Web/Windows e Pages; Update 0.56 estável.
