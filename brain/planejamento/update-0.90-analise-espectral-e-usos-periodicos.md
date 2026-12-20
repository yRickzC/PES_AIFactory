# Update 0.90 — Análise espectral e usos periódicos

## Objetivo

Dar uso industrial verificável às barras dos 118 elementos sem criar uma receita diferente para cada elemento. A saída entra na logística da fábrica e alimenta uma melhoria opcional da nave.

## Auditoria

- O catálogo tem 118 entradas com IDs estáveis, depósito por seed, barra automática, inventário, depósito e comércio.
- As receitas específicas atuais cobrem materiais como cobre/carbono, ferro, silício, alumínio, níquel/cromo, estanho e urânio. A maioria das barras periódicas ainda termina na venda ou na conversão genérica.
- O sistema já tem modos selecionáveis na fundidora, entrada por esteira, saída por esteira, buffers persistidos e custos de módulos da nave. Usar esses fluxos reduz interfaces e formatos de save novos.
- As fontes do catálogo são 68 minerais, 14 voláteis, 10 radioativos e 26 anomalias. Uma análise espectral comum aceita os produtos das quatro classes.

## Decisões

- Acrescentar um modo **Análise espectral** à fundidora. Ele aceita uma barra de qualquer elemento registrada no catálogo e produz um `spectral_data`; usa o buffer, o temporizador, a esteira e o inventário que já existem.
- Preservar os modos automáticos e as receitas atuais. A barra só é consumida quando a fundidora está explicitamente neste modo; minério cru continua no fluxo normal.
- Usar `spectral_data` para fabricar a peça opcional **matriz espectral** da nave. A matriz reduz em uma unidade o combustível estimado e consumido por trecho de viagem, com custo mínimo de uma unidade.
- Transportar e guardar `spectral_data` nas esteiras e depósitos existentes. Mostrar nome, receita e custo na interface de fábrica/nave.
- Versionar o save como v55; saves v54 continuam com zero dados espectrais e nenhuma matriz instalada.
- Manter uma receita compartilhada por todos os elementos. Testar a cobertura dos 118 IDs, a produção real para uma amostra de cada classe e os trajetos de saída, sem manter uma lista manual de 118 receitas.

## Escopo

1. Implementar a receita espectral na fundidora, aceitando produtos periódicos de entrada e emitindo `spectral_data` pelo inventário ou pela esteira.
2. Preservar os modos antigos, a fundição automática e as ligas de bronze/nichrome.
3. Adicionar `spectral_data` ao inventário, aos depósitos, à identificação visual e ao save v55.
4. Adicionar a matriz espectral como módulo construível da nave e aplicar a economia de combustível ao planejamento e à execução de rotas.
5. Cobrir cada entrada do catálogo e testar um ciclo completo com itens transportados, matriz, cálculo de combustível, save/load e migração v54.
6. Manter cada GDScript abaixo de 400 linhas.

## Verificação e critérios de saída

- Todos os 118 produtos periódicos têm um ID de entrada aceito no modo espectral.
- Um ciclo real consome a barra e produz o dado; esteiras e depósitos mantêm o item; o modo automático continua convertendo minério cru como antes.
- A matriz espectral exige dados produzidos pela fábrica e reduz em uma unidade o combustível de uma rota viável, nunca abaixo de um.
- Save v55 mantém buffers, item, peça da nave e combustível; v54 carrega com os novos campos neutros e preserva a nave anterior.
- Passam a suíte completa, o smoke, exports Android/Web/Windows e deploy Pages.

## Fora deste pacote

- Criar 118 receitas individuais ou inventar cadeias de subprodutos para cada elemento.
- Alterar receitas existentes de combustível, bronze, nichrome, aço ou circuito.
- Usar geração de imagem ou áudio.

## Registro de execução

Plano publicado após 0.89 ficar estável em `master`, no código `d347c2d` e Actions #187.

- Implementação: commit `a740b13` em `master`; fundidora espectral, logística por esteiras/depósitos, matriz de nave e save v55.
- Verificação local: importação do Godot e suíte completa passaram, incluindo cobertura dos 118 produtos, quatro classes de fonte, produção, transporte, compra da matriz, economia por rota, save/load e migração v54.
- Actions: run #189 (`50563408223`) passou gameplay smoke, Android, Web, Windows e Pages. Update 0.90 está estável.
