# Update 0.74 — Contratos pela janela de NPC

## Origem

Os Updates 0.9 e 0.11 já permitem contratar um ferreiro para a fundidora e uma fazendeira para um canteiro. O Update 0.73 acrescentou moradores procedurais com as mesmas profissões. A contratação, porém, depende de uma tecla `P` e as janelas de conversa não mostram o posto, os requisitos ou o estado do contrato. No celular não há um botão de trabalho.

Esta fatia melhora o uso das profissões e dos moradores novos sem duplicar a simulação já existente.

## Objetivo

Permitir ver e administrar um contrato de trabalho a partir da janela do morador, usando o mesmo fluxo de contratação e demissão em desktop e mobile.

## Escopo fechado

### Janela do morador

- Mostrar profissão, pedido, relação, estado de contrato e máquina/posto que a pessoa pode operar.
- Para fazendeiros e ferreiros, incluir um botão de contexto: `Contratar` sem contrato e `Dispensar` com contrato ativo.
- Exibir os requisitos de contratação e o motivo exato quando faltarem amizade, pedido concluído, acesso ou posto livre.
- Após fechar e reabrir a janela, refletir a atribuição ou demissão atual.
- Ocultar o controle de trabalho para comerciante, explorador e moradores que não tenham um tipo de contrato nesta fatia.

### Controles e compatibilidade

- Ligar o botão à função já usada pelo atalho `P`, preservando sua validação e efeitos.
- Fazer o botão funcionar com clique, toque e controle de mouse; manter `P` para quem prefere teclado.
- Manter contratos de um funcionário por máquina, rotina de expediente e bônus já definidos para a fundidora e a fazenda.
- Não alterar o save v43: a associação atual entre morador e posto já é serializada.

## Regras de implementação

- Não contratar automaticamente nem conceder itens, dinheiro ou reputação ao atribuir o trabalho.
- Recusar contratação se o NPC estiver hostil/ameaçado, o pedido não tiver sido concluído, a relação for menor que 20 ou não houver posto acessível e livre.
- Reutilizar as verificações de contratação e os caminhos de produção dos Updates 0.9, 0.11 e 0.58.
- Manter cada script tocado com no máximo 400 linhas.

## Fora deste pacote

- Salários, trabalho forçado, fuga, sabotagem, novos tipos de máquina, novos ofícios e novas regras de produção.
- Trabalho de comerciantes, exploradores e tripulantes de nave.
- Novas espécies, diálogos gravados, geração de imagens ou sons.

## Tarefas

- [x] Publicar este plano em `master` antes do código do Update 0.74.
- [x] Acrescentar um botão de contrato dinâmico à janela para fazendeiro e ferreiro.
- [x] Mostrar posto, estado do contrato e requisitos de contratação junto ao diálogo.
- [x] Encaminhar o botão de desktop e mobile ao fluxo já usado por `P`.
- [x] Verificar contratação e demissão, ausência de posto, hostilidade, requisitos sociais e demais profissões.
- [x] Importação e suíte completa passaram localmente; Actions #155 passou gameplay, exports Android/Web/Windows e Pages. A sessão gráfica continuou indisponível para inspeção visual.

## Critérios de saída

- A janela informa o posto e requisitos do NPC e mostra `Contratar` ou `Dispensar` conforme o contrato salvo.
- Um fazendeiro qualificado pode assumir um canteiro e um ferreiro qualificado pode assumir uma fundidora pela janela em desktop e mobile.
- A contratação continua limitada a um trabalhador por posto e não produz fora do horário ou sem alcançar a estação.
- Hostilidade, ameaça, pedido incompleto, relação insuficiente e falta de posto livre continuam impedindo a contratação.
- Os outros ofícios não mostram controles de trabalho falsos; a tecla `P` continua compatível.
- Save v43 preserva a atribuição sem migração; importação, suíte e pipeline Android/Web/Windows/Pages passam.
