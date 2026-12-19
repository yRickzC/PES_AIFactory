# Update 0.58 — Ferreiro abastece a fundidora

## Origem

O usuário pediu que moradores recrutados possam trabalhar na fábrica, colocando itens nas máquinas. O Update 0.9 contratou o ferreiro para operar uma fundidora e concedeu +50% de velocidade durante o expediente; esta etapa fecha uma parte prática da tarefa dele, usando o estoque que já existe na logística.

## Objetivo

Deixar a fundidora contratada funcionar com menos abastecimento manual, sem criar recursos, receita paralela, vantagem fora do horário de trabalho ou novas regras de save.

## Escopo fechado

- Durante o expediente, um ferreiro cooperativo contratado para a fundidora vinculada pode retirar minério de um depósito de armazenamento adjacente ortogonalmente e colocá-lo no buffer de entrada da própria máquina.
- O trabalhador só adiciona itens que a receita selecionada ainda precisa. No modo automático, respeita as receitas que o jogo já consegue resolver; receitas explícitas recebem primeiro os componentes ausentes.
- Transferir no máximo uma unidade por intervalo curto e nunca ultrapassar a capacidade existente. Não retirar minério se o buffer já contém uma receita pronta para produzir.
- Consumir exatamente uma unidade do depósito para cada unidade inserida. Sem depósito adjacente, minério compatível ou espaço no buffer, parar sem perder ou duplicar itens.
- Manter os requisitos existentes de contratação, vínculo, turno, proximidade, abrigo e hostilidade. O ferreiro continua dando somente o bônus de velocidade atual enquanto estiver ativo no posto.
- Exibir na interação de contratação e no status da fundidora que o trabalhador precisa de um depósito adjacente; quando estiver sem suprimento, diferenciar a falta de minério e a falta de depósito.
- Preservar esteiras, seleção de receita, produção/saída e todos os saves v43; o timer do abastecimento, se usado, é transitório.
- Manter os arquivos de script/teste abaixo de 400 linhas, criando um módulo/extensão pequeno se necessário.

## Fora do escopo

- Contratar qualquer profissão para qualquer máquina ou automatizar fazendas, montadoras e refinarias.
- Trabalho forçado, salários, turnos configuráveis, transporte de itens entre depósitos ou rotas de NPCs.
- Mudança de receitas, bônus de velocidade, capacidade de buffer, energia, temperatura, economia ou versão do save.

## Verificação e entrega

- Cobrir contratação ativa, fora do turno, trabalhador ausente/inativo, receita explícita e automática, minério disponível/ausente e depósito adjacente/ausente.
- Confirmar que só o minério necessário é transferido, cada retirada reduz o estoque do depósito em uma unidade, o buffer respeita a capacidade e produção pronta não é sobreabastecida.
- Confirmar que as regras atuais de +50%, hostilidade, abrigo, proximidade, esteiras e save/load v43 continuam funcionando.
- Rodar importação Godot, suíte completa de gameplay e `graphify update .`.
- Fazer o primeiro push documental em `master`; depois da implementação e das verificações, fazer o segundo push e aguardar gameplay, Android/Web/Windows e Pages verdes.

## Critérios de saída

- Um ferreiro contratado abastece apenas sua fundidora e apenas durante o expediente, retirando os insumos necessários de um depósito adjacente.
- Nenhum item é criado, descartado, duplicado ou colocado acima da capacidade; as receitas existentes continuam produzindo.
- O jogador entende pelo feedback da máquina por que o abastecimento está ou não ocorrendo.
- Saves v43 permanecem compatíveis e Actions passa em gameplay, Android, Web, Windows e Pages.

## Registro de execução

- **Estado inicial:** Update 0.57 estável; documentação `dd9f439` e código `b139dee`, Actions #131/#132 verdes.
- **Push documental:** `72d2a83`.
- **Verificação local:** Godot 4.7.2 importou o projeto; suíte completa de gameplay passou, incluindo fornecedor ausente/diagonal, turno, receita automática/explícita, receita de aço, buffer cheio e save v43.
- **Push de código:** `cab28c7`.
- **Actions:** run #134 verde em gameplay, exports Android/Web/Windows, artefatos e Pages.
