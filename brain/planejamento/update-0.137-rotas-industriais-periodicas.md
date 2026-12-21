# Update 0.137 — Rotas úteis dos elementos

## Lacuna confirmada

O catálogo reconhece os 118 elementos e o refino agrupa as entradas por quatro fontes. Cada saída já tem um consumidor real — liga estrutural no casco, combustível na nave e no gerador, célula isotópica no gerador e malha de ressonância no scanner — mas a tabela não conta esse caminho ao jogador e a regressão não percorre as 118 entradas até um destino.

## Objetivo

Fazer o catálogo explicar de onde sai cada barra, em que a fundição a transforma e qual equipamento consome o resultado. Confirmar que nenhum dos 118 elementos termina numa saída sem uso.

## Escopo

1. Representar as quatro rotas em dados pequenos e claros, reutilizados pelo refino e pela interface.
2. Vincular cada rota a um consumidor implementado: `structural_alloy` → casco; `refined_fuel` → tanques da nave e gerador; `isotope_cell` → gerador; `resonance_lattice` → scanner orbital.
3. Mostrar o destino industrial da entrada selecionada na tabela periódica, junto da origem e da barra.
4. Testar todas as 118 entradas, a produção da família correta, consumidores reais e a descrição exibida pelo catálogo.
5. Manter o catálogo de materiais, as receitas curtas e o save atual; não adicionar uma receita diferente para cada elemento.

## Fora deste pacote

- Criar 118 cadeias químicas ou receitas individuais.
- Adicionar novas saídas industriais sem consumidor no jogo.
- Alterar save, balancear comércio ou inventar novos sistemas de pesquisa.

## Critérios de saída

- Os 118 elementos têm origem, produto de refino e destino industrial não vazio.
- Cada uma das quatro saídas é aceita por seu consumidor real em jogo.
- A tabela mostra a rota do elemento selecionado sem esconder os dados de origem e barra.
- A regressão percorre todos os 118 elementos; suíte, exports Android/Web/Windows e Pages passam.

## Tarefas

- [x] Definir as rotas reutilizáveis e ligar cada saída aos consumidores já existentes.
- [x] Mostrar a rota na tabela periódica.
- [x] Cobrir catálogo, refino, consumo e save existente com regressão.
- [x] Atualizar wiki e matriz com o resultado observado.
- [x] Passar localmente as 67 verificações, incluindo as 118 rotas.
- [x] Validar o pacote no workflow e no Pages: Actions #341 passou smoke, exports Android/Web/Windows e Pages.

## Registro de execução

- A fundição mantém quatro rotas compartilhadas; não foram criadas 118 receitas.
- A tabela mostra a saída industrial e o consumidor do elemento selecionado.
- As 67 verificações locais passaram, incluindo casco, combustível/gerador, célula isotópica e scanner.
- Actions #341 passou; `/`, `/wiki/` e `/jogo/` responderam HTTP 200 e a wiki publicada contém os destinos industriais dos 118 elementos.
