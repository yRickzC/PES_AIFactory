# Update 0.89 — Trabalho coercivo e consequências sociais

## Objetivo

Completar a rota moral da vila: o jogador pode exigir trabalho de um morador ameaçado, mas a coerção tem efeitos duradouros no morador e na cidade. O pacote registra também a auditoria de cobertura que define as pendências para o 0.90 e o fechamento da 1.0.

## Auditoria inicial

- O caminho cooperativo já exige pedido concluído e relação positiva para contratar ferreiro/fazendeiro e convidar tripulantes.
- Intimidar reduz relação e reputação, abandona pedidos e bloqueia o contrato voluntário. Ainda não existe a alternativa solicitada de obrigar o morador a trabalhar.
- O catálogo tem 118 elementos com origem, minério, barra, armazenamento e comércio; o teste confirma conversão genérica minério→barra. A utilidade industrial ainda precisa ser auditada por grupos e fechada no 0.90 sem adicionar receitas redundantes.
- Dungeons, eventos orgânicos e migrações de save já têm pacotes e verificações próprias; a auditoria registra suas evidências e qualquer lacuna restante.
- O PvP 0.88 está estável em rede local. PvP publicado sob HTTPS continua sem WSS verificado.

## Decisões

- A rota coerciva só pode ser usada contra ferreiro ou fazendeiro já ameaçado/hostil e exige um posto compatível livre. A rota amistosa e seus bônus continuam intactos.
- A ação aparece na janela de NPC para toque/mouse. No desktop, `P` contrata normalmente ou, depois da intimidação, força o posto de trabalho.
- O contrato coercivo usa as tarefas e a produção existentes. Cada dia de trabalho aumenta a resistência; ao completar dois dias, o morador escapa e sabota a cidade, perde o posto e não pode ser forçado novamente. A reputação e a integridade urbana sofrem uma penalidade visível.
- O resultado é determinístico: sem sorteio, o jogador consegue prever o custo e não recebe um trabalhador infinito.
- Persistir coerção, resistência e fuga em save v54; saves v53 e anteriores carregam esses campos como neutros.

## Escopo

1. Implementar atribuição coerciva para postos de ferreiro/fazendeiro com os prédios e rotinas que já existem.
2. Tornar o trabalhador coagido funcional durante o expediente sem reabrir pedidos ou bônus de relacionamento.
3. Após dois dias, encerrar o posto, mover o morador para uma rotina de fuga, reduzir reputação/integridade e registrar a consequência na mensagem/HUD.
4. Mostrar a ação e o custo na janela de NPC em desktop e mobile; manter contratação/dispensa voluntária sem regressão.
5. Salvar os novos campos em v54 e migrar v53 mantendo relação, pedido, rotina, identidade e prédio de trabalho.
6. Manter cada GDScript abaixo de 400 linhas.

## Verificação e critérios de saída

- Dois caminhos testados: contrato voluntário continua exigindo relação/pedido; coerção exige intimidação e posto disponível.
- Testar coerção sem prédio, em profissão incompatível, dispensa voluntária, produção no turno e fuga/sabotagem exatamente no segundo dia.
- Salvar/carregar trabalhador coagido e morador que escapou; migrar save v53 sem campos novos sem perder os dados antigos.
- Reexecutar auditoria de elementos, eventos/dungeons e migrações; documentar os achados restantes para 0.90.
- Passar importação, suíte de gameplay, smoke, exports Android/Web/Windows e Pages.

## Fora deste pacote

- Novos ofícios, novos itens periódicos ou trabalho remoto em nave.
- Alterar a rede PvP, adicionar matchmaking ou alegar que Pages hospeda WSS.

## Registro de execução

- Ferreiros e fazendeiros explicitamente intimidados podem trabalhar em um posto compatível. `P` abre/encerra o contrato no desktop; a janela de NPC oferece a mesma ação no toque.
- Iniciar a coerção custa 15 de relação e 8 de reputação. No segundo dia, o morador escapa, deixa a rotina de fuga salva, reduz a integridade da cidade em 12 e a reputação em 10. A rota não pode ser repetida com esse morador.
- Save v54 persiste coerção, resistência e fuga; a migração v53 mantém os contratos antigos e inicia os campos novos em estado neutro.
- A suíte completa local passou, incluindo interface mobile, contrato voluntário, produção, penalidade no segundo dia, persistência v54 e migração v53.
- O código `d347c2d` passou smoke de gameplay, exports Android/Web/Windows, upload e deploy Pages na Actions run #187 (`50558896153`); update 0.89 está estável em `master`.
